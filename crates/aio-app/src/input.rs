//! Đọc và kiểm tra đầu vào từ UI.

use std::str::FromStr;

use aio_calc::CalcError;
use aio_store::StoreError;
use jiff::civil::Date;
use rust_decimal::Decimal;

use crate::{
    decimal::{self, ParseError},
    model::{AppError, ErrorCode},
};

pub type Result<T> = std::result::Result<T, AppError>;

/// Số lớn hơn mức này không có trong đời thực và có thể làm tràn phép tính.
const MAX: i64 = 1_000_000_000_000_000;
const MAX_TEXT: usize = 200;

pub fn fail<T>(code: ErrorCode, field: &str) -> Result<T> {
    Err(error(code, field))
}

pub fn error(code: ErrorCode, field: &str) -> AppError {
    AppError {
        code,
        field: (!field.is_empty()).then(|| field.to_owned()),
    }
}

impl From<StoreError> for AppError {
    fn from(e: StoreError) -> Self {
        let code = match e {
            StoreError::NotFound => ErrorCode::NotFound,
            StoreError::NewerSchema => ErrorCode::NewerData,
            StoreError::WrongPassword => ErrorCode::WrongPassword,
            StoreError::BadBackup => ErrorCode::BadBackup,
            StoreError::Internal(_) => ErrorCode::Storage,
        };
        error(code, "")
    }
}

pub fn calc_error(e: CalcError, field: &str) -> AppError {
    let code = match e {
        CalcError::MustBePositive => ErrorCode::MustBePositive,
        CalcError::Negative => ErrorCode::Negative,
        CalcError::OutOfRange | CalcError::UnknownZone => ErrorCode::OutOfRange,
        CalcError::InvalidDate => ErrorCode::InvalidDate,
        CalcError::DateOrder => ErrorCode::DateOrder,
    };
    error(code, field)
}

/// Số không âm.
pub fn number(text: &str, field: &str) -> Result<Decimal> {
    decimal::parse(text).map_err(|e| {
        let code = match e {
            ParseError::Empty => ErrorCode::Required,
            ParseError::Invalid => ErrorCode::InvalidNumber,
            ParseError::TooLong => ErrorCode::TooLong,
        };
        error(code, field)
    })?;
    let value = Decimal::from_str(text).map_err(|_| error(ErrorCode::OutOfRange, field))?;
    if value < Decimal::ZERO {
        return fail(ErrorCode::Negative, field);
    }
    if value > Decimal::from(MAX) {
        return fail(ErrorCode::OutOfRange, field);
    }
    Ok(value)
}

pub fn positive(text: &str, field: &str) -> Result<Decimal> {
    let value = number(text, field)?;
    if value.is_zero() {
        return fail(ErrorCode::MustBePositive, field);
    }
    Ok(value)
}

pub fn whole(text: &str, field: &str, max: u32) -> Result<u32> {
    let value = positive(text, field)?;
    if !value.is_integer() {
        return fail(ErrorCode::InvalidNumber, field);
    }
    match u32::try_from(value) {
        Ok(n) if n <= max => Ok(n),
        _ => fail(ErrorCode::OutOfRange, field),
    }
}

pub fn date(text: &str, field: &str) -> Result<Date> {
    if text.is_empty() {
        return fail(ErrorCode::Required, field);
    }
    text.parse()
        .map_err(|_| error(ErrorCode::InvalidDate, field))
}

pub fn optional_date(text: &Option<String>, field: &str) -> Result<Option<Date>> {
    text.as_deref().map(|t| date(t, field)).transpose()
}

/// Tên bắt buộc: bỏ khoảng trắng thừa, không rỗng, không quá dài.
pub fn name(text: &str, field: &str) -> Result<String> {
    let text = text.trim();
    if text.is_empty() {
        return fail(ErrorCode::Required, field);
    }
    if text.chars().count() > MAX_TEXT {
        return fail(ErrorCode::TooLong, field);
    }
    Ok(text.to_owned())
}

/// Số gọn để hiển thị: làm tròn và bỏ số 0 thừa.
pub fn show(value: Decimal, places: u32) -> String {
    aio_calc::finance::round_money(value, places)
        .normalize()
        .to_string()
}
