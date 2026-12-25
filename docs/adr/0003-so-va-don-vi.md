# 0003. Biểu diễn số, tiền và đơn vị đo

Trạng thái: đã duyệt, 25/12/2026

- **Qua FFI:** số thập phân đi dạng chuỗi chuẩn (`-1234.5`). Dart chuyển từ định dạng người dùng; Rust kiểm tra lại toàn bộ.
- **Đo lường:** tính bằng `f64`, kết quả làm tròn 12 chữ số có nghĩa. Số nguyên dưới 10^15 giữ đủ chữ số (1 TiB = 1099511627776 byte).
- **Tiền** (khi có module tài chính): số nguyên theo đơn vị nhỏ nhất kèm mã tiền tệ. Đơn giá dùng số thập phân chính xác. Không dùng `f64`.
- **Lưu trữ:** giữ giá trị và đơn vị người dùng đã nhập; giá trị quy đổi chỉ là cột dẫn xuất.
- **ID đơn vị** là định danh ổn định, không đổi hay tái sử dụng sau khi phát hành.

Ô nhập tiếng Việt: `1.500` là 1500, `1,5` là 1,5, và `1.5` cũng được hiểu là 1,5 vì không thể là phân nhóm hàng nghìn. Màn hình luôn nhắc lại số đã hiểu.
