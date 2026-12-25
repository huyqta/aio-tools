//! Tính ngày theo lịch Gregory. "Ngày" ở đây là ngày lịch, không gắn múi giờ.

use jiff::{Span, ToSpan, Unit, civil::Date, civil::DateTime, civil::Weekday, tz::TimeZone};

use crate::CalcError;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Difference {
    pub total_days: i64,
    pub years: i32,
    pub months: i32,
    pub days: i32,
    /// Thứ Hai đến thứ Sáu, không trừ ngày lễ.
    pub weekdays: i64,
}

/// Khoảng cách từ `start` đến `end`. `include_end` tính thêm chính ngày cuối,
/// ví dụ 01/01 đến 03/01 là 2 ngày, hoặc 3 ngày nếu tính cả ngày cuối.
pub fn difference(start: Date, end: Date, include_end: bool) -> Result<Difference, CalcError> {
    let end = if include_end {
        end.tomorrow().map_err(|_| CalcError::InvalidDate)?
    } else {
        end
    };
    if end < start {
        return Err(CalcError::DateOrder);
    }
    let calendar = start
        .until((Unit::Year, end))
        .map_err(|_| CalcError::InvalidDate)?;
    let total_days = days_between(start, end);
    let full_weeks = total_days / 7;
    let mut weekdays = full_weeks * 5;
    let mut day = start
        .checked_add((full_weeks * 7).days())
        .map_err(|_| CalcError::InvalidDate)?;
    while day < end {
        if !matches!(day.weekday(), Weekday::Saturday | Weekday::Sunday) {
            weekdays += 1;
        }
        day = day.tomorrow().map_err(|_| CalcError::InvalidDate)?;
    }
    Ok(Difference {
        total_days,
        years: i32::from(calendar.get_years()),
        months: calendar.get_months(),
        days: calendar.get_days(),
        weekdays,
    })
}

/// Số ngày từ `a` đến `b`, âm nếu `b` trước `a`.
pub fn days_between(a: Date, b: Date) -> i64 {
    a.duration_until(b).as_hours() / 24
}

/// Cộng (hoặc trừ, nếu số âm). Cộng tháng rơi vào ngày không tồn tại thì lấy
/// ngày cuối tháng: 31/01 + 1 tháng = 28/02.
pub fn add(date: Date, years: i32, months: i32, days: i32) -> Result<Date, CalcError> {
    let span = Span::new()
        .try_years(years)
        .and_then(|s| s.try_months(months));
    let moved = span
        .and_then(|s| date.checked_add(s))
        .map_err(|_| CalcError::OutOfRange)?;
    Span::new()
        .try_days(days)
        .and_then(|s| moved.checked_add(s))
        .map_err(|_| CalcError::OutOfRange)
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ZoneConversion {
    pub result: DateTime,
    /// Giờ nơi đến trừ giờ nơi đi, tính bằng phút, tại đúng thời điểm đó.
    pub difference_minutes: i32,
}

/// Đổi giờ địa phương `at` ở múi giờ `from` sang múi giờ `to` (tên IANA).
pub fn convert_zone(at: DateTime, from: &str, to: &str) -> Result<ZoneConversion, CalcError> {
    let zone = |name: &str| TimeZone::get(name).map_err(|_| CalcError::UnknownZone);
    let source = zone(from)?
        .to_zoned_datetime(at)
        .map_err(|_| CalcError::OutOfRange)?;
    let target = source.with_time_zone(zone(to)?);
    Ok(ZoneConversion {
        result: target.datetime(),
        difference_minutes: (target.offset().seconds() - source.offset().seconds()) / 60,
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use jiff::civil::{date, datetime};
    use proptest::prelude::*;

    #[test]
    fn differences() {
        let d = difference(date(2024, 1, 31), date(2024, 3, 1), false).unwrap();
        // 2024 là năm nhuận: 29 ngày tháng Hai + 1.
        assert_eq!((d.total_days, d.months, d.days), (30, 1, 1));
        let d = difference(date(2026, 1, 1), date(2027, 1, 1), false).unwrap();
        // Năm 2026 có 261 ngày từ thứ Hai đến thứ Sáu.
        assert_eq!((d.total_days, d.years, d.weekdays), (365, 1, 261));
        let same = difference(date(2026, 12, 26), date(2026, 12, 26), true).unwrap();
        assert_eq!((same.total_days, same.weekdays), (1, 0)); // Thứ Bảy.
        assert_eq!(
            difference(date(2026, 1, 2), date(2026, 1, 1), false),
            Err(CalcError::DateOrder)
        );
    }

    #[test]
    fn adds_and_clamps_to_month_end() {
        assert_eq!(add(date(2026, 1, 31), 0, 1, 0), Ok(date(2026, 2, 28)));
        assert_eq!(add(date(2024, 2, 29), 1, 0, 0), Ok(date(2025, 2, 28)));
        assert_eq!(add(date(2026, 12, 26), 0, 0, 100), Ok(date(2027, 4, 5)));
        assert_eq!(add(date(2026, 3, 31), 0, -1, -1), Ok(date(2026, 2, 27)));
        assert_eq!(
            add(date(2026, 1, 1), i32::MAX, 0, 0),
            Err(CalcError::OutOfRange)
        );
    }

    #[test]
    fn converts_time_zones_with_daylight_saving() {
        let go = |at, to| convert_zone(at, "Asia/Ho_Chi_Minh", to).unwrap();
        let winter = go(datetime(2026, 12, 26, 9, 0, 0, 0), "America/New_York");
        assert_eq!(winter.result, datetime(2026, 12, 25, 21, 0, 0, 0));
        assert_eq!(winter.difference_minutes, -720);
        let summer = go(datetime(2026, 7, 1, 9, 0, 0, 0), "America/New_York");
        assert_eq!(summer.result, datetime(2026, 6, 30, 22, 0, 0, 0));
        let india = go(datetime(2026, 7, 1, 9, 0, 0, 0), "Asia/Kolkata");
        assert_eq!(india.difference_minutes, -90);
        assert_eq!(
            convert_zone(datetime(2026, 1, 1, 0, 0, 0, 0), "Asia/Hue", "UTC"),
            Err(CalcError::UnknownZone)
        );
    }

    proptest! {
        #[test]
        fn weekday_shortcut_matches_counting(start in 0i32..40_000, len in 0i32..500) {
            let from = date(1970, 1, 1).checked_add(start.days()).unwrap();
            let to = from.checked_add(len.days()).unwrap();
            let counted = (0..len)
                .map(|i| from.checked_add(i.days()).unwrap().weekday())
                .filter(|w| !matches!(w, Weekday::Saturday | Weekday::Sunday))
                .count() as i64;
            let d = difference(from, to, false).unwrap();
            prop_assert_eq!(d.weekdays, counted);
            prop_assert_eq!(d.total_days, i64::from(len));
        }
    }
}
