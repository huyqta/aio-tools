//! Ánh xạ giữa bản ghi và bảng SQLite.

use rusqlite::{
    Row, ToSql,
    types::{Assign, FromSql, FromSqlError, FromSqlResult, ValueRef},
};

use crate::records::*;

macro_rules! text_enum {
    ($type:ident { $($variant:ident = $text:literal),+ }) => {
        impl ToSql for $type {
            fn to_sql(&self, to: Assign) -> rusqlite::Result<()> {
                match self { $(Self::$variant => $text),+ }.to_sql(to)
            }
        }
        impl FromSql for $type {
            fn column_result(value: ValueRef<'_>) -> FromSqlResult<Self> {
                match value.as_str()? { $($text => Ok(Self::$variant),)+ _ => Err(FromSqlError::InvalidType) }
            }
        }
    };
}
text_enum!(Utility { Electricity = "electricity", Water = "water" });
text_enum!(ReadingSource { Manual = "manual", Ocr = "ocr" });
text_enum!(VehicleEnergy { Petrol = "petrol", Diesel = "diesel", Electric = "electric" });
text_enum!(FoodPlace { Fridge = "fridge", Freezer = "freezer", Pantry = "pantry" });
text_enum!(FoodOutcome { Eaten = "eaten", Wasted = "wasted" });

/// Bản ghi có thể thêm, sửa, xóa, liệt kê qua `Store`.
pub trait Entity: Sized {
    const TABLE: &'static str;
    /// Cột đầu tiên luôn là `id`.
    const COLUMNS: &'static [&'static str];
    fn id(&self) -> &str;
    fn params(&self) -> Vec<&dyn ToSql>;
    fn from_row(row: &Row<'_>) -> rusqlite::Result<Self>;
}

macro_rules! entity {
    ($type:ident in $table:literal: $($field:ident),+) => {
        impl Entity for $type {
            const TABLE: &'static str = $table;
            const COLUMNS: &'static [&'static str] = &[$(stringify!($field)),+];
            fn id(&self) -> &str {
                &self.id
            }
            fn params(&self) -> Vec<&dyn ToSql> {
                vec![$(&self.$field),+]
            }
            fn from_row(row: &Row<'_>) -> rusqlite::Result<Self> {
                Ok(Self { $($field: row.get(stringify!($field))?),+ })
            }
        }
    };
}

entity!(Meter in "meters": id, utility, name, tariff_id, households, remind_day);
entity!(Reading in "readings": id, meter_id, read_on, value, is_start, source, note);
entity!(Tariff in "tariffs": id, name, utility);
entity!(Asset in "assets": id, name, category, location, brand, model, serial, supplier, purchased_on, price, warranty_until, note);
entity!(MaintenanceTask in "maintenance_tasks": id, asset_id, name, every_months, next_on, note);
entity!(ServiceLog in "service_logs": id, asset_id, task_id, title, done_on, cost, provider, note);
entity!(Category in "categories": id, name, is_income);
entity!(Transaction in "transactions": id, is_income, amount, category_id, happened_on, note);
entity!(Attachment in "attachments": id, owner_id);
entity!(Budget in "budgets": id, category_id, amount);
entity!(Recurring in "recurring": id, is_income, amount, category_id, note, start_on, every_months, handled);
entity!(Vehicle in "vehicles": id, asset_id, plate, energy, inspection_until, insurance_until);
entity!(FuelLog in "fuel_logs": id, vehicle_id, filled_on, odometer, quantity, cost, is_full);
entity!(FoodItem in "food_items": id, name, place, quantity, expires_on, outcome, finished_on);
entity!(ShoppingItem in "shopping_items": id, name, quantity, is_done);
entity!(Scan in "scans": id, content, scanned_at);
entity!(TariffVersionRow in "tariff_versions": id, tariff_id, effective_from, vat_percent, tiers);

/// Dạng lưu trong bảng: danh sách bậc nằm trong một cột JSON.
pub(crate) struct TariffVersionRow {
    id: String,
    tariff_id: String,
    effective_from: String,
    vat_percent: String,
    tiers: String,
}

impl TariffVersion {
    pub(crate) fn to_row(&self) -> serde_json::Result<TariffVersionRow> {
        Ok(TariffVersionRow {
            id: self.id.clone(),
            tariff_id: self.tariff_id.clone(),
            effective_from: self.effective_from.clone(),
            vat_percent: self.vat_percent.clone(),
            tiers: serde_json::to_string(&self.tiers)?,
        })
    }

    pub(crate) fn from_stored(row: TariffVersionRow) -> serde_json::Result<Self> {
        Ok(Self {
            tiers: serde_json::from_str(&row.tiers)?,
            id: row.id,
            tariff_id: row.tariff_id,
            effective_from: row.effective_from,
            vat_percent: row.vat_percent,
        })
    }
}
