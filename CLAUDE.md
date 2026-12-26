# Quy tắc làm việc trong repository này

Đọc `docs/adr/` trước khi thay đổi kiến trúc. `docs/PRD.md` là tài liệu gốc; khi PRD và ADR khác nhau, theo ADR.

## Phạm vi
Đã có: danh mục và tìm kiếm, các công cụ tính toán, đổi đơn vị, theo dõi điện nước, tài sản và bảo trì, thu chi có hạn mức và khoản định kỳ, xe cộ, thực phẩm và mua sắm, công cụ văn bản/dữ liệu/ảnh/PDF/CSV, ảnh đính kèm, khóa ứng dụng, QR, OCR chỉ số công tơ, sao lưu mã hóa. Chưa làm và cần chủ dự án quyết định trước: gia đình, đồng bộ, AI. Không thêm công cụ khác khi chưa được yêu cầu. Android trước; build iOS chỉ chạy khi bấm tay.

## Kiến trúc
- `aio-ffi` → `aio-app` → `aio-store` và `aio-calc`. Không có chiều ngược; `aio-calc` không biết `aio-store`.
- `aio-calc` là hàm thuần. Chỉ `aio-store` mở SQLite. `aio-ffi` chỉ gọi tiếp.
- `aio-app::model` và `aio-store::records` được bộ sinh cầu nối đọc: chỉ đặt struct và enum không mang dữ liệu.
- Lỗi là `AppError { code, field }`; `field` trùng với ID ô nhập ở Dart.
- Rust không gọi API hệ điều hành và không chứa câu chữ hiển thị.
- Dart không tính lại kết quả nghiệp vụ.

## Bắt buộc
- Không sửa tay `app/lib/bridge/` và `crates/aio-ffi/src/frb_generated.rs`.
- Không `unwrap`/`expect`/`panic!` ngoài test. Không đặt `panic = "abort"`.
- Câu chữ nằm trong file ARB, đủ cả vi và en.
- Công thức mới phải có ví dụ đối chiếu từ nguồn ngoài, ghi rõ nguồn.
- Không ghi cứng biểu giá, tỷ giá, thuế trong mã. Biểu giá nằm ở `data/tariffs/`, có ngày hiệu lực và nguồn.
- Migration đã phát hành thì không sửa; thêm file mới. Trước khi thêm, tạo file mẫu của schema cũ bằng `cargo run -p aio-store --example fixture`. ID công cụ, đơn vị, danh mục cũng không đổi.
- Ứng dụng không có quyền mạng. `tools/check_apk.sh` sẽ chặn nếu một plugin thêm vào.
- Dữ liệu OCR luôn phải qua bước người dùng chọn và lưu.
- Không để nút bấm chưa có hành vi.
- Không tuyên bố test đạt nếu chưa chạy.

## Trước khi báo hoàn thành
```
cargo fmt --all --check && cargo clippy --workspace --all-targets -- -D warnings && cargo test --workspace
cd app && flutter analyze && flutter test
```
