//! Theo dõi điện, nước: ghi chỉ số, tính lượng dùng và tiền từng kỳ.

use aio_calc::{dates::days_between, tariff};
use aio_store::{
    Store,
    records::{Meter, Reading, Utility},
};
use jiff::civil::Date;
use rust_decimal::{Decimal, dec};

use crate::{
    input::{Result, calc_error, date, error, fail, name, number, show},
    model::{ErrorCode, MeterDetail, MeterPeriod},
    tariffs,
};

/// Mức dùng trung bình ngày vượt trung bình các kỳ trước chừng này thì cảnh báo.
const UNUSUAL_RATIO: Decimal = dec!(1.3);
/// Số kỳ liền trước dùng để so sánh; cần tối thiểu hai kỳ.
const UNUSUAL_WINDOW: usize = 3;

pub fn list(store: &Store, utility: Utility) -> Result<Vec<MeterDetail>> {
    store
        .list::<Meter>()?
        .into_iter()
        .filter(|m| m.utility == utility)
        .map(|m| detail(store, &m.id))
        .collect()
}

pub fn save(store: &Store, meter: &Meter) -> Result<String> {
    if !(1..=1000).contains(&meter.households) {
        return fail(ErrorCode::OutOfRange, "households");
    }
    if meter.remind_day.is_some_and(|d| !(1..=31).contains(&d)) {
        return fail(ErrorCode::OutOfRange, "remind_day");
    }
    Ok(store.save(&Meter {
        name: name(&meter.name, "name")?,
        ..meter.clone()
    })?)
}

pub fn delete(store: &Store, id: &str) -> Result<()> {
    store.atomically(|store| {
        store.delete_where::<Reading>("meter_id", id)?;
        Ok(store.delete::<Meter>(id)?)
    })
}

/// Các lần ghi theo thứ tự ngày tăng dần.
fn readings(store: &Store, meter_id: &str) -> Result<Vec<Reading>> {
    let mut all = store.query::<Reading>("meter_id = ?", &[&meter_id])?;
    all.sort_by(|a, b| a.read_on.cmp(&b.read_on));
    Ok(all)
}

pub fn save_reading(store: &Store, reading: &Reading, today: &str) -> Result<String> {
    let day = date(&reading.read_on, "read_on")?;
    if day > date(today, "today")? {
        return fail(ErrorCode::FutureDate, "read_on");
    }
    let value = number(&reading.value, "value")?;
    if value > dec!(1000000000) {
        return fail(ErrorCode::OutOfRange, "value");
    }
    store.get::<Meter>(&reading.meter_id)?;

    let others: Vec<Reading> = readings(store, &reading.meter_id)?
        .into_iter()
        .filter(|r| r.id != reading.id)
        .collect();
    if others.iter().any(|r| r.read_on == reading.read_on) {
        return fail(ErrorCode::DuplicateDate, "read_on");
    }
    let before = others.iter().rev().find(|r| r.read_on < reading.read_on);
    let after = others.iter().find(|r| r.read_on > reading.read_on);
    if let Some(before) = before
        && !reading.is_start
        && value < number(&before.value, "value")?
    {
        return fail(ErrorCode::ReadingTooLow, "value");
    }
    if let Some(after) = after
        && !after.is_start
        && value > number(&after.value, "value")?
    {
        return fail(ErrorCode::ReadingTooHigh, "value");
    }
    Ok(store.save(&Reading {
        value: show(value, 3),
        read_on: day.to_string(),
        note: reading.note.trim().to_owned(),
        ..reading.clone()
    })?)
}

pub fn delete_reading(store: &Store, id: &str) -> Result<()> {
    Ok(store.delete::<Reading>(id)?)
}

pub fn detail(store: &Store, meter_id: &str) -> Result<MeterDetail> {
    let meter: Meter = store.get(meter_id)?;
    let mut readings = readings(store, meter_id)?;
    let versions = match &meter.tariff_id {
        Some(id) => tariffs::versions(store, id)?,
        None => Vec::new(),
    };
    let mut periods = periods(&readings, &versions, meter.households)?;
    readings.reverse();
    periods.reverse();
    Ok(MeterDetail {
        meter,
        readings,
        periods,
    })
}

