-- Ảnh đính kèm. File nằm ở thư mục attachments/, tên là `<id>.jpg`.
CREATE TABLE attachments (
  id TEXT PRIMARY KEY,
  -- ID của tài sản, lần sửa chữa hoặc khoản thu chi. ID là UUID nên không trùng giữa các bảng.
  owner_id TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;
CREATE INDEX attachments_by_owner ON attachments (owner_id) WHERE deleted_at IS NULL;

-- Hạn mức chi mỗi tháng cho một danh mục.
CREATE TABLE budgets (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL,
  amount INTEGER NOT NULL CHECK (amount > 0),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;
CREATE UNIQUE INDEX budgets_by_category ON budgets (category_id) WHERE deleted_at IS NULL;

-- Khoản thu chi lặp lại. Kỳ thứ n rơi vào start_on + n × every_months, nên khoản ngày 31
-- không bị trôi dần về ngày 28 sau tháng Hai.
CREATE TABLE recurring (
  id TEXT PRIMARY KEY,
  is_income INTEGER NOT NULL,
  amount INTEGER NOT NULL CHECK (amount > 0),
  category_id TEXT NOT NULL,
  note TEXT NOT NULL,
  start_on TEXT NOT NULL,
  every_months INTEGER NOT NULL CHECK (every_months BETWEEN 1 AND 120),
  -- Số kỳ đã ghi vào sổ hoặc bỏ qua.
  handled INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

-- Phần riêng của xe. Tên, giá mua, bảo hành, bảo trì, sửa chữa dùng chung với tài sản.
CREATE TABLE vehicles (
  id TEXT PRIMARY KEY,
  asset_id TEXT NOT NULL REFERENCES assets (id),
  plate TEXT NOT NULL,
  energy TEXT NOT NULL CHECK (energy IN ('petrol', 'diesel', 'electric')),
  inspection_until TEXT,
  insurance_until TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

CREATE TABLE fuel_logs (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL REFERENCES vehicles (id),
  filled_on TEXT NOT NULL,
  odometer INTEGER NOT NULL CHECK (odometer >= 0),
  -- Lít hoặc kWh.
  quantity TEXT NOT NULL,
  cost INTEGER NOT NULL CHECK (cost >= 0),
  -- Chỉ tính được mức tiêu thụ giữa hai lần đổ đầy.
  is_full INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

CREATE TABLE food_items (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  place TEXT NOT NULL CHECK (place IN ('fridge', 'freezer', 'pantry')),
  quantity TEXT NOT NULL,
  expires_on TEXT NOT NULL,
  -- NULL khi còn; 'eaten' hoặc 'wasted' khi đã hết.
  outcome TEXT CHECK (outcome IN ('eaten', 'wasted')),
  finished_on TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;

CREATE TABLE shopping_items (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  quantity TEXT NOT NULL,
  is_done INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  rev INTEGER NOT NULL
) STRICT, WITHOUT ROWID;
