//! Ảnh đính kèm. Bảng `attachments` là nguồn sự thật; file không có dòng tương ứng là rác.

use std::{collections::HashSet, fs, path::PathBuf};

use crate::{Result, Store, StoreError, new_id, records::Attachment};

impl Store {
    fn photo_dir(&self) -> PathBuf {
        self.path.with_file_name("attachments")
    }

    /// Đường dẫn file của một ảnh. ID có thể đến từ file sao lưu, nên phải là UUID thật
    /// để không ghi được ra ngoài thư mục.
    pub fn photo_path(&self, id: &str) -> Result<PathBuf> {
        let id = uuid::Uuid::parse_str(id).map_err(|_| StoreError::BadBackup)?;
        Ok(self.photo_dir().join(format!("{id}.jpg")))
    }

    pub(crate) fn write_photo(&self, id: &str, bytes: &[u8]) -> Result<()> {
        fs::create_dir_all(self.photo_dir())?;
        Ok(fs::write(self.photo_path(id)?, bytes)?)
    }

    pub fn add_photo(&self, owner_id: &str, jpeg: &[u8]) -> Result<String> {
        let id = new_id();
        self.write_photo(&id, jpeg)?;
        self.save(&Attachment {
            id,
            owner_id: owner_id.to_owned(),
        })
    }

    pub fn photos_of(&self, owner_id: &str) -> Result<Vec<Attachment>> {
        self.query("owner_id = ?", &[&owner_id])
    }

    /// Xóa các file ảnh không còn bản ghi nào dùng. Gọi sau khi xóa bản ghi và đã commit.
    pub fn sweep_photos(&self) -> Result<()> {
        let Ok(files) = fs::read_dir(self.photo_dir()) else {
            return Ok(()); // Chưa từng có ảnh.
        };
        let used: HashSet<String> = self
            .list::<Attachment>()?
            .into_iter()
            .map(|a| a.id)
            .collect();
        for file in files {
            let path = file?.path();
            let known = path
                .file_stem()
                .and_then(|s| s.to_str())
                .is_some_and(|s| used.contains(s));
            if !known {
                fs::remove_file(path)?;
            }
        }
        Ok(())
    }
}
