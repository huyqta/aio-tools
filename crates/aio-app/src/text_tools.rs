//! Công cụ văn bản và dữ liệu. Không công cụ nào lưu lại nội dung người dùng nhập.

use std::collections::HashSet;

use base64::{Engine, prelude::BASE64_STANDARD as BASE64};
use jiff::Timestamp;
use serde::de::IgnoredAny;
use sha2::{Digest, Sha256, Sha512};
use unicode_normalization::{UnicodeNormalization, char::is_combining_mark};
use unicode_segmentation::UnicodeSegmentation;

use crate::{
    input::{Result, error, fail},
    model::{ErrorCode, JsonResult, TextOperation, TextStats},
};

/// Đếm theo ký tự người dùng nhìn thấy: "ế" gõ kiểu nào cũng là một, emoji gia đình cũng là một.
pub fn text_stats(text: &str) -> TextStats {
    let visible = || text.graphemes(true).filter(|g| *g != "\n" && *g != "\r\n");
    TextStats {
        characters: visible().count() as u32,
        without_spaces: visible().filter(|g| !g.trim().is_empty()).count() as u32,
        words: text.split_whitespace().count() as u32,
        lines: text.lines().count() as u32,
    }
}

pub fn transform_text(text: &str, operation: TextOperation) -> String {
    let lines = || text.lines();
    match operation {
        TextOperation::Uppercase => text.to_uppercase(),
        TextOperation::Lowercase => text.to_lowercase(),
        TextOperation::TitleCase => {
            let mut start = true;
            text.chars()
                .flat_map(|c| {
                    let upper = start && c.is_alphanumeric();
                    start = c.is_whitespace() || (start && !c.is_alphanumeric());
                    if upper {
                        c.to_uppercase().collect::<Vec<_>>()
                    } else {
                        c.to_lowercase().collect()
                    }
                })
                .collect()
        }
        TextOperation::RemoveAccents => text
            .nfd()
            .filter(|c| !is_combining_mark(*c))
            .map(|c| match c {
                'đ' => 'd',
                'Đ' => 'D',
                _ => c,
            })
            .nfc()
            .collect(),
        TextOperation::TidySpaces => lines()
            .map(|l| l.split_whitespace().collect::<Vec<_>>().join(" "))
            .collect::<Vec<_>>()
            .join("\n"),
        TextOperation::SortLines => {
            let mut sorted: Vec<&str> = lines().collect();
            sorted.sort_by_cached_key(|l| {
                (
                    transform_text(l, TextOperation::RemoveAccents).to_lowercase(),
                    l.to_lowercase(),
                )
            });
            sorted.join("\n")
        }
        TextOperation::UniqueLines => {
            let mut seen = HashSet::new();
            lines()
                .filter(|l| seen.insert(*l))
                .collect::<Vec<_>>()
                .join("\n")
        }
    }
}

/// Kiểm tra rồi trình bày lại JSON. Chỉ thay khoảng trắng: thứ tự khóa, khóa trùng và số
/// rất lớn được giữ nguyên từng ký tự.
pub fn format_json(text: &str, compact: bool) -> JsonResult {
    if let Err(e) = serde_json::from_str::<IgnoredAny>(text) {
        return JsonResult {
            output: None,
            line: e.line() as u32,
            column: e.column() as u32,
        };
    }
    let mut out = String::with_capacity(text.len());
    let mut depth = 0usize;
    let mut chars = text.chars().filter(|c| !matches!(c, '\u{feff}')).peekable();
    let newline = |out: &mut String, depth: usize| {
        if !compact {
            out.push('\n');
            out.push_str(&"  ".repeat(depth));
        }
    };
    while let Some(c) = chars.next() {
        match c {
            '"' => {
                out.push(c);
                while let Some(c) = chars.next() {
                    out.push(c);
                    match c {
                        '\\' => out.extend(chars.next()),
                        '"' => break,
                        _ => {}
                    }
                }
            }
            '{' | '[' => {
                out.push(c);
                while chars.next_if(|c| c.is_ascii_whitespace()).is_some() {}
                if let Some(end) = chars.next_if(|c| matches!(c, '}' | ']')) {
                    out.push(end);
                } else {
                    depth += 1;
                    newline(&mut out, depth);
                }
            }
            '}' | ']' => {
                depth = depth.saturating_sub(1);
                newline(&mut out, depth);
                out.push(c);
            }
            ',' => {
                out.push(c);
                newline(&mut out, depth);
            }
            ':' => out.push_str(if compact { ":" } else { ": " }),
            c if c.is_ascii_whitespace() => {}
            c => out.push(c),
        }
    }
    JsonResult {
        output: Some(out),
        line: 0,
        column: 0,
    }
}

