//! Thử biểu thức chính quy. Dùng engine chạy trong thời gian tuyến tính, nên mẫu "độc" không
//! làm treo ứng dụng; đổi lại không có lookaround và tham chiếu ngược.

use regex::RegexBuilder;

use crate::{
    input::{Result, fail},
    model::{ErrorCode, RegexMatch, RegexResult},
};

const MAX_MATCHES: usize = 500;

/// `replacement` dùng `$1` cho nhóm.
pub fn test(
    pattern: &str,
    text: &str,
    replacement: &str,
    ignore_case: bool,
    multi_line: bool,
) -> Result<RegexResult> {
    if pattern.is_empty() {
        return fail(ErrorCode::Required, "pattern");
    }
    if let Some(at) = error_position(pattern) {
        return Ok(RegexResult {
            error_at: Some(at),
            matches: Vec::new(),
            total: 0,
            replaced: String::new(),
        });
    }
    let Ok(regex) = RegexBuilder::new(pattern)
        .case_insensitive(ignore_case)
        .multi_line(multi_line)
        .build()
    else {
        // Cú pháp đúng nhưng mẫu quá lớn khi biên dịch.
        return fail(ErrorCode::TooLong, "pattern");
    };
    let mut matches = Vec::new();
    let mut total = 0;
    // Cộng dồn vị trí thay vì đếm lại từ đầu cho mỗi kết quả.
    let (mut byte, mut unit) = (0, 0);
    let mut utf16 = |to: usize| {
        unit += text[byte..to].encode_utf16().count() as u32;
        byte = to;
        unit
    };
    for found in regex.captures_iter(text) {
        total += 1;
        if matches.len() == MAX_MATCHES {
            continue;
        }
        if let Some(all) = found.get(0) {
            matches.push(RegexMatch {
                start: utf16(all.start()),
                end: utf16(all.end()),
                groups: found
                    .iter()
                    .skip(1)
                    .map(|g| g.map(|g| g.as_str().to_owned()))
                    .collect(),
            });
        }
    }
    Ok(RegexResult {
        error_at: None,
        matches,
        total,
        replaced: regex.replace_all(text, replacement).into_owned(),
    })
}

fn error_position(pattern: &str) -> Option<u32> {
    let span = match regex_syntax::Parser::new().parse(pattern) {
        Err(regex_syntax::Error::Parse(e)) => *e.span(),
        Err(regex_syntax::Error::Translate(e)) => *e.span(),
        _ => return None,
    };
    let before = pattern.get(..span.start.offset).unwrap_or(pattern);
    Some(before.chars().count() as u32 + 1)
}

#[cfg(test)]
mod tests {
    use super::*;
    use proptest::prelude::*;

    #[test]
    fn finds_groups_and_replaces() {
        let r = test(r"(\d+)-(\d+)?", "😀 12-34, 5-", "$2/$1", false, false).unwrap();
        // Emoji chiếm hai đơn vị UTF-16.
        assert_eq!((r.matches[0].start, r.matches[0].end), (3, 8));
        assert_eq!(r.matches[0].groups, [Some("12".into()), Some("34".into())]);
        assert_eq!(r.matches[1].groups[1], None);
        assert_eq!(r.replaced, "😀 34/12, /5");
        assert_eq!(test("^b", "a\nB", "", true, true).unwrap().total, 1);
        assert_eq!(test("^b", "a\nB", "", true, false).unwrap().total, 0);
    }

    #[test]
    fn points_at_the_mistake() {
        assert_eq!(test("ấ(b", "", "", false, false).unwrap().error_at, Some(2));
        assert_eq!(
            test("(?=a)", "", "", false, false).unwrap().error_at,
            Some(1)
        );
        assert!(test("", "a", "", false, false).is_err());
        assert!(test(r"(\w{500}){500}", "a", "", false, false).is_err());
    }

    #[test]
    fn a_hostile_pattern_finishes() {
        let text = "a".repeat(50_000) + "!";
        assert_eq!(test("^(a+)+$", &text, "", false, false).unwrap().total, 0);
    }

    proptest! {
        #[test]
        fn never_panics(pattern in "\\PC{0,12}", text in "\\PC{0,30}") {
            let _ = test(&pattern, &text, "$1", true, true);
        }
    }
}
