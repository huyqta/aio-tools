//! Các công cụ tính toán không lưu dữ liệu.

use aio_calc::{
    dates, finance,
    finance::LoanMethod,
    geometry::{MeasureKind, SHAPES},
    units,
};
use jiff::civil::DateTime;
use rust_decimal::{Decimal, dec, prelude::ToPrimitive};

use crate::{
    decimal,
    input::{Result, calc_error, date, error, fail, number, positive, show, whole},
    model::*,
    tariffs,
};

pub fn date_difference(start: &str, end: &str, include_end: bool) -> Result<DateDifference> {
    let d = dates::difference(date(start, "start")?, date(end, "end")?, include_end)
        .map_err(|e| calc_error(e, "end"))?;
    Ok(DateDifference {
        total_days: d.total_days,
        years: d.years,
        months: d.months,
        days: d.days,
        weekdays: d.weekdays,
    })
}

pub fn date_add(start: &str, amount: &str, unit: &str, subtract: bool) -> Result<String> {
    let start = date(start, "start")?;
    let amount = whole(amount, "amount", 100_000)? as i32;
    let amount = if subtract { -amount } else { amount };
    let (years, months, days) = match unit {
        "year" => (amount, 0, 0),
        "month" => (0, amount, 0),
        "week" => (0, 0, amount * 7),
        _ => (0, 0, amount),
    };
    dates::add(start, years, months, days)
        .map(|d| d.to_string())
        .map_err(|e| calc_error(e, "amount"))
}

/// `at` có dạng `YYYY-MM-DDTHH:MM`.
pub fn convert_time_zone(at: &str, from: &str, to: &str) -> Result<ZoneResult> {
    let at: DateTime = at
        .parse()
        .map_err(|_| error(ErrorCode::InvalidDate, "at"))?;
    let z = dates::convert_zone(at, from, to).map_err(|e| calc_error(e, "at"))?;
    Ok(ZoneResult {
        local_time: z.result.strftime("%Y-%m-%dT%H:%M").to_string(),
        difference_minutes: z.difference_minutes,
    })
}

pub fn shapes() -> Vec<ShapeInfo> {
    SHAPES
        .iter()
        .map(|s| ShapeInfo {
            id: s.id.to_owned(),
            is_solid: s.is_solid,
            dimensions: s.dimensions.iter().map(|d| (*d).to_owned()).collect(),
        })
        .collect()
}

/// `values` theo đúng thứ tự `ShapeInfo::dimensions`, cùng một đơn vị dài `unit_id`.
pub fn measure_shape(
    shape_id: &str,
    values: &[String],
    unit_id: &str,
) -> Result<Vec<MeasureResult>> {
    let Some(shape) = SHAPES.iter().find(|s| s.id == shape_id) else {
        return fail(ErrorCode::NotFound, "");
    };
    let mut meters = Vec::new();
    for (id, text) in shape.dimensions.iter().zip(values) {
        positive(text, id)?;
        let value = decimal::parse(text).map_err(|_| error(ErrorCode::InvalidNumber, id))?;
        meters.push(
            units::convert(value, unit_id, "meter")
                .map_err(|_| error(ErrorCode::OutOfRange, id))?,
        );
    }
    let measures = shape
        .measure(&meters)
        // Lỗi duy nhất còn lại là ba cạnh không tạo thành tam giác.
        .map_err(|e| calc_error(e, shape.dimensions[shape.dimensions.len() - 1]))?;
    let mut results = Vec::new();
    for m in measures {
        let mut push = |symbol: &str, value: f64| {
            results.push(MeasureResult {
                id: m.id.to_owned(),
                symbol: symbol.to_owned(),
                value: decimal::format_places(value, 4),
            });
        };
        match m.kind {
            MeasureKind::Length => push("m", m.value),
            MeasureKind::Area => push("m²", m.value),
            MeasureKind::Volume => {
                push("m³", m.value);
                push("l", m.value * 1000.0);
            }
        }
    }
    Ok(results)
}

