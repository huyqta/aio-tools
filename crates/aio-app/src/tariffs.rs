//! Biểu giá: biểu đóng kèm ứng dụng và biểu người dùng tự tạo.

use std::sync::LazyLock;

use aio_calc::tariff;
use aio_store::{
    Store,
    records::{Meter, Tariff, TariffTier, TariffVersion, Utility},
};
use jiff::civil::Date;
use rust_decimal::Decimal;
use serde::Deserialize;

use crate::{
    input::{Result, date, error, fail, name, number, show},
    model::{BillLineView, BillView, ErrorCode, TariffView},
};

pub const BUILTIN_ELECTRICITY: &str = "vn-evn-residential";

#[derive(Deserialize)]
struct BuiltinFile {
    id: String,
    versions: Vec<BuiltinVersion>,
}

#[derive(Deserialize)]
struct BuiltinVersion {
    effective_from: String,
    vat_percent: String,
    tiers: Vec<(Option<String>, String)>,
}

/// Đọc một lần. File đi kèm mã nguồn và có test, nên lỗi chỉ dẫn tới danh sách rỗng.
static BUILTIN: LazyLock<Vec<TariffView>> = LazyLock::new(|| {
    let text = include_str!("../../../data/tariffs/vn-electricity.json");
    serde_json::from_str::<BuiltinFile>(text)
        .into_iter()
        .map(|file| TariffView {
            versions: file
                .versions
                .into_iter()
                .map(|v| TariffVersion {
                    id: format!("{}@{}", file.id, v.effective_from),
                    tariff_id: file.id.clone(),
                    effective_from: v.effective_from,
                    vat_percent: v.vat_percent,
                    tiers: v
                        .tiers
                        .into_iter()
                        .map(|(up_to, price)| TariffTier { up_to, price })
                        .collect(),
                })
                .collect(),
            id: file.id,
            name: String::new(),
            utility: Utility::Electricity,
            is_builtin: true,
        })
        .collect()
});

pub fn list(store: &Store, utility: Utility) -> Result<Vec<TariffView>> {
    let mut all: Vec<TariffView> = BUILTIN
        .iter()
        .filter(|t| t.utility == utility)
        .cloned()
        .collect();
    for t in store.list::<Tariff>()? {
        if t.utility == utility {
            all.push(view(store, t)?);
        }
    }
    Ok(all)
}

fn view(store: &Store, t: Tariff) -> Result<TariffView> {
    let mut versions = store.tariff_versions(&t.id)?;
    versions.sort_by(|a, b| a.effective_from.cmp(&b.effective_from));
    Ok(TariffView {
        versions,
        id: t.id,
        name: t.name,
        utility: t.utility,
        is_builtin: false,
    })
}

fn parse_version(v: &TariffVersion) -> Result<tariff::Version> {
    let tiers = v
        .tiers
        .iter()
        .map(|t| {
            Ok(tariff::Tier {
                up_to: t
                    .up_to
                    .as_deref()
                    .map(|limit| number(limit, "tiers"))
                    .transpose()?,
                price: number(&t.price, "tiers")?,
            })
        })
        .collect::<Result<Vec<_>>>()?;
    tariff::validate_tiers(&tiers).map_err(|_| error(ErrorCode::InvalidTiers, "tiers"))?;
    let vat_percent = number(&v.vat_percent, "vat")?;
    if vat_percent > Decimal::ONE_HUNDRED {
        return fail(ErrorCode::OutOfRange, "vat");
    }
    Ok(tariff::Version {
        effective_from: date(&v.effective_from, "effective_from")?,
        vat_percent,
        tiers,
    })
}

