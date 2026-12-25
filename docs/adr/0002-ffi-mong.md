# 0002. flutter_rust_bridge với một lớp FFI mỏng

Trạng thái: đã duyệt, 25/12/2026

## Quyết định
- `aio-ffi` là crate duy nhất biết đến `flutter_rust_bridge`. Nó chỉ chuyển kiểu dữ liệu.
- Kiểu dữ liệu lấy thẳng từ `aio-app::model` và `aio-store::records`, không khai báo lại. Lỗi là struct gồm mã và ô nhập. Không truyền JSON tự do.
- Biên dịch bằng build hook (`app/hook/build.dart`), không dùng Cargokit.
- Phiên bản bridge ghim cứng ở cả Rust, Dart và CI.

## Panic
Đường chạy có đầu vào người dùng không được panic; clippy chặn `unwrap`, `expect`, `panic!`. Nếu vẫn có lỗi lập trình, bridge biến panic thành `PanicException` phía Dart. Vì vậy **không được đặt `panic = "abort"`**.

Đã thử bằng một hàm cố ý panic trong bản release:

| Môi trường | Kết quả |
|---|---|
| `flutter test` trên Linux | Thành exception, app chạy tiếp |
| App release Linux desktop | **Sập.** `libflutter_linux_gtk.so` xuất ký hiệu `_Unwind_RaiseException` trùng với libgcc |
| App release Linux, nạp trước libgcc | Thành exception, app chạy tiếp |
| Android, iOS | Chưa thử |

Linux desktop không phải nền tảng đích. Với Android, `tools/check_apk.sh` kiểm tra unwinder đã nằm sẵn trong thư viện. Vẫn cần thử panic trên thiết bị Android thật trước khi coi rủi ro này đã đóng.

## Lối thoát
Nếu flutter_rust_bridge ngừng bảo trì, chỉ cần viết lại `aio-ffi`.
