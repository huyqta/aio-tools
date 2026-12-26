//! Truy cập dữ liệu đã lưu. Truy vấn nhỏ chạy đồng bộ (dưới một phần nghìn giây);
//! sao lưu và khôi phục chạy ở luồng nền vì phải sinh khóa từ mật khẩu.

use std::{
    path::Path,
    sync::{Mutex, PoisonError},
};

use aio_app::{expenses, food, home, meters, model::*, reminders, scan_history, tariffs, vehicles};
use aio_store::{Store, records::*};
use flutter_rust_bridge::frb;

static STORE: Mutex<Option<Store>> = Mutex::new(None);

fn with<T>(work: impl FnOnce(&Store) -> Result<T, AppError>) -> Result<T, AppError> {
    // Một panic trước đó không làm hỏng dữ liệu, vì mọi thay đổi đều nằm trong transaction.
    let guard = STORE.lock().unwrap_or_else(PoisonError::into_inner);
    match guard.as_ref() {
        Some(store) => work(store),
        None => Err(AppError {
            code: ErrorCode::Storage,
            field: None,
        }),
    }
}

/// Mở file dữ liệu. Gọi một lần khi khởi động.
#[frb(sync)]
pub fn open_store(path: String) -> Result<(), AppError> {
    let store = Store::open(Path::new(&path))?;
    *STORE.lock().unwrap_or_else(PoisonError::into_inner) = Some(store);
    Ok(())
}

pub fn export_backup(password: String) -> Result<Vec<u8>, AppError> {
    check_password(&password)?;
    with(|s| Ok(s.export_backup(&password)?))
}

pub fn import_backup(file: Vec<u8>, password: String) -> Result<(), AppError> {
    with(|s| Ok(s.import_backup(&file, &password)?))
}

pub fn erase_all() -> Result<(), AppError> {
    with(|s| Ok(s.erase_all()?))
}

fn check_password(password: &str) -> Result<(), AppError> {
    if password.chars().count() < 8 {
        return Err(AppError {
            code: ErrorCode::WeakPassword,
            field: Some("password".into()),
        });
    }
    Ok(())
}

#[frb(sync)]
pub fn get_setting(key: String) -> Result<Option<String>, AppError> {
    with(|s| Ok(s.setting(&key)?))
}

#[frb(sync)]
pub fn set_setting(key: String, value: String) -> Result<(), AppError> {
    with(|s| Ok(s.set_setting(&key, &value)?))
}

#[frb(sync)]
pub fn touch_tool(id: String) -> Result<(), AppError> {
    with(|s| Ok(s.touch_tool(&id)?))
}

#[frb(sync)]
pub fn set_favorite(id: String, favorite: bool) -> Result<(), AppError> {
    with(|s| Ok(s.set_favorite(&id, favorite)?))
}

#[frb(sync)]
pub fn favorite_tools() -> Result<Vec<String>, AppError> {
    with(|s| Ok(s.favorite_tools()?))
}

#[frb(sync)]
pub fn recent_tools() -> Result<Vec<String>, AppError> {
    with(|s| Ok(s.recent_tools()?))
}

#[frb(sync)]
pub fn list_meters(utility: Utility) -> Result<Vec<MeterDetail>, AppError> {
    with(|s| meters::list(s, utility))
}

#[frb(sync)]
pub fn meter_detail(id: String) -> Result<MeterDetail, AppError> {
    with(|s| meters::detail(s, &id))
}

#[frb(sync)]
pub fn save_meter(meter: Meter) -> Result<String, AppError> {
    with(|s| meters::save(s, &meter))
}

#[frb(sync)]
pub fn delete_meter(id: String) -> Result<(), AppError> {
    with(|s| meters::delete(s, &id))
}

#[frb(sync)]
pub fn save_reading(reading: Reading, today: String) -> Result<String, AppError> {
    with(|s| meters::save_reading(s, &reading, &today))
}

#[frb(sync)]
pub fn delete_reading(id: String) -> Result<(), AppError> {
    with(|s| meters::delete_reading(s, &id))
}

#[frb(sync)]
pub fn export_meter_csv(id: String, headers: Vec<String>) -> Result<String, AppError> {
    with(|s| meters::export_csv(s, &id, &headers))
}

#[frb(sync)]
pub fn list_tariffs(utility: Utility) -> Result<Vec<TariffView>, AppError> {
    with(|s| tariffs::list(s, utility))
}

