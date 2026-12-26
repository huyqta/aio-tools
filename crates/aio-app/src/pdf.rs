//! Ghép, tách, xoay và nén PDF ngay trên máy.

use std::{collections::BTreeSet, io::Cursor};

use image::{
    ImageDecoder, codecs::jpeg::JpegDecoder, codecs::jpeg::JpegEncoder, imageops::FilterType,
};
use lopdf::{Dictionary, Document, Object, ObjectId, Stream, dictionary};

use crate::{
    input::{Result, error, fail},
    model::{ErrorCode, PageAction},
};

/// Các thuộc tính trang có thể nằm ở nút cha trong cây trang.
const INHERITED: [&[u8]; 4] = [b"Resources", b"MediaBox", b"CropBox", b"Rotate"];
const MAX_TREE_DEPTH: usize = 64;
/// A4 theo đơn vị point.
const A4: (f32, f32) = (595.0, 842.0);

fn bad(_: impl std::fmt::Debug) -> crate::model::AppError {
    error(ErrorCode::InvalidFormat, "file")
}

/// File có mật khẩu mở hoặc giới hạn quyền đều bị từ chối: AIO không gỡ giới hạn mà tác giả đặt.
fn open(file: &[u8]) -> Result<Document> {
    let doc = match Document::load_mem(file) {
        Err(lopdf::Error::InvalidPassword) => return fail(ErrorCode::PdfLocked, "file"),
        other => other.map_err(bad)?,
    };
    if doc.is_encrypted() || doc.was_encrypted() {
        return fail(ErrorCode::PdfLocked, "file");
    }
    if doc.get_pages().is_empty() {
        return fail(ErrorCode::InvalidFormat, "file");
    }
    Ok(doc)
}

fn write(mut doc: Document) -> Result<Vec<u8>> {
    doc.prune_objects();
    doc.compress();
    let mut out = Vec::new();
    doc.save_modern(&mut out)
        .map_err(|_| error(ErrorCode::Storage, ""))?;
    Ok(out)
}

pub fn page_count(file: &[u8]) -> Result<u32> {
    Ok(open(file)?.get_pages().len() as u32)
}

/// Giá trị của thuộc tính trang, tìm ngược lên các nút cha.
fn inherited(doc: &Document, page: ObjectId, key: &[u8]) -> Option<Object> {
    let mut node = doc.get_dictionary(page).ok()?;
    for _ in 0..MAX_TREE_DEPTH {
        if let Ok(value) = node.get(key) {
            return Some(value.clone());
        }
        node = doc
            .get_dictionary(node.get(b"Parent").ok()?.as_reference().ok()?)
            .ok()?;
    }
    None
}

/// Đọc "1-3, 5, 8-" thành danh sách trang, giữ nguyên thứ tự đã ghi.
pub fn parse_pages(text: &str, count: u32) -> Result<Vec<u32>> {
    let wrong = || error(ErrorCode::InvalidFormat, "pages");
    let number = |s: &str, empty: u32| -> Result<u32> {
        let s = s.trim();
        let n = if s.is_empty() {
            empty
        } else {
            s.parse().map_err(|_| wrong())?
        };
        if (1..=count).contains(&n) {
            Ok(n)
        } else {
            fail(ErrorCode::OutOfRange, "pages")
        }
    };
    if text.trim().is_empty() {
        return fail(ErrorCode::Required, "pages");
    }
    let mut pages = Vec::new();
    for part in text.split([',', ';']) {
        match part.split_once(['-', '–']) {
            None if part.trim().is_empty() => return Err(wrong()),
            None => pages.push(number(part, 0)?),
            Some((a, b)) if a.trim().is_empty() && b.trim().is_empty() => return Err(wrong()),
            Some((a, b)) => {
                let (a, b) = (number(a, 1)?, number(b, count)?);
                if a > b {
                    return Err(wrong());
                }
                pages.extend(a..=b);
            }
        }
    }
    Ok(pages)
}

