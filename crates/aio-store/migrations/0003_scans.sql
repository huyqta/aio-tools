-- Lịch sử quét mã. Chỉ có dữ liệu khi người dùng bật; xóa là xóa hẳn, không giữ dấu vết.
CREATE TABLE scans (
  id TEXT PRIMARY KEY,
  content TEXT NOT NULL,
  -- Thời điểm UTC theo ISO 8601.
  scanned_at TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;