pub fn base64_encode(text: &str) -> String {
    BASE64.encode(text)
}

/// Bỏ qua xuống dòng, nhận cả dạng dùng trong URL và dạng thiếu `=` ở cuối.
pub fn base64_decode(text: &str) -> Result<String> {
    let mut clean: String = text
        .chars()
        .filter(|c| !c.is_whitespace() && *c != '=')
        .map(|c| match c {
            '-' => '+',
            '_' => '/',
            c => c,
        })
        .collect();
    while !clean.len().is_multiple_of(4) {
        clean.push('=');
    }
    BASE64
        .decode(clean)
        .ok()
        .and_then(|bytes| String::from_utf8(bytes).ok())
        .ok_or_else(|| error(ErrorCode::InvalidFormat, "text"))
}

pub fn hash_text(text: &str, sha512: bool) -> String {
    let hex = |bytes: &[u8]| bytes.iter().map(|b| format!("{b:02x}")).collect();
    if sha512 {
        hex(&Sha512::digest(text))
    } else {
        hex(&Sha256::digest(text))
    }
}

/// Phiên bản 4 (ngẫu nhiên) hoặc 7 (sắp xếp được theo thời gian tạo).
pub fn new_uuid(time_ordered: bool) -> String {
    if time_ordered {
        uuid::Uuid::now_v7()
    } else {
        uuid::Uuid::new_v4()
    }
    .to_string()
}

/// Đọc Unix timestamp (giây hoặc mili giây) hoặc thời điểm ISO 8601. Trả về mili giây.
pub fn parse_timestamp(text: &str) -> Result<i64> {
    let text = text.trim();
    if text.is_empty() {
        return fail(ErrorCode::Required, "text");
    }
    let bad = || error(ErrorCode::InvalidFormat, "text");
    let millis = match text.parse::<i64>() {
        // Giây có tối đa 11 chữ số cho tới năm 5138; dài hơn là mili giây.
        Ok(n) if n.unsigned_abs() < 100_000_000_000 => n * 1000,
        Ok(n) => n,
        Err(_) => text
            .parse::<Timestamp>()
            .map_err(|_| bad())?
            .as_millisecond(),
    };
    Timestamp::from_millisecond(millis).map_err(|_| bad())?;
    Ok(millis)
}

const LOWER: &str = "abcdefghijkmnopqrstuvwxyz";
const UPPER: &str = "ABCDEFGHJKLMNPQRSTUVWXYZ";
const DIGITS: &str = "23456789";
const SYMBOLS: &str = "!@#$%&*-_=+?";

/// Mật khẩu ngẫu nhiên từ nguồn an toàn của hệ điều hành. Bỏ các ký tự dễ nhầm (l, I, O, 0, 1)
/// và luôn có ít nhất một ký tự của mỗi loại được chọn.
pub fn generate_password(length: u32, symbols: bool) -> Result<String> {
    if !(8..=64).contains(&length) {
        return fail(ErrorCode::OutOfRange, "length");
    }
    let mut groups = vec![LOWER, UPPER, DIGITS];
    if symbols {
        groups.push(SYMBOLS);
    }
    let all: Vec<char> = groups.iter().flat_map(|g| g.chars()).collect();
    loop {
        let password = (0..length)
            .map(|_| Ok(all[random_below(all.len() as u8)? as usize]))
            .collect::<Result<String>>()?;
        // Sinh lại cả chuỗi thay vì vá từng chữ, để mọi mật khẩu hợp lệ có xác suất như nhau.
        if groups.iter().all(|g| password.contains(|c| g.contains(c))) {
            return Ok(password);
        }
    }
}