pub fn edit(file: &[u8], action: PageAction, pages: &str) -> Result<Vec<u8>> {
    let mut doc = open(file)?;
    let all = doc.get_pages();
    let chosen = parse_pages(pages, all.len() as u32)?;
    let turn = match action {
        PageAction::Keep => return assemble(vec![(doc, chosen)]),
        PageAction::Remove => {
            let kept: Vec<u32> = all.into_keys().filter(|p| !chosen.contains(p)).collect();
            if kept.is_empty() {
                return fail(ErrorCode::NoPages, "pages");
            }
            return assemble(vec![(doc, kept)]);
        }
        PageAction::RotateRight => 90,
        PageAction::HalfTurn => 180,
        PageAction::RotateLeft => 270,
    };
    // Xoay chỉ đổi một thuộc tính, nên sửa tại chỗ để giữ mục lục và biểu mẫu.
    for number in BTreeSet::from_iter(chosen) {
        let Some(&id) = all.get(&number) else {
            continue;
        };
        let old = inherited(&doc, id, b"Rotate")
            .and_then(|r| r.as_i64().ok())
            .unwrap_or(0);
        doc.get_dictionary_mut(id)
            .map_err(bad)?
            .set("Rotate", (old + turn).rem_euclid(360));
    }
    write(doc)
}

pub fn merge(files: &[Vec<u8>]) -> Result<Vec<u8>> {
    if files.len() < 2 {
        return fail(ErrorCode::Required, "file");
    }
    let parts = files
        .iter()
        .map(|f| {
            let doc = open(f)?;
            let pages = doc.get_pages().into_keys().collect();
            Ok((doc, pages))
        })
        .collect::<Result<_>>()?;
    assemble(parts)
}

/// Tạo tài liệu mới từ các trang đã chọn. Mục lục và phần tương tác của biểu mẫu không được
/// mang theo; nội dung nhìn thấy trên trang thì giữ nguyên.
fn assemble(parts: Vec<(Document, Vec<u32>)>) -> Result<Vec<u8>> {
    let mut out = Document::with_version("1.7");
    let root = out.new_object_id();
    let mut kids: Vec<Object> = Vec::new();
    for (mut doc, chosen) in parts {
        doc.renumber_objects_with(out.max_id + 1);
        let pages = doc.get_pages();
        let mut used = BTreeSet::new();
        let mut ready = Vec::new();
        for number in chosen {
            let id = *pages.get(&number).ok_or_else(|| bad("page"))?;
            // Một trang được chọn hai lần thì lần sau cần đối tượng trang riêng.
            let copy = !used.insert(id);
            let mut page = doc.get_dictionary(id).map_err(bad)?.clone();
            for key in INHERITED {
                if let Some(value) = inherited(&doc, id, key) {
                    page.set(key, value);
                }
            }
            page.set("Parent", root);
            page.remove(b"StructParents");
            page.remove(b"B");
            ready.push((id, copy, page));
        }
        detach_form_fields(&mut doc);
        // Bỏ hẳn các trang không chọn: một liên kết trỏ tới chúng cũng đủ giữ nội dung
        // "đã xóa" nằm lại trong file.
        for id in pages.values() {
            doc.objects.remove(id);
        }
        out.max_id = doc.max_id;
        out.objects.extend(doc.objects);
        for (id, copy, page) in ready {
            let id = if copy { out.new_object_id() } else { id };
            out.objects.insert(id, page.into());
            kids.push(id.into());
        }
    }
    let count = kids.len() as i64;
    out.objects.insert(
        root,
        dictionary! { "Type" => "Pages", "Kids" => kids, "Count" => count }.into(),
    );
    let catalog = out.add_object(dictionary! { "Type" => "Catalog", "Pages" => root });
    out.trailer.set("Root", catalog);
    write(out)
}

/// Ô biểu mẫu trỏ về trường cha, và trường cha giữ giá trị của ô ở các trang khác.
fn detach_form_fields(doc: &mut Document) {
    for object in doc.objects.values_mut() {
        if let Ok(dict) = object.as_dict_mut()
            && dict
                .get(b"Subtype")
                .and_then(Object::as_name)
                .is_ok_and(|n| n == b"Widget")
        {
            dict.remove(b"Parent");
        }
    }
}

