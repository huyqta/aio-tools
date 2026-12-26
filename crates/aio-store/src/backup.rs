//! Sao lưu và khôi phục toàn bộ dữ liệu trong một file mã hóa bằng mật khẩu.
//!
//! Định dạng: `AIOBAK1\n` | salt 16 byte | nonce 24 byte | bản mã XChaCha20-Poly1305.
//! Khóa sinh từ mật khẩu bằng Argon2id. Phần đầu file được xác thực cùng bản mã.

use argon2::{Algorithm, Argon2, Params, Version};
use base64::{Engine, prelude::BASE64_STANDARD as BASE64};
use chacha20poly1305::{
    KeyInit, XChaCha20Poly1305, XNonce,
    aead::{Aead, Payload},
};
use rusqlite::{params_from_iter, types::Value as SqlValue};
use serde::{Deserialize, Serialize};
use serde_json::Value;

use crate::{MIGRATIONS, Result, Store, StoreError, records::Attachment, schema_version, snapshot};

const MAGIC: &[u8; 8] = b"AIOBAK1\n";
const SALT: usize = 16;
const NONCE: usize = 24;
const HEADER: usize = MAGIC.len() + SALT + NONCE;

/// Mọi bảng dữ liệu, bảng cha đứng trước bảng con.
pub const TABLES: &[&str] = &[
    "settings",
    "tool_state",
    "tariffs",
    "tariff_versions",
    "meters",
    "readings",
    "assets",
    "maintenance_tasks",
    "service_logs",
    "categories",
    "transactions",
    "attachments",
    "budgets",
    "recurring",
    "vehicles",
    "fuel_logs",
    "food_items",
    "shopping_items",
    "scans",
];

#[derive(Serialize, Deserialize)]
struct Dump {
    schema_version: usize,
    created_at: String,
    tables: Vec<Table>,
    /// Bản sao lưu từ schema 1 chưa có trường này.
    #[serde(default)]
    photos: Vec<Photo>,
}

#[derive(Serialize, Deserialize)]
struct Photo {
    id: String,
    base64: String,
}

#[derive(Serialize, Deserialize)]
struct Table {
    name: String,
    columns: Vec<String>,
    rows: Vec<Vec<Value>>,
}

fn cipher(password: &str, salt: &[u8]) -> Result<XChaCha20Poly1305> {
    let internal = |e: argon2::Error| StoreError::Internal(e.to_string());
    // 19 MiB, 2 vòng: mức tối thiểu OWASP khuyến nghị cho Argon2id.
    let params = Params::new(19 * 1024, 2, 1, Some(32)).map_err(internal)?;
    let mut key = [0u8; 32];
    Argon2::new(Algorithm::Argon2id, Version::V0x13, params)
        .hash_password_into(password.as_bytes(), salt, &mut key)
        .map_err(internal)?;
    Ok(XChaCha20Poly1305::new(&key.into()))
}

fn seal(plain: &[u8], password: &str) -> Result<Vec<u8>> {
    let mut header = [0u8; HEADER];
    header[..MAGIC.len()].copy_from_slice(MAGIC);
    getrandom::fill(&mut header[MAGIC.len()..]).map_err(|e| StoreError::Internal(e.to_string()))?;
    let (salt, nonce) = header[MAGIC.len()..].split_at(SALT);
    let nonce = XNonce::try_from(nonce).map_err(|_| StoreError::BadBackup)?;
    let sealed = cipher(password, salt)?
        .encrypt(
            &nonce,
            Payload {
                msg: plain,
                aad: &header,
            },
        )
        .map_err(|_| StoreError::Internal("encrypt".into()))?;
    Ok([header.as_slice(), &sealed].concat())
}

fn open(file: &[u8], password: &str) -> Result<Vec<u8>> {
    if file.len() < HEADER || !file.starts_with(MAGIC) {
        return Err(StoreError::BadBackup);
    }
    let (header, sealed) = file.split_at(HEADER);
    let (salt, nonce) = header[MAGIC.len()..].split_at(SALT);
    let nonce = XNonce::try_from(nonce).map_err(|_| StoreError::BadBackup)?;
    cipher(password, salt)?
        .decrypt(
            &nonce,
            Payload {
                msg: sealed,
                aad: header,
            },
        )
        // Không phân biệt được sai mật khẩu với file bị sửa; sai mật khẩu phổ biến hơn.
        .map_err(|_| StoreError::WrongPassword)
}

