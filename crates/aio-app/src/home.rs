//! Tài sản, bảo hành, bảo trì và sửa chữa.

use aio_calc::dates;
use aio_store::{
    Store,
    records::{Asset, Attachment, FuelLog, MaintenanceTask, ServiceLog, Transaction, Vehicle},
};
use jiff::civil::Date;

use crate::{
    expenses,
    input::{Result, date, error, fail, name, optional_date},
    model::{AppError, AssetDetail, AssetView, ErrorCode},
};

fn view(asset: Asset, today: Date) -> Result<AssetView> {
    let until = optional_date(&asset.warranty_until, "warranty_until")?;
    Ok(AssetView {
        warranty_days_left: until.map(|d| dates::days_between(today, d)),
        asset,
    })
}

pub fn list_assets(store: &Store, today: &str) -> Result<Vec<AssetView>> {
    let today = date(today, "today")?;
    let mut assets = store.list::<Asset>()?;
    assets.sort_by_key(|a| a.name.to_lowercase());
    assets.into_iter().map(|a| view(a, today)).collect()
}

pub fn asset_detail(store: &Store, id: &str, today: &str) -> Result<AssetDetail> {
    let asset = view(store.get(id)?, date(today, "today")?)?;
    let mut tasks = store.query::<MaintenanceTask>("asset_id = ?", &[&id])?;
    sort_tasks(&mut tasks);
    let mut logs = store.query::<ServiceLog>("asset_id = ?", &[&id])?;
    logs.sort_by(|a, b| b.done_on.cmp(&a.done_on));
    Ok(AssetDetail {
        total_cost: logs.iter().filter_map(|l| l.cost).sum(),
        asset,
        tasks,
        logs,
    })
}

fn cost(value: Option<i64>, field: &str) -> Result<()> {
    match value {
        Some(v) if v < 0 => fail(ErrorCode::Negative, field),
        Some(v) if v > expenses::MAX_AMOUNT => fail(ErrorCode::OutOfRange, field),
        _ => Ok(()),
    }
}

pub fn save_asset(store: &Store, asset: &Asset) -> Result<String> {
    let purchased = optional_date(&asset.purchased_on, "purchased_on")?;
    let until = optional_date(&asset.warranty_until, "warranty_until")?;
    if let (Some(purchased), Some(until)) = (purchased, until)
        && until < purchased
    {
        return fail(ErrorCode::DateOrder, "warranty_until");
    }
    cost(asset.price, "price")?;
    let clean = |text: &String| text.trim().to_owned();
    Ok(store.save(&Asset {
        name: name(&asset.name, "name")?,
        location: clean(&asset.location),
        brand: clean(&asset.brand),
        model: clean(&asset.model),
        serial: clean(&asset.serial),
        supplier: clean(&asset.supplier),
        note: clean(&asset.note),
        ..asset.clone()
    })?)
}

pub fn delete_asset(store: &Store, id: &str) -> Result<()> {
    store.atomically(|store| {
        store.delete_where::<MaintenanceTask>("asset_id", id)?;
        for log in store.query::<ServiceLog>("asset_id = ?", &[&id])? {
            store.delete_where::<Attachment>("owner_id", &log.id)?;
        }
        store.delete_where::<ServiceLog>("asset_id", id)?;
        for vehicle in store.query::<Vehicle>("asset_id = ?", &[&id])? {
            store.delete_where::<FuelLog>("vehicle_id", &vehicle.id)?;
            store.delete::<Vehicle>(&vehicle.id)?;
        }
        store.delete_where::<Attachment>("owner_id", id)?;
        store.delete::<Asset>(id)?;
        Ok::<_, AppError>(())
    })?;
    Ok(store.sweep_photos()?)
}

/// Việc đến hạn sớm nhất trước, việc đã xong hẳn ở cuối.
fn sort_tasks(tasks: &mut [MaintenanceTask]) {
    tasks.sort_by_key(|t| (t.next_on.is_none(), t.next_on.clone()));
}

pub fn list_tasks(store: &Store) -> Result<Vec<MaintenanceTask>> {
    let mut tasks = store.list::<MaintenanceTask>()?;
    sort_tasks(&mut tasks);
    Ok(tasks)
}

pub fn save_task(store: &Store, task: &MaintenanceTask) -> Result<String> {
    if task.every_months.is_some_and(|m| !(1..=240).contains(&m)) {
        return fail(ErrorCode::OutOfRange, "every_months");
    }
    if task.id.is_empty() && task.next_on.is_none() {
        return fail(ErrorCode::Required, "next_on");
    }
    optional_date(&task.next_on, "next_on")?;
    Ok(store.save(&MaintenanceTask {
        name: name(&task.name, "name")?,
        note: task.note.trim().to_owned(),
        ..task.clone()
    })?)
}

pub fn delete_task(store: &Store, id: &str) -> Result<()> {
    Ok(store.delete::<MaintenanceTask>(id)?)
}

