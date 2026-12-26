//! Thực phẩm trong nhà, danh sách mua sắm và định lượng công thức nấu ăn.

use std::sync::LazyLock;

use aio_calc::dates;
use aio_store::{
    Store,
    records::{FoodItem, FoodOutcome, ShoppingItem},
};
use rust_decimal::Decimal;

use crate::{
    input::{Result, date, name, positive, show},
    model::{FoodList, FoodView},
};

const STATS_DAYS: i64 = 30;

pub fn list(store: &Store, today: &str) -> Result<FoodList> {
    let today = date(today, "today")?;
    let mut result = FoodList {
        items: Vec::new(),
        eaten: 0,
        wasted: 0,
    };
    for item in store.list::<FoodItem>()? {
        match (item.outcome, &item.finished_on) {
            (None, _) => {
                let expires = date(&item.expires_on, "expires_on")?;
                result.items.push(FoodView {
                    days_left: dates::days_between(today, expires),
                    item,
                });
            }
            (Some(outcome), Some(day))
                if dates::days_between(date(day, "finished_on")?, today) < STATS_DAYS =>
            {
                match outcome {
                    FoodOutcome::Eaten => result.eaten += 1,
                    FoodOutcome::Wasted => result.wasted += 1,
                }
            }
            _ => {}
        }
    }
    result.items.sort_by(|a, b| {
        (&a.item.expires_on, &a.item.name).cmp(&(&b.item.expires_on, &b.item.name))
    });
    Ok(result)
}

pub fn save(store: &Store, item: &FoodItem) -> Result<String> {
    Ok(store.save(&FoodItem {
        name: name(&item.name, "name")?,
        quantity: item.quantity.trim().to_owned(),
        expires_on: date(&item.expires_on, "expires_on")?.to_string(),
        ..item.clone()
    })?)
}

/// Đánh dấu đã dùng hoặc đã bỏ. `None` để hoàn tác.
pub fn finish(store: &Store, id: &str, outcome: Option<FoodOutcome>, today: &str) -> Result<()> {
    let mut item: FoodItem = store.get(id)?;
    item.outcome = outcome;
    item.finished_on = outcome
        .map(|_| date(today, "today"))
        .transpose()?
        .map(|d| d.to_string());
    store.save(&item)?;
    Ok(())
}

pub fn delete(store: &Store, id: &str) -> Result<()> {
    Ok(store.delete::<FoodItem>(id)?)
}

/// Món chưa mua trước, theo thứ tự đã thêm.
pub fn shopping(store: &Store) -> Result<Vec<ShoppingItem>> {
    let mut items = store.list::<ShoppingItem>()?;
    items.sort_by_key(|i| i.is_done);
    Ok(items)
}

pub fn save_shopping(store: &Store, item: &ShoppingItem) -> Result<String> {
    Ok(store.save(&ShoppingItem {
        name: name(&item.name, "name")?,
        quantity: item.quantity.trim().to_owned(),
        ..item.clone()
    })?)
}

pub fn delete_shopping(store: &Store, id: &str) -> Result<()> {
    Ok(store.delete::<ShoppingItem>(id)?)
}

pub fn clear_bought(store: &Store) -> Result<()> {
    store.atomically(|store| {
        for item in store.query::<ShoppingItem>("is_done", &[])? {
            store.delete::<ShoppingItem>(&item.id)?;
        }
        Ok(())
    })
}

/// Đổi định lượng của công thức từ `servings` sang `wanted` người. Mỗi dòng một nguyên liệu;
/// số ở đầu dòng được nhân, phần còn lại giữ nguyên. Hiểu "1/2", "1 1/2", "0,5" và "2-3".
pub fn scale_recipe(
    text: &str,
    servings: &str,
    wanted: &str,
    decimal_comma: bool,
) -> Result<String> {
    let ratio = positive(wanted, "wanted")? / positive(servings, "servings")?;
    let lines: Vec<String> = text
        .lines()
        .map(|line| scale_line(line, ratio, decimal_comma).unwrap_or_else(|| line.to_owned()))
        .collect();
    Ok(lines.join("\n"))
}

fn scale_line(line: &str, ratio: Decimal, decimal_comma: bool) -> Option<String> {
    let body = line.trim_start_matches(|c: char| c.is_whitespace() || "-*•".contains(c));
    let indent = &line[..line.len() - body.len()];
    let (first, rest) = quantity(body)?;
    let write = |n: Decimal| {
        let text = show(n * ratio, 2);
        if decimal_comma {
            text.replace('.', ",")
        } else {
            text
        }
    };
    // Khoảng "2-3 quả": nhân cả hai đầu.
    if let Some(after) = rest.trim_start().strip_prefix(['-', '–'])
        && let Some((second, tail)) = quantity(after.trim_start())
    {
        return Some(format!("{indent}{}-{}{tail}", write(first), write(second)));
    }
    Some(format!("{indent}{}{rest}", write(first)))
}

static FRACTIONS: LazyLock<[(char, Decimal); 5]> = LazyLock::new(|| {
    let part = |a: i64, b: i64| Decimal::from(a) / Decimal::from(b);
    [
        ('½', part(1, 2)),
        ('¼', part(1, 4)),
        ('¾', part(3, 4)),
        ('⅓', part(1, 3)),
        ('⅔', part(2, 3)),
    ]
});

