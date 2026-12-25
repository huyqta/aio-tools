//! Tiền điện, nước theo biểu giá bậc thang có phiên bản.
//!
//! Quy tắc chia kỳ theo Điều 12 Thông tư 60/2025/TT-BCT, trường hợp không có dữ liệu đo xa:
//! sản lượng chia theo số ngày áp dụng từng giá, định mức mỗi bậc tính theo số ngày thực tế.

use jiff::civil::Date;
use rust_decimal::Decimal;

use crate::{CalcError, dates::days_between, finance::round_money};

/// Kỳ lệch không quá số ngày này so với một tháng được coi là kỳ bình thường, dùng đủ
/// định mức: ngày ghi chỉ số thường xê dịch một vài hôm.
const NORMAL_PERIOD_TOLERANCE: i64 = 3;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Tier {
    /// Mức trên của bậc trong một tháng, `None` cho bậc cuối.
    pub up_to: Option<Decimal>,
    pub price: Decimal,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Version {
    pub effective_from: Date,
    pub vat_percent: Decimal,
    pub tiers: Vec<Tier>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BillLine {
    pub effective_from: Date,
    /// Bậc, đếm từ 1.
    pub tier: u32,
    pub quantity: Decimal,
    pub price: Decimal,
    pub amount: Decimal,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Bill {
    pub lines: Vec<BillLine>,
    pub subtotal: Decimal,
    pub vat_percent: Decimal,
    pub vat: Decimal,
    pub total: Decimal,
}

/// Các bậc phải tăng dần, giá không âm, và đúng một bậc cuối không giới hạn.
pub fn validate_tiers(tiers: &[Tier]) -> Result<(), CalcError> {
    let Some((last, rest)) = tiers.split_last() else {
        return Err(CalcError::MustBePositive);
    };
    if tiers.iter().any(|t| t.price < Decimal::ZERO) {
        return Err(CalcError::Negative);
    }
    let mut previous = Decimal::ZERO;
    for tier in rest {
        match tier.up_to {
            Some(limit) if limit > previous => previous = limit,
            _ => return Err(CalcError::OutOfRange),
        }
    }
    if last.up_to.is_some() {
        return Err(CalcError::OutOfRange);
    }
    Ok(())
}

fn version_on(versions: &[Version], day: Date) -> Option<&Version> {
    versions
        .iter()
        .filter(|v| v.effective_from <= day)
        .max_by_key(|v| v.effective_from)
}

/// Phân bổ `quantity` vào các bậc, với định mức nhân `quota`.
fn charge(version: &Version, quantity: Decimal, quota: Decimal, lines: &mut Vec<BillLine>) {
    let mut floor = Decimal::ZERO;
    for (index, tier) in version.tiers.iter().enumerate() {
        let ceiling = tier.up_to.map_or(quantity, |limit| limit * quota);
        let used = quantity.min(ceiling) - floor;
        if used <= Decimal::ZERO {
            break;
        }
        lines.push(BillLine {
            effective_from: version.effective_from,
            tier: index as u32 + 1,
            quantity: used,
            price: tier.price,
            amount: used * tier.price,
        });
        floor = ceiling;
    }
}

fn total(lines: Vec<BillLine>, vat_percent: Decimal, places: u32) -> Bill {
    let subtotal = round_money(lines.iter().map(|l| l.amount).sum(), places);
    let vat = round_money(subtotal * vat_percent / Decimal::ONE_HUNDRED, places);
    Bill {
        lines,
        subtotal,
        vat_percent,
        vat,
        total: subtotal + vat,
    }
}

/// Tiền cho đúng một tháng, theo giá có hiệu lực vào `day`. `None` nếu chưa có giá.
pub fn monthly_bill(
    versions: &[Version],
    day: Date,
    quantity: Decimal,
    households: u32,
    places: u32,
) -> Option<Bill> {
    let version = version_on(versions, day)?;
    let mut lines = Vec::new();
    charge(version, quantity, households.max(1).into(), &mut lines);
    Some(total(lines, version.vat_percent, places))
}

/// Tiền cho lượng dùng giữa hai lần ghi chỉ số `from` và `to`.
///
/// Những ngày được tính tiền là `from..to` (không gồm `to`), nên ghi chỉ số đúng ngày đổi
/// giá thì cả kỳ vẫn theo giá cũ. VAT lấy theo ngày cuối cùng của kỳ.
/// Trả về `None` nếu có ngày trong kỳ chưa có giá.
pub fn period_bill(
    versions: &[Version],
    from: Date,
    to: Date,
    quantity: Decimal,
    households: u32,
    places: u32,
) -> Result<Option<Bill>, CalcError> {
    let days = days_between(from, to);
    if days <= 0 {
        return Err(CalcError::DateOrder);
    }
    if quantity < Decimal::ZERO {
        return Err(CalcError::Negative);
    }
    let last_day = to.yesterday().map_err(|_| CalcError::InvalidDate)?;
    let (Some(first), Some(last)) = (version_on(versions, from), version_on(versions, last_day))
    else {
        return Ok(None);
    };

    // Các đoạn giá trong kỳ. Đổi VAT mà giá không đổi thì không tách đoạn.
    let mut segments: Vec<(&Version, Date)> = vec![(first, from)];
    let mut later: Vec<&Version> = versions
        .iter()
        .filter(|v| v.effective_from > from && v.effective_from < to)
        .collect();
    later.sort_by_key(|v| v.effective_from);
    for version in later {
        if segments
            .last()
            .is_none_or(|(current, _)| current.tiers != version.tiers)
        {
            segments.push((version, version.effective_from));
        }
    }

    let month = i64::from(from.days_in_month());
    let months = if (days - month).abs() <= NORMAL_PERIOD_TOLERANCE {
        Decimal::ONE
    } else {
        Decimal::from(days) / Decimal::from(month)
    };
    let quota = months * Decimal::from(households.max(1));

    let mut lines = Vec::new();
    for (i, (version, start)) in segments.iter().enumerate() {
        let end = segments.get(i + 1).map_or(to, |(_, next)| *next);
        let share = Decimal::from(days_between(*start, end)) / Decimal::from(days);
        charge(version, quantity * share, quota * share, &mut lines);
    }
    Ok(Some(total(lines, last.vat_percent, places)))
}

#[cfg(test)]
mod tests {
    use super::*;
    use jiff::civil::date;
    use proptest::prelude::*;
    use rust_decimal::dec;

    fn version(from: Date, vat: Decimal, tiers: &[(i64, i64)]) -> Version {
        Version {
            effective_from: from,
            vat_percent: vat,
            tiers: tiers
                .iter()
                .map(|&(limit, price)| Tier {
                    up_to: (limit > 0).then(|| limit.into()),
                    price: price.into(),
                })
                .collect(),
        }
    }

    fn evn() -> Vec<Version> {
        let old = &[
            (50, 1984),
            (100, 2050),
            (200, 2380),
            (300, 2998),
            (400, 3350),
            (0, 3460),
        ];
        let new = &[
            (100, 1901),
            (200, 2289),
            (400, 2894),
            (700, 3456),
            (0, 3844),
        ];
        vec![
            version(date(2025, 5, 10), dec!(8), old),
            version(date(2026, 11, 1), dec!(8), new),
            version(date(2027, 1, 1), dec!(10), new),
        ]
    }

    #[test]
    fn matches_published_examples() {
        let bill = |day, kwh: i64| monthly_bill(&evn(), day, kwh.into(), 1, 0).unwrap();
        let (old, new) = (date(2026, 10, 1), date(2026, 11, 1));
        // vietnamsolar.vn: 350 kWh theo biểu mới và biểu cũ.
        assert_eq!(
            (bill(new, 350).subtotal, bill(new, 350).total),
            (dec!(853100), dec!(921348))
        );
        assert_eq!(
            (bill(old, 350).subtotal, bill(old, 350).total),
            (dec!(907000), dec!(979560))
        );
        // wiki.batdongsan.com.vn: 250 kWh theo biểu cũ = 99.200 + 102.500 + 238.000 + 149.900.
        assert_eq!(bill(old, 250).subtotal, dec!(589600));
    }

    #[test]
    fn households_multiply_the_quota() {
        // calculatorlib.com: 2 hộ thì bậc 1 là 0–200, 300 kWh = 200 × 1901 + 100 × 2289.
        let bill = monthly_bill(&evn(), date(2026, 11, 15), dec!(300), 2, 0).unwrap();
        assert_eq!(bill.subtotal, dec!(609100));
    }

    #[test]
    fn normal_month_uses_full_quota() {
        let full = monthly_bill(&evn(), date(2026, 11, 5), dec!(350), 1, 0).unwrap();
        for end in [date(2026, 12, 3), date(2026, 12, 5), date(2026, 12, 8)] {
            let bill = period_bill(&evn(), date(2026, 11, 5), end, dec!(350), 1, 0);
            assert_eq!(bill.unwrap().unwrap().subtotal, full.subtotal, "{end}");
        }
    }

    #[test]
    fn splits_period_at_price_change() {
        // 17/10 → 16/11/2026 = 30 ngày: 15 ngày giá cũ, 15 ngày giá mới, 300 kWh.
        // Mỗi nửa 150 kWh với nửa định mức:
        //   cũ  25×1984 + 25×2050 + 50×2380 + 50×2998 = 369.750
        //   mới 50×1901 + 50×2289 + 50×2894           = 354.200
        let bill = period_bill(
            &evn(),
            date(2026, 10, 17),
            date(2026, 11, 16),
            dec!(300),
            1,
            0,
        )
        .unwrap()
        .unwrap();
        assert_eq!(bill.subtotal, dec!(723950));
        assert_eq!(bill.total, dec!(781866));
        assert_eq!(bill.lines.len(), 7);
    }

    #[test]
    fn reading_on_the_change_day_stays_on_old_price() {
        let bill = period_bill(
            &evn(),
            date(2026, 10, 1),
            date(2026, 11, 1),
            dec!(100),
            1,
            0,
        )
        .unwrap()
        .unwrap();
        assert_eq!(bill.subtotal, dec!(201700));
    }

    #[test]
    fn vat_follows_the_last_day_without_splitting() {
        let vat = |to| {
            let bill = period_bill(&evn(), date(2026, 12, 10), to, dec!(50), 1, 0);
            let bill = bill.unwrap().unwrap();
            (bill.lines.len(), bill.vat_percent)
        };
        assert_eq!(vat(date(2027, 1, 1)), (1, dec!(8)));
        assert_eq!(vat(date(2027, 1, 10)), (1, dec!(10)));
    }

    #[test]
    fn short_and_long_periods_scale_the_quota() {
        // 10 ngày trong tháng 30 ngày: định mức bậc 1 còn 100/3 kWh.
        let bill = period_bill(
            &evn(),
            date(2026, 11, 1),
            date(2026, 11, 11),
            dec!(50),
            1,
            0,
        )
        .unwrap()
        .unwrap();
        assert_eq!(bill.lines.len(), 2);
        // 100/3 × 1901 + 50/3 × 2289 = 101.516,67
        assert_eq!(bill.subtotal, dec!(101517));
    }

    #[test]
    fn missing_price_and_bad_input() {
        let v = evn();
        assert_eq!(
            period_bill(&v, date(2025, 5, 1), date(2025, 6, 1), dec!(1), 1, 0),
            Ok(None)
        );
        assert_eq!(
            period_bill(&v, date(2026, 6, 1), date(2026, 6, 1), dec!(1), 1, 0),
            Err(CalcError::DateOrder)
        );
        let tier = |limit: Option<i64>, price: i64| Tier {
            up_to: limit.map(Into::into),
            price: price.into(),
        };
        assert!(validate_tiers(&[tier(None, 4000)]).is_ok());
        assert!(validate_tiers(&[]).is_err());
        assert!(validate_tiers(&[tier(Some(100), 1)]).is_err());
        assert!(validate_tiers(&[tier(Some(100), 1), tier(Some(50), 1), tier(None, 1)]).is_err());
        assert!(validate_tiers(&[tier(None, -1)]).is_err());
    }

    proptest! {
        #[test]
        fn every_unit_is_charged_exactly_once(start in 0i32..700, days in 1i32..120, milli in 0i64..5_000_000, households in 1u32..5) {
            let from = date(2025, 5, 10).checked_add(jiff::Span::new().days(start)).unwrap();
            let to = from.checked_add(jiff::Span::new().days(days)).unwrap();
            let quantity = Decimal::new(milli, 3);
            let bill = period_bill(&evn(), from, to, quantity, households, 0).unwrap().unwrap();
            let charged: Decimal = bill.lines.iter().map(|l| l.quantity).sum();
            prop_assert!((charged - quantity).abs() < dec!(0.000001));
        }
    }
}