fn periods(
    readings: &[Reading],
    versions: &[tariff::Version],
    households: u32,
) -> Result<Vec<MeterPeriod>> {
    let mut result = Vec::new();
    let mut averages: Vec<Decimal> = Vec::new();
    for pair in readings.windows(2) {
        let (previous, current) = (&pair[0], &pair[1]);
        if current.is_start {
            continue;
        }
        let (from, to): (Date, Date) = (
            date(&previous.read_on, "read_on")?,
            date(&current.read_on, "read_on")?,
        );
        let used = number(&current.value, "value")? - number(&previous.value, "value")?;
        let days = days_between(from, to);
        let average = used
            .checked_div(Decimal::from(days))
            .ok_or_else(|| error(ErrorCode::DateOrder, "read_on"))?;
        let bill = tariff::period_bill(versions, from, to, used, households, 0)
            .map_err(|e| calc_error(e, "read_on"))?;

        let change = averages
            .last()
            .filter(|a| !a.is_zero())
            .map(|a| (average / a - Decimal::ONE) * Decimal::ONE_HUNDRED);
        let window = &averages[averages.len().saturating_sub(UNUSUAL_WINDOW)..];
        let is_unusual = window.len() >= 2 && {
            let mean = window.iter().sum::<Decimal>() / Decimal::from(window.len());
            !mean.is_zero() && average > mean * UNUSUAL_RATIO
        };
        averages.push(average);

        result.push(MeterPeriod {
            from_day: previous.read_on.clone(),
            to_day: current.read_on.clone(),
            days,
            used: show(used, 3),
            daily_average: show(average, 2),
            bill: bill.map(tariffs::bill_view),
            change_percent: change.map(|c| show(c, 0)),
            is_unusual,
        });
    }
    Ok(result)
}

/// CSV cho bảng tính. Dòng tiêu đề do UI cung cấp để đúng ngôn ngữ.
pub fn export_csv(store: &Store, meter_id: &str, headers: &[String]) -> Result<String> {
    let detail = detail(store, meter_id)?;
    // BOM để Excel nhận đúng UTF-8.
    let mut csv = String::from("\u{feff}");
    csv.push_str(&csv_row(headers.iter().map(String::as_str)));
    for reading in detail.readings.iter().rev() {
        let period = detail.periods.iter().find(|p| p.to_day == reading.read_on);
        let bill = period.and_then(|p| p.bill.as_ref());
        csv.push_str(&csv_row([
            reading.read_on.as_str(),
            &reading.value,
            period.map_or("", |p| &p.used),
            &period.map_or(String::new(), |p| p.days.to_string()),
            bill.map_or("", |b| &b.subtotal),
            bill.map_or("", |b| &b.vat),
            bill.map_or("", |b| &b.total),
            &reading.note,
        ]));
    }
    Ok(csv)
}

pub(crate) fn csv_row<'a>(cells: impl IntoIterator<Item = &'a str>) -> String {
    let cells: Vec<String> = cells
        .into_iter()
        .map(|cell| {
            // Ô bắt đầu bằng = + - @ bị bảng tính hiểu là công thức.
            let risky =
                cell.starts_with(['=', '+', '-', '@', '\t', '\r']) && cell.parse::<f64>().is_err();
            let cell = if risky {
                format!("'{cell}")
            } else {
                cell.to_owned()
            };
            if cell.contains([',', '"', '\n', '\r']) {
                format!("\"{}\"", cell.replace('"', "\"\""))
            } else {
                cell
            }
        })
        .collect();
    cells.join(",") + "\r\n"
}

#[cfg(test)]
mod tests {
    use super::*;
    use aio_store::records::{ReadingSource, Tariff, TariffTier, TariffVersion};

    const TODAY: &str = "2026-12-26";

    fn setup(tariff_id: Option<&str>) -> (tempfile::TempDir, Store, String) {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        let id = save(
            &store,
            &Meter {
                id: String::new(),
                utility: Utility::Electricity,
                name: " Nhà ".into(),
                tariff_id: tariff_id.map(Into::into),
                households: 1,
                remind_day: None,
            },
        )
        .unwrap();
        (dir, store, id)
    }

    fn read(store: &Store, meter: &str, day: &str, value: &str, is_start: bool) -> Result<String> {
        save_reading(
            store,
            &Reading {
                id: String::new(),
                meter_id: meter.into(),
                read_on: day.into(),
                value: value.into(),
                is_start,
                source: ReadingSource::Manual,
                note: String::new(),
            },
            TODAY,
        )
    }

    #[test]
    fn computes_usage_and_cost() {
        let (_d, store, m) = setup(Some(tariffs::BUILTIN_ELECTRICITY));
        read(&store, &m, "2026-11-05", "1000", false).unwrap();
        read(&store, &m, "2026-12-05", "1350", false).unwrap();
        let d = detail(&store, &m).unwrap();
        assert_eq!(d.meter.name, "Nhà");
        assert_eq!(d.periods.len(), 1);
        let p = &d.periods[0];
        assert_eq!(
            (p.used.as_str(), p.days, p.daily_average.as_str()),
            ("350", 30, "11.67")
        );
        assert_eq!(p.bill.as_ref().unwrap().total, "921348");
        assert_eq!(p.change_percent, None);
    }