/// `monthly_use` là số điện cả nhà đang dùng mỗi tháng; để trống thì không tính tiền.
pub fn appliance_energy(
    watts: &str,
    hours_per_day: &str,
    days_per_month: &str,
    count: &str,
    monthly_use: &str,
    today: &str,
) -> Result<ApplianceEnergy> {
    let watts = positive(watts, "watts")?;
    let hours = positive(hours_per_day, "hours")?;
    if hours > dec!(24) {
        return fail(ErrorCode::OutOfRange, "hours");
    }
    let days = whole(days_per_month, "days", 31)?;
    let count = whole(count, "count", 10_000)?;
    let kwh = watts / dec!(1000) * hours * Decimal::from(days) * Decimal::from(count);
    if kwh > dec!(1000000000) {
        return fail(ErrorCode::OutOfRange, "watts");
    }
    let extra_cost = if monthly_use.is_empty() {
        None
    } else {
        let base = number(monthly_use, "monthly_use")?;
        let today = date(today, "today")?;
        let more = tariffs::monthly(today, base + kwh, 1)?;
        let before = tariffs::monthly(today, base, 1)?;
        Some(show(more.total - before.total, 0))
    };
    Ok(ApplianceEnergy {
        kwh_per_month: show(kwh, 2),
        extra_cost,
    })
}

pub fn loan(
    principal: &str,
    annual_percent: &str,
    months: &str,
    equal_principal: bool,
) -> Result<LoanResult> {
    let method = if equal_principal {
        LoanMethod::EqualPrincipal
    } else {
        LoanMethod::Annuity
    };
    let rate = number(annual_percent, "rate")?;
    if rate > dec!(1000) {
        return fail(ErrorCode::OutOfRange, "rate");
    }
    let rows = finance::loan_schedule(
        positive(principal, "principal")?,
        rate,
        whole(months, "months", finance::MAX_MONTHS)?,
        method,
        0,
    )
    .map_err(|e| calc_error(e, "rate"))?;
    let payment = |i: Option<&finance::Installment>| {
        show(i.map_or(Decimal::ZERO, |r| r.principal + r.interest), 0)
    };
    let interest: Decimal = rows.iter().map(|r| r.interest).sum();
    let principal: Decimal = rows.iter().map(|r| r.principal).sum();
    Ok(LoanResult {
        first_payment: payment(rows.first()),
        last_payment: payment(rows.last()),
        total_interest: show(interest, 0),
        total_paid: show(interest + principal, 0),
        rows: rows
            .iter()
            .map(|r| LoanRow {
                month: r.month,
                payment: payment(Some(r)),
                principal: show(r.principal, 0),
                interest: show(r.interest, 0),
                balance: show(r.balance, 0),
            })
            .collect(),
    })
}

pub fn compound(
    principal: &str,
    monthly: &str,
    annual_percent: &str,
    years: &str,
    compounds_per_year: u32,
) -> Result<Vec<GrowthRow>> {
    let optional = |text: &str, field| {
        if text.is_empty() {
            Ok(Decimal::ZERO)
        } else {
            number(text, field)
        }
    };
    let principal = optional(principal, "principal")?;
    let monthly = optional(monthly, "monthly")?;
    let rate = number(annual_percent, "rate")?;
    if rate > dec!(1000) {
        return fail(ErrorCode::OutOfRange, "rate");
    }
    let years = whole(years, "years", finance::MAX_MONTHS / 12)?;
    let rows = finance::compound_growth(principal, monthly, rate, years, compounds_per_year, 0)
        .map_err(|e| {
            let field = if e == aio_calc::CalcError::MustBePositive {
                "principal"
            } else {
                "rate"
            };
            calc_error(e, field)
        })?;
    Ok(rows
        .into_iter()
        .map(|r| GrowthRow {
            year: r.year,
            contributed: show(r.contributed, 0),
            interest: show(r.balance - r.contributed, 0),
            balance: show(r.balance, 0),
        })
        .collect())
}