/// Số ở đầu chuỗi và phần còn lại.
fn quantity(text: &str) -> Option<(Decimal, &str)> {
    if let Some((value, rest)) = fraction(text) {
        return Some((value, rest));
    }
    let end = text
        .find(|c: char| !(c.is_ascii_digit() || c == ',' || c == '.'))
        .unwrap_or(text.len());
    // Dấu phẩy hoặc chấm cuối cùng là dấu câu, không thuộc về số.
    let number = text[..end].trim_end_matches([',', '.']);
    let value: Decimal = number.replace(',', ".").parse().ok()?;
    let rest = &text[number.len()..];
    // "1 1/2" và "1½" là hỗn số.
    if !number.contains([',', '.'])
        && let Some((extra, tail)) = fraction(rest.trim_start())
    {
        return Some((value + extra, tail));
    }
    Some((value, rest))
}

fn fraction(text: &str) -> Option<(Decimal, &str)> {
    let first = text.chars().next()?;
    if let Some((_, value)) = FRACTIONS.iter().find(|(c, _)| *c == first) {
        return Some((*value, &text[first.len_utf8()..]));
    }
    let digits = |s: &str| s.find(|c: char| !c.is_ascii_digit()).unwrap_or(s.len());
    let top_end = digits(text);
    let after = text[top_end..].strip_prefix('/')?;
    let bottom_end = digits(after);
    let top: Decimal = text[..top_end].parse().ok()?;
    let bottom: Decimal = after[..bottom_end].parse().ok()?;
    Some((top.checked_div(bottom)?, &after[bottom_end..]))
}

#[cfg(test)]
mod tests {
    use super::*;
    use aio_store::records::FoodPlace;
    use proptest::prelude::*;

    #[test]
    fn scales_common_ways_to_write_amounts() {
        let vi = |line: &str| scale_recipe(line, "4", "6", true).unwrap();
        for (line, expected) in [
            ("200 g thịt bò", "300 g thịt bò"),
            ("200g thịt", "300g thịt"),
            ("0,5 kg gạo", "0,75 kg gạo"),
            ("1/2 thìa muối", "0,75 thìa muối"),
            ("1 1/2 chén nước", "2,25 chén nước"),
            ("1½ chén nước", "2,25 chén nước"),
            ("2-3 quả trứng", "3-4,5 quả trứng"),
            ("- 4 củ hành", "- 6 củ hành"),
            ("Muối, tiêu vừa đủ", "Muối, tiêu vừa đủ"),
            ("Ướp 30 phút", "Ướp 30 phút"),
            ("", ""),
        ] {
            assert_eq!(vi(line), expected);
        }
        assert_eq!(
            scale_recipe("1.5 cups\n2 eggs", "2", "1", false).unwrap(),
            "0.75 cups\n1 eggs"
        );
        assert!(scale_recipe("1", "0", "1", false).is_err());
    }

    proptest! {
        #[test]
        fn scaling_never_panics(text in "[0-9/ ,.½⅔–-]{0,20}.{0,10}") {
            let _ = scale_recipe(&text, "3", "7", true);
        }
    }

    #[test]
    fn tracks_expiry_and_waste() {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        let add = |name: &str, day: &str| {
            let item = FoodItem {
                id: String::new(),
                name: name.into(),
                place: FoodPlace::Fridge,
                quantity: String::new(),
                expires_on: day.into(),
                outcome: None,
                finished_on: None,
            };
            save(&store, &item).unwrap()
        };
        let milk = add("Sữa", "2026-12-28");
        let ham = add("Giăm bông", "2026-12-25");
        let days: Vec<i64> = list(&store, "2026-12-26")
            .unwrap()
            .items
            .iter()
            .map(|i| i.days_left)
            .collect();
        assert_eq!(days, [-1, 2]);
        finish(&store, &milk, Some(FoodOutcome::Eaten), "2026-12-26").unwrap();
        finish(&store, &ham, Some(FoodOutcome::Wasted), "2026-12-26").unwrap();
        let l = list(&store, "2026-12-26").unwrap();
        assert_eq!((l.items.len(), l.eaten, l.wasted), (0, 1, 1));
        assert_eq!(list(&store, "2027-02-01").unwrap().wasted, 0);
        finish(&store, &milk, None, "2026-12-26").unwrap();
        assert_eq!(list(&store, "2026-12-26").unwrap().items.len(), 1);
    }

    #[test]
    fn shopping_puts_bought_items_last() {
        let dir = tempfile::tempdir().unwrap();
        let store = Store::open(&dir.path().join("aio.db")).unwrap();
        for (n, done) in [("Gạo", true), ("Trứng", false)] {
            let item = ShoppingItem {
                id: String::new(),
                name: n.into(),
                quantity: String::new(),
                is_done: done,
            };
            save_shopping(&store, &item).unwrap();
        }
        assert_eq!(shopping(&store).unwrap()[0].name, "Trứng");
        clear_bought(&store).unwrap();
        assert_eq!(shopping(&store).unwrap().len(), 1);
    }
}
