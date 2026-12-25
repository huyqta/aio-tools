# AIO

Bộ công cụ cá nhân và gia đình cho Android và iOS. Chạy offline, không cần tài khoản.

Hiện có: **Đổi đơn vị** (9 đại lượng, tiếng Việt và tiếng Anh).

## Cấu trúc

| Thư mục | Vai trò |
|---|---|
| `crates/aio-calc` | Công thức thuần |
| `crates/aio-app` | Use case: kiểm tra đầu vào, gọi công thức, định dạng kết quả |
| `crates/aio-ffi` | Cầu nối sang Flutter |
| `app` | Ứng dụng Flutter |
| `testdata/vectors` | Ví dụ đối chiếu cho công thức |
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

## Trước khi phát hành

- Chốt application ID. Hiện là `io.github.huyqta.aio`; không đổi được sau khi lên cửa hàng.
- Tạo khóa ký Android. Bản release hiện ký bằng khóa debug, chỉ dùng để thử.
- Thay icon mặc định của Flutter.
