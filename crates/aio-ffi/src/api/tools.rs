//! Công cụ không cần dữ liệu đã lưu.

use aio_app::{catalog, model::*, scan, tariffs, tools};
use flutter_rust_bridge::frb;

#[frb(sync)]
pub fn list_tools() -> Vec<ToolInfo> {
    catalog::tools()
}

#[frb(sync)]
pub fn search_tools(query: String, entries: Vec<SearchEntry>) -> Vec<String> {
    catalog::search(&query, &entries)
}

#[frb(sync)]
pub fn date_difference(
    start: String,
    end: String,
    include_end: bool,
) -> Result<DateDifference, AppError> {
    tools::date_difference(&start, &end, include_end)
}

/// `unit`: `day`, `week`, `month` hoặc `year`.
#[frb(sync)]
pub fn date_add(
    start: String,
    amount: String,
    unit: String,
    subtract: bool,
) -> Result<String, AppError> {
    tools::date_add(&start, &amount, &unit, subtract)
}

#[frb(sync)]
pub fn convert_time_zone(at: String, from: String, to: String) -> Result<ZoneResult, AppError> {
    tools::convert_time_zone(&at, &from, &to)
}

#[frb(sync)]
pub fn list_shapes() -> Vec<ShapeInfo> {
    tools::shapes()
}

#[frb(sync)]
pub fn measure_shape(
    shape_id: String,
    values: Vec<String>,
    unit_id: String,
) -> Result<Vec<MeasureResult>, AppError> {
    tools::measure_shape(&shape_id, &values, &unit_id)
}

#[frb(sync)]
pub fn appliance_energy(
    watts: String,
    hours: String,
    days: String,
    count: String,
    monthly_use: String,
    today: String,
) -> Result<ApplianceEnergy, AppError> {
    tools::appliance_energy(&watts, &hours, &days, &count, &monthly_use, &today)
}

#[frb(sync)]
pub fn calculate_loan(
    principal: String,
    rate: String,
    months: String,
    equal_principal: bool,
) -> Result<LoanResult, AppError> {
    tools::loan(&principal, &rate, &months, equal_principal)
}

#[frb(sync)]
pub fn calculate_growth(
    principal: String,
    monthly: String,
    rate: String,
    years: String,
    compounds_per_year: u32,
) -> Result<Vec<GrowthRow>, AppError> {
    tools::compound(&principal, &monthly, &rate, &years, compounds_per_year)
}

#[frb(sync)]
pub fn compare_prices(items: Vec<PriceItem>) -> Result<Vec<PriceRank>, AppError> {
    tools::compare_prices(&items)
}

#[frb(sync)]
pub fn estimate_electricity(
    kwh: String,
    households: String,
    today: String,
) -> Result<BillView, AppError> {
    tariffs::estimate_electricity(&kwh, &households, &today)
}

#[frb(sync)]
pub fn qr_matrix(text: String) -> Result<QrMatrix, AppError> {
    scan::qr_matrix(&text)
}

#[frb(sync)]
pub fn meter_candidates(lines: Vec<String>, previous: Option<String>) -> Vec<String> {
    scan::meter_candidates(&lines, previous)
}
