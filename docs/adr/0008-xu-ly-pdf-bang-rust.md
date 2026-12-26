# 0008. Xử lý PDF bằng Rust trên máy

Trạng thái: đã triển khai, 26/12/2026

## Bối cảnh
PRD cần ghép, tách, xoay và nén PDF. PDF thường là hợp đồng, giấy tờ, nên không được gửi đi đâu.

## Quyết định
- Dùng `lopdf` (MIT) trong `aio-app::pdf`. PDFium xử lý được nhiều hơn nhưng thêm khoảng vài MB cho mỗi kiến trúc và là thư viện C++ phải tự cập nhật bản vá.
- **Từ chối file có mật khẩu hoặc bị tác giả giới hạn quyền**, thay vì gỡ giới hạn.
- Giữ hoặc xóa trang thì tạo tài liệu mới và bỏ hẳn các trang không chọn. Nếu chỉ gỡ khỏi danh sách trang, nội dung "đã xóa" vẫn đọc lại được từ file.
- Xoay sửa tại chỗ, nên mục lục và biểu mẫu còn nguyên.
- Nén chỉ thu nhỏ ảnh JPEG màu RGB hoặc xám. Chữ và hình vẽ không đổi. Giảm dưới 10% thì giữ nguyên ảnh.

## Hệ quả
- Khi ghép, giữ hoặc xóa trang, mục lục và ô nhập của biểu mẫu mất. Giao diện nói rõ điều này.
- Chưa xem trước được trang trong ứng dụng.
- Cả file nằm trong bộ nhớ, nên file vài trăm MB có thể không mở được trên máy yếu.
- File mẫu trong `testdata/pdf` do công cụ khác tạo ra. Đặt `AIO_PDF_OUT` để ghi kết quả ra đĩa và kiểm tra lại bằng qpdf hoặc poppler.
