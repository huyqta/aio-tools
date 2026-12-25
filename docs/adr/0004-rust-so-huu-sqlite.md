# 0004. Rust sở hữu SQLite, chưa mã hóa ở MVP

Trạng thái: đã duyệt, chưa triển khai, 25/12/2026

- Chỉ Rust mở file DB, qua `rusqlite` với SQLite biên dịch kèm. Dart không dùng thư viện DB riêng.
- Migration là file SQL đánh số, chỉ tiến, không sửa sau khi phát hành. Sao lưu trước khi nâng cấp.
- Mọi bảng dữ liệu người dùng có UUIDv7, `created_at`, `updated_at`, `deleted_at` và số phiên bản bản ghi.
- MVP dựa vào mã hóa và sandbox của hệ điều hành. File export được mã hóa bằng mật khẩu. Xem lại SQLCipher trước khi phát hành module tài chính.

Crate `aio-store` được tạo khi có chức năng đầu tiên cần lưu dữ liệu.