/// Mỗi ảnh JPEG một trang A4, dọc hoặc ngang theo ảnh.
pub fn from_images(images: &[Vec<u8>]) -> Result<Vec<u8>> {
    if images.is_empty() {
        return fail(ErrorCode::Required, "file");
    }
    let mut doc = Document::with_version("1.7");
    let root = doc.new_object_id();
    let mut kids: Vec<Object> = Vec::new();
    for jpeg in images {
        let decoder = JpegDecoder::new(Cursor::new(jpeg)).map_err(bad)?;
        let (width, height) = decoder.dimensions();
        let space = match decoder.color_type().channel_count() {
            1 => "DeviceGray",
            3 => "DeviceRGB",
            _ => return fail(ErrorCode::InvalidFormat, "file"),
        };
        let (page_w, page_h) = if width > height { (A4.1, A4.0) } else { A4 };
        let scale = (page_w / width as f32).min(page_h / height as f32);
        let (w, h) = (width as f32 * scale, height as f32 * scale);
        let image = doc.add_object(
            Stream::new(
                dictionary! {
                    "Type" => "XObject", "Subtype" => "Image",
                    "Width" => i64::from(width), "Height" => i64::from(height),
                    "ColorSpace" => space, "BitsPerComponent" => 8, "Filter" => "DCTDecode",
                },
                jpeg.clone(),
            )
            .with_compression(false),
        );
        let draw = format!(
            "q {w} 0 0 {h} {} {} cm /Im0 Do Q",
            (page_w - w) / 2.0,
            (page_h - h) / 2.0
        );
        let content = doc.add_object(Stream::new(Dictionary::new(), draw.into_bytes()));
        let page = doc.add_object(dictionary! {
            "Type" => "Page", "Parent" => root,
            "MediaBox" => vec![0.into(), 0.into(), page_w.into(), page_h.into()],
            "Resources" => dictionary! { "XObject" => dictionary! { "Im0" => image } },
            "Contents" => content,
        });
        kids.push(page.into());
    }
    let count = kids.len() as i64;
    doc.objects.insert(
        root,
        dictionary! { "Type" => "Pages", "Kids" => kids, "Count" => count }.into(),
    );
    let catalog = doc.add_object(dictionary! { "Type" => "Catalog", "Pages" => root });
    doc.trailer.set("Root", catalog);
    write(doc)
}

/// Thu nhỏ và nén lại ảnh JPEG trong file; chữ và hình vẽ giữ nguyên.
pub fn compress(file: &[u8], longest_side: u32, quality: u8) -> Result<Vec<u8>> {
    let mut doc = open(file)?;
    let ids: Vec<ObjectId> = doc.objects.keys().copied().collect();
    for id in ids {
        let Ok(stream) = doc.get_object(id).and_then(Object::as_stream) else {
            continue;
        };
        let Some((jpeg, width, height)) = shrink(&doc, stream, longest_side, quality) else {
            continue;
        };
        if let Ok(stream) = doc.get_object_mut(id).and_then(Object::as_stream_mut) {
            stream.dict.set("Width", i64::from(width));
            stream.dict.set("Height", i64::from(height));
            stream.dict.set("Filter", "DCTDecode");
            stream.dict.remove(b"DecodeParms");
            stream.set_content(jpeg);
        }
    }
    let out = write(doc)?;
    if out.len() >= file.len() {
        return fail(ErrorCode::AlreadySmall, "file");
    }
    Ok(out)
}

/// `None` khi không phải ảnh JPEG thường, hoặc nén lại không nhỏ hơn đáng kể.
fn shrink(
    doc: &Document,
    stream: &Stream,
    longest_side: u32,
    quality: u8,
) -> Option<(Vec<u8>, u32, u32)> {
    let dict = &stream.dict;
    if dict.get(b"Subtype").ok()?.as_name().ok()? != b"Image"
        || stream.filters().ok()? != [b"DCTDecode"]
        // Mặt nạ theo màu cần đúng từng giá trị điểm ảnh.
        || dict.get(b"Mask").is_ok_and(|m| m.as_array().is_ok())
    {
        return None;
    }
    let channels = channels(doc, dict.get_deref(b"ColorSpace", doc).ok()?)?;
    let decoder = JpegDecoder::new(Cursor::new(&stream.content)).ok()?;
    if decoder.color_type().channel_count() != channels {
        return None;
    }
    let image = image::DynamicImage::from_decoder(decoder).ok()?;
    let image = if image.width().max(image.height()) > longest_side {
        image.resize(longest_side, longest_side, FilterType::Triangle)
    } else {
        image
    };
    let mut jpeg = Vec::new();
    image
        .write_with_encoder(JpegEncoder::new_with_quality(&mut jpeg, quality))
        .ok()?;
    // Mỗi lần nén lại đều mất chất lượng, nên chỉ đổi khi giảm được ít nhất 10%.
    (jpeg.len() * 10 < stream.content.len() * 9).then(|| (jpeg, image.width(), image.height()))
}

