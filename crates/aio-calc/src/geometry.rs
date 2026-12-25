//! Diện tích và thể tích. Đầu vào tính bằng mét, đầu ra m² và m³.

use std::f64::consts::PI;

use crate::CalcError;

#[derive(Debug, Clone, Copy)]
pub struct Shape {
    pub id: &'static str,
    pub is_solid: bool,
    /// ID các kích thước, theo thứ tự nhập.
    pub dimensions: &'static [&'static str],
    compute: fn(&[f64]) -> Option<Vec<Measure>>,
}

#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Measure {
    pub id: &'static str,
    pub kind: MeasureKind,
    pub value: f64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum MeasureKind {
    Length,
    Area,
    Volume,
}

use MeasureKind::{Area, Length, Volume};

const fn m(id: &'static str, kind: MeasureKind, value: f64) -> Measure {
    Measure { id, kind, value }
}

pub const SHAPES: &[Shape] = &[
    Shape {
        id: "rectangle",
        is_solid: false,
        dimensions: &["length", "width"],
        compute: |d| {
            Some(vec![
                m("area", Area, d[0] * d[1]),
                m("perimeter", Length, 2.0 * (d[0] + d[1])),
            ])
        },
    },
    Shape {
        id: "triangle",
        is_solid: false,
        dimensions: &["side_a", "side_b", "side_c"],
        compute: |d| {
            // Công thức Heron. Ba cạnh phải thỏa bất đẳng thức tam giác.
            let s = (d[0] + d[1] + d[2]) / 2.0;
            let square = s * (s - d[0]) * (s - d[1]) * (s - d[2]);
            (square > 0.0).then(|| {
                vec![
                    m("area", Area, square.sqrt()),
                    m("perimeter", Length, 2.0 * s),
                ]
            })
        },
    },
    Shape {
        id: "trapezoid",
        is_solid: false,
        dimensions: &["base_a", "base_b", "height"],
        compute: |d| Some(vec![m("area", Area, (d[0] + d[1]) * d[2] / 2.0)]),
    },
    Shape {
        id: "circle",
        is_solid: false,
        dimensions: &["diameter"],
        compute: |d| {
            Some(vec![
                m("area", Area, PI * d[0] * d[0] / 4.0),
                m("perimeter", Length, PI * d[0]),
            ])
        },
    },
    Shape {
        id: "room",
        is_solid: true,
        dimensions: &["length", "width", "height"],
        compute: |d| {
            Some(vec![
                m("floor", Area, d[0] * d[1]),
                m("walls", Area, 2.0 * (d[0] + d[1]) * d[2]),
                m("volume", Volume, d[0] * d[1] * d[2]),
            ])
        },
    },
    Shape {
        id: "box",
        is_solid: true,
        dimensions: &["length", "width", "height"],
        compute: |d| {
            Some(vec![
                m("volume", Volume, d[0] * d[1] * d[2]),
                m(
                    "surface",
                    Area,
                    2.0 * (d[0] * d[1] + d[1] * d[2] + d[0] * d[2]),
                ),
            ])
        },
    },
    Shape {
        id: "cylinder",
        is_solid: true,
        dimensions: &["diameter", "height"],
        compute: |d| {
            let r = d[0] / 2.0;
            Some(vec![
                m("volume", Volume, PI * r * r * d[1]),
                m("surface", Area, 2.0 * PI * r * (r + d[1])),
            ])
        },
    },
    Shape {
        id: "sphere",
        is_solid: true,
        dimensions: &["diameter"],
        compute: |d| {
            let r = d[0] / 2.0;
            Some(vec![
                m("volume", Volume, 4.0 / 3.0 * PI * r * r * r),
                m("surface", Area, 4.0 * PI * r * r),
            ])
        },
    },
];

impl Shape {
    pub fn measure(&self, dimensions: &[f64]) -> Result<Vec<Measure>, CalcError> {
        if dimensions.len() != self.dimensions.len()
            || dimensions.iter().any(|d| !d.is_finite() || *d <= 0.0)
        {
            return Err(CalcError::MustBePositive);
        }
        let measures = (self.compute)(dimensions).ok_or(CalcError::OutOfRange)?;
        if measures.iter().any(|x| !x.value.is_finite()) {
            return Err(CalcError::OutOfRange);
        }
        Ok(measures)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn get(shape: &str, dims: &[f64], measure: &str) -> f64 {
        let shape = SHAPES.iter().find(|s| s.id == shape).unwrap();
        let all = shape.measure(dims).unwrap();
        all.iter().find(|x| x.id == measure).unwrap().value
    }

    #[test]
    fn matches_textbook_values() {
        for (shape, dims, measure, expected) in [
            ("rectangle", &[5.0, 4.0][..], "area", 20.0),
            ("rectangle", &[5.0, 4.0], "perimeter", 18.0),
            ("triangle", &[3.0, 4.0, 5.0], "area", 6.0),
            ("trapezoid", &[6.0, 4.0, 3.0], "area", 15.0),
            ("circle", &[2.0], "area", PI),
            ("room", &[5.0, 4.0, 3.0], "walls", 54.0),
            ("room", &[5.0, 4.0, 3.0], "volume", 60.0),
            ("box", &[1.0, 2.0, 3.0], "surface", 22.0),
            ("cylinder", &[2.0, 1.0], "volume", PI),
            ("sphere", &[2.0], "volume", 4.188_790_204_786_391),
        ] {
            assert!(
                (get(shape, dims, measure) - expected).abs() < 1e-12,
                "{shape} {measure}"
            );
        }
    }

    #[test]
    fn rejects_impossible_shapes() {
        let find = |id| SHAPES.iter().find(|s| s.id == id).unwrap();
        assert_eq!(
            find("triangle").measure(&[1.0, 2.0, 3.0]),
            Err(CalcError::OutOfRange)
        );
        assert_eq!(
            find("circle").measure(&[0.0]),
            Err(CalcError::MustBePositive)
        );
        assert_eq!(find("box").measure(&[1.0]), Err(CalcError::MustBePositive));
        assert_eq!(find("sphere").measure(&[1e200]), Err(CalcError::OutOfRange));
    }
}
