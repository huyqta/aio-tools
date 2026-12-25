# 0001. Một lớp UI bằng Flutter

Trạng thái: đã duyệt, 25/12/2026

## Bối cảnh
AIO có rất nhiều màn hình dạng biểu mẫu và được phát triển bởi nhóm rất nhỏ. Android ưu tiên trước, iOS theo sau; desktop là tùy chọn. Máy phát triển là Windows.

## Quyết định
Dùng Flutter cho cả Android và iOS. Dùng `material_ui`, không dùng `package:flutter/material.dart` vì đã lỗi thời từ Flutter 3.50.

## Đánh đổi
- Được: viết và kiểm thử mỗi màn hình một lần; làm được phần lớn việc trên Windows.
- Mất: giao diện iOS không hoàn toàn chuẩn Apple; thêm ngôn ngữ Dart.
- Đã loại: SwiftUI + Compose (hai lớp UI), Compose Multiplatform (cầu nối Rust là bên thứ ba và đi sau UniFFI), React Native (cầu nối tự ghi chưa sẵn sàng cho production), Tauri 2 (WebView).

## Xem lại khi
Widget màn hình chính, AR hoặc Live Activities trở thành tính năng trung tâm.
