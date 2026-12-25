-- Mọi bảng dữ liệu người dùng có created_at, updated_at, deleted_at (UTC, ISO 8601)
-- và rev tăng dần, để sau này đồng bộ được mà không phải đổi schema.
-- Ngày lịch lưu dạng 'YYYY-MM-DD'. Tiền là số nguyên theo đơn vị nhỏ nhất (VND: đồng).

CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
) STRICT, WITHOUT ROWID;

CREATE TABLE tool_state (
  tool_id TEXT PRIMARY KEY,
  favorite_at TEXT,
  last_used_at TEXT
) STRICT, WITHOUT ROWID;

CREATE TABLE tariffs (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  utility TEXT NOT NULL CHECK (utility IN ('electricity', 'water')),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

CREATE TABLE tariff_versions (
  id TEXT PRIMARY KEY,
  tariff_id TEXT NOT NULL REFERENCES tariffs (id),
  effective_from TEXT NOT NULL,
  vat_percent TEXT NOT NULL,
  tiers TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

CREATE TABLE meters (
  id TEXT PRIMARY KEY,
  utility TEXT NOT NULL CHECK (utility IN ('electricity', 'water')),
  name TEXT NOT NULL,
  -- ID trong bảng tariffs hoặc ID biểu giá đóng kèm ứng dụng, nên không có khóa ngoại.
  tariff_id TEXT,
  households INTEGER NOT NULL CHECK (households BETWEEN 1 AND 1000),
  remind_day INTEGER CHECK (remind_day BETWEEN 1 AND 31),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

CREATE TABLE readings (
  id TEXT PRIMARY KEY,
  meter_id TEXT NOT NULL REFERENCES meters (id),
  read_on TEXT NOT NULL,
  value TEXT NOT NULL,
  -- Công tơ mới hoặc quay về 0: không tính tiêu thụ so với lần trước.
  is_start INTEGER NOT NULL,
  source TEXT NOT NULL CHECK (source IN ('manual', 'ocr')),
  note TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;
CREATE UNIQUE INDEX readings_by_day ON readings (meter_id, read_on) WHERE deleted_at IS NULL;

CREATE TABLE assets (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  location TEXT NOT NULL,
  brand TEXT NOT NULL,
  model TEXT NOT NULL,
  serial TEXT NOT NULL,
  supplier TEXT NOT NULL,
  purchased_on TEXT,
  price INTEGER,
  warranty_until TEXT,
  note TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

CREATE TABLE maintenance_tasks (
  id TEXT PRIMARY KEY,
  asset_id TEXT REFERENCES assets (id),
  name TEXT NOT NULL,
  -- NULL: việc làm một lần.
  every_months INTEGER CHECK (every_months BETWEEN 1 AND 240),
  -- NULL: đã xong, không còn lần nào.
  next_on TEXT,
  note TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

-- Lịch sử bảo trì lẫn sửa chữa.
CREATE TABLE service_logs (
  id TEXT PRIMARY KEY,
  asset_id TEXT REFERENCES assets (id),
  task_id TEXT REFERENCES maintenance_tasks (id),
  title TEXT NOT NULL,
  done_on TEXT NOT NULL,
  cost INTEGER,
  provider TEXT NOT NULL,
  note TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

CREATE TABLE categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  is_income INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

CREATE TABLE transactions (
  id TEXT PRIMARY KEY,
  is_income INTEGER NOT NULL,
  amount INTEGER NOT NULL CHECK (amount > 0),
  -- ID trong bảng categories hoặc ID danh mục có sẵn.
  category_id TEXT NOT NULL,
  happened_on TEXT NOT NULL,
  note TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;
CREATE INDEX transactions_by_day ON transactions (happened_on) WHERE deleted_at IS NULL;
