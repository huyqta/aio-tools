# 0007. Khóa ứng dụng và ảnh đính kèm

Trạng thái: đã triển khai, 26/12/2026

## Bối cảnh
Sổ thu chi, hóa đơn và tài sản là dữ liệu riêng tư. PRD yêu cầu khóa sinh trắc học và lưu ảnh hóa đơn.

## Quyết định
- **Khóa** dùng hộp thoại của hệ điều hành: vân tay, khuôn mặt hoặc mã mở máy. Tắt theo mặc định. Hỏi khi mở ứng dụng và khi quay lại sau 30 giây.
- **Khóa là lớp che màn hình, không phải mã hóa.** File SQLite dựa vào sandbox và mã hóa bộ nhớ của Android. Ai có quyền root vẫn đọc được. Mã hóa SQLite sẽ làm tăng kích thước và rủi ro mất dữ liệu khi khóa bị hỏng, nên để lại cho đến khi có đồng bộ.
- Nếu máy đã bỏ khóa màn hình thì ứng dụng tự mở. Giữ khóa lúc đó sẽ làm người dùng mất dữ liệu vĩnh viễn.
- **Ảnh** lưu thành file JPEG tối đa 1600 px ở cạnh dài, đặt cạnh file cơ sở dữ liệu, không nằm trong SQLite. Bảng `attachments` là nguồn sự thật; file không có dòng tương ứng bị dọn khi mở ứng dụng. Ảnh được mã hóa lại nên không còn vị trí chụp.
- Ảnh nằm trong file sao lưu mã hóa.

## Hệ quả
- Nội dung có thể hiện trong danh sách ứng dụng gần đây của Android. Chặn việc này cần `FLAG_SECURE`, đồng nghĩa người dùng không chụp được màn hình.
- File sao lưu lớn lên theo số ảnh, vì toàn bộ được mã hóa trong bộ nhớ.
