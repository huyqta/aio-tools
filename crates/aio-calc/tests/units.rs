use std::collections::HashSet;

use aio_calc::units::{QUANTITIES, UnitError, convert, find};
use proptest::prelude::*;

fn close(actual: f64, expected: f64) -> bool {
    (actual - expected).abs() <= 1e-9 * expected.abs().max(1.0)
}

#[test]
fn matches_reference_vectors() {
    let csv = include_str!("../../../testdata/vectors/units.csv");
    let mut checked = 0;
    for line in csv.lines().filter(|l| !l.starts_with('#') && !l.is_empty()) {
        let c: Vec<&str> = line.splitn(5, ',').collect();
        let (value, expected): (f64, f64) = (c[0].parse().unwrap(), c[3].parse().unwrap());
        let actual = convert(value, c[1], c[2]).unwrap();
        assert!(close(actual, expected), "{line}: nhận {actual}");
        checked += 1;
    }
    assert_eq!(checked, 38);
}

#[test]
fn every_unit_without_si_prefix_has_a_vector() {
    let csv = include_str!("../../../testdata/vectors/units.csv");
    let used: HashSet<&str> = csv
        .lines()
        .filter(|l| !l.starts_with('#'))
        .flat_map(|l| l.split(',').skip(1).take(2))
        .collect();
    // Tiền tố SI thuần, không có hệ số riêng cần đối chiếu.
    let si = [
        "milligram",
        "kilogram",
        "tonne",
        "square_centimeter",
        "square_kilometer",
        "milliliter",
        "cubic_meter",
        "megapascal",
        "foot_per_second",
        "kilojoule",
        "watt_hour",
        "calorie",
        "kilobyte",
        "terabyte",
        "kibibyte",
    ];
    for unit in QUANTITIES.iter().flat_map(|q| q.units) {
        assert!(
            used.contains(unit.id) || si.contains(&unit.id),
            "thiếu ví dụ đối chiếu cho {}",
            unit.id
        );
    }
}

#[test]
fn unit_ids_are_unique() {
    let mut seen = HashSet::new();
    for unit in QUANTITIES.iter().flat_map(|q| q.units) {
        assert!(seen.insert(unit.id), "trùng id {}", unit.id);
    }
}

#[test]
fn rejects_invalid_input() {
    assert_eq!(convert(1.0, "parsec", "meter"), Err(UnitError::UnknownUnit));
    assert_eq!(
        convert(1.0, "meter", "gram"),
        Err(UnitError::IncompatibleUnits)
    );
    assert_eq!(
        convert(-1.0, "meter", "foot"),
        Err(UnitError::NegativeNotAllowed)
    );
    assert_eq!(
        convert(f64::NAN, "meter", "foot"),
        Err(UnitError::OutOfRange)
    );
    assert_eq!(
        convert(f64::INFINITY, "meter", "foot"),
        Err(UnitError::OutOfRange)
    );
    assert_eq!(
        convert(1e308, "kilometer", "millimeter"),
        Err(UnitError::OutOfRange)
    );
}

#[test]
fn rejects_below_absolute_zero() {
    for (value, unit) in [
        (-273.16, "celsius"),
        (-459.68, "fahrenheit"),
        (-0.01, "kelvin"),
    ] {
        assert_eq!(
            convert(value, unit, "celsius"),
            Err(UnitError::BelowAbsoluteZero)
        );
    }
    assert!(convert(-273.15, "celsius", "kelvin").is_ok());
    assert!(convert(-459.67, "fahrenheit", "kelvin").is_ok());
}

proptest! {
    #[test]
    fn round_trip_returns_original(value in 0.0f64..1e9, q in 0..QUANTITIES.len(), a in 0usize..16, b in 0usize..16) {
        let units = QUANTITIES[q].units;
        let (from, to) = (units[a % units.len()].id, units[b % units.len()].id);
        let there = convert(value, from, to).unwrap();
        let back = convert(there, to, from).unwrap();
        // Nhiệt độ cộng trừ offset nên sai số tính theo thang tuyệt đối.
        prop_assert!((back - value).abs() <= 1e-9 * value.max(1000.0), "{value} {from} -> {to}: {back}");
    }

    #[test]
    fn never_panics(value in any::<f64>(), from in ".{0,12}", to in ".{0,12}") {
        let _ = convert(value, &from, &to);
        let _ = find(&from);
        let _ = convert(value, "celsius", "fahrenheit");
    }
}
