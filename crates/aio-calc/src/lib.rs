//! Công thức thuần của AIO. Mọi hàm ở đây là hàm thuần: cùng đầu vào thì cùng kết quả.

pub mod dates;
pub mod electric;
pub mod finance;
pub mod geometry;
pub mod tariff;
pub mod units;

/// Đầu vào hợp lệ về cú pháp nhưng không có nghĩa với công thức.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum CalcError {
    MustBePositive,
    Negative,
    OutOfRange,
    InvalidDate,
    DateOrder,
    UnknownZone,
}
