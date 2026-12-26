//! Nâng cấp từ file dữ liệu của các phiên bản đã phát hành.
#![allow(clippy::unwrap_used)]

use aio_store::{Store, StoreError, records::*};

fn check_v1_data(store: &Store) {
    assert_eq!(store.list::<Meter>().unwrap()[0].name, "Nhà");
    assert_eq!(store.list::<Reading>().unwrap().len(), 2);
    assert_eq!(store.list::<Asset>().unwrap()[0].price, Some(12_000_000));
    assert_eq!(store.list::<Transaction>().unwrap()[0].note, "chợ");
    assert_eq!(store.favorite_tools().unwrap(), ["electricity"]);
}

fn budget() -> Budget {
    Budget {
        id: String::new(),
        category_id: "food".into(),
        amount: 1,
    }
}

#[test]
fn opens_a_v1_database_without_losing_anything() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("aio.db");
    std::fs::write(&path, include_bytes!("../../../testdata/db/v1.db")).unwrap();
    let store = Store::open(&path).unwrap();
    check_v1_data(&store);
    store.save(&budget()).unwrap();
    // Bản sao trước khi nâng cấp vẫn là schema cũ.
    assert!(dir.path().join("aio.v1.bak").exists());
    drop(store);
    check_v1_data(&Store::open(&path).unwrap());
}

#[test]
fn opens_and_restores_v2_data() {
    let dir = tempfile::tempdir().unwrap();
    let path = dir.path().join("aio.db");
    std::fs::write(&path, include_bytes!("../../../testdata/db/v2.db")).unwrap();
    let store = Store::open(&path).unwrap();
    let check = || {
        check_v1_data(&store);
        assert_eq!(store.list::<Budget>().unwrap()[0].amount, 3_000_000);
        assert_eq!(store.list::<ShoppingItem>().unwrap()[0].name, "Gạo");
    };
    check();
    assert!(dir.path().join("aio.v2.bak").exists());
    store.erase_all().unwrap();
    let file = include_bytes!("../../../testdata/db/v2.db.aiobak");
    store.import_backup(file, "mật khẩu mẫu").unwrap();
    check();
}

#[test]
fn restores_a_v1_backup() {
    let dir = tempfile::tempdir().unwrap();
    let store = Store::open(&dir.path().join("aio.db")).unwrap();
    store.save(&budget()).unwrap();
    let file = include_bytes!("../../../testdata/db/v1.db.aiobak");
    store.import_backup(file, "mật khẩu mẫu").unwrap();
    check_v1_data(&store);
    assert!(store.list::<Budget>().unwrap().is_empty());
}

#[test]
fn photos_follow_their_records_and_backups() {
    let dir = tempfile::tempdir().unwrap();
    let store = Store::open(&dir.path().join("aio.db")).unwrap();
    let photos = || {
        std::fs::read_dir(dir.path().join("attachments"))
            .unwrap()
            .count()
    };
    let keep = store.add_photo("a", b"anh 1").unwrap();
    let gone = store.add_photo("b", b"anh 2").unwrap();
    store.delete::<Attachment>(&gone).unwrap();
    store.sweep_photos().unwrap();
    assert_eq!(photos(), 1);
    assert_eq!(store.photos_of("a").unwrap()[0].id, keep);

    let backup = store.export_backup("mật khẩu dài").unwrap();
    store.erase_all().unwrap();
    assert_eq!(photos(), 0);
    store.add_photo("c", b"anh khac").unwrap();
    // Khôi phục lỗi thì ảnh hiện có còn nguyên.
    assert!(store.import_backup(&backup, "sai").is_err());
    assert_eq!(photos(), 1);
    store.import_backup(&backup, "mật khẩu dài").unwrap();
    assert_eq!(photos(), 1);
    assert_eq!(
        std::fs::read(store.photo_path(&keep).unwrap()).unwrap(),
        b"anh 1"
    );
    assert!(matches!(
        store.photo_path("../../x"),
        Err(StoreError::BadBackup)
    ));
}