#[frb(sync)]
pub fn save_tariff(tariff: Tariff, versions: Vec<TariffVersion>) -> Result<String, AppError> {
    with(|s| tariffs::save(s, &tariff, &versions))
}

#[frb(sync)]
pub fn delete_tariff(id: String) -> Result<(), AppError> {
    with(|s| tariffs::delete(s, &id))
}

#[frb(sync)]
pub fn list_assets(today: String) -> Result<Vec<AssetView>, AppError> {
    with(|s| home::list_assets(s, &today))
}

#[frb(sync)]
pub fn asset_detail(id: String, today: String) -> Result<AssetDetail, AppError> {
    with(|s| home::asset_detail(s, &id, &today))
}

#[frb(sync)]
pub fn save_asset(asset: Asset) -> Result<String, AppError> {
    with(|s| home::save_asset(s, &asset))
}

#[frb(sync)]
pub fn delete_asset(id: String) -> Result<(), AppError> {
    with(|s| home::delete_asset(s, &id))
}

#[frb(sync)]
pub fn list_tasks() -> Result<Vec<MaintenanceTask>, AppError> {
    with(home::list_tasks)
}

#[frb(sync)]
pub fn save_task(task: MaintenanceTask) -> Result<String, AppError> {
    with(|s| home::save_task(s, &task))
}

#[frb(sync)]
pub fn delete_task(id: String) -> Result<(), AppError> {
    with(|s| home::delete_task(s, &id))
}

#[frb(sync)]
pub fn log_service(log: ServiceLog, add_expense: bool, today: String) -> Result<String, AppError> {
    with(|s| home::log_service(s, &log, add_expense, &today))
}

#[frb(sync)]
pub fn delete_service_log(id: String) -> Result<(), AppError> {
    with(|s| home::delete_log(s, &id))
}

#[frb(sync)]
pub fn list_categories() -> Result<Vec<CategoryView>, AppError> {
    with(expenses::categories)
}

#[frb(sync)]
pub fn save_category(category: Category) -> Result<String, AppError> {
    with(|s| expenses::save_category(s, &category))
}

#[frb(sync)]
pub fn delete_category(id: String) -> Result<(), AppError> {
    with(|s| expenses::delete_category(s, &id))
}

#[frb(sync)]
pub fn save_transaction(transaction: Transaction) -> Result<String, AppError> {
    with(|s| expenses::save_transaction(s, &transaction))
}

#[frb(sync)]
pub fn delete_transaction(id: String) -> Result<(), AppError> {
    with(|s| expenses::delete_transaction(s, &id))
}

/// `month` có dạng `YYYY-MM`.
#[frb(sync)]
pub fn month_summary(month: String) -> Result<MonthSummary, AppError> {
    with(|s| expenses::month_summary(s, &month))
}

/// `category_ids[i]` có tên hiển thị `category_names[i]`.
#[frb(sync)]
pub fn export_expenses_csv(
    headers: Vec<String>,
    category_ids: Vec<String>,
    category_names: Vec<String>,
) -> Result<String, AppError> {
    let labels: Vec<_> = category_ids.into_iter().zip(category_names).collect();
    with(|s| expenses::export_csv(s, &headers, &labels))
}

/// Mọi việc sắp tới, để đặt thông báo.
#[frb(sync)]
pub fn plan_reminders(today: String) -> Result<Vec<Reminder>, AppError> {
    with(|s| reminders::plan(s, &today))
}

/// Việc cần hiện trên màn hình chính.
#[frb(sync)]
pub fn upcoming_reminders(today: String) -> Result<Vec<Reminder>, AppError> {
    with(|s| reminders::upcoming(s, &today))
}

/// Thêm ảnh JPEG (đã thu nhỏ) cho một bản ghi.
#[frb(sync)]
pub fn add_photo(owner_id: String, jpeg: Vec<u8>) -> Result<String, AppError> {
    with(|s| Ok(s.add_photo(&owner_id, &jpeg)?))
}

/// ID và đường dẫn file của các ảnh thuộc một bản ghi.
#[frb(sync)]
pub fn list_photos(owner_id: String) -> Result<Vec<PhotoFile>, AppError> {
    with(|s| {
        s.photos_of(&owner_id)?
            .into_iter()
            .map(|a| {
                Ok(PhotoFile {
                    path: s.photo_path(&a.id)?.to_string_lossy().into_owned(),
                    id: a.id,
                })
            })
            .collect()
    })
}

