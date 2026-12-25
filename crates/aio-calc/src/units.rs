//! Đổi đơn vị đo.
//!
//! Mỗi đơn vị được mô tả bằng phép biến đổi về đơn vị gốc của đại lượng:
//! `gốc = (giá_trị + offset) * factor`. `offset` chỉ khác 0 ở nhiệt độ.
//!
//! ID (`"foot"`, `"sao_bac_bo"`...) là định danh ổn định, được lưu vào dữ liệu người dùng.
//! Không đổi tên hay tái sử dụng ID sau khi phát hành.

/// Một đơn vị đo.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Unit {
    pub id: &'static str,
    /// Ký hiệu dùng chung cho mọi ngôn ngữ. Tên đầy đủ nằm ở lớp hiển thị.
    pub symbol: &'static str,
    factor: f64,
    offset: f64,
}

/// Một đại lượng và các đơn vị của nó, theo thứ tự hiển thị.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Quantity {
    pub id: &'static str,
    /// Đại lượng có ý nghĩa với giá trị âm hay không. Chiều dài thì không, nhiệt độ thì có.
    pub allows_negative: bool,
    pub units: &'static [Unit],
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum UnitError {
    UnknownUnit,
    /// Hai đơn vị không cùng đại lượng, ví dụ mét và kilôgam.
    IncompatibleUnits,
    /// NaN, vô cực, hoặc kết quả vượt khả năng biểu diễn.
    OutOfRange,
    NegativeNotAllowed,
    BelowAbsoluteZero,
}

const fn u(id: &'static str, symbol: &'static str, factor: f64) -> Unit {
    Unit {
        id,
        symbol,
        factor,
        offset: 0.0,
    }
}

const fn affine(id: &'static str, symbol: &'static str, factor: f64, offset: f64) -> Unit {
    Unit {
        id,
        symbol,
        factor,
        offset,
    }
}

const FOOT: f64 = 0.3048; // Đúng theo định nghĩa quốc tế 1959.
const INCH: f64 = 0.0254;
const POUND: f64 = 0.453_592_37;
const US_GALLON: f64 = 3.785_411_784; // lít
const GRAVITY: f64 = 9.806_65;

