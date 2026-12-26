//! Xe: giấy tờ đến hạn, đổ nhiên liệu và mức tiêu thụ.

use aio_store::{
    Store,
    records::{Asset, FuelLog, Transaction, Vehicle},
};
use rust_decimal::{Decimal, dec};

use crate::{
    expenses, home,
    input::{Result, date, fail, name, optional_date, positive, show},
    model::{AppError, ErrorCode, FuelEntry, VehicleDetail, VehicleView},
};

const MAX_ODOMETER: i64 = 10_000_000;

/// Các lần đổ theo thứ tự ngày, cùng ngày thì theo số km.
fn fuel_logs(store: &Store, vehicle_id: &str) -> Result<Vec<FuelLog>> {
    let mut logs = store.query::<FuelLog>("vehicle_id = ?", &[&vehicle_id])?;
    logs.sort_by(|a, b| (&a.filled_on, a.odometer).cmp(&(&b.filled_on, b.odometer)));
    Ok(logs)
}

fn view(store: &Store, vehicle: Vehicle) -> Result<VehicleView> {
    Ok(VehicleView {
        name: store.get::<Asset>(&vehicle.asset_id)?.name,
        odometer: fuel_logs(store, &vehicle.id)?.last().map(|l| l.odometer),
        vehicle,
    })
}

pub fn list(store: &Store) -> Result<Vec<VehicleView>> {
    let vehicles = store.list::<Vehicle>()?;
    vehicles.into_iter().map(|v| view(store, v)).collect()
}

/// Lưu xe. Xe mới chưa có `asset_id` thì tạo luôn tài sản tương ứng, để dùng chung phần
/// bảo hành, bảo trì, sửa chữa và ảnh.
pub fn save(store: &Store, vehicle: &Vehicle, vehicle_name: &str) -> Result<String> {
    let vehicle_name = name(vehicle_name, "name")?;
    optional_date(&vehicle.inspection_until, "inspection_until")?;
    optional_date(&vehicle.insurance_until, "insurance_until")?;
    store.atomically(|store| {
        let asset_id = if vehicle.asset_id.is_empty() {
            store.save(&Asset {
                id: String::new(),
                name: vehicle_name,
                category: "vehicle".into(),
                location: String::new(),
                brand: String::new(),
                model: String::new(),
                serial: String::new(),
                supplier: String::new(),
                purchased_on: None,
                price: None,
                warranty_until: None,
                note: String::new(),
            })?
        } else {
            let mut asset: Asset = store.get(&vehicle.asset_id)?;
            asset.name = vehicle_name;
            store.save(&asset)?
        };
        Ok(store.save(&Vehicle {
            asset_id,
            plate: vehicle.plate.trim().to_uppercase(),
            ..vehicle.clone()
        })?)
    })
}

/// Xóa xe cùng tài sản và mọi lịch sử của nó.
pub fn delete(store: &Store, id: &str) -> Result<()> {
    home::delete_asset(store, &store.get::<Vehicle>(id)?.asset_id)
}

pub fn save_fuel(store: &Store, log: &FuelLog, add_expense: bool, today: &str) -> Result<String> {
    let day = date(&log.filled_on, "filled_on")?;
    if day > date(today, "today")? {
        return fail(ErrorCode::FutureDate, "filled_on");
    }
    if !(0..=MAX_ODOMETER).contains(&log.odometer) {
        return fail(ErrorCode::OutOfRange, "odometer");
    }
    if !(0..=expenses::MAX_AMOUNT).contains(&log.cost) {
        return fail(ErrorCode::OutOfRange, "cost");
    }
    let quantity = positive(&log.quantity, "quantity")?;
    if quantity > dec!(10000) {
        return fail(ErrorCode::OutOfRange, "quantity");
    }
    let vehicle = view(store, store.get(&log.vehicle_id)?)?;
    let conflict = fuel_logs(store, &log.vehicle_id)?.iter().any(|other| {
        other.id != log.id
            && ((other.filled_on < log.filled_on && other.odometer > log.odometer)
                || (other.filled_on > log.filled_on && other.odometer < log.odometer))
    });
    if conflict {
        return fail(ErrorCode::OdometerOrder, "odometer");
    }
    store.atomically(|store| {
        let id = store.save(&FuelLog {
            filled_on: day.to_string(),
            quantity: show(quantity, 3),
            ..log.clone()
        })?;
        if add_expense && log.cost > 0 {
            store.save(&Transaction {
                id: String::new(),
                is_income: false,
                amount: log.cost,
                category_id: "transport".into(),
                happened_on: day.to_string(),
                note: vehicle.name,
            })?;
        }
        Ok::<_, AppError>(id)
    })
}

pub fn delete_fuel(store: &Store, id: &str) -> Result<()> {
    Ok(store.delete::<FuelLog>(id)?)
}

