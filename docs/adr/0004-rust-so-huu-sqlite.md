# 0004. Rust sở hữu SQLite, chưa mã hóa ở MVP

Trạng thái: đã triển khai, 26/12/2026

- Chỉ Rust mở file DB, qua `rusqlite` với SQLite biên dịch kèm. Dart không dùng thư viện DB riêng.
- Migration là file SQL đánh số, chỉ tiến, không sửa sau khi phát hành. Sao lưu trước khi nâng cấp.
- Mọi bảng dữ liệu người dùng có UUIDv7, `created_at`, `updated_at`, `deleted_at` và số phiên bản bản ghi.
- MVP dựa vào mã hóa và sandbox của hệ điều hành. File export được mã hóa bằng mật khẩu. Xem lại SQLCipher trước khi phát hành module tài chính.

## Bổ sung khi triển khai
- Truy vấn nhỏ chạy đồng bộ từ Dart. Dữ liệu một gia đình chỉ vài nghìn dòng và SQLite chạy ở chế độ WAL với `synchronous = NORMAL`, nên giao diện đơn giản hơn nhiều mà không giật. Sao lưu, khôi phục và xóa sạch chạy ở luồng nền.
- Xóa là xóa mềm. "Xóa toàn bộ dữ liệu" thì xóa thật, dọn file và xóa các bản sao.
- File sao lưu: Argon2id (19 MiB, 2 vòng) sinh khóa, XChaCha20-Poly1305 mã hóa và xác thực. Khôi phục thay toàn bộ dữ liệu trong một transaction và giữ một bản sao trước đó.
- Tắt sao lưu tự động của Android và chuyển dữ liệu sang máy mới, vì cả hai chép dữ liệu ra ngoài mà người dùng không hay.
