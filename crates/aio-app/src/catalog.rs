//! Danh mục công cụ và tìm kiếm.

use unicode_normalization::{UnicodeNormalization, char::is_combining_mark};

use crate::model::{SearchEntry, ToolInfo};

/// (ID, nhóm). ID được lưu trong dữ liệu người dùng, không đổi sau khi phát hành.
const TOOLS: &[(&str, &str)] = &[
    ("electricity", "home"),
    ("water", "home"),
    ("assets", "home"),
    ("maintenance", "home"),
    ("vehicles", "home"),
    ("food", "home"),
    ("shopping", "home"),
    ("expenses", "money"),
    ("recurring", "money"),
    ("electricity_bill", "money"),
    ("loan", "money"),
    ("compound", "money"),
    ("unit_price", "money"),
    ("discount", "money"),
    ("split_bill", "money"),
    ("energy", "calculate"),
    ("date", "calculate"),
    ("time_zone", "calculate"),
    ("area", "calculate"),
    ("volume", "calculate"),
    ("trip_cost", "calculate"),
    ("ohm", "calculate"),
    ("recipe", "calculate"),
    ("unit.length", "convert"),
    ("unit.mass", "convert"),
    ("unit.area", "convert"),
    ("unit.volume", "convert"),
    ("unit.temperature", "convert"),
    ("unit.pressure", "convert"),
    ("unit.speed", "convert"),
    ("unit.energy", "convert"),
    ("unit.data", "convert"),
    ("qr_scan", "scan"),
    ("qr_create", "scan"),
    ("ocr_text", "scan"),
    ("image", "data"),
    ("pdf_merge", "data"),
    ("pdf_pages", "data"),
    ("pdf_compress", "data"),
    ("images_to_pdf", "data"),
    ("csv", "data"),
    ("text", "data"),
    ("password", "data"),
    ("json", "data"),
    ("regex", "data"),
    ("base64", "data"),
    ("hash", "data"),
    ("uuid", "data"),
    ("timestamp", "data"),
];

pub fn tools() -> Vec<ToolInfo> {
    TOOLS
        .iter()
        .map(|&(id, category)| ToolInfo {
            id: id.to_owned(),
            category: category.to_owned(),
        })
        .collect()
}

/// Một từ ở hai dạng: `plain` bỏ dấu để tìm rộng, `exact` giữ dấu để xếp hạng.
struct Word {
    plain: String,
    exact: String,
}

/// Chữ thường, chỉ giữ chữ và số. "Đổi Đơn Vị" có dạng bỏ dấu là "doi", "don", "vi".
fn words(text: &str) -> Vec<Word> {
    let lower: String = text.to_lowercase().nfc().collect();
    lower
        .split(|c: char| !c.is_alphanumeric() && !is_combining_mark(c))
        .filter(|w| !w.is_empty())
        .map(|w| Word {
            plain: w
                .nfd()
                .filter(|c| !is_combining_mark(*c))
                // "đ" là một chữ cái riêng, không tách được thành d cộng dấu.
                .map(|c| if c == 'đ' { 'd' } else { c })
                .collect(),
            exact: w.to_owned(),
        })
        .collect()
}

/// Sai khác đúng một ký tự (thêm, bớt, thay hoặc đảo hai ký tự kề nhau).
fn one_typo_apart(a: &str, b: &str) -> bool {
    let (a, b): (Vec<char>, Vec<char>) = (a.chars().collect(), b.chars().collect());
    let (short, long) = if a.len() <= b.len() {
        (&a, &b)
    } else {
        (&b, &a)
    };
    let Some(i) = (0..short.len()).find(|&i| short[i] != long[i]) else {
        return long.len() == short.len() + 1;
    };
    match long.len() - short.len() {
        0 => {
            short[i + 1..] == long[i + 1..]
                || (i + 1 < short.len()
                    && short[i] == long[i + 1]
                    && short[i + 1] == long[i]
                    && short[i + 2..] == long[i + 2..])
        }
        1 => short[i..] == long[i + 1..],
        _ => false,
    }
}

const TYPO_SCORE: u32 = 2;

/// Người gõ có dấu thì "điện" phải đứng trước "diện"; gõ không dấu thì cả hai như nhau.
fn word_score(query: &Word, word: &Word) -> u32 {
    let accented = query.plain != query.exact;
    if query.plain == word.plain {
        if accented && query.exact != word.exact {
            3
        } else {
            6
        }
    } else if query.plain.len() >= 2 && word.plain.starts_with(&query.plain) {
        if accented && !word.exact.starts_with(&query.exact) {
            TYPO_SCORE
        } else {
            4
        }
    } else if query.plain.len() >= 4 && one_typo_apart(&query.plain, &word.plain) {
        TYPO_SCORE
    } else {
        0
    }
}

