# Theo dõi điện, nước

**Nghiệp vụ:** ghi chỉ số theo ngày; ứng dụng tính lượng dùng, tiền, so với kỳ trước và nhắc ngày ghi.

**Cách tính một kỳ** (giữa hai lần ghi, không tính ngày ghi sau)
1. Lượng dùng là hiệu hai chỉ số. Lần ghi đánh dấu "Công tơ mới" bắt đầu chuỗi mới.
2. Kỳ dài gần một tháng (lệch không quá 3 ngày) dùng đủ định mức từng bậc. Kỳ dài hoặc ngắn hơn thì định mức chia theo số ngày.
3. Kỳ vắt qua ngày đổi giá: lượng dùng và định mức chia theo số ngày của từng đợt giá.
4. Số hộ nhân định mức. VAT theo ngày cuối cùng của kỳ.

**Căn cứ:** Điều 12 Thông tư 60/2025/TT-BCT, trường hợp không có dữ liệu đo xa. Mức lệch 3 ngày và cách chọn VAT là giả định của ứng dụng. Hóa đơn thật có thể khác, nhất là khi điện lực có dữ liệu đo xa.

**Cảnh báo bất thường:** trung bình ngày cao hơn 30% so với trung bình tối đa 3 kỳ trước, cần ít nhất 2 kỳ.

**OCR:** ảnh chụp được đọc trên máy rồi xóa. Kết quả chỉ là danh sách gợi ý; người dùng phải chọn và bấm lưu. Đã kiểm tra với ảnh chữ in, chưa kiểm tra với công tơ thật.

**Kiểm chứng:** ví dụ 350 kWh, 250 kWh và 300 kWh cho 2 hộ lấy từ nguồn công khai, ghi trong test của `tariff.rs`.
