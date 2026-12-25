# Đổi đơn vị

**Nghiệp vụ:** nhập một số và đơn vị, xem kết quả ở đơn vị đích và mọi đơn vị cùng đại lượng. Hoạt động hoàn toàn offline, không cần quyền nào.

**Đầu vào:** chuỗi số chuẩn, tối đa 40 ký tự, và ID đơn vị.
**Đầu ra:** danh sách `{unit_id, digits, exponent}`. `exponent` khác 0 khi kết quả từ 10^15 trở lên hoặc nhỏ hơn 10^-6.

**Công thức:** `gốc = (giá_trị + offset) × factor`, `kết_quả = gốc / factor_đích − offset_đích`. Hệ số nằm ở `crates/aio-calc/src/units.rs`.

**Giả định cần biết**
- Thìa, cốc, gallon, ounce chất lỏng theo chuẩn Mỹ.
- cal/kcal là calo nhiệt hóa học; BTU theo chuẩn IT.
- 1 lượng = 10 chỉ = 37,5 g; 1 sào Bắc Bộ = 360 m². Sào Trung Bộ và công Nam Bộ chưa có vì mỗi nơi tính khác nhau.
- Chiều dài, khối lượng, diện tích, thể tích, dữ liệu không nhận số âm.

**Lỗi:** ô trống, số không hợp lệ, quá dài, âm, dưới độ không tuyệt đối, quá lớn, đơn vị lạ.

**Kiểm chứng:** `testdata/vectors/units.csv`. Người duyệt nên đối chiếu file này với nguồn độc lập, không để AI vừa viết công thức vừa tự xác nhận đáp án.

## Thêm một đơn vị
1. Thêm vào `QUANTITIES` trong `units.rs`.
2. Thêm ví dụ đối chiếu vào `units.csv` và sửa số lượng trong test.
3. Thêm tên vào `app_vi.arb`, `app_en.arb` và `labels.dart`. Test sẽ báo nếu thiếu.
