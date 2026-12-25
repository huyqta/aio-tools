//! Use case "Đổi đơn vị".

use aio_calc::units::{self, UnitError};

use crate::decimal::{self, Decimal, ParseError};

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Conversion {
    pub unit_id: &'static str,
    pub value: Decimal,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ConvertError {
    EmptyInput,
    InvalidNumber,
    NumberTooLong,
    UnknownUnit,
    NegativeNotAllowed,
    BelowAbsoluteZero,
    OutOfRange,
}

impl From<ParseError> for ConvertError {
    fn from(e: ParseError) -> Self {
        match e {
            ParseError::Empty => Self::EmptyInput,
            ParseError::Invalid => Self::InvalidNumber,
            ParseError::TooLong => Self::NumberTooLong,
        }
    }
}

impl From<UnitError> for ConvertError {
    fn from(e: UnitError) -> Self {
        match e {
            // Chỉ xảy ra khi UI gửi sai ID, vì đơn vị đích luôn lấy từ cùng đại lượng.
            UnitError::UnknownUnit | UnitError::IncompatibleUnits => Self::UnknownUnit,
            UnitError::NegativeNotAllowed => Self::NegativeNotAllowed,
            UnitError::BelowAbsoluteZero => Self::BelowAbsoluteZero,
            UnitError::OutOfRange => Self::OutOfRange,
        }
    }
}

/// Đổi `value` (dạng chuẩn, xem [`decimal::parse`]) sang mọi đơn vị cùng đại lượng,
/// kể cả chính nó. Một lần gọi phục vụ cả kết quả chính lẫn bảng các đơn vị khác.
pub fn convert_to_all(value: &str, from_unit: &str) -> Result<Vec<Conversion>, ConvertError> {
    let (quantity, _) = units::find(from_unit).ok_or(ConvertError::UnknownUnit)?;
    let number = decimal::parse(value)?;
    quantity
        .units
        .iter()
        .map(|to| {
            Ok(Conversion {
                unit_id: to.id,
                value: decimal::format(units::convert(number, from_unit, to.id)?),
            })
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn get(value: &str, from: &str, to: &str) -> String {
        let all = convert_to_all(value, from).unwrap();
        all.into_iter()
            .find(|c| c.unit_id == to)
            .unwrap()
            .value
            .digits
    }

    #[test]
    fn converts_to_every_unit_of_the_quantity() {
        assert_eq!(convert_to_all("5", "foot").unwrap().len(), 9);
        assert_eq!(get("5", "foot", "centimeter"), "152.4");
        assert_eq!(get("5", "foot", "foot"), "5");
        assert_eq!(get("98.6", "fahrenheit", "celsius"), "37");
        assert_eq!(get("-40", "celsius", "fahrenheit"), "-40");
    }

    #[test]
    fn maps_every_error() {
        let err = |v: &str, u: &str| convert_to_all(v, u).unwrap_err();
        assert_eq!(err("", "meter"), ConvertError::EmptyInput);
        assert_eq!(err("1,5", "meter"), ConvertError::InvalidNumber);
        assert_eq!(err(&"1".repeat(41), "meter"), ConvertError::NumberTooLong);
        assert_eq!(err("1", "parsec"), ConvertError::UnknownUnit);
        assert_eq!(err("-1", "meter"), ConvertError::NegativeNotAllowed);
        assert_eq!(err("-300", "celsius"), ConvertError::BelowAbsoluteZero);
    }
}
