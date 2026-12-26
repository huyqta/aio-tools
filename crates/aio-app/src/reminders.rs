//! Việc sắp tới. Rust quyết định nhắc gì và khi nào; ứng dụng chỉ đặt lịch với hệ điều hành.

use aio_calc::dates;
use aio_store::{
    Store,
    records::{Asset, FoodItem, MaintenanceTask, Meter, Reading, Recurring, Vehicle},
};
use jiff::civil::Date;

use crate::{
    expenses,
    input::{Result, date},
    model::{Reminder, ReminderKind},
};

/// Báo trước khi hết bảo hành, đủ thời gian để mang máy đi kiểm tra.
const WARRANTY_NOTICE_DAYS: i32 = 30;
/// Đã ghi chỉ số trong khoảng này trước ngày nhắc thì coi như xong kỳ đó.
const READING_GRACE_DAYS: i64 = 10;
/// Đăng kiểm và bảo hiểm xe cần thời gian đặt lịch.
const PAPERS_NOTICE_DAYS: i32 = 14;
const FOOD_NOTICE_DAYS: i32 = 2;
const MONTHS_AHEAD: i32 = 3;

/// Mọi việc từ quá hạn đến ba tháng tới, gần nhất trước.
pub fn plan(store: &Store, today: &str) -> Result<Vec<Reminder>> {
    let today = date(today, "today")?;
    let mut all = Vec::new();

    for meter in store.list::<Meter>()? {
        let Some(day) = meter.remind_day else {
            continue;
        };
        let last = last_reading(store, &meter.id)?;
        for ahead in 0..=MONTHS_AHEAD {
            let Ok(month) = dates::add(today.first_of_month(), 0, ahead, 0) else {
                break;
            };
            let due = on_day(month, day);
            let done = last.is_some_and(|l| dates::days_between(l, due) <= READING_GRACE_DAYS);
            if !done {
                all.push(reminder(
                    ReminderKind::MeterReading,
                    &meter.id,
                    &meter.name,
                    due,
                    due,
                    today,
                ));
            }
        }
    }
    for task in store.list::<MaintenanceTask>()? {
        if let Some(next) = &task.next_on {
            let due = date(next, "next_on")?;
            all.push(reminder(
                ReminderKind::Maintenance,
                &task.id,
                &task.name,
                due,
                due,
                today,
            ));
        }
    }
    for asset in store.list::<Asset>()? {
        if let Some(until) = &asset.warranty_until {
            let due = date(until, "warranty_until")?;
            let notify = dates::add(due, 0, 0, -WARRANTY_NOTICE_DAYS).unwrap_or(due);
            // Hết bảo hành rồi thì không còn gì để làm.
            if due >= today {
                all.push(reminder(
                    ReminderKind::WarrantyEnding,
                    &asset.id,
                    &asset.name,
                    due,
                    notify,
                    today,
                ));
            }
        }
    }
    let mut before = |kind, id: &str, title: &str, until: &str, notice: i32| -> Result<()> {
        let due = date(until, "until")?;
        let notify = dates::add(due, 0, 0, -notice).unwrap_or(due);
        all.push(reminder(kind, id, title, due, notify, today));
        Ok(())
    };
    for r in store.list::<Recurring>()? {
        let due = expenses::next_due(&r)?.to_string();
        before(ReminderKind::RecurringPayment, &r.id, &r.note, &due, 0)?;
    }
    for v in store.list::<Vehicle>()? {
        let name = store.get::<Asset>(&v.asset_id)?.name;
        if let Some(until) = &v.inspection_until {
            before(
                ReminderKind::VehicleInspection,
                &v.id,
                &name,
                until,
                PAPERS_NOTICE_DAYS,
            )?;
        }
        if let Some(until) = &v.insurance_until {
            before(
                ReminderKind::VehicleInsurance,
                &v.id,
                &name,
                until,
                PAPERS_NOTICE_DAYS,
            )?;
        }
    }
    for f in store.query::<FoodItem>("outcome IS NULL", &[])? {
        before(
            ReminderKind::FoodExpiring,
            &f.id,
            &f.name,
            &f.expires_on,
            FOOD_NOTICE_DAYS,
        )?;
    }
    all.sort_by(|a, b| (&a.due_on, &a.title).cmp(&(&b.due_on, &b.title)));
    Ok(all)
}

