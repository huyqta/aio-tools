//! Khoản vay, lãi kép, so sánh giá. Tiền dùng số thập phân chính xác, không dùng `f64`.

use rust_decimal::{Decimal, MathematicalOps, RoundingStrategy, dec};

use crate::CalcError;

pub const MAX_MONTHS: u32 = 600;

/// Làm tròn tiền tới `places` chữ số thập phân, nửa thì làm tròn lên.
pub fn round_money(value: Decimal, places: u32) -> Decimal {
    value.round_dp_with_strategy(places, RoundingStrategy::MidpointAwayFromZero)
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LoanMethod {
    /// Trả đều gốc và lãi mỗi tháng.
    Annuity,
    /// Gốc chia đều, lãi tính trên dư nợ giảm dần.
    EqualPrincipal,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Installment {
    pub month: u32,
    pub principal: Decimal,
    pub interest: Decimal,
    pub balance: Decimal,
}

fn monthly_rate(annual_percent: Decimal) -> Result<Decimal, CalcError> {
    if annual_percent < Decimal::ZERO {
        return Err(CalcError::Negative);
    }
    if annual_percent > dec!(1000) {
        return Err(CalcError::OutOfRange);
    }
    Ok(annual_percent / dec!(1200))
}

/// Lịch trả nợ, lãi suất cố định. Kỳ cuối nhận phần lẻ do làm tròn.
pub fn loan_schedule(
    principal: Decimal,
    annual_percent: Decimal,
    months: u32,
    method: LoanMethod,
    places: u32,
) -> Result<Vec<Installment>, CalcError> {
    if principal <= Decimal::ZERO || months == 0 {
        return Err(CalcError::MustBePositive);
    }
    if months > MAX_MONTHS {
        return Err(CalcError::OutOfRange);
    }
    let rate = monthly_rate(annual_percent)?;
    let n = Decimal::from(months);
    let payment = if rate.is_zero() {
        principal / n
    } else {
        let growth = (Decimal::ONE + rate)
            .checked_powu(u64::from(months))
            .ok_or(CalcError::OutOfRange)?;
        // P·r / (1 − (1+r)^−n)
        let discount = Decimal::ONE - Decimal::ONE / growth;
        (principal * rate)
            .checked_div(discount)
            .ok_or(CalcError::OutOfRange)?
    };
    let payment = round_money(payment, places);
    let equal_part = round_money(principal / n, places);

    let mut balance = principal;
    let mut rows = Vec::with_capacity(months as usize);
    for month in 1..=months {
        let interest = round_money(balance * rate, places);
        let part = if month == months {
            balance
        } else {
            match method {
                LoanMethod::Annuity => payment - interest,
                LoanMethod::EqualPrincipal => equal_part,
            }
            .clamp(Decimal::ZERO, balance)
        };
        balance -= part;
        rows.push(Installment {
            month,
            principal: part,
            interest,
            balance,
        });
    }
    Ok(rows)
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct YearBalance {
    pub year: u32,
    pub contributed: Decimal,
    pub balance: Decimal,
}

/// Lãi kép với khoản góp cuối mỗi tháng. `compounds_per_year` là 1, 2, 4 hoặc 12:
/// lãi được cộng dồn theo tháng và chỉ nhập gốc ở cuối mỗi kỳ ghép lãi.
pub fn compound_growth(
    principal: Decimal,
    monthly_contribution: Decimal,
    annual_percent: Decimal,
    years: u32,
    compounds_per_year: u32,
    places: u32,
) -> Result<Vec<YearBalance>, CalcError> {
    if principal < Decimal::ZERO || monthly_contribution < Decimal::ZERO {
        return Err(CalcError::Negative);
    }
    if years == 0 || (principal.is_zero() && monthly_contribution.is_zero()) {
        return Err(CalcError::MustBePositive);
    }
    if years > MAX_MONTHS / 12 || !matches!(compounds_per_year, 1 | 2 | 4 | 12) {
        return Err(CalcError::OutOfRange);
    }
    let rate = monthly_rate(annual_percent)?;
    let period = 12 / compounds_per_year;
    let (mut balance, mut pending, mut contributed) = (principal, Decimal::ZERO, principal);
    let mut rows = Vec::with_capacity(years as usize);
    for month in 1..=years * 12 {
        let interest = balance.checked_mul(rate).ok_or(CalcError::OutOfRange)?;
        pending += interest;
        balance += monthly_contribution;
        contributed += monthly_contribution;
        if month % period == 0 {
            balance = balance.checked_add(pending).ok_or(CalcError::OutOfRange)?;
            pending = Decimal::ZERO;
        }
        if month % 12 == 0 {
            rows.push(YearBalance {
                year: month / 12,
                contributed: round_money(contributed, places),
                balance: round_money(balance, places),
            });
        }
    }
    Ok(rows)
}

#[cfg(test)]
mod tests {
    use super::*;
    use proptest::prelude::*;

    #[test]
    fn annuity_matches_reference() {
        // Ví dụ kinh điển: 200.000, 6%/năm, 30 năm → 1.199,10 mỗi tháng.
        let rows = loan_schedule(dec!(200000), dec!(6), 360, LoanMethod::Annuity, 2).unwrap();
        assert_eq!(rows[0].interest, dec!(1000.00));
        assert_eq!(rows[0].principal + rows[0].interest, dec!(1199.10));
        assert_eq!(rows.len(), 360);
    }

    #[test]
    fn equal_principal_matches_hand_calculation() {
        // 120 triệu, 12%/năm, 12 tháng: gốc 10 triệu, lãi 1% dư nợ.
        let rows =
            loan_schedule(dec!(120000000), dec!(12), 12, LoanMethod::EqualPrincipal, 0).unwrap();
        assert_eq!(rows[0].interest, dec!(1200000));
        assert_eq!(rows[11].interest, dec!(100000));
        // 1% × (120 + 110 + ... + 10) triệu = 7,8 triệu.
        let total: Decimal = rows.iter().map(|r| r.interest).sum();
        assert_eq!(total, dec!(7800000));
    }

    #[test]
    fn zero_rate_splits_evenly() {
        let rows = loan_schedule(dec!(100), dec!(0), 3, LoanMethod::Annuity, 0).unwrap();
        let parts: Vec<Decimal> = rows.iter().map(|r| r.principal).collect();
        assert_eq!(parts, [dec!(33), dec!(33), dec!(34)]);
    }

    #[test]
    fn compound_matches_reference() {
        // 1.000 × 1,05^10 = 1.628,89.
        let rows = compound_growth(dec!(1000), dec!(0), dec!(5), 10, 1, 2).unwrap();
        assert_eq!(rows[9].balance, dec!(1628.89));
        // 1.000 × (1 + 0,06/12)^12 = 1.061,68.
        let rows = compound_growth(dec!(1000), dec!(0), dec!(6), 1, 12, 2).unwrap();
        assert_eq!(rows[0].balance, dec!(1061.68));
        // Góp 100 cuối mỗi tháng, 6%/năm ghép tháng, 1 năm: 100 × 12,33556 = 1.233,56.
        let rows = compound_growth(dec!(0), dec!(100), dec!(6), 1, 12, 2).unwrap();
        assert_eq!(rows[0].balance, dec!(1233.56));
        assert_eq!(rows[0].contributed, dec!(1200));
    }

    #[test]
    fn rejects_nonsense() {
        let loan = |p, r, n| loan_schedule(p, r, n, LoanMethod::Annuity, 0);
        assert_eq!(loan(dec!(0), dec!(5), 12), Err(CalcError::MustBePositive));
        assert_eq!(loan(dec!(1), dec!(-1), 12), Err(CalcError::Negative));
        assert_eq!(loan(dec!(1), dec!(5), 601), Err(CalcError::OutOfRange));
        assert_eq!(
            compound_growth(dec!(1), dec!(0), dec!(5), 1, 3, 0),
            Err(CalcError::OutOfRange)
        );
    }

    proptest! {
        #[test]
        fn schedule_always_pays_off_exactly(
            principal in 1i64..1_000_000_000_000, percent in 0u32..100_000, months in 1u32..=600, annuity: bool
        ) {
            let method = if annuity { LoanMethod::Annuity } else { LoanMethod::EqualPrincipal };
            // Lãi suất cực cao và kỳ hạn dài có thể vượt miền số; khi đó phải là lỗi, không panic.
            if let Ok(rows) = loan_schedule(principal.into(), Decimal::new(percent.into(), 2), months, method, 0) {
                let paid: Decimal = rows.iter().map(|r| r.principal).sum();
                prop_assert_eq!(paid, Decimal::from(principal));
                prop_assert_eq!(rows.last().unwrap().balance, Decimal::ZERO);
                prop_assert!(rows.iter().all(|r| r.balance >= Decimal::ZERO && r.principal >= Decimal::ZERO));
            }
        }
    }
}