/// Nhập đúng hai trong bốn đại lượng; ô còn lại để trống.
pub fn ohm(volts: &str, amps: &str, ohms: &str, watts: &str) -> Result<CircuitResult> {
    let read = |text: &str, field| -> Result<Option<Decimal>> {
        (!text.is_empty())
            .then(|| positive(text, field))
            .transpose()
    };
    let (v, i, r, p) = (
        read(volts, "volts")?,
        read(amps, "amps")?,
        read(ohms, "ohms")?,
        read(watts, "watts")?,
    );
    if [v, i, r, p].iter().flatten().count() != 2 {
        return fail(ErrorCode::Required, "");
    }
    let c = aio_calc::electric::ohm(v, i, r, p).map_err(|e| calc_error(e, ""))?;
    // Giữ chữ số có nghĩa thay vì số chữ số thập phân, vì dòng điện có thể rất nhỏ.
    let show = |x: Decimal| {
        let digits = x.round_sf(6).unwrap_or(x).normalize();
        digits.to_string()
    };
    Ok(CircuitResult {
        volts: show(c.volts),
        amps: show(c.amps),
        ohms: show(c.ohms),
        watts: show(c.watts),
    })
}

/// `per_100km` là lít hoặc kWh trên 100 km. `extra` là cầu đường, gửi xe; có thể để trống.
pub fn trip_cost(
    distance: &str,
    per_100km: &str,
    fuel_price: &str,
    extra: &str,
    people: &str,
) -> Result<TripCost> {
    let fuel = positive(distance, "distance")?
        .checked_mul(positive(per_100km, "per_100km")?)
        .and_then(|x| x.checked_div(Decimal::ONE_HUNDRED))
        .and_then(|used| used.checked_mul(positive(fuel_price, "fuel_price").ok()?));
    positive(fuel_price, "fuel_price")?;
    let fuel = fuel.ok_or_else(|| error(ErrorCode::OutOfRange, "distance"))?;
    let extra = if extra.is_empty() {
        Decimal::ZERO
    } else {
        number(extra, "extra")?
    };
    let people = whole(people, "people", 1000)?;
    let total = fuel + extra;
    Ok(TripCost {
        fuel: show(fuel, 0),
        total: show(total, 0),
        per_person: show(total / Decimal::from(people), 0),
    })
}

/// Giá sau giảm. `extra_percent` là phần giảm thêm trên giá đã giảm, như mã giảm giá.
pub fn discount(price: &str, percent: &str, extra_percent: &str) -> Result<DiscountResult> {
    let price = positive(price, "price")?;
    let factor = |text: &str, field| -> Result<Decimal> {
        let percent = if text.is_empty() {
            Decimal::ZERO
        } else {
            number(text, field)?
        };
        if percent > Decimal::ONE_HUNDRED {
            return fail(ErrorCode::OutOfRange, field);
        }
        Ok(Decimal::ONE - percent / Decimal::ONE_HUNDRED)
    };
    if percent.is_empty() {
        return fail(ErrorCode::Required, "percent");
    }
    let after = price * factor(percent, "percent")? * factor(extra_percent, "extra_percent")?;
    Ok(DiscountResult {
        price: show(after, 0),
        saved: show(price - after, 0),
    })
}

/// Chia đều hóa đơn. `round_to` là mức làm tròn lên phần mỗi người (0 là không làm tròn).
pub fn split_bill(
    total: &str,
    tip_percent: &str,
    people: &str,
    round_to: u32,
) -> Result<SplitResult> {
    let bill = positive(total, "total")?;
    let tip = if tip_percent.is_empty() {
        Decimal::ZERO
    } else {
        number(tip_percent, "tip")?
    };
    if tip > Decimal::ONE_HUNDRED {
        return fail(ErrorCode::OutOfRange, "tip");
    }
    let people = Decimal::from(whole(people, "people", 1000)?);
    let total = finance::round_money(bill * (Decimal::ONE + tip / Decimal::ONE_HUNDRED), 0);
    // Tối thiểu làm tròn tới đồng, để tổng thu không bao giờ thiếu.
    let step = Decimal::from(round_to.max(1));
    let each = (total / people / step).ceil() * step;
    Ok(SplitResult {
        total: show(total, 0),
        per_person: show(each, 0),
        extra: show(each * people - total, 0),
    })
}

