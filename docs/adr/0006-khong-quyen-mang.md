# 0006. Ứng dụng không có quyền dùng mạng

Trạng thái: đã triển khai, 26/12/2026

## Bối cảnh
AIO hứa dữ liệu không rời máy. Quét QR và OCR dùng ML Kit với mô hình đóng kèm, chạy hoàn toàn trên máy. Tuy vậy ML Kit tự thêm quyền `INTERNET` để gửi thống kê sử dụng về Google.

## Quyết định
Gỡ `INTERNET` và `ACCESS_NETWORK_STATE` khỏi bản release, đồng thời gỡ kênh gửi thống kê của ML Kit để nó không cố kết nối. Hệ điều hành khi đó bảo đảm lời hứa, thay vì chỉ dựa vào mã của ta. CI chặn mọi APK có quyền mạng.

## Hệ quả
- Đồng bộ, tỷ giá trực tuyến hay AI cloud sau này đều cần một quyết định mới và phải nói rõ với người dùng.
- Biểu giá điện chỉ cập nhật theo bản ứng dụng. Trong lúc chờ, người dùng tự tạo biểu giá riêng.
