//! Lưu trữ cục bộ của AIO. Đây là nơi duy nhất mở file SQLite.

mod attachments;
pub mod backup;
mod entity;
pub mod records;

use std::path::{Path, PathBuf};

use jiff::Timestamp;
use rusqlite::{Connection, OptionalExtension, ToSql, params, params_from_iter};

pub use entity::Entity;
use entity::TariffVersionRow;
use records::TariffVersion;

/// Migration chỉ thêm vào cuối, không sửa mục đã phát hành.
const MIGRATIONS: &[&str] = &[
    include_str!("../migrations/0001_init.sql"),
    include_str!("../migrations/0002_photos_budgets_vehicles_food.sql"),
    include_str!("../migrations/0003_scans.sql"),
];

#[derive(Debug)]
pub enum StoreError {
    NotFound,
    /// File dữ liệu được tạo bởi phiên bản ứng dụng mới hơn.
    NewerSchema,
    WrongPassword,
    BadBackup,
    /// Lỗi SQLite hoặc hệ thống file. Chuỗi chỉ để ghi log kỹ thuật.
    Internal(String),
}

impl From<rusqlite::Error> for StoreError {
    fn from(e: rusqlite::Error) -> Self {
        Self::Internal(e.to_string())
    }
}
impl From<serde_json::Error> for StoreError {
    fn from(e: serde_json::Error) -> Self {
        Self::Internal(e.to_string())
    }
}
impl From<std::io::Error> for StoreError {
    fn from(e: std::io::Error) -> Self {
        Self::Internal(e.to_string())
    }
}

pub type Result<T> = std::result::Result<T, StoreError>;

pub struct Store {
    db: Connection,
    path: PathBuf,
}

fn now() -> String {
    Timestamp::now().to_string()
}

fn new_id() -> String {
    uuid::Uuid::now_v7().to_string()
}

pub(crate) fn schema_version(db: &Connection) -> Result<usize> {
    Ok(db.query_row("PRAGMA user_version", [], |r| r.get::<_, i64>(0))? as usize)
}

impl Store {
    /// Mở hoặc tạo file dữ liệu, nâng cấp schema nếu cần.
    pub fn open(path: &Path) -> Result<Self> {
        let mut db = Connection::open(path)?;
        // WAL + NORMAL: ghi nhanh, vẫn an toàn khi ứng dụng bị tắt đột ngột.
        db.pragma_update(None, "journal_mode", "WAL")?;
        db.pragma_update(None, "synchronous", "NORMAL")?;
        db.pragma_update(None, "foreign_keys", "ON")?;

        let current = schema_version(&db)?;
        if current > MIGRATIONS.len() {
            return Err(StoreError::NewerSchema);
        }
        if current > 0 && current < MIGRATIONS.len() {
            // Giữ một bản sao trước khi nâng cấp, phòng khi cần cứu dữ liệu.
            snapshot(&db, &path.with_extension(format!("v{current}.bak")))?;
        }
        for (index, sql) in MIGRATIONS.iter().enumerate().skip(current) {
            let tx = db.transaction()?;
            tx.execute_batch(sql)?;
            tx.pragma_update(None, "user_version", index as i64 + 1)?;
            tx.commit()?;
        }
        let store = Self {
            db,
            path: path.to_owned(),
        };
        store.sweep_photos()?;
        Ok(store)
    }

    /// Thêm mới nếu `id` rỗng, ngược lại cập nhật. Trả về ID.
    pub fn save<T: Entity>(&self, record: &T) -> Result<String> {
        let id = if record.id().is_empty() {
            new_id()
        } else {
            record.id().to_owned()
        };
        let columns = T::COLUMNS.join(", ");
        let holders = vec!["?"; T::COLUMNS.len() + 2].join(", ");
        let updates: Vec<String> = T::COLUMNS[1..]
            .iter()
            .map(|c| format!("{c} = excluded.{c}"))
            .collect();
        let sql = format!(
            "INSERT INTO {} ({columns}, created_at, updated_at, rev) VALUES ({holders}, 1)
             ON CONFLICT (id) DO UPDATE SET {}, updated_at = excluded.updated_at, rev = rev + 1",
            T::TABLE,
            updates.join(", ")
        );
        let now = now();
        let mut values = record.params();
        values[0] = &id;
        values.push(&now);
        values.push(&now);
        self.db.execute(&sql, params_from_iter(values))?;
        Ok(id)
    }

    pub fn get<T: Entity>(&self, id: &str) -> Result<T> {
        self.query::<T>("id = ?", &[&id])?
            .into_iter()
            .next()
            .ok_or(StoreError::NotFound)
    }

    pub fn list<T: Entity>(&self) -> Result<Vec<T>> {
        self.query("1", &[])
    }

    /// `filter` là mệnh đề WHERE viết sẵn trong mã nguồn; giá trị luôn đi qua tham số.
    pub fn query<T: Entity>(&self, filter: &str, args: &[&dyn ToSql]) -> Result<Vec<T>> {
        let sql = format!(
            "SELECT {} FROM {} WHERE deleted_at IS NULL AND ({filter}) ORDER BY id",
            T::COLUMNS.join(", "),
            T::TABLE
        );
        let mut statement = self.db.prepare_cached(&sql)?;
        let rows = statement.query_map(args, |row| T::from_row(row))?;
        Ok(rows.collect::<rusqlite::Result<_>>()?)
    }

