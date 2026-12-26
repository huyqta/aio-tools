//! Kiểu dữ liệu trao đổi với UI. Số thập phân là chuỗi dạng chuẩn (xem `decimal`),
//! ngày là `YYYY-MM-DD`.

use aio_store::records::{
    Asset, FoodItem, FuelLog, MaintenanceTask, Meter, Reading, Recurring, ServiceLog,
    TariffVersion, Transaction, Utility, Vehicle,
};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ErrorCode {
    Required,
    InvalidNumber,
    TooLong,
    MustBePositive,
    Negative,
    OutOfRange,
    InvalidDate,
    DateOrder,
    FutureDate,
    DuplicateDate,
    /// Chỉ số nhỏ hơn lần ghi trước.
    ReadingTooLow,
    /// Chỉ số lớn hơn lần ghi sau.
    ReadingTooHigh,
    /// Các bậc giá không tăng dần hoặc thiếu bậc cuối.
    InvalidTiers,
    /// Số km không khớp với thứ tự ngày của các lần đổ khác.
    OdometerOrder,
    /// Văn bản không đúng định dạng cần giải mã.
    InvalidFormat,
    /// PDF có mật khẩu hoặc bị tác giả giới hạn quyền chỉnh sửa.
    PdfLocked,
    /// Không trang nào còn lại sau khi chỉnh sửa.
    NoPages,
    /// File đã gọn, nén thêm không nhỏ hơn.
    AlreadySmall,
    InUse,
    NotFound,
    WeakPassword,
    WrongPassword,
    BadBackup,
    NewerData,
    Storage,
}

/// Lỗi trả về UI. `field` là ID của ô nhập gây lỗi, nếu có.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct AppError {
    pub code: ErrorCode,
    pub field: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ToolInfo {
    pub id: String,
    pub category: String,
}

