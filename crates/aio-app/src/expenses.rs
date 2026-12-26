//! Sổ thu chi. Mọi số liệu do người dùng nhập; ứng dụng không kết nối ngân hàng.

use aio_calc::dates;
use aio_store::{
    Store,
    records::{Attachment, Budget, Category, Recurring, Transaction},
};

use jiff::civil::Date;

use crate::{
    input::{Result, calc_error, date, error, fail, name},
    meters::csv_row,
    model::{CategoryTotal, CategoryView, ErrorCode, MonthSummary, RecurringList, RecurringView},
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
        budget: None,
    });
    let custom = store.list::<Category>()?;
    let custom = custom.into_iter().map(|c| CategoryView {
        id: c.id,
        name: c.name,
        is_income: c.is_income,
        is_builtin: false,
        budget: None,
    });
    let mut all: Vec<CategoryView> = builtin.chain(custom).collect();
    for budget in store.list::<Budget>()? {
        if let Some(category) = all.iter_mut().find(|c| c.id == budget.category_id) {
            category.budget = Some(budget.amount);
        }
    }
    Ok(all)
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
    if !store
        .query::<Recurring>("category_id = ?", &[&id])?
        .is_empty()
    {
        return fail(ErrorCode::InUse, "");
    }
    store.atomically(|store| {
        store.delete_where::<Budget>("category_id", id)?;
        Ok(store.delete::<Category>(id)?)
    })
}

fn check_amount(amount: i64) -> Result<()> {
    match amount {
        ..=0 => fail(ErrorCode::MustBePositive, "amount"),
        MAX_AMOUNT.. => fail(ErrorCode::OutOfRange, "amount"),
        _ => Ok(()),
    }
}

fn check_category(store: &Store, id: &str, is_income: bool) -> Result<()> {
    if categories(store)?
        .iter()
        .any(|c| c.id == id && c.is_income == is_income)
    {
        Ok(())
    } else {
        fail(ErrorCode::Required, "category")
    }
}

pub fn save_transaction(store: &Store, transaction: &Transaction) -> Result<String> {
    check_amount(transaction.amount)?;
    let day = date(&transaction.happened_on, "happened_on")?;
    check_category(store, &transaction.category_id, transaction.is_income)?;
    Ok(store.save(&Transaction {
        happened_on: day.to_string(),
        note: transaction.note.trim().to_owned(),
        ..transaction.clone()
    })?)
}

pub fn delete_transaction(store: &Store, id: &str) -> Result<()> {
    store.delete::<Transaction>(id)?;
    store.delete_where::<Attachment>("owner_id", id)?;
    Ok(store.sweep_photos()?)
}

/// Đặt hạn mức tháng cho một danh mục chi. `None` là bỏ hạn mức.
pub fn set_budget(store: &Store, category_id: &str, amount: Option<i64>) -> Result<()> {
    if let Some(amount) = amount {
        check_amount(amount)?;
        check_category(store, category_id, false)?;
    }
    store.atomically(|store| {
        store.delete_where::<Budget>("category_id", category_id)?;
        if let Some(amount) = amount {
            store.save(&Budget {
                id: String::new(),
                category_id: category_id.to_owned(),
                amount,
            })?;
        }
        Ok(())
    })
}

/// Ngày của kỳ chưa xử lý gần nhất.
pub(crate) fn next_due(r: &Recurring) -> Result<Date> {
    let months = i32::try_from(u64::from(r.handled) * u64::from(r.every_months))
        .map_err(|_| error(ErrorCode::OutOfRange, "next_on"))?;
    dates::add(date(&r.start_on, "next_on")?, 0, months, 0).map_err(|e| calc_error(e, "next_on"))
}

pub fn list_recurring(store: &Store, today: &str) -> Result<RecurringList> {
    let today = date(today, "today")?;
    let all = store.list::<Recurring>()?;
    let monthly_expense = all
        .iter()
        .filter(|r| !r.is_income)
        .map(|r| (r.amount + i64::from(r.every_months) / 2) / i64::from(r.every_months))
        .sum();
    let mut items = all
        .into_iter()
        .map(|recurring| {
            let next = next_due(&recurring)?;
            Ok(RecurringView {
                next_on: next.to_string(),
                days_left: dates::days_between(today, next),
                recurring,
            })
        })
        .collect::<Result<Vec<_>>>()?;
    items.sort_by(|a, b| a.next_on.cmp(&b.next_on));
    Ok(RecurringList {
        items,
        monthly_expense,
    })
}