    /// Xóa mềm: ẩn khỏi mọi truy vấn nhưng còn trong file, để đồng bộ sau này biết là đã xóa.
    pub fn delete<T: Entity>(&self, id: &str) -> Result<()> {
        self.delete_where::<T>("id", id)
    }

    /// Xóa mọi bản ghi có `column` bằng `value`, dùng khi xóa bản ghi cha.
    pub fn delete_where<T: Entity>(&self, column: &'static str, value: &str) -> Result<()> {
        let sql = format!(
            "UPDATE {} SET deleted_at = ?1, updated_at = ?1, rev = rev + 1
             WHERE {column} = ?2 AND deleted_at IS NULL",
            T::TABLE
        );
        self.db.execute(&sql, params![now(), value])?;
        Ok(())
    }

    /// Xóa hẳn, không để lại bản ghi đã xóa. Chỉ dùng cho dữ liệu riêng tư không đồng bộ.
    pub fn purge<T: Entity>(&self, filter: &'static str, args: &[&dyn ToSql]) -> Result<()> {
        self.db
            .execute(&format!("DELETE FROM {} WHERE {filter}", T::TABLE), args)?;
        Ok(())
    }

    /// Chạy nhiều thao tác như một: lỗi giữa chừng thì hoàn tác tất cả.
    pub fn atomically<T, E: From<StoreError>>(
        &self,
        work: impl FnOnce(&Self) -> std::result::Result<T, E>,
    ) -> std::result::Result<T, E> {
        let tx = self.db.unchecked_transaction().map_err(StoreError::from)?;
        let value = work(self)?;
        tx.commit().map_err(StoreError::from)?;
        Ok(value)
    }

    pub fn save_tariff_version(&self, version: &TariffVersion) -> Result<String> {
        self.save(&version.to_row()?)
    }

    pub fn tariff_versions(&self, tariff_id: &str) -> Result<Vec<TariffVersion>> {
        self.query::<TariffVersionRow>("tariff_id = ?", &[&tariff_id])?
            .into_iter()
            .map(|r| Ok(TariffVersion::from_stored(r)?))
            .collect()
    }

    pub fn delete_tariff_versions(&self, tariff_id: &str) -> Result<()> {
        self.delete_where::<TariffVersionRow>("tariff_id", tariff_id)
    }

    pub fn setting(&self, key: &str) -> Result<Option<String>> {
        Ok(self
            .db
            .query_row("SELECT value FROM settings WHERE key = ?", [key], |r| {
                r.get(0)
            })
            .optional()?)
    }

    pub fn set_setting(&self, key: &str, value: &str) -> Result<()> {
        self.db.execute(
            "INSERT INTO settings VALUES (?1, ?2) ON CONFLICT (key) DO UPDATE SET value = ?2",
            [key, value],
        )?;
        Ok(())
    }

    pub fn touch_tool(&self, tool_id: &str) -> Result<()> {
        self.db.execute(
            "INSERT INTO tool_state (tool_id, last_used_at) VALUES (?1, ?2)
             ON CONFLICT (tool_id) DO UPDATE SET last_used_at = ?2",
            [tool_id, &now()],
        )?;
        Ok(())
    }

    pub fn set_favorite(&self, tool_id: &str, favorite: bool) -> Result<()> {
        self.db.execute(
            "INSERT INTO tool_state (tool_id, favorite_at) VALUES (?1, ?2)
             ON CONFLICT (tool_id) DO UPDATE SET favorite_at = ?2",
            params![tool_id, favorite.then(now)],
        )?;
        Ok(())
    }

    /// Công cụ yêu thích, theo thứ tự đã thêm.
    pub fn favorite_tools(&self) -> Result<Vec<String>> {
        self.tool_ids("favorite_at IS NOT NULL ORDER BY favorite_at")
    }

    /// Công cụ vừa dùng, mới nhất trước.
    pub fn recent_tools(&self) -> Result<Vec<String>> {
        self.tool_ids("last_used_at IS NOT NULL ORDER BY last_used_at DESC")
    }

    fn tool_ids(&self, tail: &str) -> Result<Vec<String>> {
        let sql = format!("SELECT tool_id FROM tool_state WHERE {tail}");
        let mut statement = self.db.prepare_cached(&sql)?;
        let rows = statement.query_map([], |r| r.get(0))?;
        Ok(rows.collect::<rusqlite::Result<_>>()?)
    }

    /// Xóa toàn bộ dữ liệu người dùng, không khôi phục được.
    pub fn erase_all(&self) -> Result<()> {
        self.atomically(|store| {
            for table in backup::TABLES.iter().rev() {
                store.db.execute(&format!("DELETE FROM {table}"), [])?;
            }
            Ok::<_, StoreError>(())
        })?;
        self.sweep_photos()?;
        // Dọn cả phần còn sót trong file, và các bản sao cũ.
        self.db
            .execute_batch("VACUUM; PRAGMA wal_checkpoint(TRUNCATE)")?;
        if let Some(dir) = self.path.parent() {
            for entry in std::fs::read_dir(dir)? {
                let path = entry?.path();
                if path.extension().is_some_and(|e| e == "bak") {
                    std::fs::remove_file(path)?;
                }
            }
        }
        Ok(())
    }
}

fn snapshot(db: &Connection, to: &Path) -> Result<()> {
    if to.exists() {
        std::fs::remove_file(to)?;
    }
    db.execute("VACUUM INTO ?", [to.to_string_lossy()])?;
    Ok(())
}