/// Số kênh màu nếu là không gian màu xám hoặc RGB. CMYK và bảng màu thì bỏ qua, vì nén lại
/// sẽ sai màu.
fn channels(doc: &Document, space: &Object) -> Option<u8> {
    let count = |name: &[u8]| match name {
        b"DeviceGray" | b"CalGray" => Some(1),
        b"DeviceRGB" | b"CalRGB" => Some(3),
        _ => None,
    };
    if let Ok(name) = space.as_name() {
        return count(name);
    }
    let parts = space.as_array().ok()?;
    let name = parts.first()?.as_name().ok()?;
    if name != b"ICCBased" {
        return count(name);
    }
    let profile = doc.dereference(parts.get(1)?).ok()?.1.as_stream().ok()?;
    match profile.dict.get(b"N").ok()?.as_i64().ok()? {
        1 => Some(1),
        3 => Some(3),
        _ => None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use proptest::prelude::*;

    const THREE: &[u8] = include_bytes!("../../../testdata/pdf/three-pages.pdf");
    const INHERITED_PDF: &[u8] = include_bytes!("../../../testdata/pdf/inherited.pdf");
    const LOCKED: &[u8] = include_bytes!("../../../testdata/pdf/locked.pdf");
    const RESTRICTED: &[u8] = include_bytes!("../../../testdata/pdf/restricted.pdf");
    const SCAN: &[u8] = include_bytes!("../../../testdata/pdf/scan.pdf");
    const PHOTO: &[u8] = include_bytes!("../../../testdata/pdf/photo.jpg");

    /// Số in trên mỗi trang, theo thứ tự trang.
    fn labels(file: &[u8]) -> Vec<char> {
        let doc = Document::load_mem(file).unwrap();
        doc.page_iter()
            .map(|p| {
                let text = String::from_utf8_lossy(&doc.get_page_content(p)).into_owned();
                let at = text.find("PAGE-").unwrap() + 5;
                text[at..].chars().next().unwrap()
            })
            .collect()
    }

    fn all_content(file: &[u8]) -> String {
        let mut doc = Document::load_mem(file).unwrap();
        doc.decompress();
        doc.objects
            .values()
            .map(|o| match o {
                Object::Stream(s) => String::from_utf8_lossy(&s.content).into_owned(),
                other => format!("{other:?}"),
            })
            .collect()
    }

    fn rotations(file: &[u8]) -> Vec<i64> {
        let doc = Document::load_mem(file).unwrap();
        doc.page_iter()
            .map(|p| inherited(&doc, p, b"Rotate").map_or(0, |r| r.as_i64().unwrap()))
            .collect()
    }

    #[test]
    fn page_ranges() {
        assert_eq!(parse_pages("1-3, 5, 8-", 9).unwrap(), [1, 2, 3, 5, 8, 9]);
        assert_eq!(parse_pages("3,1", 3).unwrap(), [3, 1]);
        assert_eq!(parse_pages("-2", 3).unwrap(), [1, 2]);
        for bad in ["", "0", "4", "3-1", "a", "1,,2", "-", "1-2-3"] {
            assert!(parse_pages(bad, 3).is_err(), "{bad}");
        }
    }

    #[test]
    fn keeps_reorders_and_repeats_pages() {
        assert_eq!(
            labels(&edit(THREE, PageAction::Keep, "3,1,3").unwrap()),
            ['3', '1', '3']
        );
        assert_eq!(
            labels(&edit(THREE, PageAction::Remove, "2").unwrap()),
            ['1', '3']
        );
        let none = edit(THREE, PageAction::Remove, "1-").unwrap_err();
        assert_eq!(none.code, ErrorCode::NoPages);
    }

    #[test]
    fn removed_pages_are_really_gone() {
        // Trang 1 có liên kết tới trang 3.
        let out = edit(THREE, PageAction::Keep, "1").unwrap();
        let content = all_content(&out);
        assert!(content.contains("PAGE-1"));
        assert!(!content.contains("PAGE-3") && !content.contains("PAGE-2"));
    }

    #[test]
    fn merges_and_keeps_inherited_attributes() {
        let out = merge(&[THREE.to_vec(), INHERITED_PDF.to_vec()]).unwrap();
        assert_eq!(labels(&out), ['1', '2', '3', '1', '2', '3']);
        assert_eq!(rotations(&out), [0, 0, 0, 90, 90, 90]);
        let doc = Document::load_mem(&out).unwrap();
        assert!(
            doc.page_iter()
                .all(|p| inherited(&doc, p, b"MediaBox").is_some())
        );
        assert!(merge(&[THREE.to_vec()]).is_err());
    }

    #[test]
    fn rotates_from_the_current_angle() {
        let out = edit(INHERITED_PDF, PageAction::RotateLeft, "2").unwrap();
        assert_eq!(rotations(&out), [90, 0, 90]);
        assert_eq!(labels(&out), ['1', '2', '3']);
        // Xoay không làm mất mục lục.
        assert!(all_content(&edit(THREE, PageAction::HalfTurn, "1").unwrap()).contains("Outline"));
    }

    #[test]
    fn refuses_protected_and_broken_files() {
        for file in [LOCKED, RESTRICTED] {
            assert_eq!(page_count(file).unwrap_err().code, ErrorCode::PdfLocked);
        }
        assert_eq!(
            page_count(b"hello").unwrap_err().code,
            ErrorCode::InvalidFormat
        );
        assert_eq!(page_count(b"").unwrap_err().code, ErrorCode::InvalidFormat);
    }

    #[test]
    fn compresses_scans_but_not_text() {
        let out = compress(SCAN, 1200, 60).unwrap();
        assert!(out.len() * 2 < SCAN.len(), "{} {}", out.len(), SCAN.len());
        let doc = Document::load_mem(&out).unwrap();
        let page = doc.page_iter().next().unwrap();
        let images = doc.get_page_images(page).unwrap();
        assert_eq!((images[0].width, images[0].height), (900, 1200));
        // Nén lần hai không giảm được nữa.
        let again = compress(&out, 1200, 60).map_err(|e| e.code);
        assert!(matches!(again, Err(ErrorCode::AlreadySmall)));
    }

    #[test]
    fn makes_a_pdf_from_photos() {
        let out = from_images(&[PHOTO.to_vec(), PHOTO.to_vec()]).unwrap();
        assert_eq!(page_count(&out).unwrap(), 2);
        assert!(from_images(&[b"khong phai anh".to_vec()]).is_err());
        assert!(from_images(&[]).is_err());
    }

    /// Ghi kết quả ra đĩa để kiểm tra bằng qpdf và poppler:
    /// `AIO_PDF_OUT=/tmp/pdf cargo test -p aio-app write_samples`
    #[test]
    fn write_samples() {
        let Ok(dir) = std::env::var("AIO_PDF_OUT") else {
            return;
        };
        for (name, bytes) in [
            (
                "merged",
                merge(&[THREE.to_vec(), INHERITED_PDF.to_vec(), SCAN.to_vec()]).unwrap(),
            ),
            ("kept", edit(THREE, PageAction::Keep, "3,1,3").unwrap()),
            (
                "rotated",
                edit(INHERITED_PDF, PageAction::RotateRight, "1").unwrap(),
            ),
            ("compressed", compress(SCAN, 1200, 60).unwrap()),
            ("images", from_images(&[PHOTO.to_vec()]).unwrap()),
        ] {
            std::fs::write(format!("{dir}/{name}.pdf"), bytes).unwrap();
        }
    }

    proptest! {
        #![proptest_config(ProptestConfig::with_cases(64))]
        #[test]
        fn damaged_files_never_panic(at in 0..THREE.len(), byte: u8, cut in 0..THREE.len()) {
            let mut file = THREE.to_vec();
            file[at] = byte;
            let _ = edit(&file, PageAction::Remove, "2");
            let _ = page_count(&file[..cut]);
        }
    }
}