/// Việc cần hiện trên màn hình chính: đã đến ngày báo, hoặc còn không quá một tuần.
pub fn upcoming(store: &Store, today: &str) -> Result<Vec<Reminder>> {
    let mut all = plan(store, today)?;
    // Thực phẩm thì nhiều và thay đổi nhanh, nên chỉ hiện khi đã sát ngày.
    all.retain(|r| {
        r.notify_on.as_str() <= today || (r.days_left <= 7 && r.kind != ReminderKind::FoodExpiring)
    });
    // Một công tơ chỉ hiện một lần dù đã lỡ kỳ trước.
    let mut seen = std::collections::HashSet::new();
    all.retain(|r| r.kind != ReminderKind::MeterReading || seen.insert(r.target_id.clone()));
    Ok(all)
}

fn reminder(
    kind: ReminderKind,
    id: &str,
    title: &str,
    due: Date,
    notify: Date,
    today: Date,
) -> Reminder {
    Reminder {
        kind,
        target_id: id.to_owned(),
        title: title.to_owned(),
        due_on: due.to_string(),
        notify_on: notify.to_string(),
        days_left: dates::days_between(today, due),
    }
}

fn last_reading(store: &Store, meter_id: &str) -> Result<Option<Date>> {
    let readings = store.query::<Reading>("meter_id = ?", &[&meter_id])?;
    readings
        .iter()
        .map(|r| r.read_on.as_str())
        .max()
        .map(|d| date(d, "read_on"))
        .transpose()
}

/// Ngày `day` trong tháng, hoặc ngày cuối tháng nếu tháng ngắn hơn.
fn on_day(first_of_month: Date, day: u32) -> Date {
    let extra = day.min(first_of_month.days_in_month() as u32) as i32 - 1;
    dates::add(first_of_month, 0, 0, extra).unwrap_or(first_of_month)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::home::{
        self,
        tests::{asset, task},
    };
    use aio_store::records::{ReadingSource, Utility};

    #[test]
    fn plans_everything_in_order() {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        let meter = store
            .save(&Meter {
                id: String::new(),
                utility: Utility::Water,
                name: "Nước".into(),
                tariff_id: None,
                households: 1,
                remind_day: Some(31),
            })
            .unwrap();
        home::save_asset(&store, &asset("TV", Some("2027-01-10"))).unwrap();
        home::save_asset(&store, &asset("Tủ lạnh", Some("2026-01-01"))).unwrap();
        home::save_task(&store, &task(None, Some(6), "2026-12-20")).unwrap();

        let days = |list: Vec<Reminder>| -> Vec<(String, i64)> {
            list.into_iter().map(|r| (r.due_on, r.days_left)).collect()
        };
        let all = days(plan(&store, "2026-12-26").unwrap());
        assert_eq!(all[0], ("2026-12-20".into(), -6));
        assert_eq!(all[1], ("2026-12-31".into(), 5));
        assert_eq!(all[2], ("2027-01-10".into(), 15));
        assert_eq!(all[4], ("2027-02-28".into(), 64));
        assert_eq!(days(upcoming(&store, "2026-12-26").unwrap()).len(), 3);

        // Ghi chỉ số sớm vài hôm thì kỳ này không nhắc nữa.
        let reading = Reading {
            id: String::new(),
            meter_id: meter,
            read_on: "2026-12-25".into(),
            value: "5".into(),
            is_start: false,
            source: ReadingSource::Manual,
            note: String::new(),
        };
        store.save(&reading).unwrap();
        let all = days(plan(&store, "2026-12-26").unwrap());
        assert!(!all.iter().any(|(d, _)| d == "2026-12-31"));
        assert!(all.iter().any(|(d, _)| d == "2027-01-31"));
    }
}