/// Số đều trong `0..limit`. Bỏ các byte ở phần lẻ cuối, nếu không vài ký tự sẽ hay gặp hơn.
fn random_below(limit: u8) -> Result<u8> {
    let usable = u8::MAX - u8::MAX % limit;
    loop {
        let mut byte = [0];
        getrandom::fill(&mut byte).map_err(|_| error(ErrorCode::Storage, ""))?;
        if byte[0] < usable {
            return Ok(byte[0] % limit);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use proptest::prelude::*;

    #[test]
    fn counts_what_people_see() {
        // "ế" dạng tổ hợp gồm ba mã Unicode.
        let s = text_stats("Vie\u{302}\u{301}t Nam 👨‍👩‍👧\nhai");
        assert_eq!(
            (s.characters, s.without_spaces, s.words, s.lines),
            (13, 11, 4, 2)
        );
        assert_eq!(text_stats("").lines, 0);
    }

    #[test]
    fn transforms_vietnamese() {
        use TextOperation::*;
        for (text, op, expected) in [
            ("Đường phố", RemoveAccents, "Duong pho"),
            ("nguyễn văn an", TitleCase, "Nguyễn Văn An"),
            ("đất", Uppercase, "ĐẤT"),
            ("  a   b \n c ", TidySpaces, "a b\nc"),
            ("quýt\nổi\nCam\nđào", SortLines, "Cam\nđào\nổi\nquýt"),
            ("a\nb\na", UniqueLines, "a\nb"),
        ] {
            assert_eq!(transform_text(text, op), expected);
        }
    }

    #[test]
    fn formats_json_without_touching_values() {
        let source = r#"{"b":[1,{}],"a":"x: {\"y\", z}","n":12345678901234567890.10,"b":null}"#;
        let pretty = format_json(source, false).output.unwrap();
        assert!(pretty.starts_with("{\n  \"b\": [\n    1,\n    {}\n  ],"));
        assert_eq!(format_json(&pretty, true).output.unwrap(), source);
        let bad = format_json("{\n  \"a\": 1,\n}", false);
        assert_eq!((bad.output, bad.line), (None, 3));
    }

    #[test]
    fn known_hashes_and_base64() {
        // Giá trị mẫu của NIST cho chuỗi "abc".
        assert_eq!(
            hash_text("abc", false),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
        assert!(hash_text("abc", true).starts_with("ddaf35a193617abacc417349ae204131"));
        assert_eq!(base64_encode("Tiếng Việt"), "VGnhur9uZyBWaeG7h3Q=");
        assert_eq!(
            base64_decode("VGnhur9u\nZyBWaeG7h3Q").unwrap(),
            "Tiếng Việt"
        );
        assert!(base64_decode("@@@").is_err());
        assert!(base64_decode("/w==").is_err());
    }

    #[test]
    fn reads_timestamps() {
        assert_eq!(parse_timestamp("1700000000").unwrap(), 1_700_000_000_000);
        assert_eq!(parse_timestamp("1700000000123").unwrap(), 1_700_000_000_123);
        assert_eq!(
            parse_timestamp("2023-11-14T22:13:20Z").unwrap(),
            1_700_000_000_000
        );
        assert_eq!(
            parse_timestamp("2023-11-15T05:13:20+07:00").unwrap(),
            1_700_000_000_000
        );
        assert_eq!(parse_timestamp("-1").unwrap(), -1000);
        for bad in ["", "hôm nay", "9999999999999999999", "9223372036854775807"] {
            assert!(parse_timestamp(bad).is_err(), "{bad}");
        }
    }

    #[test]
    fn passwords_have_every_kind_of_character() {
        for _ in 0..200 {
            let p = generate_password(8, true).unwrap();
            assert_eq!(p.len(), 8);
            for group in [LOWER, UPPER, DIGITS, SYMBOLS] {
                assert!(p.contains(|c| group.contains(c)));
            }
        }
        assert!(
            !generate_password(64, false)
                .unwrap()
                .contains(|c| SYMBOLS.contains(c))
        );
        assert!(generate_password(7, true).is_err());
        assert_eq!(new_uuid(false).as_bytes()[14], b'4');
        assert_eq!(new_uuid(true).as_bytes()[14], b'7');
    }

    proptest! {
        #[test]
        fn json_round_trips(text in "\\PC{0,40}", n: i64) {
            let source = serde_json::json!({ "k": [text, n, null, { "x": [] }] });
            let pretty = format_json(&source.to_string(), false).output.unwrap();
            let back: serde_json::Value = serde_json::from_str(&pretty).unwrap();
            prop_assert_eq!(back, source);
        }

        #[test]
        fn base64_round_trips(text in "\\PC{0,60}") {
            prop_assert_eq!(base64_decode(&base64_encode(&text)).unwrap(), text);
        }
    }
}