/// Lưu khoản định kỳ. `next_on` là ngày của kỳ tới mà người dùng thấy và sửa; `start_on` và
/// `handled` do core quản lý.
pub fn save_recurring(store: &Store, recurring: &Recurring, next_on: &str) -> Result<String> {
    check_amount(recurring.amount)?;
    check_category(store, &recurring.category_id, recurring.is_income)?;
    if !(1..=120).contains(&recurring.every_months) {
        return fail(ErrorCode::OutOfRange, "every_months");
    }
    let next = date(next_on, "next_on")?.to_string();
    let mut saved = Recurring {
        note: name(&recurring.note, "note")?,
        start_on: next.clone(),
        handled: 0,
        ..recurring.clone()
    };
    if !recurring.id.is_empty() {
        let old: Recurring = store.get(&recurring.id)?;
        // Không đổi lịch thì giữ mốc cũ, để khoản ngày 31 không bị kéo về ngày 28.
        if old.every_months == recurring.every_months && next_due(&old)?.to_string() == next {
            saved.start_on = old.start_on;
            saved.handled = old.handled;
        }
    }
    Ok(store.save(&saved)?)
}

/// Xử lý kỳ đang chờ: ghi vào sổ hoặc bỏ qua, rồi chuyển sang kỳ sau.
pub fn settle_recurring(store: &Store, id: &str, record: bool) -> Result<()> {
    let mut recurring: Recurring = store.get(id)?;
    let due = next_due(&recurring)?;
    store.atomically(|store| {
        if record {
            store.save(&Transaction {
                id: String::new(),
                is_income: recurring.is_income,
                amount: recurring.amount,
                category_id: recurring.category_id.clone(),
                happened_on: due.to_string(),
                note: recurring.note.clone(),
            })?;
        }
        recurring.handled += 1;
        store.save(&recurring)?;
        Ok(())
    })
}

pub fn delete_recurring(store: &Store, id: &str) -> Result<()> {
    Ok(store.delete::<Recurring>(id)?)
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
                budget: None,
            }),
        }
    }
    // Danh mục có hạn mức vẫn hiện dù chưa chi, để thấy còn bao nhiêu.
    for budget in store.list::<Budget>()? {
        match by_category
            .iter_mut()
            .find(|c| c.category_id == budget.category_id)
        {
            Some(total) => total.budget = Some(budget.amount),
            None => by_category.push(CategoryTotal {
                category_id: budget.category_id,
                is_income: false,
                amount: 0,
                budget: Some(budget.amount),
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

    #[test]
    fn budgets_show_even_before_spending() {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        set_budget(&store, "food", Some(3_000_000)).unwrap();
        set_budget(&store, "food", Some(2_000_000)).unwrap();
        save_transaction(&store, &entry(50_000, "home", false, "2026-12-01")).unwrap();
        let s = month_summary(&store, "2026-12").unwrap();
        let food = s
            .by_category
            .iter()
            .find(|c| c.category_id == "food")
            .unwrap();
        assert_eq!((food.amount, food.budget), (0, Some(2_000_000)));
        set_budget(&store, "food", None).unwrap();
        assert_eq!(
            month_summary(&store, "2026-12").unwrap().by_category.len(),
            1
        );
        assert!(set_budget(&store, "salary", Some(1)).is_err());
    }

    #[test]
    fn recurring_keeps_its_day_and_records_each_period_once() {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        let mut rent = Recurring {
            id: String::new(),
            is_income: false,
            amount: 5_000_000,
            category_id: "home".into(),
            note: "Tiền nhà".into(),
            start_on: String::new(),
            every_months: 1,
            handled: 0,
        };
        rent.id = save_recurring(&store, &rent, "2026-12-31").unwrap();
        let next = || {
            list_recurring(&store, "2026-12-26").unwrap().items[0]
                .next_on
                .clone()
        };
        settle_recurring(&store, &rent.id, true).unwrap();
        settle_recurring(&store, &rent.id, false).unwrap();
        assert_eq!(next(), "2027-02-28");
        // Sửa số tiền mà không đổi lịch: kỳ sau vẫn là ngày 31.
        rent.amount = 6_000_000;
        save_recurring(&store, &rent, "2027-02-28").unwrap();
        settle_recurring(&store, &rent.id, true).unwrap();
        assert_eq!(next(), "2027-03-31");
        let days: Vec<String> = store
            .list::<Transaction>()
            .unwrap()
            .into_iter()
            .map(|t| t.happened_on)
            .collect();
        assert_eq!(days, ["2026-12-31", "2027-02-28"]);

        let yearly = Recurring {
            id: String::new(),
            every_months: 12,
            amount: 1_200_000,
            ..rent
        };
        save_recurring(&store, &yearly, "2027-01-01").unwrap();
        assert_eq!(
            list_recurring(&store, "2026-12-26")
                .unwrap()
                .monthly_expense,
            6_100_000
        );
    }
}
