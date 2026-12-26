//! Các bản ghi. Ngày là `YYYY-MM-DD`; số đo là số thập phân dạng chuẩn; tiền là số nguyên đồng.
//! `id` rỗng nghĩa là bản ghi mới, kho lưu trữ sẽ tạo ID.
//!
//! Module này chỉ chứa dữ liệu vì bộ sinh cầu nối Flutter đọc nó. Cách lưu nằm ở `entity`.

use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Utility {
    Electricity,
    Water,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ReadingSource {
    Manual,
    Ocr,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Meter {
    pub id: String,
    pub utility: Utility,
    pub name: String,
    pub tariff_id: Option<String>,
    /// Số hộ dùng chung công tơ; định mức mỗi bậc nhân với số này.
    pub households: u32,
    /// Ngày trong tháng cần nhắc ghi chỉ số.
    pub remind_day: Option<u32>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Reading {
    pub id: String,
    pub meter_id: String,
    pub read_on: String,
    pub value: String,
    pub is_start: bool,
    pub source: ReadingSource,
    pub note: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Tariff {
    pub id: String,
    pub name: String,
    pub utility: Utility,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Asset {
    pub id: String,
    pub name: String,
    pub category: String,
    pub location: String,
    pub brand: String,
    pub model: String,
    pub serial: String,
    pub supplier: String,
    pub purchased_on: Option<String>,
    pub price: Option<i64>,
    pub warranty_until: Option<String>,
    pub note: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MaintenanceTask {
    pub id: String,
    pub asset_id: Option<String>,
    pub name: String,
    pub every_months: Option<u32>,
    pub next_on: Option<String>,
    pub note: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ServiceLog {
    pub id: String,
    pub asset_id: Option<String>,
    pub task_id: Option<String>,
    pub title: String,
    pub done_on: String,
    pub cost: Option<i64>,
    pub provider: String,
    pub note: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Category {
    pub id: String,
    pub name: String,
    pub is_income: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Transaction {
    pub id: String,
    pub is_income: bool,
    pub amount: i64,
    pub category_id: String,
    pub happened_on: String,
    pub note: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum VehicleEnergy {
    Petrol,
    Diesel,
    Electric,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FoodPlace {
    Fridge,
    Freezer,
    Pantry,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FoodOutcome {
    Eaten,
    Wasted,
}

/// Ảnh gắn với một bản ghi khác. Nội dung nằm trong file riêng.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Attachment {
    pub id: String,
    pub owner_id: String,
}

/// Hạn mức chi mỗi tháng.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Budget {
    pub id: String,
    pub category_id: String,
    pub amount: i64,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Recurring {
    pub id: String,
    pub is_income: bool,
    pub amount: i64,
    pub category_id: String,
    pub note: String,
    /// Ngày của kỳ đầu tiên.
    pub start_on: String,
    pub every_months: u32,
    /// Số kỳ đã ghi vào sổ hoặc bỏ qua.
    pub handled: u32,
}

/// Phần riêng của xe; tên và phần còn lại nằm ở tài sản `asset_id`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Vehicle {
    pub id: String,
    pub asset_id: String,
    pub plate: String,
    pub energy: VehicleEnergy,
    pub inspection_until: Option<String>,
    pub insurance_until: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FuelLog {
    pub id: String,
    pub vehicle_id: String,
    pub filled_on: String,
    pub odometer: i64,
    /// Lít hoặc kWh.
    pub quantity: String,
    pub cost: i64,
    pub is_full: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FoodItem {
    pub id: String,
    pub name: String,
    pub place: FoodPlace,
    pub quantity: String,
    pub expires_on: String,
    pub outcome: Option<FoodOutcome>,
    pub finished_on: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ShoppingItem {
    pub id: String,
    pub name: String,
    pub quantity: String,
    pub is_done: bool,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct TariffTier {
    pub up_to: Option<String>,
    pub price: String,
}

/// Giá có hiệu lực từ một ngày.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TariffVersion {
    pub id: String,
    pub tariff_id: String,
    pub effective_from: String,
    pub vat_percent: String,
    pub tiers: Vec<TariffTier>,
}

/// Một mã đã quét, chỉ lưu khi người dùng bật lịch sử.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Scan {
    pub id: String,
    pub content: String,
    pub scanned_at: String,
}