/// Ghi một lần bảo trì hoặc sửa chữa. Nếu gắn với một việc định kỳ thì dời việc đó sang
/// kỳ sau, tính từ ngày làm thật. `add_expense` ghi luôn chi phí vào sổ thu chi.
pub fn log_service(
    store: &Store,
    log: &ServiceLog,
    add_expense: bool,
    today: &str,
) -> Result<String> {
    let done = date(&log.done_on, "done_on")?;
    if done > date(today, "today")? {
        return fail(ErrorCode::FutureDate, "done_on");
    }
    cost(log.cost, "cost")?;
    let title = name(&log.title, "title")?;
    store.atomically(|store| {
        let id = store.save(&ServiceLog {
            title: title.clone(),
            provider: log.provider.trim().to_owned(),
            note: log.note.trim().to_owned(),
            ..log.clone()
        })?;
        if let Some(task_id) = &log.task_id
            && log.id.is_empty()
        {
            let mut task: MaintenanceTask = store.get(task_id)?;
            task.next_on = task
                .every_months
                .map(|m| dates::add(done, 0, m as i32, 0))
                .transpose()
                .map_err(|_| error(ErrorCode::OutOfRange, "done_on"))?
                .map(|d| d.to_string());
            store.save(&task)?;
        }
        if add_expense && let Some(amount) = log.cost.filter(|c| *c > 0) {
            store.save(&Transaction {
                id: String::new(),
                is_income: false,
                amount,
                category_id: "home".into(),
                happened_on: done.to_string(),
                note: title,
            })?;
        }
        Ok(id)
    })
}

pub fn delete_log(store: &Store, id: &str) -> Result<()> {
    store.delete::<ServiceLog>(id)?;
    store.delete_where::<Attachment>("owner_id", id)?;
    Ok(store.sweep_photos()?)
}

#[cfg(test)]
pub(crate) mod tests {
    use super::*;

    const TODAY: &str = "2026-12-26";

    pub fn asset(name: &str, until: Option<&str>) -> Asset {
        Asset {
            id: String::new(),
            name: name.into(),
            category: "appliance".into(),
            location: " Phòng khách ".into(),
            brand: String::new(),
            model: String::new(),
            serial: String::new(),
            supplier: String::new(),
            purchased_on: Some("2025-01-10".into()),
            price: Some(12_000_000),
            warranty_until: until.map(Into::into),
            note: String::new(),
        }
    }

    pub fn task(asset_id: Option<&str>, every: Option<u32>, next: &str) -> MaintenanceTask {
        MaintenanceTask {
            id: String::new(),
            asset_id: asset_id.map(Into::into),
            name: "Vệ sinh máy lạnh".into(),
            every_months: every,
            next_on: Some(next.into()),
            note: String::new(),
        }
    }

    fn log(asset_id: &str, task_id: Option<&str>, done: &str) -> ServiceLog {
        ServiceLog {
            id: String::new(),
            asset_id: Some(asset_id.into()),
            task_id: task_id.map(Into::into),
            title: "Vệ sinh".into(),
            done_on: done.into(),
            cost: Some(300_000),
            provider: String::new(),
            note: String::new(),
        }
    }

    #[test]
    fn completing_a_task_schedules_the_next_one() {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        let a = save_asset(&store, &asset("Máy lạnh", Some("2027-01-10"))).unwrap();
        let repeating = save_task(&store, &task(Some(&a), Some(6), "2026-12-01")).unwrap();
        let once = save_task(&store, &task(Some(&a), None, "2026-12-01")).unwrap();
        log_service(
            &store,
            &log(&a, Some(&repeating), "2026-12-20"),
            true,
            TODAY,
        )
        .unwrap();
        log_service(&store, &log(&a, Some(&once), "2026-12-20"), false, TODAY).unwrap();

        let d = asset_detail(&store, &a, TODAY).unwrap();
        assert_eq!(d.asset.asset.location, "Phòng khách");
        assert_eq!(d.asset.warranty_days_left, Some(15));
        assert_eq!(d.tasks[0].next_on.as_deref(), Some("2027-06-20"));
        assert_eq!(d.tasks[1].next_on, None);
        assert_eq!((d.logs.len(), d.total_cost), (2, 600_000));
        assert_eq!(store.list::<Transaction>().unwrap().len(), 1);

        delete_asset(&store, &a).unwrap();
        assert!(list_tasks(&store).unwrap().is_empty());
        // Chi tiêu đã xảy ra thì không mất theo tài sản.
        assert_eq!(store.list::<Transaction>().unwrap().len(), 1);
    }

    #[test]
    fn rejects_bad_input() {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        let e = save_asset(&store, &asset("  ", None)).unwrap_err();
        assert_eq!(
            (e.code, e.field.as_deref()),
            (ErrorCode::Required, Some("name"))
        );
        let e = save_asset(&store, &asset("TV", Some("2024-01-01"))).unwrap_err();
        assert_eq!(e.code, ErrorCode::DateOrder);
        let a = save_asset(&store, &asset("TV", None)).unwrap();
        let e = log_service(&store, &log(&a, None, "2027-01-01"), false, TODAY).unwrap_err();
        assert_eq!(e.code, ErrorCode::FutureDate);
        assert_eq!(
            save_task(&store, &task(None, Some(0), TODAY))
                .unwrap_err()
                .code,
            ErrorCode::OutOfRange
        );
    }
}