impl Store {
    pub fn export_backup(&self, password: &str) -> Result<Vec<u8>> {
        let mut tables = Vec::new();
        for name in TABLES {
            let mut statement = self.db.prepare(&format!("SELECT * FROM {name}"))?;
            let columns: Vec<String> = statement.column_names().map(ToOwned::to_owned).collect();
            let rows = statement
                .query_map([], |row| {
                    (0..columns.len())
                        .map(|i| {
                            Ok(match row.get::<_, SqlValue>(i)? {
                                SqlValue::Null => Value::Null,
                                SqlValue::Integer(n) => n.into(),
                                SqlValue::Real(n) => n.into(),
                                SqlValue::Text(s) => s.into(),
                                // Schema không có cột BLOB.
                                SqlValue::Blob(_) => Value::Null,
                            })
                        })
                        .collect::<rusqlite::Result<Vec<Value>>>()
                })?
                .collect::<rusqlite::Result<_>>()?;
            tables.push(Table {
                name: (*name).to_owned(),
                columns,
                rows,
            });
        }
        let dump = Dump {
            schema_version: schema_version(&self.db)?,
            created_at: crate::now(),
            tables,
            photos: self.dump_photos()?,
        };
        seal(&serde_json::to_vec(&dump)?, password)
    }

    /// Thay toàn bộ dữ liệu hiện có bằng bản sao lưu. Lỗi thì dữ liệu cũ giữ nguyên.
    pub fn import_backup(&self, file: &[u8], password: &str) -> Result<()> {
        let dump: Dump =
            serde_json::from_slice(&open(file, password)?).map_err(|_| StoreError::BadBackup)?;
        if dump.schema_version > MIGRATIONS.len() {
            return Err(StoreError::NewerSchema);
        }
        snapshot(&self.db, &self.path.with_extension("before-import.bak"))?;
        // Ghi ảnh trước: tên là UUID nên không đè ảnh cũ, và nếu khôi phục lỗi thì
        // `sweep_photos` dọn các ảnh thừa.
        for photo in &dump.photos {
            let bytes = BASE64
                .decode(&photo.base64)
                .map_err(|_| StoreError::BadBackup)?;
            self.write_photo(&photo.id, &bytes)?;
        }
        let restored = self.atomically(|store| {
            for table in TABLES.iter().rev() {
                store.db.execute(&format!("DELETE FROM {table}"), [])?;
            }
            for name in TABLES {
                if let Some(table) = dump.tables.iter().find(|t| t.name == *name) {
                    store.insert_rows(name, table)?;
                }
            }
            Ok(())
        });
        self.sweep_photos()?;
        restored
    }

    fn dump_photos(&self) -> Result<Vec<Photo>> {
        let mut photos = Vec::new();
        for a in self.list::<Attachment>()? {
            // Thiếu một file ảnh không được làm hỏng cả bản sao lưu.
            if let Ok(bytes) = std::fs::read(self.photo_path(&a.id)?) {
                photos.push(Photo {
                    id: a.id,
                    base64: BASE64.encode(bytes),
                });
            }
        }
        Ok(photos)
    }

    fn insert_rows(&self, name: &str, table: &Table) -> Result<()> {
        // Tên cột đến từ file, nên chỉ nhận cột có thật trong schema.
        let known: Vec<String> = self
            .db
            .prepare(&format!("SELECT * FROM {name}"))?
            .column_names()
            .map(ToOwned::to_owned)
            .collect();
        if table.columns.iter().any(|c| !known.contains(c)) {
            return Err(StoreError::BadBackup);
        }
        let sql = format!(
            "INSERT INTO {name} ({}) VALUES ({})",
            table.columns.join(", "),
            vec!["?"; table.columns.len()].join(", ")
        );
        let mut statement = self.db.prepare(&sql)?;
        for row in &table.rows {
            let values = row
                .iter()
                .map(|v| match v {
                    Value::Null => Ok(SqlValue::Null),
                    Value::Number(n) => n
                        .as_i64()
                        .map(SqlValue::Integer)
                        .ok_or(StoreError::BadBackup),
                    Value::String(s) => Ok(SqlValue::Text(s.clone())),
                    _ => Err(StoreError::BadBackup),
                })
                .collect::<Result<Vec<_>>>()?;
            statement
                .execute(params_from_iter(values))
                .map_err(|_| StoreError::BadBackup)?;
        }
        Ok(())
    }
}
