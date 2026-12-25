//! Sổ thu chi. Mọi số liệu do người dùng nhập; ứng dụng không kết nối ngân hàng.

use aio_store::{
    Store,
    records::{Category, Transaction},
};

use crate::{
    input::{Result, date, fail, name},
    meters::csv_row,
    model::{CategoryTotal, CategoryView, ErrorCode, MonthSummary},
};

pub(crate) const MAX_AMOUNT: i64 = 1_000_000_000_000;

/// (ID, là khoản thu). ID được lưu trong dữ liệu, không đổi sau khi phát hành.
const BUILTIN: &[(&str, bool)] = &[
    ("food", false),
    ("transport", false),
    ("home", false),
    ("utilities", false),
    ("health", false),
    ("education", false),
    ("shopping", false),
    ("leisure", false),
    ("other_expense", false),
    ("salary", true),
    ("other_income", true),
];

pub fn categories(store: &Store) -> Result<Vec<CategoryView>> {
    let builtin = BUILTIN.iter().map(|&(id, is_income)| CategoryView {
        id: id.to_owned(),
        name: String::new(),
        is_income,
        is_builtin: true,
    });
    let custom = store.list::<Category>()?;
    let custom = custom.into_iter().map(|c| CategoryView {
        id: c.id,
        name: c.name,
        is_income: c.is_income,
        is_builtin: false,
    });
    Ok(builtin.chain(custom).collect())
}

pub fn save_category(store: &Store, category: &Category) -> Result<String> {
    Ok(store.save(&Category {
        name: name(&category.name, "name")?,
        ..category.clone()
    })?)
}

pub fn delete_category(store: &Store, id: &str) -> Result<()> {
    let used = store.query::<Transaction>("category_id = ?", &[&id])?;
    if !used.is_empty() {
        return fail(ErrorCode::InUse, "");
    }
    Ok(store.delete::<Category>(id)?)
}

pub fn save_transaction(store: &Store, transaction: &Transaction) -> Result<String> {
    if transaction.amount <= 0 {
        return fail(ErrorCode::MustBePositive, "amount");
    }
    if transaction.amount > MAX_AMOUNT {
        return fail(ErrorCode::OutOfRange, "amount");
    }
    let day = date(&transaction.happened_on, "happened_on")?;
    if !categories(store)?
        .iter()
        .any(|c| c.id == transaction.category_id && c.is_income == transaction.is_income)
    {
        return fail(ErrorCode::Required, "category");
    }
    Ok(store.save(&Transaction {
        happened_on: day.to_string(),
        note: transaction.note.trim().to_owned(),
        ..transaction.clone()
    })?)
}

pub fn delete_transaction(store: &Store, id: &str) -> Result<()> {
    Ok(store.delete::<Transaction>(id)?)
}

/// `month` có dạng `YYYY-MM`.
pub fn month_summary(store: &Store, month: &str) -> Result<MonthSummary> {
    let first = date(&format!("{month}-01"), "month")?;
    let last = first.last_of_month();
    let mut transactions = store.query::<Transaction>(
        "happened_on BETWEEN ? AND ?",
        &[&first.to_string(), &last.to_string()],
    )?;
    transactions.sort_by(|a, b| (&b.happened_on, &b.id).cmp(&(&a.happened_on, &a.id)));
    let mut by_category: Vec<CategoryTotal> = Vec::new();
    for t in &transactions {
        match by_category
            .iter_mut()
            .find(|c| c.category_id == t.category_id)
        {
            Some(total) => total.amount += t.amount,
            None => by_category.push(CategoryTotal {
                category_id: t.category_id.clone(),
                is_income: t.is_income,
                amount: t.amount,
            }),
        }
    }
    by_category.sort_by_key(|c| std::cmp::Reverse(c.amount));
    let sum = |income: bool| {
        transactions
            .iter()
            .filter(|t| t.is_income == income)
            .map(|t| t.amount)
            .sum()
    };
    Ok(MonthSummary {
        income: sum(true),
        expense: sum(false),
        by_category,
        transactions,
    })
}

/// Toàn bộ sổ. `labels` là tên đã dịch cho từng ID danh mục có sẵn.
pub fn export_csv(
    store: &Store,
    headers: &[String],
    labels: &[(String, String)],
) -> Result<String> {
    let categories = categories(store)?;
    let label = |id: &str| {
        let custom = categories.iter().find(|c| c.id == id && !c.is_builtin);
        let builtin = labels.iter().find(|(key, _)| key == id);
        custom
            .map(|c| c.name.clone())
            .or_else(|| builtin.map(|(_, text)| text.clone()))
            .unwrap_or_else(|| id.to_owned())
    };
    let mut all = store.list::<Transaction>()?;
    all.sort_by(|a, b| (&a.happened_on, &a.id).cmp(&(&b.happened_on, &b.id)));
    let mut csv = String::from("\u{feff}");
    csv.push_str(&csv_row(headers.iter().map(String::as_str)));
    for t in &all {
        let amount = if t.is_income { t.amount } else { -t.amount };
        csv.push_str(&csv_row([
            t.happened_on.as_str(),
            &label(&t.category_id),
            &amount.to_string(),
            &t.note,
        ]));
    }
    Ok(csv)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn entry(amount: i64, category: &str, is_income: bool, day: &str) -> Transaction {
        Transaction {
            id: String::new(),
            is_income,
            amount,
            category_id: category.into(),
            happened_on: day.into(),
            note: "=chợ".into(),
        }
    }

    #[test]
    fn summarises_one_month() {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        for t in [
            entry(50_000, "food", false, "2026-12-01"),
            entry(70_000, "food", false, "2026-12-31"),
            entry(200_000, "home", false, "2026-12-15"),
            entry(10_000_000, "salary", true, "2026-12-05"),
            entry(1, "food", false, "2026-11-30"),
        ] {
            save_transaction(&store, &t).unwrap();
        }
        let s = month_summary(&store, "2026-12").unwrap();
        assert_eq!((s.income, s.expense), (10_000_000, 320_000));
        let order: Vec<&str> = s
            .by_category
            .iter()
            .map(|c| c.category_id.as_str())
            .collect();
        assert_eq!(order, ["salary", "home", "food"]);
        assert_eq!(s.transactions[0].happened_on, "2026-12-31");
        let csv = export_csv(
            &store,
            &["Ngày".into()],
            &[("food".into(), "Ăn uống".into())],
        )
        .unwrap();
        assert!(csv.contains("2026-11-30,Ăn uống,-1,'=chợ\r\n"));
    }

    #[test]
    fn validates_amount_and_category() {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        let code = |t: Transaction| save_transaction(&store, &t).unwrap_err().code;
        assert_eq!(
            code(entry(0, "food", false, "2026-12-01")),
            ErrorCode::MustBePositive
        );
        // Danh mục thu không dùng được cho khoản chi.
        assert_eq!(
            code(entry(1, "salary", false, "2026-12-01")),
            ErrorCode::Required
        );
        let custom = save_category(
            &store,
            &Category {
                id: String::new(),
                name: "Thú cưng".into(),
                is_income: false,
            },
        )
        .unwrap();
        save_transaction(&store, &entry(1, &custom, false, "2026-12-01")).unwrap();
        assert_eq!(
            delete_category(&store, &custom).unwrap_err().code,
            ErrorCode::InUse
        );
    }
}
