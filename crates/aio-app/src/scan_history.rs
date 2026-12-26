//! Lịch sử quét mã: tắt theo mặc định, giữ tối đa 90 ngày.

use aio_store::{Store, records::Scan};
use jiff::{SignedDuration, Timestamp};

use crate::input::Result;

const SETTING: &str = "scan_history";
const KEEP_DAYS: i64 = 90;

pub fn enabled(store: &Store) -> Result<bool> {
    Ok(store.setting(SETTING)?.as_deref() == Some("on"))
}

/// Tắt thì xóa luôn những gì đã lưu.
pub fn set_enabled(store: &Store, on: bool) -> Result<()> {
    store.atomically(|store| {
        store.set_setting(SETTING, if on { "on" } else { "off" })?;
        if !on {
            store.purge::<Scan>("1", &[])?;
        }
        Ok(())
    })
}

/// Ghi một lần quét nếu người dùng đã bật. Mã Wi-Fi chứa mật khẩu nên không bao giờ được lưu.
pub fn record(store: &Store, content: &str) -> Result<()> {
    record_at(store, content, Timestamp::now())
}

fn record_at(store: &Store, content: &str, now: Timestamp) -> Result<()> {
    let is_wifi = content
        .trim_start()
        .get(..5)
        .is_some_and(|p| p.eq_ignore_ascii_case("wifi:"));
    if is_wifi || content.trim().is_empty() || !enabled(store)? {
        return Ok(());
    }
    store.atomically(|store| {
        // Quét lại mã cũ thì chỉ đưa nó lên đầu.
        store.purge::<Scan>("content = ?", &[&content])?;
        store.save(&Scan {
            id: String::new(),
            content: content.to_owned(),
            scanned_at: now.to_string(),
        })?;
        Ok(())
    })
}

/// Mới nhất trước.
pub fn list(store: &Store) -> Result<Vec<Scan>> {
    list_at(store, Timestamp::now())
}

fn list_at(store: &Store, now: Timestamp) -> Result<Vec<Scan>> {
    let limit = now
        .checked_sub(SignedDuration::from_hours(24 * KEEP_DAYS))
        .unwrap_or(Timestamp::MIN);
    let old = |s: &Scan| s.scanned_at.parse::<Timestamp>().is_ok_and(|t| t < limit);
    let (expired, mut kept): (Vec<Scan>, Vec<Scan>) =
        store.list::<Scan>()?.into_iter().partition(old);
    for scan in expired {
        delete(store, &scan.id)?;
    }
    kept.sort_by_key(|s| std::cmp::Reverse(s.scanned_at.parse::<Timestamp>().ok()));
    Ok(kept)
}

pub fn delete(store: &Store, id: &str) -> Result<()> {
    Ok(store.purge::<Scan>("id = ?", &[&id])?)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn is_opt_in_expires_and_skips_wifi_passwords() {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        let at = |s: &str| s.parse::<Timestamp>().unwrap();
        record(&store, "https://a.vn").unwrap();
        assert!(list(&store).unwrap().is_empty());

        set_enabled(&store, true).unwrap();
        record_at(&store, "cũ", at("2026-01-01T00:00:00Z")).unwrap();
        record_at(&store, "https://a.vn", at("2026-12-01T00:00:00Z")).unwrap();
        record_at(&store, "b", at("2026-12-02T00:00:00Z")).unwrap();
        record_at(&store, "https://a.vn", at("2026-12-03T00:00:00Z")).unwrap();
        record_at(&store, "WIFI:S:nha;P:matkhau;;", at("2026-12-04T00:00:00Z")).unwrap();
        let now = at("2026-12-26T00:00:00Z");
        let contents: Vec<String> = list_at(&store, now)
            .unwrap()
            .into_iter()
            .map(|s| s.content)
            .collect();
        assert_eq!(contents, ["https://a.vn", "b"]);

        set_enabled(&store, false).unwrap();
        set_enabled(&store, true).unwrap();
        assert!(list_at(&store, now).unwrap().is_empty());
    }
}