/// Tên và từ khóa của một công cụ, theo ngôn ngữ đang dùng.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SearchEntry {
    pub id: String,
    pub name: String,
    pub keywords: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DateDifference {
    pub total_days: i64,
    pub years: i32,
    pub months: i32,
    pub days: i32,
    pub weekdays: i64,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ZoneResult {
    /// `YYYY-MM-DDTHH:MM`
    pub local_time: String,
    pub difference_minutes: i32,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ShapeInfo {
    pub id: String,
    pub is_solid: bool,
    pub dimensions: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MeasureResult {
    pub id: String,
    /// `m`, `m²`, `m³` hoặc `l`.
    pub symbol: String,
    pub value: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ApplianceEnergy {
    pub kwh_per_month: String,
    /// Phần tiền tăng thêm trên hóa đơn, gồm VAT.
    pub extra_cost: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LoanRow {
    pub month: u32,
    pub payment: String,
    pub principal: String,
    pub interest: String,
    pub balance: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LoanResult {
    pub first_payment: String,
    pub last_payment: String,
    pub total_interest: String,
    pub total_paid: String,
    pub rows: Vec<LoanRow>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct GrowthRow {
    pub year: u32,
    pub contributed: String,
    pub interest: String,
    pub balance: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PriceItem {
    pub price: String,
    pub quantity: String,
    pub unit_id: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PriceRank {
    /// Giá cho một đơn vị so sánh.
    pub unit_price: String,
    /// `kg`, `l` hoặc `piece`.
    pub per: String,
    pub is_cheapest: bool,
    /// Đắt hơn loại rẻ nhất bao nhiêu phần trăm.
    pub percent_more: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BillLineView {
    pub effective_from: String,
    pub tier: u32,
    pub quantity: String,
    pub price: String,
    pub amount: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BillView {
    pub lines: Vec<BillLineView>,
    pub subtotal: String,
    pub vat_percent: String,
    pub vat: String,
    pub total: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TariffView {
    pub id: String,
    /// Rỗng với biểu giá đóng kèm; UI tự đặt tên theo `id`.
    pub name: String,
    pub utility: Utility,
    pub is_builtin: bool,
    pub versions: Vec<TariffVersion>,
}

/// Lượng dùng giữa hai lần ghi chỉ số liên tiếp.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MeterPeriod {
    pub from_day: String,
    pub to_day: String,
    pub days: i64,
    pub used: String,
    pub daily_average: String,
    /// `None` khi công tơ chưa gắn biểu giá hoặc chưa có giá cho kỳ này.
    pub bill: Option<BillView>,
    /// Thay đổi mức dùng trung bình ngày so với kỳ liền trước, tính bằng phần trăm.
    pub change_percent: Option<String>,
    pub is_unusual: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MeterDetail {
    pub meter: Meter,
    /// Mới nhất trước.
    pub readings: Vec<Reading>,
    /// Mới nhất trước.
    pub periods: Vec<MeterPeriod>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct AssetView {
    pub asset: Asset,
    /// Âm nếu đã hết hạn.
    pub warranty_days_left: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct AssetDetail {
    pub asset: AssetView,
    pub tasks: Vec<MaintenanceTask>,
    /// Mới nhất trước.
    pub logs: Vec<ServiceLog>,
    pub total_cost: i64,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CategoryTotal {
    pub category_id: String,
    pub is_income: bool,
    pub amount: i64,
    /// Hạn mức tháng, nếu người dùng có đặt.
    pub budget: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct MonthSummary {
    pub income: i64,
    pub expense: i64,
    /// Lớn nhất trước.
    pub by_category: Vec<CategoryTotal>,
    /// Mới nhất trước.
    pub transactions: Vec<Transaction>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CategoryView {
    pub id: String,
    /// Rỗng với danh mục có sẵn; UI tự đặt tên theo `id`.
    pub name: String,
    pub is_income: bool,
    pub is_builtin: bool,
    /// Hạn mức tháng.
    pub budget: Option<i64>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ReminderKind {
    MeterReading,
    Maintenance,
    WarrantyEnding,
    RecurringPayment,
    VehicleInspection,
    VehicleInsurance,
    FoodExpiring,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Reminder {
    pub kind: ReminderKind,
    /// ID của công tơ, việc bảo trì hoặc tài sản.
    pub target_id: String,
    pub title: String,
    /// Ngày cần làm.
    pub due_on: String,
    /// Ngày gửi thông báo.
    pub notify_on: String,
    /// Âm nếu đã quá hạn.
    pub days_left: i64,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct QrMatrix {
    pub size: u32,
    /// Theo từng hàng, `true` là ô đen.
    pub modules: Vec<bool>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RecurringView {
    pub recurring: Recurring,
    pub next_on: String,
    pub days_left: i64,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RecurringList {
    /// Đến hạn sớm nhất trước.
    pub items: Vec<RecurringView>,
    /// Tổng các khoản chi quy về một tháng.
    pub monthly_expense: i64,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct VehicleView {
    pub vehicle: Vehicle,
    pub name: String,
    pub odometer: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FuelEntry {
    pub log: FuelLog,
    /// Tiêu thụ trên 100 km kể từ lần đổ đầy trước; chỉ có ở lần đổ đầy.
    pub per_100km: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct VehicleDetail {
    pub view: VehicleView,
    /// Mới nhất trước.
    pub fuel: Vec<FuelEntry>,
    pub average_per_100km: Option<String>,
    pub cost_per_km: Option<String>,
    pub total_fuel_cost: i64,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FoodView {
    pub item: FoodItem,
    pub days_left: i64,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FoodList {
    /// Hết hạn sớm nhất trước.
    pub items: Vec<FoodView>,
    /// Trong 30 ngày gần đây.
    pub eaten: u32,
    pub wasted: u32,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TripCost {
    pub fuel: String,
    pub total: String,
    pub per_person: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DiscountResult {
    pub price: String,
    pub saved: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SplitResult {
    pub total: String,
    pub per_person: String,
    /// Phần dư ra do làm tròn lên.
    pub extra: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TextStats {
    pub characters: u32,
    pub without_spaces: u32,
    pub words: u32,
    pub lines: u32,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TextOperation {
    Uppercase,
    Lowercase,
    TitleCase,
    RemoveAccents,
    TidySpaces,
    SortLines,
    UniqueLines,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct JsonResult {
    /// `None` nếu JSON sai; khi đó `line` và `column` chỉ vị trí lỗi.
    pub output: Option<String>,
    pub line: u32,
    pub column: u32,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PhotoFile {
    pub id: String,
    pub path: String,
}

/// Bốn đại lượng của mạch; đại lượng người dùng nhập được giữ nguyên.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CircuitResult {
    pub volts: String,
    pub amps: String,
    pub ohms: String,
    pub watts: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CsvTable {
    pub columns: Vec<String>,
    /// Tối đa 1000 dòng; mỗi dòng đủ số cột.
    pub rows: Vec<Vec<String>>,
    pub total: u32,
    /// Số dòng khớp bộ lọc.
    pub matched: u32,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RegexMatch {
    /// Vị trí theo đơn vị UTF-16, đúng cách Dart đánh số chuỗi.
    pub start: u32,
    pub end: u32,
    /// Các nhóm bắt được, bắt đầu từ nhóm 1. `None` là nhóm không tham gia.
    pub groups: Vec<Option<String>>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RegexResult {
    /// Ký tự thứ mấy trong mẫu bị sai; có giá trị thì các phần khác rỗng.
    pub error_at: Option<u32>,
    /// Tối đa 500 kết quả đầu tiên.
    pub matches: Vec<RegexMatch>,
    pub total: u32,
    pub replaced: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PageAction {
    /// Giữ các trang đã chọn, theo đúng thứ tự đã ghi.
    Keep,
    Remove,
    RotateRight,
    RotateLeft,
    HalfTurn,
}
