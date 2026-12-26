//! Định luật Ohm và công suất cho mạch một chiều, hoặc tải thuần trở.

use rust_decimal::{Decimal, MathematicalOps};

use crate::CalcError;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Circuit {
    pub volts: Decimal,
    pub amps: Decimal,
    pub ohms: Decimal,
    pub watts: Decimal,
}

/// Tính bốn đại lượng từ đúng hai đại lượng đã biết, theo V = I·R và P = V·I.
pub fn ohm(
    volts: Option<Decimal>,
    amps: Option<Decimal>,
    ohms: Option<Decimal>,
    watts: Option<Decimal>,
) -> Result<Circuit, CalcError> {
    if [volts, amps, ohms, watts]
        .into_iter()
        .flatten()
        .any(|x| x <= Decimal::ZERO)
    {
        return Err(CalcError::MustBePositive);
    }
    let pair = match (volts, amps, ohms, watts) {
        (Some(v), Some(i), None, None) => Some((v, i)),
        (Some(v), None, Some(r), None) => v.checked_div(r).map(|i| (v, i)),
        (Some(v), None, None, Some(p)) => p.checked_div(v).map(|i| (v, i)),
        (None, Some(i), Some(r), None) => i.checked_mul(r).map(|v| (v, i)),
        (None, Some(i), None, Some(p)) => p.checked_div(i).map(|v| (v, i)),
        (None, None, Some(r), Some(p)) => p
            .checked_mul(r)
            .and_then(|x| x.sqrt())
            .and_then(|v| v.checked_div(r).map(|i| (v, i))),
        _ => None,
    };
    pair.and_then(|(volts, amps)| {
        Some(Circuit {
            volts,
            amps,
            ohms: match ohms {
                Some(r) => r,
                None => volts.checked_div(amps)?,
            },
            watts: match watts {
                Some(p) => p,
                None => volts.checked_mul(amps)?,
            },
        })
    })
    .ok_or(CalcError::OutOfRange)
}

#[cfg(test)]
mod tests {
    use super::*;
    use rust_decimal::dec;

    #[test]
    fn textbook_examples() {
        // OpenStax Physics, mục 19.4: 12 V qua 100 Ω cho 0,12 A.
        // https://openstax.org/books/physics/pages/19-4-electric-power
        let c = ohm(Some(dec!(12)), None, Some(dec!(100)), None).unwrap();
        assert_eq!((c.amps, c.watts), (dec!(0.12), dec!(1.44)));
        // OpenStax Physics, bài tập chương 19: 12 V và 120 W ứng với 10 A.
        // https://openstax.org/books/physics/pages/19-problems
        let c = ohm(Some(dec!(12)), None, None, Some(dec!(120))).unwrap();
        assert_eq!((c.amps, c.ohms), (dec!(10), dec!(1.2)));
    }

    #[test]
    fn every_pair_gives_the_same_circuit() {
        let all = [dec!(12), dec!(0.12), dec!(100), dec!(1.44)];
        for a in 0..4 {
            for b in a + 1..4 {
                let get = |k| (k == a || k == b).then(|| all[k]);
                let c = ohm(get(0), get(1), get(2), get(3)).unwrap();
                let got = [c.volts, c.amps, c.ohms, c.watts].map(|x| x.round_dp(9).normalize());
                assert_eq!(got, all, "{a} {b}");
            }
        }
    }

    #[test]
    fn needs_exactly_two_positive_values() {
        let one = Some(dec!(1));
        assert!(ohm(one, None, None, None).is_err());
        assert!(ohm(one, one, one, None).is_err());
        assert!(ohm(one, Some(dec!(0)), None, None).is_err());
        let huge = Some(dec!(1000000000000000));
        assert!(ohm(None, None, huge, huge).is_err());
    }
}
