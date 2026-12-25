# Quy tắc làm việc trong repository này

Đọc `docs/adr/` trước khi thay đổi kiến trúc. `docs/PRD.md` là tài liệu gốc; khi PRD và ADR khác nhau, theo ADR.

## Phạm vi MVP
Một workflow (Theo dõi điện) và sáu công cụ: đổi đơn vị, ngày, diện tích/thể tích, điện năng thiết bị, khoản vay/lãi kép, so sánh giá. Không thêm công cụ khác khi chưa được yêu cầu. Android trước, iOS sau.

## Kiến trúc
- `aio-ffi` → `aio-app` → `aio-calc`. Không có chiều ngược.
- `aio-calc` là hàm thuần. `aio-ffi` chỉ chuyển kiểu dữ liệu.
- Rust không gọi API hệ điều hành và không chứa câu chữ hiển thị.
- Dart không tính lại kết quả nghiệp vụ.

## Bắt buộc
- Không sửa tay `app/lib/bridge/` và `crates/aio-ffi/src/frb_generated.rs`.
- Không `unwrap`/`expect`/`panic!` ngoài test. Không đặt `panic = "abort"`.
- Câu chữ nằm trong file ARB, đủ cả vi và en.
- Công thức mới phải có ví dụ đối chiếu từ nguồn ngoài, ghi rõ nguồn.
- Không ghi cứng biểu giá, tỷ giá, thuế.
- Không để nút bấm chưa có hành vi.
- Không tuyên bố test đạt nếu chưa chạy.

## Trước khi báo hoàn thành
```
cargo fmt --all --check && cargo clippy --workspace --all-targets -- -D warnings && cargo test --workspace
cd app && flutter analyze && flutter test
```
