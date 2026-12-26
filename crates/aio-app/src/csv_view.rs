//! Đọc CSV để xem: tự nhận dấu phân cách và bảng mã, lọc và sắp xếp.

use std::{borrow::Cow, cmp::Ordering};

use encoding_rs::{Encoding, UTF_8, WINDOWS_1258};

use crate::{
    input::{Result, error, fail},
    model::{CsvTable, ErrorCode},
};

const MAX_BYTES: usize = 10 * 1024 * 1024;
/// Đủ để xem trên điện thoại; muốn tìm dòng khác thì lọc.
const MAX_ROWS: usize = 1000;
const DELIMITERS: [u8; 4] = *b",;\t|";

/// Dòng đầu là tiêu đề. `sort_by` là số thứ tự cột.
pub fn read(file: &[u8], query: &str, sort_by: Option<u32>, descending: bool) -> Result<CsvTable> {
    if file.len() > MAX_BYTES {
        return fail(ErrorCode::OutOfRange, "file");
    }
    let text = decode(file);
    // Byte NUL không có trong văn bản: đây là file nhị phân.
    if text.contains('\0') {
        return fail(ErrorCode::InvalidFormat, "file");
    }
    let mut records = records(&text, delimiter(&text), usize::MAX)?;
    if records.is_empty() {
        return fail(ErrorCode::InvalidFormat, "file");
    }
    let mut columns = records.remove(0);
    let width = records.iter().map(Vec::len).max().unwrap_or(0);
    columns.resize(columns.len().max(width), String::new());
    let total = records.len() as u32;

    let query = query.trim().to_lowercase();
    if !query.is_empty() {
        records.retain(|r| r.iter().any(|cell| cell.to_lowercase().contains(&query)));
    }
    if let Some(column) = sort_by {
        let cell = |r: &Vec<String>| r.get(column as usize).cloned().unwrap_or_default();
        records.sort_by(|a, b| compare(&cell(a), &cell(b)));
        if descending {
            records.reverse();
        }
    }
    let matched = records.len() as u32;
    records.truncate(MAX_ROWS);
    for r in &mut records {
        r.resize(columns.len(), String::new());
    }
    Ok(CsvTable {
        columns,
        rows: records,
        total,
        matched,
    })
}

fn decode(file: &[u8]) -> Cow<'_, str> {
    if let Some((encoding, bom)) = Encoding::for_bom(file) {
        return encoding.decode_without_bom_handling(&file[bom..]).0;
    }
    match UTF_8.decode_without_bom_handling_and_without_replacement(file) {
        Some(text) => text,
        // File không phải UTF-8 ở Việt Nam thường do Excel cũ lưu theo Windows-1258.
        None => WINDOWS_1258.decode_without_bom_handling(file).0,
    }
}

fn records(text: &str, delimiter: u8, limit: usize) -> Result<Vec<Vec<String>>> {
    csv::ReaderBuilder::new()
        .has_headers(false)
        .flexible(true)
        .delimiter(delimiter)
        .from_reader(text.as_bytes())
        .records()
        .take(limit)
        .map(|r| {
            r.map(|r| r.iter().map(ToOwned::to_owned).collect())
                .map_err(|_| error(ErrorCode::InvalidFormat, "file"))
        })
        .collect()
}

/// Dấu tách các dòng đầu thành cùng một số cột, nhiều cột nhất.
fn delimiter(text: &str) -> u8 {
    let score = |d: u8| {
        let sample = records(text, d, 20).unwrap_or_default();
        let width = sample.first().map_or(0, Vec::len);
        let same = sample.iter().filter(|r| r.len() == width).count();
        (width > 1, same * 10 / sample.len().max(1), width)
    };
    // `max_by_key` lấy phần tử cuối khi bằng nhau, nên đảo để ưu tiên dấu phẩy.
    DELIMITERS
        .into_iter()
        .rev()
        .max_by_key(|&d| score(d))
        .unwrap_or(b',')
}

/// Số so theo giá trị và đứng trước chữ; ô trống luôn ở cuối khi tăng dần.
fn compare(a: &str, b: &str) -> Ordering {
    let number = |s: &str| s.trim().parse::<f64>().ok().filter(|n| n.is_finite());
    let rank = |s: &str| match (s.trim().is_empty(), number(s)) {
        (true, _) => 2,
        (_, None) => 1,
        _ => 0,
    };
    rank(a)
        .cmp(&rank(b))
        .then_with(|| match (number(a), number(b)) {
            (Some(x), Some(y)) => x.total_cmp(&y),
            _ => a.to_lowercase().cmp(&b.to_lowercase()),
        })
}

#[cfg(test)]
mod tests {
    use super::*;
    use proptest::prelude::*;

    fn open(file: &[u8]) -> CsvTable {
        read(file, "", None, false).unwrap()
    }

    #[test]
    fn detects_delimiters_and_quotes() {
        let t = open("tên;giá\n\"Gạo; ST25\";30,5\nTrứng;3\n".as_bytes());
        assert_eq!(t.columns, ["tên", "giá"]);
        assert_eq!(t.rows[0], ["Gạo; ST25", "30,5"]);
        assert_eq!(open(b"a\tb\n1,5\t2,5\n").rows[0], ["1,5", "2,5"]);
        assert_eq!(open(b"a,b\n\"x\ny\",2\n").rows[0], ["x\ny", "2"]);
        assert_eq!(open(b"mot cot\nx\n").columns, ["mot cot"]);
    }

    #[test]
    fn reads_other_encodings() {
        let utf16: Vec<u8> = [0xFF, 0xFE]
            .into_iter()
            .chain("tên,b\nĐá,2".encode_utf16().flat_map(u16::to_le_bytes))
            .collect();
        assert_eq!(open(&utf16).rows[0], ["Đá", "2"]);
        // "Đá" theo Windows-1258.
        assert_eq!(open(b"a,b\n\xD0\xE1,2").rows[0], ["Đá", "2"]);
        assert_eq!(open("\u{feff}a,b\n1,2".as_bytes()).columns[0], "a");
    }

    #[test]
    fn filters_sorts_and_pads() {
        let file = b"n,v\nx,10\ny,9\nz\nxx,abc\n";
        let t = read(file, "", Some(1), false).unwrap();
        let first: Vec<&str> = t.rows.iter().map(|r| r[0].as_str()).collect();
        assert_eq!(first, ["y", "x", "xx", "z"]);
        let t = read(file, "X", None, false).unwrap();
        assert_eq!((t.total, t.matched, t.rows.len()), (4, 2, 2));
    }

    #[test]
    fn rejects_binary_and_empty_files() {
        assert!(read(b"", "", None, false).is_err());
        assert!(read(b"PK\x03\x04\0\0", "", None, false).is_err());
    }

    proptest! {
        #[test]
        fn never_panics(file: Vec<u8>, column in 0u32..5) {
            let _ = read(&file, "a", Some(column), true);
        }
    }
}
