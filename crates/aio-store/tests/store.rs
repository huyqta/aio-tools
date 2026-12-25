#![allow(clippy::unwrap_used)]

use aio_store::{Store, StoreError, records::*};

fn open() -> (tempfile::TempDir, Store) {
    let dir = tempfile::tempdir().unwrap();
    let store = Store::open(&dir.path().join("aio.db")).unwrap();
    (dir, store)
}

fn meter() -> Meter {
    Meter {
        id: String::new(),
        utility: Utility::Electricity,
        name: "Nhà".into(),
        tariff_id: Some("vn-evn-residential".into()),
        households: 1,
        remind_day: Some(5),
    }
}

fn reading(meter_id: &str, read_on: &str) -> Reading {
    Reading {
        id: String::new(),
        meter_id: meter_id.into(),
        read_on: read_on.into(),
        value: "1250.5".into(),
        is_start: false,
        source: ReadingSource::Ocr,
        note: "ghi chú".into(),
    }
}

#[test]
fn saves_updates_and_soft_deletes() {
    let (_dir, store) = open();
    let id = store.save(&meter()).unwrap();
    let mut saved: Meter = store.get(&id).unwrap();
    assert_eq!(
        saved,
        Meter {
            id: id.clone(),
            ..meter()
        }
    );

    saved.name = "Phòng trọ".into();
    saved.remind_day = None;
    assert_eq!(store.save(&saved).unwrap(), id);
    assert_eq!(store.list::<Meter>().unwrap(), [saved]);

    store.delete::<Meter>(&id).unwrap();
    assert!(matches!(store.get::<Meter>(&id), Err(StoreError::NotFound)));
}

#[test]
fn one_reading_per_day_but_deleted_ones_do_not_count() {
    let (_dir, store) = open();
    let m = store.save(&meter()).unwrap();
    let first = store.save(&reading(&m, "2026-12-01")).unwrap();
    assert!(store.save(&reading(&m, "2026-12-01")).is_err());
    store.delete::<Reading>(&first).unwrap();
    store.save(&reading(&m, "2026-12-01")).unwrap();
    // Khóa ngoại: không ghi được chỉ số cho công tơ không tồn tại.
    assert!(store.save(&reading("khong-co", "2026-12-01")).is_err());
}

#[test]
fn rolls_back_on_error() {
    let (_dir, store) = open();
    let result: Result<(), StoreError> = store.atomically(|s| {
        s.save(&meter())?;
        Err(StoreError::NotFound)
    });
    assert!(result.is_err());
    assert!(store.list::<Meter>().unwrap().is_empty());
}

#[test]
fn remembers_favorites_and_recents() {
    let (_dir, store) = open();
    for tool in ["loan", "date"] {
        store.touch_tool(tool).unwrap();
        store.set_favorite(tool, true).unwrap();
        std::thread::sleep(std::time::Duration::from_millis(2));
    }
    assert_eq!(store.recent_tools().unwrap(), ["date", "loan"]);
    store.set_favorite("loan", false).unwrap();
    assert_eq!(store.favorite_tools().unwrap(), ["date"]);
    assert_eq!(store.recent_tools().unwrap().len(), 2);
}

#[test]
fn data_survives_reopening_and_newer_files_are_refused() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("aio.db");
    Store::open(&path).unwrap().save(&meter()).unwrap();
    assert_eq!(
        Store::open(&path).unwrap().list::<Meter>().unwrap().len(),
        1
    );

    rusqlite::Connection::open(&path)
        .unwrap()
        .pragma_update(None, "user_version", 999)
        .unwrap();
    assert!(matches!(Store::open(&path), Err(StoreError::NewerSchema)));
}

#[test]
fn backup_round_trip() {
    let (_a, source) = open();
    let m = source.save(&meter()).unwrap();
    source.save(&reading(&m, "2026-12-01")).unwrap();
    let version = TariffVersion {
        id: String::new(),
        tariff_id: source
            .save(&Tariff {
                id: String::new(),
                name: "Chủ trọ".into(),
                utility: Utility::Electricity,
            })
            .unwrap(),
        effective_from: "2026-01-01".into(),
        vat_percent: "0".into(),
        tiers: vec![TariffTier {
            up_to: None,
            price: "4000".into(),
        }],
    };
    source.save_tariff_version(&version).unwrap();
    source.set_setting("k", "v").unwrap();
    let file = source.export_backup("mật khẩu dài").unwrap();
    // Không lộ nội dung.
    assert!(!file.windows(4).any(|w| w == b"1250"));

    let (dir, target) = open();
    target
        .save(&Meter {
            name: "Cũ".into(),
            ..meter()
        })
        .unwrap();
    target.import_backup(&file, "mật khẩu dài").unwrap();
    assert_eq!(
        target.list::<Meter>().unwrap(),
        source.list::<Meter>().unwrap()
    );
    assert_eq!(
        target.list::<Reading>().unwrap(),
        source.list::<Reading>().unwrap()
    );
    let restored = target.tariff_versions(&version.tariff_id).unwrap();
    assert_eq!(restored[0].tiers, version.tiers);
    assert_eq!(target.setting("k").unwrap().as_deref(), Some("v"));
    assert!(dir.path().join("aio.before-import.bak").exists());
    target.erase_all().unwrap();
    assert!(target.list::<Meter>().unwrap().is_empty());
    assert!(!dir.path().join("aio.before-import.bak").exists());
}

#[test]
fn bad_backups_leave_data_untouched() {
    let (_dir, store) = open();
    store.save(&meter()).unwrap();
    let file = store.export_backup("đúng mật khẩu").unwrap();
    let mut tampered = file.clone();
    *tampered.last_mut().unwrap() ^= 1;
    let import = |bytes: &[u8], password| store.import_backup(bytes, password).unwrap_err();
    assert!(matches!(import(&file, "sai"), StoreError::WrongPassword));
    assert!(matches!(
        import(&tampered, "đúng mật khẩu"),
        StoreError::WrongPassword
    ));
    assert!(matches!(
        import(b"khong phai file", "x"),
        StoreError::BadBackup
    ));
    assert!(matches!(
        import(&file[..60], "đúng mật khẩu"),
        StoreError::WrongPassword
    ));
    assert_eq!(store.list::<Meter>().unwrap().len(), 1);
}
