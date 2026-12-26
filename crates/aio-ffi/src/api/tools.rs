//! Công cụ không cần dữ liệu đã lưu.

use aio_app::{catalog, food, model::*, regex_tool, scan, tariffs, text_tools, tools};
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

#[frb(sync)]
pub fn trip_cost(
    distance: String,
    per100km: String,
    fuel_price: String,
    extra: String,
    people: String,
) -> Result<TripCost, AppError> {
    tools::trip_cost(&distance, &per100km, &fuel_price, &extra, &people)
}

#[frb(sync)]
pub fn discount(
    price: String,
    percent: String,
    extra_percent: String,
) -> Result<DiscountResult, AppError> {
    tools::discount(&price, &percent, &extra_percent)
}

#[frb(sync)]
pub fn split_bill(
    total: String,
    tip_percent: String,
    people: String,
    round_to: u32,
) -> Result<SplitResult, AppError> {
    tools::split_bill(&total, &tip_percent, &people, round_to)
}

#[frb(sync)]
pub fn scale_recipe(
    text: String,
    servings: String,
    wanted: String,
    decimal_comma: bool,
) -> Result<String, AppError> {
    food::scale_recipe(&text, &servings, &wanted, decimal_comma)
}

#[frb(sync)]
pub fn text_stats(text: String) -> TextStats {
    text_tools::text_stats(&text)
}

#[frb(sync)]
pub fn transform_text(text: String, operation: TextOperation) -> String {
    text_tools::transform_text(&text, operation)
}

#[frb(sync)]
pub fn format_json(text: String, compact: bool) -> JsonResult {
    text_tools::format_json(&text, compact)
}

#[frb(sync)]
pub fn base64_encode(text: String) -> String {
    text_tools::base64_encode(&text)
}

#[frb(sync)]
pub fn base64_decode(text: String) -> Result<String, AppError> {
    text_tools::base64_decode(&text)
}

#[frb(sync)]
pub fn hash_text(text: String, sha512: bool) -> String {
    text_tools::hash_text(&text, sha512)
}

#[frb(sync)]
pub fn new_uuid(time_ordered: bool) -> String {
    text_tools::new_uuid(time_ordered)
}

/// Mili giây kể từ 01/01/1970 UTC.
#[frb(sync)]
pub fn parse_timestamp(text: String) -> Result<i64, AppError> {
    text_tools::parse_timestamp(&text)
}

#[frb(sync)]
pub fn generate_password(length: u32, symbols: bool) -> Result<String, AppError> {
    text_tools::generate_password(length, symbols)
}

#[frb(sync)]
pub fn ohm(
    volts: String,
    amps: String,
    ohms: String,
    watts: String,
) -> Result<CircuitResult, AppError> {
    tools::ohm(&volts, &amps, &ohms, &watts)
}

#[frb(sync)]
pub fn test_regex(
    pattern: String,
    text: String,
    replacement: String,
    ignore_case: bool,
    multi_line: bool,
) -> Result<RegexResult, AppError> {
    regex_tool::test(&pattern, &text, &replacement, ignore_case, multi_line)
}