#[frb(sync)]
pub fn delete_photo(id: String) -> Result<(), AppError> {
    with(|s| {
        s.delete::<Attachment>(&id)?;
        Ok(s.sweep_photos()?)
    })
}

#[frb(sync)]
pub fn set_budget(category_id: String, amount: Option<i64>) -> Result<(), AppError> {
    with(|s| expenses::set_budget(s, &category_id, amount))
}

#[frb(sync)]
pub fn list_recurring(today: String) -> Result<RecurringList, AppError> {
    with(|s| expenses::list_recurring(s, &today))
}

#[frb(sync)]
pub fn save_recurring(recurring: Recurring, next_on: String) -> Result<String, AppError> {
    with(|s| expenses::save_recurring(s, &recurring, &next_on))
}

#[frb(sync)]
pub fn settle_recurring(id: String, record: bool) -> Result<(), AppError> {
    with(|s| expenses::settle_recurring(s, &id, record))
}

#[frb(sync)]
pub fn delete_recurring(id: String) -> Result<(), AppError> {
    with(|s| expenses::delete_recurring(s, &id))
}

#[frb(sync)]
pub fn list_vehicles() -> Result<Vec<VehicleView>, AppError> {
    with(vehicles::list)
}

#[frb(sync)]
pub fn vehicle_detail(id: String) -> Result<VehicleDetail, AppError> {
    with(|s| vehicles::detail(s, &id))
}

#[frb(sync)]
pub fn save_vehicle(vehicle: Vehicle, name: String) -> Result<String, AppError> {
    with(|s| vehicles::save(s, &vehicle, &name))
}

#[frb(sync)]
pub fn delete_vehicle(id: String) -> Result<(), AppError> {
    with(|s| vehicles::delete(s, &id))
}

#[frb(sync)]
pub fn save_fuel(log: FuelLog, add_expense: bool, today: String) -> Result<String, AppError> {
    with(|s| vehicles::save_fuel(s, &log, add_expense, &today))
}

#[frb(sync)]
pub fn delete_fuel(id: String) -> Result<(), AppError> {
    with(|s| vehicles::delete_fuel(s, &id))
}

#[frb(sync)]
pub fn list_food(today: String) -> Result<FoodList, AppError> {
    with(|s| food::list(s, &today))
}

#[frb(sync)]
pub fn save_food(item: FoodItem) -> Result<String, AppError> {
    with(|s| food::save(s, &item))
}

#[frb(sync)]
pub fn finish_food(
    id: String,
    outcome: Option<FoodOutcome>,
    today: String,
) -> Result<(), AppError> {
    with(|s| food::finish(s, &id, outcome, &today))
}

#[frb(sync)]
pub fn delete_food(id: String) -> Result<(), AppError> {
    with(|s| food::delete(s, &id))
}

#[frb(sync)]
pub fn list_shopping() -> Result<Vec<ShoppingItem>, AppError> {
    with(food::shopping)
}

#[frb(sync)]
pub fn save_shopping(item: ShoppingItem) -> Result<String, AppError> {
    with(|s| food::save_shopping(s, &item))
}

#[frb(sync)]
pub fn delete_shopping(id: String) -> Result<(), AppError> {
    with(|s| food::delete_shopping(s, &id))
}

#[frb(sync)]
pub fn clear_bought() -> Result<(), AppError> {
    with(food::clear_bought)
}

#[frb(sync)]
pub fn scan_history_enabled() -> Result<bool, AppError> {
    with(scan_history::enabled)
}

/// Tắt thì xóa luôn lịch sử đã lưu.
#[frb(sync)]
pub fn set_scan_history(enabled: bool) -> Result<(), AppError> {
    with(|s| scan_history::set_enabled(s, enabled))
}

/// Chỉ ghi khi người dùng đã bật lịch sử.
#[frb(sync)]
pub fn record_scan(content: String) -> Result<(), AppError> {
    with(|s| scan_history::record(s, &content))
}

#[frb(sync)]
pub fn list_scans() -> Result<Vec<Scan>, AppError> {
    with(scan_history::list)
}

#[frb(sync)]
pub fn delete_scan(id: String) -> Result<(), AppError> {
    with(|s| scan_history::delete(s, &id))
}