/// So sánh giá theo kg, lít hoặc cái. Mọi mặt hàng phải cùng một loại đơn vị.
pub fn compare_prices(items: &[PriceItem]) -> Result<Vec<PriceRank>> {
    let mut prices = Vec::new();
    let mut first_kind = None;
    for (i, item) in items.iter().enumerate() {
        let price = positive(&item.price, &format!("price{i}"))?;
        let quantity = positive(&item.quantity, &format!("quantity{i}"))?;
        let (kind, factor) = match item.unit_id.as_str() {
            "gram" => ("kg", dec!(0.001)),
            "kilogram" => ("kg", Decimal::ONE),
            "milliliter" => ("l", dec!(0.001)),
            "liter" => ("l", Decimal::ONE),
            _ => ("piece", Decimal::ONE),
        };
        if *first_kind.get_or_insert(kind) != kind {
            return fail(ErrorCode::OutOfRange, &format!("unit{i}"));
        }
        let unit_price = quantity
            .checked_mul(factor)
            .and_then(|base| price.checked_div(base))
            .ok_or_else(|| error(ErrorCode::OutOfRange, &format!("quantity{i}")))?;
        prices.push(unit_price);
    }
    let Some(best) = prices.iter().min().copied() else {
        return Ok(Vec::new());
    };
    Ok(prices
        .into_iter()
        .map(|p| PriceRank {
            unit_price: show(p, 2),
            per: first_kind.unwrap_or("piece").to_owned(),
            is_cheapest: p == best,
            percent_more: (p / best).to_f64().map_or_else(String::new, |r| {
                decimal::format_places((r - 1.0) * 100.0, 1)
            }),
        })
        .collect())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn dates_and_zones() {
        let d = date_difference("2026-01-01", "2026-12-26", false).unwrap();
        assert_eq!((d.total_days, d.months, d.days), (359, 11, 25));
        assert_eq!(
            date_add("2026-01-31", "1", "month", false).unwrap(),
            "2026-02-28"
        );
        assert_eq!(
            date_add("2026-12-26", "2", "week", true).unwrap(),
            "2026-12-12"
        );
        let z = convert_time_zone("2026-12-26T09:00", "Asia/Ho_Chi_Minh", "Asia/Tokyo").unwrap();
        assert_eq!(
            (z.local_time.as_str(), z.difference_minutes),
            ("2026-12-26T11:00", 120)
        );
        let e = date_difference("2026-01-02", "2026-01-01", false).unwrap_err();
        assert_eq!(
            (e.code, e.field.as_deref()),
            (ErrorCode::DateOrder, Some("end"))
        );
        assert_eq!(
            date_difference("", "2026-01-01", false).unwrap_err().code,
            ErrorCode::Required
        );
        assert_eq!(
            date_difference("2026-02-30", "2026-03-01", false)
                .unwrap_err()
                .code,
            ErrorCode::InvalidDate
        );
    }

    #[test]
    fn shapes_accept_any_length_unit() {
        let values = ["500".to_owned(), "400".to_owned(), "300".to_owned()];
        let r = measure_shape("room", &values, "centimeter").unwrap();
        let text: Vec<String> = r
            .iter()
            .map(|m| format!("{} {} {}", m.id, m.value, m.symbol))
            .collect();
        assert_eq!(
            text,
            [
                "floor 20 m²",
                "walls 54 m²",
                "volume 60 m³",
                "volume 60000 l"
            ]
        );
        let bad = ["1".to_owned(), "2".to_owned(), "9".to_owned()];
        let e = measure_shape("triangle", &bad, "meter").unwrap_err();
        assert_eq!(
            (e.code, e.field.as_deref()),
            (ErrorCode::OutOfRange, Some("side_c"))
        );
    }

    #[test]
    fn appliance_cost_uses_the_marginal_tier() {
        // 1000 W × 8 giờ × 30 ngày = 240 kWh. Đang dùng 200 thì phần thêm nằm ở bậc 3 và 4:
        // (200 × 2894 + 40 × 3456) × 1,08 = 774.403,2.
        let e = appliance_energy("1000", "8", "30", "1", "200", "2026-12-26").unwrap();
        assert_eq!(e.kwh_per_month, "240");
        assert_eq!(e.extra_cost.as_deref(), Some("774403"));
        assert_eq!(
            appliance_energy("1000", "25", "30", "1", "", "")
                .unwrap_err()
                .field
                .as_deref(),
            Some("hours")
        );
        assert_eq!(
            appliance_energy("9", "10", "30", "4", "", "")
                .unwrap()
                .kwh_per_month,
            "10.8"
        );
    }

    #[test]
    fn loan_totals_are_consistent() {
        let r = loan("120000000", "12", "12", true).unwrap();
        assert_eq!(
            (r.first_payment.as_str(), r.last_payment.as_str()),
            ("11200000", "10100000")
        );
        assert_eq!(
            (r.total_interest.as_str(), r.total_paid.as_str()),
            ("7800000", "127800000")
        );
        assert_eq!(
            loan("1", "1001", "12", false).unwrap_err().field.as_deref(),
            Some("rate")
        );
        assert_eq!(
            loan("1", "5", "1.5", false).unwrap_err().code,
            ErrorCode::InvalidNumber
        );
    }

    #[test]
    fn growth_allows_empty_principal() {
        let r = compound("", "1000000", "6", "1", 12).unwrap();
        assert_eq!(
            (r[0].contributed.as_str(), r[0].balance.as_str()),
            ("12000000", "12335562")
        );
        assert_eq!(
            compound("", "", "6", "1", 12).unwrap_err().field.as_deref(),
            Some("principal")
        );
    }

    #[test]
    fn ohm_needs_two_values() {
        let c = ohm("12", "", "7000", "").unwrap();
        assert_eq!((c.amps.as_str(), c.volts.as_str()), ("0.00171429", "12"));
        assert!(ohm("12", "", "", "").is_err());
        assert!(ohm("12", "1", "1", "").is_err());
        assert_eq!(
            ohm("0", "1", "", "").unwrap_err().field.as_deref(),
            Some("volts")
        );
    }

    #[test]
    fn trip_discount_and_split() {
        // 300 km × 7 lít/100 km = 21 lít × 20.000 = 420.000; thêm 180.000 phí, 4 người.
        let t = trip_cost("300", "7", "20000", "180000", "4").unwrap();
        assert_eq!(
            (t.fuel.as_str(), t.total.as_str(), t.per_person.as_str()),
            ("420000", "600000", "150000")
        );
        assert_eq!(
            trip_cost("300", "7", "", "", "1")
                .unwrap_err()
                .field
                .as_deref(),
            Some("fuel_price")
        );
        // 500.000 giảm 20% rồi giảm thêm 10% còn 360.000, không phải giảm 30%.
        let d = discount("500000", "20", "10").unwrap();
        assert_eq!((d.price.as_str(), d.saved.as_str()), ("360000", "140000"));
        assert_eq!(
            discount("1", "101", "").unwrap_err().field.as_deref(),
            Some("percent")
        );
        let s = split_bill("1000000", "", "3", 1000).unwrap();
        assert_eq!(
            (s.per_person.as_str(), s.extra.as_str()),
            ("334000", "2000")
        );
        let s = split_bill("1000000", "10", "3", 0).unwrap();
        assert_eq!(
            (s.total.as_str(), s.per_person.as_str(), s.extra.as_str()),
            ("1100000", "366667", "1")
        );
    }

    #[test]
    fn ranks_prices_across_units() {
        let item = |price: &str, quantity: &str, unit: &str| PriceItem {
            price: price.into(),
            quantity: quantity.into(),
            unit_id: unit.into(),
        };
        let r = compare_prices(&[
            item("45000", "900", "milliliter"),
            item("90000", "2", "liter"),
        ])
        .unwrap();
        assert_eq!(
            (r[0].unit_price.as_str(), r[0].percent_more.as_str()),
            ("50000", "11.1")
        );
        assert!(r[1].is_cheapest && r[1].unit_price == "45000" && r[1].per == "l");
        let e = compare_prices(&[item("1", "1", "gram"), item("1", "1", "liter")]).unwrap_err();
        assert_eq!(e.field.as_deref(), Some("unit1"));
    }
}
