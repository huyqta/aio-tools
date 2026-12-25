use aio_app::unit_converter as uc;
use aio_calc::units::QUANTITIES;
use flutter_rust_bridge::frb;

pub struct UnitInfo {
    pub id: String,
    pub symbol: String,
}

pub struct QuantityInfo {
    pub id: String,
    pub allows_negative: bool,
    pub units: Vec<UnitInfo>,
}

/// Giá trị bằng `digits × 10^exponent`; `digits` dùng dấu chấm thập phân.
pub struct Conversion {
    pub unit_id: String,
    pub digits: String,
    pub exponent: i32,
}

pub enum ConvertError {
    EmptyInput,
    InvalidNumber,
    NumberTooLong,
    UnknownUnit,
    NegativeNotAllowed,
    BelowAbsoluteZero,
    OutOfRange,
}

impl From<uc::ConvertError> for ConvertError {
    fn from(e: uc::ConvertError) -> Self {
        match e {
            uc::ConvertError::EmptyInput => Self::EmptyInput,
            uc::ConvertError::InvalidNumber => Self::InvalidNumber,
            uc::ConvertError::NumberTooLong => Self::NumberTooLong,
            uc::ConvertError::UnknownUnit => Self::UnknownUnit,
            uc::ConvertError::NegativeNotAllowed => Self::NegativeNotAllowed,
            uc::ConvertError::BelowAbsoluteZero => Self::BelowAbsoluteZero,
            uc::ConvertError::OutOfRange => Self::OutOfRange,
        }
    }
}

/// Mọi đại lượng và đơn vị, theo thứ tự hiển thị.
#[frb(sync)]
pub fn list_quantities() -> Vec<QuantityInfo> {
    QUANTITIES
        .iter()
        .map(|q| QuantityInfo {
            id: q.id.to_owned(),
            allows_negative: q.allows_negative,
            units: q
                .units
                .iter()
                .map(|u| UnitInfo {
                    id: u.id.to_owned(),
                    symbol: u.symbol.to_owned(),
                })
                .collect(),
        })
        .collect()
}

/// Đổi `value` sang mọi đơn vị cùng đại lượng với `from_unit`.
#[frb(sync)]
pub fn convert_to_all(value: String, from_unit: String) -> Result<Vec<Conversion>, ConvertError> {
    let all = uc::convert_to_all(&value, &from_unit)?;
    Ok(all
        .into_iter()
        .map(|c| Conversion {
            unit_id: c.unit_id.to_owned(),
            digits: c.value.digits,
            exponent: c.value.exponent,
        })
        .collect())
}
