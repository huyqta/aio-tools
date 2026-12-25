//! Số ở dạng chuẩn, không phụ thuộc locale: dấu chấm thập phân, không phân nhóm hàng nghìn.
//! Lớp hiển thị chịu trách nhiệm chuyển đổi với định dạng của người dùng.

/// Số chữ số có nghĩa của kết quả. `f64` đảm bảo 15; chừa 3 chữ số để sai số
/// dấu phẩy động (ví dụ `152.39999999999998`) không lộ ra.
pub const SIGNIFICANT_DIGITS: usize = 12;

/// Kết quả nằm ngoài khoảng `10^MIN_PLAIN..10^MAX_PLAIN` được viết dạng khoa học.
const MIN_PLAIN: i32 = -6;
const MAX_PLAIN: i32 = 15;

/// Độ dài tối đa của chuỗi nhập, đủ cho mọi số thực tế.
const MAX_INPUT_LEN: usize = 40;

/// Giá trị bằng `digits × 10^exponent`. `exponent` bằng 0 khi số đủ gọn để viết thường.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Decimal {
    pub digits: String,
    pub exponent: i32,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ParseError {
    Empty,
    Invalid,
    TooLong,
}

/// Đọc số ở dạng chuẩn. Chỉ nhận `-?[0-9]+(\.[0-9]+)?`, không nhận `inf`, `nan`, `1e5`.
pub fn parse(text: &str) -> Result<f64, ParseError> {
    if text.is_empty() {
        return Err(ParseError::Empty);
    }
    if text.len() > MAX_INPUT_LEN {
        return Err(ParseError::TooLong);
    }
    let unsigned = text.strip_prefix('-').unwrap_or(text);
    let (int, frac) = unsigned.split_once('.').unwrap_or((unsigned, "0"));
    let all_digits = |s: &str| !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit());
    if !all_digits(int) || !all_digits(frac) {
        return Err(ParseError::Invalid);
    }
    text.parse().map_err(|_| ParseError::Invalid)
}

/// Làm tròn tới [`SIGNIFICANT_DIGITS`] chữ số có nghĩa và bỏ số 0 thừa.
/// `value` phải hữu hạn.
pub fn format(value: f64) -> Decimal {
    if value == 0.0 {
        return Decimal {
            digits: "0".to_owned(),
            exponent: 0,
        };
    }
    // `{:e}` cho dạng "d.ddde±x" với phần định trị đã làm tròn đúng.
    let scientific = format!("{:.*e}", SIGNIFICANT_DIGITS - 1, value);
    let (mantissa, exponent) = scientific.split_once('e').unwrap_or((&scientific, "0"));
    let exponent: i32 = exponent.parse().unwrap_or(0);

    if !(MIN_PLAIN..MAX_PLAIN).contains(&exponent) {
        return Decimal {
            digits: trim_zeros(mantissa),
            exponent,
        };
    }
    // Số nguyên trong khoảng này biểu diễn chính xác được bằng f64, nên giữ đủ chữ số:
    // 1 TiB phải là 1099511627776 byte, không phải 1099511627780.
    if value.fract() == 0.0 {
        return Decimal {
            digits: format!("{value:.0}"),
            exponent: 0,
        };
    }
    let decimals = (SIGNIFICANT_DIGITS as i32 - 1 - exponent).max(0) as usize;
    // Làm tròn từ phần định trị đã rút gọn để số nguyên lớn cũng chỉ giữ 12 chữ số có nghĩa.
    let rounded: f64 = scientific.parse().unwrap_or(value);
    Decimal {
        digits: trim_zeros(&format!("{rounded:.decimals$}")),
        exponent: 0,
    }
}

/// Làm tròn tới `places` chữ số thập phân, dạng thường. Dùng khi độ chính xác của đầu vào
/// không cho phép nhiều chữ số hơn. `value` phải hữu hạn.
pub fn format_places(value: f64, places: usize) -> String {
    let text = trim_zeros(&format!("{value:.places$}"));
    if text == "-0" { "0".to_owned() } else { text }
}

fn trim_zeros(text: &str) -> String {
    if text.contains('.') {
        text.trim_end_matches('0').trim_end_matches('.').to_owned()
    } else {
        text.to_owned()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use proptest::prelude::*;

    fn plain(digits: &str) -> Decimal {
        Decimal {
            digits: digits.to_owned(),
            exponent: 0,
        }
    }

    #[test]
    fn parses_canonical_numbers() {
        assert_eq!(parse("5"), Ok(5.0));
        assert_eq!(parse("-40"), Ok(-40.0));
        assert_eq!(parse("0.125"), Ok(0.125));
        assert_eq!(parse("007"), Ok(7.0));
    }

    #[test]
    fn rejects_everything_else() {
        assert_eq!(parse(""), Err(ParseError::Empty));
        assert_eq!(parse(&"9".repeat(41)), Err(ParseError::TooLong));
        for bad in [
            " ", "-", ".", "1.", ".5", "1,5", "1.2.3", "--1", "+1", "1e5", "nan", "inf", "١", " 1",
            "0x10",
        ] {
            assert_eq!(parse(bad), Err(ParseError::Invalid), "{bad:?}");
        }
    }

    #[test]
    fn hides_floating_point_noise() {
        assert_eq!(format(0.1 + 0.2), plain("0.3"));
        assert_eq!(format(152.399_999_999_999_98), plain("152.4"));
        assert_eq!(format(0.0), plain("0"));
        assert_eq!(format(-0.0), plain("0"));
        assert_eq!(format(-40.0), plain("-40"));
        assert_eq!(format(1_099_511_627_776.0), plain("1099511627776"));
        assert_eq!(format(1.0 / 3.0), plain("0.333333333333"));
    }

    #[test]
    fn uses_scientific_form_only_for_extremes() {
        assert_eq!(format(0.000_001), plain("0.000001"));
        assert_eq!(format(999_999_999_999_000.0), plain("999999999999000"));
        assert_eq!(
            format(1e15),
            Decimal {
                digits: "1".into(),
                exponent: 15
            }
        );
        assert_eq!(
            format(-2.5e-9),
            Decimal {
                digits: "-2.5".into(),
                exponent: -9
            }
        );
    }

    proptest! {
        #[test]
        fn plain_output_can_be_parsed_back(value in -1e14f64..1e14) {
            let out = format(value);
            if out.exponent == 0 {
                let back = parse(&out.digits).unwrap();
                prop_assert!((back - value).abs() <= value.abs() * 1e-11);
            }
        }

        #[test]
        fn parse_never_panics(text in ".{0,60}") {
            let _ = parse(&text);
        }
    }
}
