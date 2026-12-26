//! Xử lý file. Mọi hàm chạy ở luồng nền vì file có thể lớn.

use aio_app::{csv_view, model::*, pdf};

pub fn pdf_page_count(file: Vec<u8>) -> Result<u32, AppError> {
    pdf::page_count(&file)
}

pub fn edit_pdf(file: Vec<u8>, action: PageAction, pages: String) -> Result<Vec<u8>, AppError> {
    pdf::edit(&file, action, &pages)
}

pub fn merge_pdfs(files: Vec<Vec<u8>>) -> Result<Vec<u8>, AppError> {
    pdf::merge(&files)
}

/// `images` là các ảnh JPEG đã xoay đúng chiều.
pub fn images_to_pdf(images: Vec<Vec<u8>>) -> Result<Vec<u8>, AppError> {
    pdf::from_images(&images)
}

pub fn compress_pdf(file: Vec<u8>, longest_side: u32, quality: u8) -> Result<Vec<u8>, AppError> {
    pdf::compress(&file, longest_side, quality)
}

pub fn read_csv(
    file: Vec<u8>,
    query: String,
    sort_by: Option<u32>,
    descending: bool,
) -> Result<CsvTable, AppError> {
    csv_view::read(&file, &query, sort_by, descending)
}
