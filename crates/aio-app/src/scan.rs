//! Xử lý kết quả quét: tạo mã QR và đọc chỉ số công tơ từ văn bản OCR.

use qrcode::{Color, EcLevel, QrCode};

use crate::{
    input::{Result, error, fail},
    model::{ErrorCode, QrMatrix},
};

pub fn qr_matrix(text: &str) -> Result<QrMatrix> {
    if text.is_empty() {
        return fail(ErrorCode::Required, "text");
    }
    let code = QrCode::with_error_correction_level(text.as_bytes(), EcLevel::M)
        .map_err(|_| error(ErrorCode::TooLong, "text"))?;
    Ok(QrMatrix {
        size: code.width() as u32,
        modules: code
            .to_colors()
            .into_iter()
            .map(|c| c == Color::Dark)
            .collect(),
    })
}

/// Các số có thể là chỉ số công tơ, khả năng cao nhất trước. Đây chỉ là gợi ý:
/// người dùng luôn phải chọn và xác nhận.
pub fn meter_candidates(lines: &[String], previous: Option<String>) -> Vec<String> {
    let previous: Option<i64> = previous
        .as_deref()
        .and_then(|p| p.split('.').next())
        .and_then(|p| p.parse().ok());
    let mut found: Vec<i64> = Vec::new();
    for line in lines {
        // Mặt số có khe giữa các ô nên OCR hay chèn khoảng trắng: "0 1 2 3 4".
        let digits: Vec<&str> = line.split_whitespace().collect();
        let joined = if digits.iter().all(|d| d.len() == 1) {
            digits.concat()
        } else {
            line.clone()
        };
        for group in joined.split(|c: char| !c.is_ascii_digit()) {
            if (3..=8).contains(&group.len())
                && let Ok(n) = group.parse()
                && !found.contains(&n)
            {
                found.push(n);
            }
        }
    }
    // Gần lần ghi trước và không nhỏ hơn là hợp lý nhất. Chưa có lần trước thì ưu tiên số dài.
    found.sort_by_key(|n| match previous {
        Some(p) if *n >= p => (0, n - p),
        Some(p) => (1, p - n),
        None => (0, -(n.to_string().len() as i64)),
    });
    found.truncate(5);
    found.into_iter().map(|n| n.to_string()).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn builds_a_valid_matrix() {
        let m = qr_matrix("https://example.com").unwrap();
        assert_eq!(m.modules.len(), (m.size * m.size) as usize);
        // Góc trên trái là ô định vị 7×7: hàng đầu toàn đen, rồi một ô trắng.
        assert!(m.modules[..7].iter().all(|x| *x) && !m.modules[7]);
        assert_eq!(
            qr_matrix(&"a".repeat(5000)).unwrap_err().code,
            ErrorCode::TooLong
        );
    }

    #[test]
    fn prefers_numbers_close_to_the_last_reading() {
        let lines = ["EMIC 2019", "0 1 3 5 0", "No 18273645", "220V 50Hz"].map(String::from);
        let c = meter_candidates(&lines, Some("1000.5".into()));
        assert_eq!(c[0], "1350");
        assert!(c.contains(&"18273645".to_owned()));
        assert!(meter_candidates(&["không có số".into()], None).is_empty());
    }
}