/// Trả về ID theo độ phù hợp giảm dần. Câu ngắn (tới hai từ) phải khớp mọi từ; câu dài
/// kiểu "đổi 5 feet sang cm" chỉ cần khớp phần lớn ý, vì có nhiều từ đệm.
pub fn search(query: &str, entries: &[SearchEntry]) -> Vec<String> {
    let query: Vec<Word> = words(query)
        .into_iter()
        .filter(|w| !w.plain.chars().all(|c| c.is_ascii_digit()))
        .collect();
    if query.is_empty() {
        return Vec::new();
    }
    let needed = if query.len() <= 2 { query.len() } else { 2 };
    let entry_words: Vec<(Vec<Word>, Vec<Word>)> = entries
        .iter()
        .map(|e| (words(&e.name), words(&e.keywords)))
        .collect();
    // Chỉ đoán là gõ sai khi không mục nào có từ đó: "xăng" có thật thì không hiểu thành "sang".
    let floors: Vec<u32> = query
        .iter()
        .map(|q| {
            let known = entry_words
                .iter()
                .flat_map(|(name, keywords)| name.iter().chain(keywords))
                .any(|w| word_score(q, w) > TYPO_SCORE);
            if known { TYPO_SCORE + 1 } else { TYPO_SCORE }
        })
        .collect();
    let mut ranked: Vec<(u32, usize)> = entry_words
        .iter()
        .enumerate()
        .filter_map(|(index, (name, keywords))| {
            let scores: Vec<u32> = query
                .iter()
                .zip(&floors)
                .map(|(q, floor)| {
                    let best = |list: &[Word]| {
                        list.iter()
                            .map(|w| word_score(q, w))
                            .filter(|s| s >= floor)
                            .max()
                            .unwrap_or(0)
                    };
                    (best(name) * 2).max(best(keywords))
                })
                .collect();
            let matched = scores.iter().filter(|s| **s > 0).count();
            (matched >= needed).then(|| (scores.iter().sum(), index))
        })
        .collect();
    ranked.sort_by_key(|&(score, index)| (std::cmp::Reverse(score), index));
    // Câu dài khớp lan man nhiều mục: bỏ các mục kém xa mục tốt nhất.
    let floor = ranked.first().map_or(0, |r| r.0 / 2);
    ranked
        .into_iter()
        .filter(|r| r.0 >= floor)
        .map(|(_, index)| entries[index].id.clone())
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::collections::HashSet;

    fn entries() -> Vec<SearchEntry> {
        [
            (
                "unit.length",
                "Chiều dài",
                "đổi đơn vị mét cm feet inch dặm",
            ),
            (
                "area",
                "Diện tích",
                "tính phòng sàn tường gạch lát mét vuông m2",
            ),
            (
                "maintenance",
                "Bảo trì",
                "lịch vệ sinh máy lạnh thay lọc cần định kỳ",
            ),
            (
                "electricity_bill",
                "Tính tiền điện",
                "hóa đơn số điện kwh evn",
            ),
            ("loan", "Khoản vay", "tính lãi trả góp ngân hàng"),
        ]
        .map(|(id, name, keywords)| SearchEntry {
            id: id.into(),
            name: name.into(),
            keywords: keywords.into(),
        })
        .into()
    }

    #[test]
    fn finds_examples_from_the_prd() {
        for (query, expected) in [
            ("tính gạch lát phòng 20 mét vuông", "area"),
            ("đổi 5 feet sang cm", "unit.length"),
            ("máy lạnh bao giờ cần vệ sinh", "maintenance"),
            ("tính điện 350 số", "electricity_bill"),
            ("tính diện", "area"),
            ("tính điện", "electricity_bill"),
            ("dien tich", "area"),
            ("KHOAN VAY", "loan"),
            ("khaon vay", "loan"),
            ("bảo", "maintenance"),
        ] {
            let found = search(query, &entries());
            assert_eq!(found.first().map(String::as_str), Some(expected), "{query}");
        }
    }

    #[test]
    fn returns_nothing_for_noise() {
        for query in ["", "   ", "123", "xyzzy", "?!", "🙂"] {
            assert!(search(query, &entries()).is_empty(), "{query}");
        }
    }

    #[test]
    fn ids_are_unique_and_every_quantity_is_listed() {
        let ids: HashSet<&str> = TOOLS.iter().map(|t| t.0).collect();
        assert_eq!(ids.len(), TOOLS.len());
        for q in aio_calc::units::QUANTITIES {
            assert!(ids.contains(format!("unit.{}", q.id).as_str()));
        }
    }
}