/// Mức tiêu thụ theo cách "đầy bình đến đầy bình": lượng đổ từ sau lần đầy trước cho tới
/// lần đầy này, chia quãng đường giữa hai lần. Các lần đổ chưa đầy được cộng dồn.
pub fn detail(store: &Store, id: &str) -> Result<VehicleDetail> {
    let logs = fuel_logs(store, id)?;
    let total_fuel_cost = logs.iter().map(|l| l.cost).sum();
    let mut last_full: Option<i64> = None;
    let (mut quantity, mut cost) = (Decimal::ZERO, 0i64);
    let (mut all_quantity, mut all_cost, mut all_distance) = (Decimal::ZERO, 0i64, 0i64);
    let mut fuel = Vec::with_capacity(logs.len());
    for log in logs {
        quantity += positive(&log.quantity, "quantity")?;
        cost += log.cost;
        let mut per_100km = None;
        if log.is_full {
            if let Some(start) = last_full {
                let distance = log.odometer - start;
                if distance > 0 {
                    per_100km = Some(per_hundred(quantity, distance));
                    all_quantity += quantity;
                    all_cost += cost;
                    all_distance += distance;
                }
            }
            last_full = Some(log.odometer);
            (quantity, cost) = (Decimal::ZERO, 0);
        }
        fuel.push(FuelEntry { log, per_100km });
    }
    fuel.reverse();
    let known = all_distance > 0;
    Ok(VehicleDetail {
        view: view(store, store.get(id)?)?,
        fuel,
        average_per_100km: known.then(|| per_hundred(all_quantity, all_distance)),
        cost_per_km: known.then(|| show(Decimal::from(all_cost) / Decimal::from(all_distance), 0)),
        total_fuel_cost,
    })
}

fn per_hundred(quantity: Decimal, distance: i64) -> String {
    show(quantity * Decimal::ONE_HUNDRED / Decimal::from(distance), 2)
}

#[cfg(test)]
mod tests {
    use super::*;
    use aio_store::records::VehicleEnergy;

    const TODAY: &str = "2026-12-26";

    fn setup() -> (tempfile::TempDir, Store, String) {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        let vehicle = Vehicle {
            id: String::new(),
            asset_id: String::new(),
            plate: " 59a1-234.56 ".into(),
            energy: VehicleEnergy::Petrol,
            inspection_until: None,
            insurance_until: None,
        };
        let id = save(&store, &vehicle, "Xe máy").unwrap();
        (dir, store, id)
    }

    fn fill(
        store: &Store,
        id: &str,
        day: &str,
        km: i64,
        liters: &str,
        full: bool,
    ) -> Result<String> {
        let log = FuelLog {
            id: String::new(),
            vehicle_id: id.into(),
            filled_on: day.into(),
            odometer: km,
            quantity: liters.into(),
            cost: 100_000,
            is_full: full,
        };
        save_fuel(store, &log, false, TODAY)
    }

    #[test]
    fn full_to_full_consumption() {
        let (_d, store, id) = setup();
        fill(&store, &id, "2026-12-01", 1000, "4", true).unwrap();
        fill(&store, &id, "2026-12-08", 1100, "1.5", false).unwrap();
        fill(&store, &id, "2026-12-15", 1200, "3", true).unwrap();
        fill(&store, &id, "2026-12-22", 1300, "2.5", true).unwrap();
        let d = detail(&store, &id).unwrap();
        let rates: Vec<Option<&str>> = d.fuel.iter().map(|f| f.per_100km.as_deref()).collect();
        // (1,5 + 3) lít / 200 km = 2,25; 2,5 lít / 100 km = 2,5; chung 7 lít / 300 km.
        assert_eq!(rates, [Some("2.5"), Some("2.25"), None, None]);
        assert_eq!(d.average_per_100km.as_deref(), Some("2.33"));
        assert_eq!(d.cost_per_km.as_deref(), Some("1000"));
        assert_eq!((d.view.odometer, d.total_fuel_cost), (Some(1300), 400_000));
        assert_eq!(d.view.vehicle.plate, "59A1-234.56");
    }

    #[test]
    fn odometer_must_follow_the_dates() {
        let (_d, store, id) = setup();
        fill(&store, &id, "2026-12-01", 1000, "4", true).unwrap();
        fill(&store, &id, "2026-12-20", 1200, "4", true).unwrap();
        for (day, km) in [
            ("2026-12-10", 999),
            ("2026-12-10", 1201),
            ("2026-12-25", 1100),
        ] {
            let e = fill(&store, &id, day, km, "1", true).unwrap_err();
            assert_eq!(e.code, ErrorCode::OdometerOrder);
        }
        assert!(fill(&store, &id, "2026-12-10", 1100, "0", true).is_err());
    }

    #[test]
    fn shares_its_asset_and_is_deleted_with_it() {
        let (_d, store, id) = setup();
        fill(&store, &id, "2026-12-01", 1000, "4", true).unwrap();
        let vehicle: Vehicle = store.get(&id).unwrap();
        save(&store, &vehicle, "Vision").unwrap();
        let assets = store.list::<Asset>().unwrap();
        assert_eq!((assets.len(), assets[0].name.as_str()), (1, "Vision"));
        delete(&store, &id).unwrap();
        assert!(list(&store).unwrap().is_empty());
        assert!(store.list::<Asset>().unwrap().is_empty());
        assert!(store.list::<FuelLog>().unwrap().is_empty());
    }
}