/// Tất cả đại lượng được hỗ trợ.
pub const QUANTITIES: &[Quantity] = &[
    Quantity {
        id: "length",
        allows_negative: false,
        units: &[
            u("millimeter", "mm", 0.001),
            u("centimeter", "cm", 0.01),
            u("meter", "m", 1.0),
            u("kilometer", "km", 1000.0),
            u("inch", "in", INCH),
            u("foot", "ft", FOOT),
            u("yard", "yd", 3.0 * FOOT),
            u("mile", "mi", 5280.0 * FOOT),
            u("nautical_mile", "nmi", 1852.0),
        ],
    },
    Quantity {
        id: "mass",
        allows_negative: false,
        units: &[
            u("milligram", "mg", 1e-6),
            u("gram", "g", 0.001),
            u("kilogram", "kg", 1.0),
            u("tonne", "t", 1000.0),
            u("ounce", "oz", POUND / 16.0),
            u("pound", "lb", POUND),
            u("chi_vang", "chỉ", 0.00375),
            u("luong_vang", "lượng", 0.0375),
        ],
    },
    Quantity {
        id: "area",
        allows_negative: false,
        units: &[
            u("square_centimeter", "cm²", 1e-4),
            u("square_meter", "m²", 1.0),
            u("hectare", "ha", 10_000.0),
            u("square_kilometer", "km²", 1e6),
            u("square_foot", "ft²", FOOT * FOOT),
            u("acre", "ac", 43_560.0 * FOOT * FOOT),
            u("sao_bac_bo", "sào", 360.0),
        ],
    },
    Quantity {
        id: "volume",
        allows_negative: false,
        // Đơn vị gốc: lít.
        units: &[
            u("milliliter", "ml", 0.001),
            u("liter", "l", 1.0),
            u("cubic_meter", "m³", 1000.0),
            u("us_teaspoon", "tsp", US_GALLON / 768.0),
            u("us_tablespoon", "tbsp", US_GALLON / 256.0),
            u("us_fluid_ounce", "fl oz", US_GALLON / 128.0),
            u("us_cup", "cup", US_GALLON / 16.0),
            u("us_gallon", "gal", US_GALLON),
            u("cubic_foot", "ft³", 1000.0 * FOOT * FOOT * FOOT),
        ],
    },
    Quantity {
        id: "temperature",
        allows_negative: true,
        // Đơn vị gốc: kelvin.
        units: &[
            affine("celsius", "°C", 1.0, 273.15),
            affine("fahrenheit", "°F", 5.0 / 9.0, 459.67),
            affine("kelvin", "K", 1.0, 0.0),
        ],
    },
    Quantity {
        id: "pressure",
        allows_negative: true, // Áp suất tương đối có thể âm.
        units: &[
            u("pascal", "Pa", 1.0),
            u("kilopascal", "kPa", 1000.0),
            u("megapascal", "MPa", 1e6),
            u("bar", "bar", 1e5),
            u("atmosphere", "atm", 101_325.0),
            u("psi", "psi", POUND * GRAVITY / (INCH * INCH)),
            u("mmhg", "mmHg", 133.322_387_415),
        ],
    },
    Quantity {
        id: "speed",
        allows_negative: true, // Dấu biểu thị chiều.
        units: &[
            u("meter_per_second", "m/s", 1.0),
            u("kilometer_per_hour", "km/h", 1.0 / 3.6),
            u("mile_per_hour", "mph", 5280.0 * FOOT / 3600.0),
            u("foot_per_second", "ft/s", FOOT),
            u("knot", "kn", 1852.0 / 3600.0),
        ],
    },
    Quantity {
        id: "energy",
        allows_negative: true,
        units: &[
            u("joule", "J", 1.0),
            u("kilojoule", "kJ", 1000.0),
            u("watt_hour", "Wh", 3600.0),
            u("kilowatt_hour", "kWh", 3.6e6),
            u("calorie", "cal", 4.184), // Calo nhiệt hóa học.
            u("kilocalorie", "kcal", 4184.0),
            u("btu", "BTU", 1_055.055_852_62), // BTU theo bảng hơi quốc tế (IT).
        ],
    },
    Quantity {
        id: "data",
        allows_negative: false,
        // Đơn vị gốc: byte. kB/MB/GB/TB hệ 1000 (SI), KiB/MiB/GiB/TiB hệ 1024 (IEC).
        units: &[
            u("bit", "bit", 0.125),
            u("byte", "B", 1.0),
            u("kilobyte", "kB", 1e3),
            u("megabyte", "MB", 1e6),
            u("gigabyte", "GB", 1e9),
            u("terabyte", "TB", 1e12),
            u("kibibyte", "KiB", 1024.0),
            u("mebibyte", "MiB", 1_048_576.0),
            u("gibibyte", "GiB", 1_073_741_824.0),
            u("tebibyte", "TiB", 1_099_511_627_776.0),
        ],
    },
];

/// Tìm đơn vị theo ID, kèm đại lượng chứa nó.
pub fn find(unit_id: &str) -> Option<(&'static Quantity, &'static Unit)> {
    QUANTITIES
        .iter()
        .find_map(|q| q.units.iter().find(|x| x.id == unit_id).map(|x| (q, x)))
}

/// Đổi `value` từ đơn vị `from` sang `to`.
pub fn convert(value: f64, from: &str, to: &str) -> Result<f64, UnitError> {
    let (from_q, from_u) = find(from).ok_or(UnitError::UnknownUnit)?;
    let (to_q, to_u) = find(to).ok_or(UnitError::UnknownUnit)?;
    if from_q.id != to_q.id {
        return Err(UnitError::IncompatibleUnits);
    }
    if !value.is_finite() {
        return Err(UnitError::OutOfRange);
    }
    if value < 0.0 && !from_q.allows_negative {
        return Err(UnitError::NegativeNotAllowed);
    }

    let base = (value + from_u.offset) * from_u.factor;
    if from_q.id == "temperature" && base < 0.0 {
        return Err(UnitError::BelowAbsoluteZero);
    }
    // Cùng đơn vị: trả nguyên giá trị để không sinh sai số làm tròn.
    if from_u.id == to_u.id {
        return Ok(value);
    }

    let result = base / to_u.factor - to_u.offset;
    if result.is_finite() {
        Ok(result)
    } else {
        Err(UnitError::OutOfRange)
    }
}
