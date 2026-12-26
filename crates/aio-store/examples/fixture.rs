//! Tạo file dữ liệu mẫu của schema hiện tại: `cargo run -p aio-store --example fixture -- đường/dẫn.db`.
//! Chạy một lần cho mỗi phiên bản schema trước khi thêm migration mới, rồi commit file đó.
#![allow(clippy::unwrap_used)]

use aio_store::{Store, records::*};

fn main() {
    let path = std::env::args().nth(1).unwrap();
    let store = Store::open(path.as_ref()).unwrap();
    let meter = store
        .save(&Meter {
            id: String::new(),
            utility: Utility::Electricity,
            name: "Nhà".into(),
            tariff_id: Some("vn-evn-residential".into()),
            households: 1,
            remind_day: Some(5),
        })
        .unwrap();
    for (day, value) in [("2026-11-05", "1000"), ("2026-12-05", "1350")] {
        store
            .save(&Reading {
                id: String::new(),
                meter_id: meter.clone(),
                read_on: day.into(),
                value: value.into(),
                is_start: false,
                source: ReadingSource::Manual,
                note: String::new(),
            })
            .unwrap();
    }
    store
        .save(&Asset {
            id: String::new(),
            name: "Máy lạnh".into(),
            category: "appliance".into(),
            location: String::new(),
            brand: String::new(),
            model: String::new(),
            serial: String::new(),
            supplier: String::new(),
            purchased_on: None,
            price: Some(12_000_000),
            warranty_until: Some("2027-01-10".into()),
            note: String::new(),
        })
        .unwrap();
    store
        .save(&Transaction {
            id: String::new(),
            is_income: false,
            amount: 50_000,
            category_id: "food".into(),
            happened_on: "2026-12-20".into(),
            note: "chợ".into(),
        })
        .unwrap();
    store.set_favorite("electricity", true).unwrap();
    store
        .save(&Budget {
            id: String::new(),
            category_id: "food".into(),
            amount: 3_000_000,
        })
        .unwrap();
    store
        .save(&ShoppingItem {
            id: String::new(),
            name: "Gạo".into(),
            quantity: String::new(),
            is_done: false,
        })
        .unwrap();
    let backup = store.export_backup("mật khẩu mẫu").unwrap();
    std::fs::write(format!("{path}.aiobak"), backup).unwrap();
}