/// Lưu biểu giá tự tạo cùng toàn bộ các phiên bản của nó.
pub fn save(store: &Store, tariff: &Tariff, versions: &[TariffVersion]) -> Result<String> {
    let name = name(&tariff.name, "name")?;
    if versions.is_empty() {
        return fail(ErrorCode::Required, "tiers");
    }
    for (i, v) in versions.iter().enumerate() {
        parse_version(v)?;
        if versions[..i]
            .iter()
            .any(|w| w.effective_from == v.effective_from)
        {
            return fail(ErrorCode::DuplicateDate, "effective_from");
        }
    }
    store.atomically(|store| {
        let id = store.save(&Tariff {
            name,
            ..tariff.clone()
        })?;
        store.delete_tariff_versions(&id)?;
        for v in versions {
            store.save_tariff_version(&TariffVersion {
                id: String::new(),
                tariff_id: id.clone(),
                ..v.clone()
            })?;
        }
        Ok(id)
    })
}

pub fn delete(store: &Store, id: &str) -> Result<()> {
    if !store.query::<Meter>("tariff_id = ?", &[&id])?.is_empty() {
        return fail(ErrorCode::InUse, "");
    }
    store.atomically(|store| {
        store.delete_tariff_versions(id)?;
        Ok(store.delete::<Tariff>(id)?)
    })
}

/// Các phiên bản giá dùng để tính tiền. Biểu giá không tồn tại cho danh sách rỗng.
pub(crate) fn versions(store: &Store, tariff_id: &str) -> Result<Vec<tariff::Version>> {
    let stored = match BUILTIN.iter().find(|t| t.id == tariff_id) {
        Some(t) => t.versions.clone(),
        None => store.tariff_versions(tariff_id)?,
    };
    stored.iter().map(parse_version).collect()
}

pub(crate) fn builtin_electricity() -> Result<Vec<tariff::Version>> {
    BUILTIN
        .iter()
        .find(|t| t.id == BUILTIN_ELECTRICITY)
        .map_or(Ok(Vec::new()), |t| {
            t.versions.iter().map(parse_version).collect()
        })
}

pub(crate) fn bill_view(bill: tariff::Bill) -> BillView {
    BillView {
        lines: bill
            .lines
            .into_iter()
            .map(|l| BillLineView {
                effective_from: l.effective_from.to_string(),
                tier: l.tier,
                quantity: show(l.quantity, 2),
                price: show(l.price, 2),
                amount: show(l.amount, 0),
            })
            .collect(),
        subtotal: show(bill.subtotal, 0),
        vat_percent: show(bill.vat_percent, 2),
        vat: show(bill.vat, 0),
        total: show(bill.total, 0),
    }
}

/// Tiền điện cho một tháng theo biểu EVN có hiệu lực vào `today`.
pub fn estimate_electricity(kwh: &str, households: &str, today: &str) -> Result<BillView> {
    let kwh = number(kwh, "kwh")?;
    let households = crate::input::whole(households, "households", 1000)?;
    let today = date(today, "today")?;
    monthly(today, kwh, households).map(bill_view)
}

pub(crate) fn monthly(today: Date, kwh: Decimal, households: u32) -> Result<tariff::Bill> {
    tariff::monthly_bill(&builtin_electricity()?, today, kwh, households, 0)
        .ok_or_else(|| error(ErrorCode::InvalidDate, "today"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn builtin_file_is_complete_and_valid() {
        let versions = builtin_electricity().unwrap();
        assert_eq!(versions.len(), 4);
        assert!(versions.is_sorted_by_key(|v| v.effective_from));
        // Mỗi phiên bản phải ghi nguồn.
        let raw: serde_json::Value =
            serde_json::from_str(include_str!("../../../data/tariffs/vn-electricity.json"))
                .unwrap();
        for v in raw["versions"].as_array().unwrap() {
            assert!(v["source"].as_str().unwrap().len() > 20);
        }
    }

    #[test]
    fn estimates_a_month() {
        let bill = estimate_electricity("350", "1", "2026-12-26").unwrap();
        assert_eq!(
            (bill.subtotal.as_str(), bill.total.as_str()),
            ("853100", "921348")
        );
        // VAT trở lại 10% từ 2027: 853.100 × 1,1.
        let bill = estimate_electricity("350", "1", "2027-01-15").unwrap();
        assert_eq!(bill.total, "938410");
        assert_eq!(
            estimate_electricity("", "1", "2026-12-26")
                .unwrap_err()
                .code,
            ErrorCode::Required
        );
    }
}