    #[test]
    fn validates_readings_against_neighbours() {
        let (_d, store, m) = setup(None);
        read(&store, &m, "2026-10-01", "100", false).unwrap();
        read(&store, &m, "2026-12-01", "300", false).unwrap();
        let code = |day, value| read(&store, &m, day, value, false).unwrap_err().code;
        assert_eq!(code("2026-11-01", "99"), ErrorCode::ReadingTooLow);
        assert_eq!(code("2026-11-01", "301"), ErrorCode::ReadingTooHigh);
        assert_eq!(code("2026-12-01", "300"), ErrorCode::DuplicateDate);
        assert_eq!(code("2026-12-27", "400"), ErrorCode::FutureDate);
        assert_eq!(code("2026-12-20", "abc"), ErrorCode::InvalidNumber);
        let id = read(&store, &m, "2026-11-01", "200", false).unwrap();
        // Sửa chính lần ghi đó không bị coi là trùng ngày.
        let mut r: Reading = store.get(&id).unwrap();
        r.value = "250".into();
        save_reading(&store, &r, TODAY).unwrap();
    }

    #[test]
    fn replaced_meter_starts_a_new_series() {
        let (_d, store, m) = setup(None);
        read(&store, &m, "2026-10-01", "99000", false).unwrap();
        read(&store, &m, "2026-11-01", "0", true).unwrap();
        read(&store, &m, "2026-12-01", "120", false).unwrap();
        let d = detail(&store, &m).unwrap();
        assert_eq!(d.periods.len(), 1);
        assert_eq!(d.periods[0].used, "120");
        assert!(d.periods[0].bill.is_none());
    }

    #[test]
    fn flags_unusual_use() {
        let (_d, store, m) = setup(None);
        // 31, 30, 31 ngày; khoảng 10 số mỗi ngày rồi tăng lên 15.
        for (day, value) in [
            ("2026-08-01", "0"),
            ("2026-09-01", "310"),
            ("2026-10-01", "610"),
            ("2026-11-01", "1075"),
        ] {
            read(&store, &m, day, value, false).unwrap();
        }
        let d = detail(&store, &m).unwrap();
        assert!(d.periods[0].is_unusual);
        assert_eq!(d.periods[0].change_percent.as_deref(), Some("50"));
        assert!(!d.periods[1].is_unusual);
    }

    #[test]
    fn custom_flat_tariff_and_in_use_protection() {
        let (_d, store, m) = setup(None);
        let tariff = Tariff {
            id: String::new(),
            name: "Chủ trọ".into(),
            utility: Utility::Electricity,
        };
        let version = |from: &str, up_to: Option<&str>| TariffVersion {
            id: String::new(),
            tariff_id: String::new(),
            effective_from: from.into(),
            vat_percent: "0".into(),
            tiers: vec![TariffTier {
                up_to: up_to.map(Into::into),
                price: "4000".into(),
            }],
        };
        let bad =
            tariffs::save(&store, &tariff, &[version("2026-01-01", Some("100"))]).unwrap_err();
        assert_eq!(bad.code, ErrorCode::InvalidTiers);
        let twice = [version("2026-01-01", None), version("2026-01-01", None)];
        assert_eq!(
            tariffs::save(&store, &tariff, &twice).unwrap_err().code,
            ErrorCode::DuplicateDate
        );
        let id = tariffs::save(&store, &tariff, &twice[..1]).unwrap();

        let mut meter: Meter = store.get(&m).unwrap();
        meter.tariff_id = Some(id.clone());
        save(&store, &meter).unwrap();
        read(&store, &m, "2026-11-01", "0", false).unwrap();
        read(&store, &m, "2026-12-01", "50.5", false).unwrap();
        let d = detail(&store, &m).unwrap();
        assert_eq!(d.periods[0].bill.as_ref().unwrap().total, "202000");
        assert_eq!(
            tariffs::delete(&store, &id).unwrap_err().code,
            ErrorCode::InUse
        );
        delete(&store, &m).unwrap();
        tariffs::delete(&store, &id).unwrap();
        assert_eq!(
            tariffs::list(&store, Utility::Electricity).unwrap().len(),
            1
        );
    }

    #[test]
    fn csv_is_safe_for_spreadsheets() {
        assert_eq!(
            csv_row(["a,b", "=1+1", "-5", "nói \"x\""]),
            "\"a,b\",'=1+1,-5,\"nói \"\"x\"\"\"\r\n"
        );
        let (_d, store, m) = setup(Some(tariffs::BUILTIN_ELECTRICITY));
        read(&store, &m, "2026-11-05", "1000", false).unwrap();
        read(&store, &m, "2026-12-05", "1350", false).unwrap();
        let csv = export_csv(&store, &m, &["Ngày".into()]).unwrap();
        assert!(csv.starts_with("\u{feff}Ngày\r\n2026-11-05,1000,,,,,,\r\n"));
        assert!(csv.ends_with("2026-12-05,1350,350,30,853100,68248,921348,\r\n"));
    }
}
