# AIO

Bộ công cụ cá nhân và gia đình cho Android và iOS. Chạy offline, không cần tài khoản.

Tiếng Việt và tiếng Anh, theo ngôn ngữ của máy. Ứng dụng không có quyền dùng mạng.

| Nhóm | Công cụ |
|---|---|
| Nhà cửa | Theo dõi điện, theo dõi nước, tài sản và bảo hành, bảo trì định kỳ, xe cộ, thực phẩm và hạn dùng, danh sách mua sắm |
| Tiền bạc | Thu chi và hạn mức, khoản định kỳ, tính tiền điện, khoản vay, lãi kép, so sánh giá, giá sau giảm, chia hóa đơn |
| Tính toán | Điện năng thiết bị, ngày, múi giờ, diện tích, thể tích, chi phí chuyến đi, định luật Ohm, định lượng món ăn |
| Đổi đơn vị | 9 đại lượng |
| Quét và tạo mã | Quét QR kèm lịch sử tùy chọn, tạo QR, lấy chữ từ ảnh |
| Ảnh, văn bản và dữ liệu | Thu nhỏ và nén ảnh, ghép/tách/xoay/nén PDF, ảnh thành PDF, xem CSV, xử lý văn bản, mật khẩu, JSON, regex, Base64, SHA, UUID, Unix timestamp |

## Cấu trúc

| Thư mục | Vai trò |
|---|---|
| `crates/aio-calc` | Công thức thuần |
| `crates/aio-store` | SQLite, migration, sao lưu mã hóa |
| `crates/aio-app` | Use case: kiểm tra đầu vào, gọi công thức, tính kỳ, nhắc việc, tìm kiếm |
| `crates/aio-ffi` | Cầu nối sang Flutter |
| `app` | Ứng dụng Flutter |
| `data/tariffs` | Biểu giá điện, kèm ngày hiệu lực và nguồn |
| `testdata/vectors` | Ví dụ đối chiếu cho công thức |
| `testdata/db` | File dữ liệu của mỗi schema đã phát hành, để test nâng cấp |
| `testdata/pdf` | PDF mẫu do công cụ khác tạo |
| `docs/adr` | Các quyết định kiến trúc |

## Chuẩn bị máy (Windows)

1. [Rust qua rustup](https://rustup.rs) và Visual Studio Build Tools với thành phần "Desktop development with C++".
2. [Flutter 3.50.4](https://docs.flutter.dev/install).
3. [Android Studio](https://developer.android.com/studio), sau đó chạy `flutter doctor --android-licenses`.
4. Trong `crates/aio-ffi`, chạy `rustup toolchain install`. Lệnh này cài đúng phiên bản Rust và các target.

Build iOS cần macOS với Xcode 26 trở lên. Không có Mac thì dùng workflow iOS trên GitHub Actions.

## Chạy

```
cd app
flutter pub get
flutter run
```

Lần đầu mất vài phút vì Rust được biên dịch tự động.

## Kiểm tra

```
cargo test --workspace
cargo clippy --workspace --all-targets -- -D warnings
cd app
flutter analyze
flutter test
flutter test integration_test   # cần thiết bị hoặc emulator
```

`flutter test` chạy qua thư viện Rust thật, không dùng bản giả.

## Khi sửa API trong `crates/aio-ffi/src/api`

```
cargo install flutter_rust_bridge_codegen@2.13.0 --locked
cd app
flutter_rust_bridge_codegen generate
```

## Khi giá điện hoặc VAT thay đổi

Thêm một mục vào cuối `versions` trong `data/tariffs/vn-electricity.json`, ghi rõ văn bản nguồn. Không sửa mục cũ, vì các kỳ cũ vẫn tính theo giá cũ. Sau đó sửa số phiên bản trong test `builtin_file_is_complete_and_valid`.

Mục 01/01/2027 giả định VAT trở lại 10% vì tới 26/12/2026 chưa có văn bản gia hạn mức 8%. **Cần xem lại nếu Quốc hội gia hạn.**

## Kiểm tra trên thiết bị

GitHub Actions build APK cho mỗi thay đổi ở `main`, kiểm tra căn chỉnh 16 KB và quyền, rồi mở app, chạy bộ test thiết bị ở chế độ release và thử khóa ứng dụng bằng hộp thoại thật trên Android 15. Tải APK ở mục Artifacts, tên `aio-android`.

## Trước khi phát hành

- Chốt application ID. Hiện là `io.github.huyqta.aio`; không đổi được sau khi lên cửa hàng.
- Tạo khóa ký Android riêng và giữ ngoài repository. `test-signing.keystore` là khóa công khai, chỉ để bản thử nghiệm cài đè được lên nhau.
- Viết chính sách quyền riêng tư và khai báo dữ liệu trên Google Play.
