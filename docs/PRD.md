# AIO -- All-in-One Life Toolkit

## Product Requirements Document (PRD) & Technical Handoff for AI Coding Agent

**Phiên bản:** 0.1\
**Ngày:** 25/12/2026\
**Trạng thái:** Draft -- tài liệu định hướng để Claude phân tích, đề
xuất kiến trúc chi tiết và triển khai theo từng giai đoạn.\
**Ngôn ngữ sản phẩm:** Tiếng Việt và tiếng Anh ngay từ đầu.\
**Nền tảng mục tiêu:** Android và iOS.\
**Định hướng công nghệ:** Rust làm lõi dùng chung; native platform
adapters cho các API đặc thù hệ điều hành.

------------------------------------------------------------------------

# 1. Tóm tắt sản phẩm

AIO là ứng dụng **Personal & Family Utility Super App** -- một bộ công
cụ đa năng phục vụ nhu cầu cá nhân, gia đình, nhà cửa, đo lường, tính
toán, quản lý tài sản, tài chính, tài liệu và các tác vụ đời sống thường
ngày.

AIO không có mục tiêu thay thế toàn bộ ứng dụng hệ thống của Android,
Samsung hoặc iOS. Ứng dụng tập trung vào những chức năng chuyên biệt,
các công cụ nâng cao, và các quy trình kết hợp nhiều tiện ích để giải
quyết trọn vẹn một vấn đề thực tế.

Ví dụ:

-   Người dùng chụp ảnh công tơ điện.
-   OCR đọc chỉ số.
-   Người dùng xác nhận dữ liệu.
-   AIO lưu chỉ số theo ngày.
-   Hệ thống tính mức tiêu thụ so với kỳ trước.
-   Ước tính chi phí theo biểu giá do người dùng cấu hình.
-   Hiển thị xu hướng và cảnh báo khi mức tiêu thụ tăng bất thường.

Đây là giá trị cốt lõi: không chỉ cung cấp một danh sách công cụ rời
rạc, mà kết nối chúng thành một hệ sinh thái tiện ích có dữ liệu, lịch
sử và khả năng tự động hóa.

## 1.1. Tầm nhìn

Một ứng dụng duy nhất giúp người dùng:

-   Đo lường và tính toán những vấn đề phát sinh trong cuộc sống.
-   Quản lý nhà cửa, tài sản, thiết bị và công việc định kỳ.
-   Theo dõi chi tiêu và các chi phí vận hành gia đình.
-   Quản lý mua sắm, thực phẩm, phương tiện và chuyến đi.
-   Xử lý tài liệu, hình ảnh và dữ liệu.
-   Sử dụng các công cụ kỹ thuật nâng cao khi cần.
-   Kết hợp nhiều tiện ích thành workflow.
-   Dùng AI để hiểu yêu cầu bằng ngôn ngữ tự nhiên và điều phối công cụ
    phù hợp.

## 1.2. Nguyên tắc sản phẩm

1.  **Utility-first:** Công cụ phải giải quyết vấn đề cụ thể, không thêm
    tính năng chỉ để tăng số lượng.
2.  **Offline-first:** Các chức năng tính toán, chuyển đổi, quản lý dữ
    liệu cơ bản và xử lý cục bộ phải hoạt động khi không có Internet.
3.  **Privacy-first:** Dữ liệu cá nhân ưu tiên lưu trên thiết bị; đồng
    bộ đám mây là tùy chọn và phải có sự đồng ý.
4.  **AI is optional:** Các chức năng cốt lõi không được phụ thuộc vào
    AI hoặc dịch vụ đám mây.
5.  **Native where necessary:** Camera, cảm biến, quyền hệ thống,
    background tasks, NFC, Bluetooth và tích hợp OS phải qua adapter
    native phù hợp.
6.  **Modular:** Mỗi nhóm tiện ích là module độc lập, có interface và
    kiểm thử riêng.
7.  **Transparent accuracy:** Các phép đo dựa trên cảm biến điện thoại
    phải hiển thị sai số, giới hạn và điều kiện sử dụng.
8.  **No unnecessary duplication:** Không xây dựng lại các chức năng mặc
    định mà iOS/Android/Samsung đã làm tốt, trừ khi AIO cung cấp giá trị
    bổ sung rõ ràng.
9.  **Accessible and localized:** Hỗ trợ tiếng Việt, tiếng Anh, đơn vị
    đo lường và định dạng ngày/giờ/tiền tệ theo locale.
10. **User control:** Người dùng có quyền xuất dữ liệu, xóa dữ liệu,
    kiểm soát quyền truy cập và tắt đồng bộ.

------------------------------------------------------------------------

# 2. Mục tiêu, người dùng và phạm vi

## 2.1. Nhóm người dùng mục tiêu

-   Cá nhân muốn có bộ tiện ích đa năng trên điện thoại.
-   Gia đình muốn quản lý tài sản, việc nhà, mua sắm, chi tiêu và lịch
    bảo trì.
-   Người thường xuyên sửa chữa, cải tạo hoặc quản lý nhà cửa.
-   Người cần công cụ đo lường, tính toán, chuyển đổi.
-   Người làm công nghệ/kỹ thuật cần network tools, data tools và
    electronics calculators.
-   Người muốn xử lý tài liệu và thông tin nhanh trên điện thoại.

## 2.2. Mục tiêu phiên bản đầu

-   Có nền tảng ứng dụng Android/iOS dùng chung logic.
-   Có hệ thống module và điều hướng ổn định.
-   Có bộ công cụ offline thực sự hữu ích.
-   Có lưu trữ cục bộ, tìm kiếm và quản lý lịch sử.
-   Có localization tiếng Việt/Anh.
-   Có hệ thống quyền truy cập rõ ràng.
-   Có unit test, integration test và CI cơ bản.
-   Có tài liệu kỹ thuật đủ để mở rộng bằng AI coding agent.

## 2.3. Ngoài phạm vi ban đầu

Không triển khai ngay các nội dung sau:

-   Ứng dụng ngân hàng, thanh toán hoặc chuyển tiền.
-   Kết nối trực tiếp tài khoản ngân hàng.
-   Chẩn đoán y tế hoặc đưa ra quyết định điều trị.
-   Hệ thống giám sát vị trí người khác khi chưa có đồng ý.
-   Điều khiển thiết bị điện/gas nguy hiểm.
-   Hệ thống nhà thông minh hoàn chỉnh thay thế nền tảng chuyên dụng.
-   Mạng xã hội hoặc marketplace.
-   AI cloud bắt buộc cho mọi chức năng.
-   Đồng bộ nhiều người dùng ở MVP.
-   Thu thập dữ liệu nền liên tục không cần thiết.

------------------------------------------------------------------------

# 3. Nguyên tắc không trùng lặp với hệ điều hành

Trước khi triển khai một chức năng, Claude phải đánh giá:

1.  Android/iOS/Samsung đã có chức năng tương đương chưa?
2.  Chức năng mặc định có đủ tốt cho nhu cầu phổ thông không?
3.  AIO có thể bổ sung lịch sử, phân tích, batch processing, workflow
    hoặc tích hợp dữ liệu không?
4.  Có thể mở chức năng hệ thống thay vì xây lại không?
5.  Có giới hạn API hoặc chính sách nền tảng nào không?

## 3.1. Không ưu tiên xây lại

-   Đèn pin cơ bản.
-   Máy tính bốn phép tính cơ bản.
-   Đồng hồ, báo thức, stopwatch cơ bản.
-   Ghi âm cơ bản.
-   Ghi chú cơ bản.
-   Lịch cơ bản.
-   Thời tiết cơ bản.
-   Thư viện ảnh cơ bản.
-   Quản lý file cơ bản.
-   Quét QR cơ bản nếu camera hệ thống đã đáp ứng.
-   Quản lý mật khẩu cơ bản.
-   Chụp màn hình và quay màn hình.
-   La bàn cơ bản nếu thiết bị đã có ứng dụng tốt.

## 3.2. Chỉ triển khai phiên bản nâng cao khi có giá trị rõ ràng

Ví dụ:

-   QR Toolkit: tạo QR hàng loạt, lưu lịch sử, đọc và phân tích payload,
    xuất dữ liệu.
-   PDF Toolkit: ghép/tách/nén/chuyển đổi, OCR và xử lý batch.
-   Calculator: máy tính chuyên ngành, lịch sử, công thức và biến số.
-   Compass/Measurement: tích hợp nhiều phép đo, ghi nhận kết quả và
    xuất báo cáo.
-   Notes-like data: chỉ lưu hồ sơ tài sản, checklist hoặc dữ liệu có
    cấu trúc; không cạnh tranh với ứng dụng ghi chú.

------------------------------------------------------------------------

# 4. Danh mục chức năng (Feature Catalog)

Mức ưu tiên:

-   **P0:** Cần thiết cho MVP.
-   **P1:** Nên có trong giai đoạn tiếp theo.
-   **P2:** Nâng cao, có thể trì hoãn.
-   **P3:** Chỉ triển khai khi có nhu cầu hoặc phần cứng/API phù hợp.

Độ khả thi:

-   **High:** Có thể triển khai chủ yếu bằng Rust hoặc API phổ biến.
-   **Medium:** Cần native API, xử lý dữ liệu hoặc kiểm thử thiết bị.
-   **Low/Conditional:** Phụ thuộc phần cứng, quyền OS, độ chính xác
    hoặc dịch vụ ngoài.

## 4.1. Measurement Toolkit -- Đo lường

  ------------------------------------------------------------------------------------
  Chức năng          Mô tả                                   Ưu tiên Khả thi
  ------------------ ------------------------- --------------------- -----------------
  Unit Converter     Chuyển đổi chiều dài,                        P0 High
                     khối lượng, diện tích,                          
                     thể tích, nhiệt độ, áp                          
                     suất, tốc độ, năng lượng,                       
                     dữ liệu                                         

  Date/Time          Tính khoảng thời gian,                       P0 High
  Calculator         cộng/trừ ngày, chênh lệch                       
                     múi giờ                                         

  Area Calculator    Tính diện tích phòng,                        P0 High
                     tường, sàn, hình học cơ                         
                     bản                                             

  Volume Calculator  Tính thể tích phòng, bể,                     P0 High
                     thùng                                           

  Angle/Protractor   Đo góc từ cảm biến hoặc                      P1 Medium
                     nhập số                                         

  Level              Thước thủy bình dùng                         P1 Medium
                     accelerometer/gyroscope                         

  Ruler              Thước đo bằng màn hình                       P2 Low/Conditional
                     hoặc AR                                         

  AR Measure         Đo chiều dài/khoảng                          P2 Low/Conditional
                     cách/chiều cao bằng AR                          

  Slope Calculator   Tính độ dốc theo phần                        P1 High
                     trăm, độ và tỷ lệ                               

  Speedometer        Tốc độ GPS                                   P1 Medium

  Distance Tracker   Theo dõi quãng đường GPS                     P2 Medium

  Altimeter          Độ cao GPS/barometer, có                     P2 Medium
                     ghi rõ nguồn và sai số                          

  Sound Level        Ước tính mức âm thanh qua                    P2 Medium
  Estimator          microphone                                      

  Light Meter        Đo/ước tính độ sáng nếu                      P2 Low/Conditional
                     phần cứng cho phép                              

  Color Detector     Lấy màu từ camera, hiển                      P1 Medium
                     thị HEX/RGB/HSL                                 

  Object Counter     Đếm vật thể bằng                             P3 Medium
                     camera/ML                                       

  Shadow Calculator  Ước tính hướng và chiều                      P2 Medium
                     dài bóng theo vị trí/thời                       
                     gian                                            

  Vibration          Hiển thị gia tốc/rung                        P3 Medium
  Indicator          tương đối, không tuyên bố                       
                     là thiết bị đo chuẩn                            
  ------------------------------------------------------------------------------------

**Yêu cầu chất lượng đo lường:**

-   Hiển thị đơn vị và độ phân giải.
-   Hiển thị nguồn dữ liệu: GPS, barometer, accelerometer, camera/AR hay
    người dùng nhập.
-   Ghi rõ đây là phép đo ước tính nếu không có hiệu chuẩn.
-   Không đưa ra tuyên bố độ chính xác tuyệt đối.
-   Cho phép lưu kết quả kèm thời gian, ghi chú và vị trí nếu người dùng
    cho phép.
-   Có hướng dẫn hiệu chuẩn hoặc kiểm tra cảm biến khi phù hợp.
-   Không chạy cảm biến liên tục khi màn hình/chức năng không cần hoạt
    động.

## 4.2. Home & Property Management -- Quản lý nhà cửa và tài sản

  ------------------------------------------------------------------------
  Chức năng             Mô tả                                      Ưu tiên
  --------------------- --------------------- ----------------------------
  Asset Inventory       Danh sách tài sản,                              P0
                        thiết bị, đồ nội thất 

  Asset Profile         Tên, thương hiệu,                               P0
                        model, serial, vị     
                        trí, ngày mua         

  Warranty Manager      Thời hạn bảo hành,                              P0
                        nhà cung cấp, giấy tờ 

  Maintenance Scheduler Lịch vệ sinh/bảo                                P0
                        trì/thay thế định kỳ  

  Repair Log            Lịch sử sửa chữa, chi                           P1
                        phí, đơn vị thực hiện 

  Home Inventory        Kiểm kê vật dụng và                             P1
                        vị trí lưu trữ        

  Electricity Tracker   Ghi chỉ số điện, tính                           P1
                        mức tiêu thụ          

  Water Tracker         Ghi chỉ số nước và                              P1
                        chi phí               

  Energy Calculator     Ước tính điện năng từ                           P0
                        công suất và thời     
                        gian                  

  Electricity Bill      Ước tính tiền điện                              P1
  Estimator             theo biểu giá cấu     
                        hình                  

  Room Planner          Tính diện tích và vật                           P1
                        liệu phòng            

  Paint Calculator      Tính lượng sơn                                  P1

  Tile Calculator       Tính gạch lát/ốp và                             P1
                        hao hụt               

  Furniture Fit Checker So sánh kích thước đồ                           P2
                        với không gian        

  Home Emergency Info   Lưu thông tin cầu                               P2
                        dao, van nước/gas và  
                        liên hệ               

  Home Expense History  Tổng hợp chi phí vận                            P1
                        hành/bảo trì          
  ------------------------------------------------------------------------

**Luồng dữ liệu mẫu -- theo dõi điện:**

1.  Tạo đồng hồ điện.
2.  Nhập chỉ số thủ công hoặc chụp ảnh để OCR hỗ trợ.
3.  Người dùng xác nhận chỉ số OCR.
4.  Lưu chỉ số, thời điểm và nguồn dữ liệu.
5.  Tính chênh lệch so với lần trước.
6.  Tính chi phí theo biểu giá có phiên bản và ngày hiệu lực.
7.  So sánh theo ngày/tháng/kỳ.
8.  Xuất CSV/PDF.

Không được tự động coi kết quả OCR là dữ liệu đúng nếu chưa có bước xác
nhận, đặc biệt với hóa đơn hoặc chỉ số tài chính.

## 4.3. Personal & Family Finance -- Tài chính cá nhân/gia đình

  Chức năng                  Mô tả                                        Ưu tiên
  -------------------------- ------------------------------------------ ---------
  Expense Tracker            Ghi nhận thu/chi                                  P0
  Category Management        Danh mục thu chi tùy chỉnh                        P0
  Family Budget              Ngân sách theo tháng/danh mục                     P1
  Recurring Payments         Khoản thu/chi định kỳ                             P1
  Subscription Manager       Theo dõi dịch vụ thuê bao                         P1
  Bill Splitter              Chia hóa đơn                                      P1
  Loan Calculator            Tính khoản vay và lịch trả nợ                     P0
  Mortgage Calculator        Tính khoản vay mua nhà                            P1
  Compound Interest          Tính lãi kép                                      P0
  Savings Goal               Mục tiêu tiết kiệm                                P1
  Inflation Calculator       Quy đổi giá trị theo lạm phát nhập vào            P2
  Currency Converter         Quy đổi tiền tệ, tỷ giá có timestamp              P1
  Tax Calculator             Công cụ tính thuế theo cấu hình/quốc gia          P2
  Net Worth Tracker          Theo dõi tài sản ròng                             P1
  Financial Dashboard        Tổng hợp thu, chi, tài sản và nợ                  P1
  Purchase Cost Calculator   Tổng chi phí mua hàng                             P1

**Ràng buộc:**

-   Không kết nối tài khoản ngân hàng trong MVP.
-   Không thực hiện thanh toán.
-   Phân biệt dữ liệu người dùng nhập và dữ liệu lấy từ nguồn ngoài.
-   Tỷ giá/biểu thuế phải có ngày cập nhật và nguồn.
-   Công thức tính phải có unit test và ví dụ đối chiếu.
-   Dữ liệu tài chính riêng tư, mặc định không chia sẻ với thành viên
    gia đình.

## 4.4. Family Organizer -- Quản lý gia đình

  Chức năng                 Mô tả                                        Ưu tiên
  ------------------------- ------------------------------------------ ---------
  Family Workspace          Không gian gia đình                               P1
  Shared Calendar           Lịch chung                                        P2
  Shared Tasks              Công việc chung                                   P1
  Chore Management          Phân chia việc nhà                                P1
  Shopping List             Danh sách mua sắm chung                           P1
  Important Dates           Sinh nhật, kỷ niệm, ngày quan trọng               P1
  Family Contacts           Liên hệ gia đình                                  P2
  School Schedule           Lịch học, lịch thi, hoạt động của con             P2
  Allowance Tracker         Tiền tiêu vặt của trẻ                             P2
  Family Expense Sharing    Theo dõi khoản chi được chia sẻ                   P2
  Medication Reminder       Nhắc lịch theo thông tin người dùng nhập          P2
  Emergency Card            Thông tin liên hệ khẩn cấp                        P2
  Family Location Sharing   Chia sẻ vị trí có đồng ý rõ ràng                  P3
  Role & Permission         Phân quyền thành viên                             P1

**Vai trò đề xuất:**

-   Owner: tạo và quản lý workspace, mời thành viên.
-   Adult member: truy cập các dữ liệu được chia sẻ.
-   Child member: quyền hạn giới hạn, có kiểm soát của người giám hộ.
-   Guest: quyền truy cập giới hạn theo lời mời.

Không được mặc định mọi thành viên có quyền xem tài chính, giấy tờ cá
nhân hoặc dữ liệu nhạy cảm của nhau.

## 4.5. Kitchen & Food -- Nhà bếp và thực phẩm

  Chức năng                 Mô tả                                        Ưu tiên
  ------------------------- ------------------------------------------ ---------
  Kitchen Unit Converter    g, kg, ml, l, cup, tbsp, tsp                      P0
  Recipe Scaler             Thay đổi định lượng theo số người                 P1
  Food Inventory            Theo dõi thực phẩm trong tủ lạnh/tủ đông          P1
  Expiry Tracker            Theo dõi hạn sử dụng                              P1
  Grocery Cost Calculator   Tính chi phí nguyên liệu                          P1
  Unit Price Comparator     So sánh giá/kg, lít, đơn vị                       P1
  Meal Planner              Lên thực đơn tuần                                 P2
  Food Waste Tracker        Theo dõi thực phẩm lãng phí                       P2
  Nutrition Calculator      Ước tính dinh dưỡng từ dữ liệu đầu vào            P2
  Water Intake Tracker      Ghi nhận lượng nước uống                          P2
  Food Storage Guide        Hướng dẫn bảo quản có nguồn tham khảo             P3

Lưu ý: quy đổi thể tích sang khối lượng phụ thuộc loại nguyên liệu và
mật độ. Không dùng một hệ số chung cho mọi loại thực phẩm.

## 4.6. Document & Data Toolkit -- Tài liệu và dữ liệu

  Chức năng                  Mô tả                                      Ưu tiên
  -------------------------- ---------------------------------------- ---------
  Image Resize               Thay đổi kích thước ảnh                         P0
  Image Compress             Nén ảnh                                         P0
  Image Convert              JPEG, PNG, WebP và định dạng hỗ trợ             P1
  QR/Barcode Reader          Đọc mã                                          P0
  QR Generator               Tạo QR                                          P0
  QR History                 Lịch sử QR                                      P1
  OCR                        Trích xuất văn bản từ ảnh                       P1
  PDF Merge/Split            Ghép/tách PDF                                   P1
  PDF Rotate/Compress        Xoay/nén PDF                                    P1
  Metadata Viewer            Xem metadata/EXIF                               P1
  Text Toolkit               Đếm từ, ký tự, chuẩn hóa văn bản                P0
  JSON Formatter/Validator   Format và validate JSON                         P0
  CSV Viewer                 Đọc và xem CSV                                  P1
  Base64                     Encode/decode                                   P0
  Hash Generator             SHA-256, SHA-512 và thuật toán phù hợp          P0
  UUID Generator             Sinh UUID                                       P0
  Timestamp Converter        Unix timestamp và timezone                      P0
  Regex Tester               Kiểm tra biểu thức chính quy                    P1
  Password Generator         Sinh mật khẩu ngẫu nhiên an toàn                P1
  Clipboard Tools            Công cụ clipboard trong giới hạn OS             P3

Không lưu mật khẩu, token hoặc dữ liệu clipboard nhạy cảm trong lịch sử
mặc định. Nếu có chức năng lưu, phải có opt-in, thời hạn lưu và cơ chế
xóa.

## 4.7. Vehicle & Travel -- Xe cộ và du lịch

-   Vehicle Profile -- hồ sơ xe, model, biển số, thông số.
-   Fuel Log -- lịch sử đổ nhiên liệu.
-   Fuel Economy -- mức tiêu thụ nhiên liệu.
-   Maintenance Reminder -- thay dầu, lọc, lốp, bảo dưỡng.
-   Vehicle Expense -- tổng hợp chi phí xe.
-   Insurance/Registration Reminder -- nhắc hạn giấy tờ.
-   Mileage Tracker -- ghi nhận quãng đường.
-   Trip Cost Calculator -- tính chi phí chuyến đi.
-   Toll/Parking Calculator -- tính phí đường bộ và đỗ xe.
-   Packing Checklist -- danh sách hành lý.
-   Travel Budget -- ngân sách chuyến đi.

Ưu tiên P1 cho các calculator và reminder; P2 cho theo dõi GPS và phân
tích hành trình.

## 4.8. Personal Productivity -- Năng suất cá nhân

-   Habit Tracker.
-   Goal Tracker.
-   Focus Session với thống kê.
-   Time Calculator.
-   Date Calculator.
-   Age Calculator.
-   Work Hours Calculator.
-   Overtime Calculator.
-   Countdown cho sự kiện.
-   Routine Tracker.
-   Decision Matrix.
-   Random Picker.

Không cạnh tranh trực tiếp với ứng dụng Calendar/Reminders mặc định. Chỉ
triển khai khi có workflow, thống kê hoặc dữ liệu chuyên biệt.

## 4.9. Network & Electronics Toolkit -- Công cụ kỹ thuật

  ------------------------------------------------------------------------
  Chức năng             Mô tả                                      Ưu tiên
  --------------------- --------------------- ----------------------------
  IP Calculator         IPv4, subnet, CIDR                              P1

  DNS Lookup            Tra cứu DNS khi có                              P2
                        mạng                  

  Ping                  Kiểm tra kết nối, tùy                           P2
                        API/OS                

  Traceroute            Phân tích đường đi,                             P3
                        tùy nền tảng          

  LAN Device Discovery  Khám phá thiết bị                               P3
                        trong mạng cục bộ, có 
                        giới hạn OS           

  Wi-Fi Signal Info     Thông tin Wi-Fi được                            P3
                        OS cho phép           

  Sensor Dashboard      Accelerometer,                                  P1
                        gyroscope,            
                        magnetometer,         
                        barometer             

  Screen Test           Kiểm tra màu, điểm                              P2
                        ảnh, cảm ứng          

  Frequency Generator   Phát âm tần số                                  P2

  Audio Analyzer        Phân tích âm thanh                              P2

  Ohm's Law Calculator  V, A, Ω, W                                      P0

  Resistor Calculator   Tính điện trở                                   P1

  LED Resistor          Tính điện trở LED                               P1
  Calculator                                  

  Cable Calculator      Ước tính tiết diện                              P2
                        dây theo tham số và   
                        tiêu chuẩn cấu hình   

  Electronics Converter Đơn vị điện tử                                  P1

  Bluetooth Explorer    Hiển thị thiết bị                               P3
                        theo quyền OS         
  ------------------------------------------------------------------------

Các công cụ điện không được thay thế tư vấn kỹ thuật hoặc tiêu chuẩn an
toàn. Phải ghi rõ giả định và tiêu chuẩn sử dụng. Không hướng dẫn thao
tác nguy hiểm với điện lưới.

## 4.10. Shopping Assistant -- Mua sắm

-   Discount Calculator.
-   VAT Calculator.
-   Price per Unit.
-   Buy X Get Y Calculator.
-   Split Bill.
-   Shopping Budget.
-   Product Notes theo barcode.
-   Price History do người dùng nhập.
-   Shopping Comparison.
-   Warranty Lookup/Tracker.

Không tuyên bố có khả năng tra cứu giá toàn thị trường nếu chưa tích hợp
nguồn dữ liệu hợp pháp và đáng tin cậy.

## 4.11. Outdoor & Everyday Tools -- Ngoài trời và đời sống

-   Sunrise/Sunset Calculator.
-   Moon Phase.
-   Coordinate Converter.
-   GPS Coordinate Logger.
-   Hiking Distance/Slope Calculator.
-   Wind Chill Calculator.
-   Dew Point Calculator.
-   Pressure Converter.
-   Emergency Checklist.

Các dữ liệu phụ thuộc vị trí/thời tiết phải thể hiện nguồn, thời điểm và
trạng thái cập nhật.

## 4.12. AI Assistant & Workflow

AI là lớp điều phối, không thay thế logic tính toán xác định.

Chức năng đề xuất:

-   Natural Language Tool Search: tìm công cụ bằng ngôn ngữ tự nhiên.
-   Intent Classification: nhận diện ý định.
-   Tool Recommendation: đề xuất module phù hợp.
-   Structured Tool Invocation: gọi tool qua schema có kiểm tra.
-   OCR Extraction: trích xuất dữ liệu từ hóa đơn, giấy bảo hành, chỉ số
    đồng hồ.
-   Expense Categorization: gợi ý phân loại chi tiêu.
-   Recipe Assistant: gợi ý món ăn dựa trên nguyên liệu.
-   Home Maintenance Assistant: hỗ trợ lập kế hoạch bảo trì.
-   Data Analysis: phân tích dữ liệu người dùng đã cho phép.
-   Voice Input: nhập yêu cầu bằng giọng nói.
-   Workflow Builder: kết hợp nhiều tool thành quy trình.

**Quy tắc AI bắt buộc:**

1.  AI không tự thực hiện thao tác ghi/xóa/chia sẻ dữ liệu quan trọng
    nếu chưa có xác nhận phù hợp.
2.  AI không tự bịa dữ liệu khi OCR hoặc nguồn ngoài không chắc chắn.
3.  Các phép tính quan trọng phải được thực hiện bởi Rust deterministic
    engine, không dựa vào câu trả lời số học tự do của LLM.
4.  Tool invocation phải có schema, validation, permission check và
    audit log phù hợp.
5.  Phân biệt rõ dữ liệu do người dùng nhập, dữ liệu OCR, dữ liệu cảm
    biến và dữ liệu lấy từ Internet.
6.  Không gửi dữ liệu cá nhân lên AI cloud nếu chưa có sự đồng ý.
7.  Có thể tắt AI hoàn toàn mà ứng dụng vẫn sử dụng được.

------------------------------------------------------------------------

# 5. Thiết kế trải nghiệm người dùng (UX)

## 5.1. Điều hướng chính

Đề xuất thanh điều hướng dưới cùng gồm:

1.  **Home:** Dashboard, công cụ yêu thích, công cụ gần đây.
2.  **Tools:** Danh mục và tìm kiếm toàn bộ tiện ích.
3.  **Family/Home:** Dữ liệu quản lý cá nhân/gia đình.
4.  **Activity:** Lịch sử thao tác, kết quả, giao dịch và workflow.
5.  **Settings:** Cấu hình, quyền riêng tư, đồng bộ, ngôn ngữ.

AI Assistant có thể là nút truy cập nổi hoặc vùng tìm kiếm nổi bật,
không nhất thiết chiếm một tab riêng.

## 5.2. Home Dashboard

Dashboard nên có:

-   Search/Ask AIO.
-   Favorite Tools.
-   Recently Used.
-   Quick Actions.
-   Upcoming Reminders.
-   Family Tasks (nếu người dùng bật).
-   Home Maintenance Alerts (nếu có dữ liệu).
-   Expense Snapshot (tùy chọn).
-   Các module có thể ẩn/hiện và sắp xếp.

Không hiển thị quá nhiều thông tin mặc định. Dashboard phải cá nhân hóa
được nhưng không làm lộ dữ liệu riêng tư khi người khác nhìn màn hình.

## 5.3. Tool Detail Screen

Mỗi tool nên có cấu trúc nhất quán:

-   Tên và mô tả ngắn.
-   Input controls.
-   Validation và thông báo lỗi.
-   Kết quả.
-   Giải thích công thức/giả định nếu cần.
-   Lưu kết quả.
-   Chia sẻ/xuất kết quả.
-   Lịch sử sử dụng.
-   Liên kết đến các tool liên quan.

## 5.4. Tìm kiếm toàn cục

Hỗ trợ:

-   Tìm theo tên.
-   Tìm theo từ đồng nghĩa.
-   Tìm tiếng Việt có dấu/không dấu.
-   Tìm tiếng Anh.
-   Tìm theo mô tả công việc.
-   Đề xuất tool khi người dùng nhập câu tự nhiên.

Ví dụ: - "tính gạch lát phòng 20 mét vuông" - "đổi 5 feet sang cm" -
"máy lạnh bao giờ cần vệ sinh" - "tính điện 350 số" - "đọc nội dung hóa
đơn này"

Nếu AI không khả dụng, tìm kiếm keyword/fuzzy search vẫn phải hoạt động.

------------------------------------------------------------------------

# 6. Kiến trúc kỹ thuật đề xuất

## 6.1. Nguyên tắc

Không ép toàn bộ ứng dụng phải viết bằng Rust. Rust là shared core; giao
diện và tích hợp hệ điều hành dùng công nghệ native hoặc framework
cross-platform có khả năng gọi native APIs.

## 6.2. Kiến trúc logic

``` text
AIO Mobile App
|
+-- Presentation Layer
|   +-- Android UI (Kotlin/Compose or selected cross-platform UI)
|   +-- iOS UI (SwiftUI or selected cross-platform UI)
|
+-- Platform Adapter Layer
|   +-- Camera
|   +-- Sensors
|   +-- Location
|   +-- Files / Share Sheet
|   +-- Notifications
|   +-- Bluetooth / NFC (where permitted)
|   +-- Background Tasks
|
+-- Rust FFI Boundary
|   +-- UniFFI or selected FFI approach
|
+-- Rust Core
    +-- Domain Models
    +-- Calculation Engine
    +-- Unit Conversion Engine
    +-- Measurement Logic
    +-- Validation
    +-- Tool Registry
    +-- Workflow Engine
    +-- Data Processing
    +-- Repository Interfaces
    +-- Security Utilities
    +-- Localization Support
```

## 6.3. Lựa chọn công nghệ cần Claude đánh giá

  -----------------------------------------------------------------------
  Thành phần              Đề xuất ban đầu         Ghi chú
  ----------------------- ----------------------- -----------------------
  Core logic              Rust                    Shared business logic

  FFI                     UniFFI                  Binding cho
                                                  Swift/Kotlin; cần
                                                  prototype

  Android UI              Kotlin + Jetpack        Chọn sau spike
                          Compose hoặc            
                          cross-platform UI       

  iOS UI                  SwiftUI hoặc            Chọn sau spike
                          cross-platform UI       

  Database                SQLite                  Local-first

  DB encryption           SQLCipher hoặc phương   Đánh giá license, build
                          án tương đương          và hiệu năng

  Serialization           Serde                   Rust

  Async                   Tokio khi thực sự cần   Không dùng runtime lớn
                                                  cho mọi module

  Error handling          thiserror/anyhow theo   Không để panic qua FFI
                          layer                   

  Logging                 tracing                 Che dữ liệu nhạy cảm

  OCR                     Native/on-device engine So sánh chất lượng,
                          hoặc optional service   offline, license

  AI                      Provider abstraction    Có thể đổi nhà cung cấp

  Cloud sync              Chưa bắt buộc ở MVP     Thiết kế interface
                                                  trước

  CI                      GitHub Actions hoặc     Build/test Android và
                          tương đương             iOS

  Crash reporting         Optional, privacy-aware Cần consent và chính
                                                  sách dữ liệu
  -----------------------------------------------------------------------

Claude phải kiểm tra phiên bản thư viện hiện hành, mức hỗ trợ
Android/iOS, license, khả năng build và bảo trì trước khi chốt
dependency. Không tự giả định một crate hoạt động tốt trên cả hai nền
tảng.

## 6.4. Ranh giới Rust và native

**Rust nên đảm nhiệm:**

-   Công thức và tính toán.
-   Unit conversion.
-   Domain logic.
-   Data validation.
-   Parsing và xử lý JSON/CSV/text.
-   Hash/UUID.
-   Workflow orchestration.
-   Tool registry.
-   Business rules.
-   Data models và repository abstractions.

**Native adapter nên đảm nhiệm:**

-   Camera capture.
-   AR framework.
-   Sensor access.
-   Location permission và location APIs.
-   Notification scheduling.
-   File picker và share sheet.
-   Background execution.
-   Bluetooth/NFC.
-   Secure storage/keychain/keystore.
-   OS lifecycle và permission prompts.

Không giả định Android và iOS có cùng khả năng. Mỗi adapter phải khai
báo capability và trả về lỗi `Unsupported` có cấu trúc nếu nền tảng
không hỗ trợ.

------------------------------------------------------------------------

# 7. Thiết kế module và API contract

## 7.1. Tool Registry

Mỗi tiện ích đăng ký metadata thống nhất:

``` json
{
  "id": "measurement.area.rectangle",
  "name_key": "tool.area_rectangle.name",
  "description_key": "tool.area_rectangle.description",
  "category": "measurement",
  "priority": "P0",
  "offline_capable": true,
  "required_capabilities": [],
  "input_schema_version": 1,
  "output_schema_version": 1
}
```

Tool Registry cần hỗ trợ:

-   ID ổn định, không phụ thuộc tên hiển thị.
-   Localization key.
-   Category và tags.
-   Input/output schema version.
-   Offline/online metadata.
-   Required permissions/capabilities.
-   Search keywords.
-   Favorite/recent metadata.
-   Tool availability theo platform.

## 7.2. Tool execution contract

Đề xuất interface logic:

``` rust
pub struct ToolRequest {
    pub tool_id: String,
    pub schema_version: u32,
    pub payload_json: String,
}

pub struct ToolResponse {
    pub tool_id: String,
    pub success: bool,
    pub result_json: Option<String>,
    pub error: Option<ToolError>,
}

pub struct ToolError {
    pub code: String,
    pub message_key: String,
    pub details_json: Option<String>,
}
```

Đây là hợp đồng minh họa. Claude cần đánh giá kiểu dữ liệu phù hợp hơn
cho FFI, tránh truyền JSON string không cần thiết nếu UniFFI hỗ trợ
record/enum trực tiếp.

## 7.3. Capability contract

Không để Rust core gọi trực tiếp API hệ điều hành.

Native adapter cung cấp capability như:

-   `camera.capture`
-   `camera.scan_document`
-   `sensor.read`
-   `location.current`
-   `file.pick`
-   `file.export`
-   `notification.schedule`
-   `secure_storage.get`
-   `secure_storage.set`
-   `network.local_discovery` (nếu nền tảng cho phép)

Mỗi capability cần:

-   Kiểm tra hỗ trợ.
-   Kiểm tra quyền.
-   Trả về kết quả có cấu trúc.
-   Có timeout/cancel khi phù hợp.
-   Không giữ tài nguyên phần cứng lâu hơn cần thiết.
-   Có test adapter riêng trên từng nền tảng.

------------------------------------------------------------------------

# 8. Data Model cấp cao

Các entity dự kiến:

## 8.1. Common

-   `UserPreference`
-   `ToolMetadata`
-   `ToolFavorite`
-   `ToolUsageHistory`
-   `MeasurementRecord`
-   `Attachment`
-   `Reminder`
-   `AuditEvent`

## 8.2. Home

-   `Home`
-   `Room`
-   `Asset`
-   `AssetCategory`
-   `Warranty`
-   `MaintenanceTask`
-   `RepairRecord`
-   `UtilityMeter`
-   `MeterReading`
-   `TariffPlan`

## 8.3. Finance

-   `Account` (chỉ là sổ theo dõi nội bộ, không phải tài khoản ngân
    hàng)
-   `Transaction`
-   `TransactionCategory`
-   `Budget`
-   `RecurringTransaction`
-   `SavingsGoal`
-   `LoanScenario`
-   `AssetValue`
-   `Liability`

## 8.4. Family

-   `FamilyWorkspace`
-   `FamilyMember`
-   `WorkspaceRole`
-   `SharedTask`
-   `ShoppingList`
-   `ShoppingListItem`
-   `FamilyEvent`
-   `PermissionGrant`

## 8.5. Kitchen

-   `FoodItem`
-   `FoodLocation`
-   `FoodBatch`
-   `ExpiryRecord`
-   `Recipe`
-   `RecipeIngredient`
-   `MealPlan`

## 8.6. Vehicle

-   `Vehicle`
-   `FuelRecord`
-   `VehicleMaintenance`
-   `VehicleExpense`
-   `VehicleDocument`

## 8.7. Data rules

-   Primary key dùng UUID.
-   Có `created_at`, `updated_at`.
-   Có timezone-aware timestamp.
-   Tiền tệ lưu bằng integer minor units hoặc decimal representation
    chính xác; không dùng floating point cho số tiền.
-   Đơn vị đo lưu giá trị chuẩn hóa và unit code.
-   Dữ liệu có nguồn gốc cần trường `source_type`/`source_metadata`.
-   Dữ liệu OCR cần trạng thái `pending_confirmation`, `confirmed`,
    `rejected`.
-   Có schema version và migration.
-   Xóa dữ liệu phải xử lý attachment liên quan.
-   Không log dữ liệu cá nhân, nội dung tài liệu hoặc thông tin tài
    chính.

------------------------------------------------------------------------

# 9. Offline, đồng bộ và lưu trữ

## 9.1. MVP

-   SQLite local database.
-   Không yêu cầu đăng nhập.
-   Dữ liệu cục bộ.
-   Export/import dữ liệu.
-   Backup do người dùng chủ động thực hiện.
-   Attachment lưu trong app sandbox.
-   Mã hóa dữ liệu nhạy cảm khi cần.

## 9.2. Giai đoạn đồng bộ

Khi triển khai cloud sync:

-   Có tài khoản và identity rõ ràng.
-   End-to-end encryption cần được cân nhắc cho dữ liệu nhạy cảm.
-   Có conflict resolution.
-   Có versioning.
-   Có retry và offline queue.
-   Có xóa dữ liệu trên cloud theo yêu cầu.
-   Có chính sách retention.
-   Phân quyền theo workspace và từng loại dữ liệu.
-   Không đồng bộ mọi dữ liệu mặc định.

Không triển khai sync trước khi xác định rõ mô hình quyền, xung đột dữ
liệu và mã hóa.

------------------------------------------------------------------------

# 10. Bảo mật, quyền riêng tư và an toàn

Các nguyên tắc bắt buộc:

1.  Xin quyền đúng thời điểm người dùng cần tính năng.
2.  Không xin quyền vị trí, camera, microphone, Bluetooth hoặc ảnh nếu
    chưa cần.
3.  Giải thích mục đích trước khi xin quyền nhạy cảm.
4.  Không thu thập dữ liệu nền không cần thiết.
5.  Dữ liệu cá nhân ưu tiên xử lý trên thiết bị.
6.  Có chức năng export và delete.
7.  Không gửi tài liệu/ảnh lên AI cloud nếu chưa được đồng ý.
8.  Không ghi token, mật khẩu, số giấy tờ hoặc nội dung nhạy cảm vào
    log.
9.  Dùng secure storage của hệ điều hành cho key/token.
10. Kiểm thử quyền truy cập giữa các thành viên gia đình.
11. Không coi thông tin do OCR/AI tạo ra là dữ liệu đã xác thực.
12. Không đưa ra kết luận y tế, pháp lý hoặc an toàn điện thay cho
    chuyên gia.

------------------------------------------------------------------------

# 11. AI Integration Design

## 11.1. Provider abstraction

Không khóa ứng dụng vào một nhà cung cấp AI.

Đề xuất abstraction:

``` text
AIProvider
├── classify_intent()
├── extract_structured_data()
├── generate_suggestions()
├── summarize()
└── execute_tool_plan()
```

Các chức năng deterministic như tính diện tích, đổi đơn vị, tính lãi,
tính tiền điện phải gọi Rust tool tương ứng.

## 11.2. Tool calling

Mỗi tool được AI gọi phải có:

-   Tool ID.
-   JSON schema hoặc typed schema.
-   Input validation.
-   Permission requirements.
-   Execution policy.
-   Output schema.
-   Error handling.
-   Confirmation policy.

## 11.3. Confirmation policy

-   Read-only, không nhạy cảm: có thể thực hiện ngay sau khi người dùng
    yêu cầu.
-   Tạo dữ liệu mới: cho phép thực hiện nếu người dùng đã yêu cầu rõ.
-   Sửa/xóa dữ liệu quan trọng: yêu cầu xác nhận.
-   Chia sẻ dữ liệu ra ngoài: luôn yêu cầu xác nhận rõ.
-   Gửi dữ liệu cá nhân lên dịch vụ AI bên ngoài: cần thông báo và đồng
    ý.
-   Thao tác tài chính hoặc pháp lý: chỉ cung cấp tính toán/thông tin,
    không tự thực hiện giao dịch.

## 11.4. AI fallback

Nếu không có mạng/API:

-   Search keyword vẫn hoạt động.
-   Tool Registry vẫn hoạt động.
-   Tất cả calculator offline vẫn hoạt động.
-   Workflow deterministic vẫn hoạt động.
-   Hiển thị rõ tính năng AI đang không khả dụng.

------------------------------------------------------------------------

# 12. Non-functional Requirements

  -----------------------------------------------------------------------
  Hạng mục                            Yêu cầu
  ----------------------------------- -----------------------------------
  Startup                             Khởi động nhanh, không tải toàn bộ
                                      module nặng ngay lúc mở app

  Performance                         Calculator và converter phản hồi
                                      gần như tức thời

  Memory                              Không giữ ảnh/video lớn trong RAM
                                      lâu hơn cần thiết

  Battery                             Không polling sensor/GPS nền vô lý

  Reliability                         Không crash khi thiếu quyền hoặc
                                      capability

  Offline                             Công cụ P0 không cần Internet

  Localization                        vi-VN và en-US tối thiểu

  Accessibility                       Hỗ trợ screen reader, font scaling,
                                      contrast

  Privacy                             Local-first, opt-in cho cloud/AI

  Testability                         Core logic có unit test độc lập

  Maintainability                     Module có interface, dependency rõ
                                      ràng

  Compatibility                       Có ma trận phiên bản Android/iOS
                                      mục tiêu

  Data integrity                      Migration, backup/restore,
                                      validation

  Observability                       Log kỹ thuật có lọc dữ liệu nhạy
                                      cảm
  -----------------------------------------------------------------------

Claude cần đề xuất minimum OS versions dựa trên thư viện và API thực tế
sau khi kiểm tra, không tự đặt phiên bản tùy ý.

------------------------------------------------------------------------

# 13. Roadmap triển khai

## Phase 0 -- Technical Discovery

Mục tiêu: giảm rủi ro kỹ thuật trước khi viết nhiều tính năng.

Deliverables:

-   Đánh giá UniFFI và Rust cross-compilation.
-   Chọn UI approach.
-   Prototype một hàm Rust gọi được từ Android.
-   Prototype một hàm Rust gọi được từ iOS.
-   Prototype native camera/sensor adapter.
-   Kiểm tra SQLite và migration trên hai nền tảng.
-   CI build tối thiểu.
-   ADR ghi lại quyết định công nghệ.

**Exit criteria:** Có app mẫu trên Android/iOS gọi Rust core thành công,
test được và build lặp lại được.

## Phase 1 -- MVP Core Utility

Phạm vi:

-   App shell và navigation.
-   Home dashboard.
-   Tool Registry.
-   Global search cơ bản.
-   Unit converter.
-   Date/time calculator.
-   Area/volume/energy calculators.
-   Text tools.
-   JSON/CSV utilities.
-   Base64, Hash, UUID, Timestamp.
-   QR reader/generator.
-   Image resize/compress.
-   Local history/favorites.
-   SQLite và migration.
-   vi/en localization.
-   Export/import dữ liệu cơ bản.

**Exit criteria:**

-   Không cần đăng nhập.
-   Các chức năng P0 chạy offline.
-   Core Rust có unit test.
-   Không crash khi từ chối quyền.
-   Có bản build Android và iOS để kiểm thử.

## Phase 2 -- Home & Personal Management

-   Asset Inventory.
-   Warranty Manager.
-   Maintenance Scheduler.
-   Repair Log.
-   Electricity/Water Tracker.
-   Expense Tracker.
-   Loan/Interest calculators.
-   Shopping List.
-   Vehicle Profile và Maintenance.

**Exit criteria:** Dữ liệu được lưu, tìm kiếm, sửa, xóa, export và
backup/restore.

## Phase 3 -- Family Workspace

-   Family workspace.
-   Invitation.
-   Roles/permissions.
-   Shared tasks.
-   Shared shopping list.
-   Shared reminders.
-   Sync.
-   Conflict resolution.

**Exit criteria:** Kiểm thử được quyền riêng tư và đồng bộ đa thiết bị.

## Phase 4 -- AI & Workflow

-   AI provider abstraction.
-   Natural-language search.
-   Tool discovery.
-   OCR extraction.
-   Structured tool calling.
-   Workflow engine.
-   Confirmation UI.
-   AI fallback.

**Exit criteria:** AI chỉ gọi tool đã đăng ký, input được validate và
không tự thực hiện thao tác nhạy cảm trái phép.

## Phase 5 -- Advanced Tools

-   AR measurement.
-   Advanced sensors.
-   Network tools.
-   Advanced PDF.
-   Kitchen inventory.
-   Outdoor tools.
-   Home IoT integrations.

Chỉ triển khai khi có nhu cầu, API và kiểm thử phần cứng phù hợp.

------------------------------------------------------------------------

# 14. Testing Strategy

## 14.1. Rust Core

-   Unit test cho từng công thức.
-   Property-based tests cho converter nếu phù hợp.
-   Boundary tests.
-   Invalid input tests.
-   Serialization/deserialization tests.
-   Database migration tests.
-   Fuzzing cho parser xử lý input không tin cậy khi phù hợp.

## 14.2. Platform Adapters

-   Test quyền được cấp.
-   Test quyền bị từ chối.
-   Test capability không được hỗ trợ.
-   Test app background/foreground.
-   Test lifecycle và hủy tác vụ.
-   Test thiết bị thật, không chỉ simulator.

## 14.3. UX & Integration

-   Kiểm thử navigation.
-   Kiểm thử localization.
-   Kiểm thử font scaling.
-   Kiểm thử dark/light mode.
-   Kiểm thử dữ liệu rỗng/lỗi.
-   Kiểm thử offline.
-   Kiểm thử export/import.
-   Kiểm thử dữ liệu lớn.

## 14.4. Calculation Quality

Mỗi calculator cần:

-   Công thức được ghi rõ.
-   Đơn vị đầu vào/đầu ra.
-   Quy tắc làm tròn.
-   Ví dụ kiểm chứng.
-   Edge cases.
-   Nguồn tham khảo nếu công thức phụ thuộc tiêu chuẩn/biểu giá.

------------------------------------------------------------------------

# 15. Definition of Done

Một module chỉ được coi là hoàn thành khi:

-   Có mô tả nghiệp vụ.
-   Có use cases.
-   Có input/output contract.
-   Có validation.
-   Có xử lý lỗi.
-   Có localization.
-   Có accessibility cơ bản.
-   Có trạng thái loading/empty/error/success phù hợp.
-   Có unit test cho Rust core.
-   Có integration test cần thiết.
-   Có kiểm thử Android và iOS.
-   Có kiểm tra quyền riêng tư.
-   Có tài liệu README hoặc module docs.
-   Không làm hỏng module khác.
-   Không có dependency không rõ license.
-   Không để TODO quan trọng hoặc stub giả làm tính năng hoàn chỉnh.

------------------------------------------------------------------------

# 16. Hướng dẫn dành cho Claude -- Cách làm việc với dự án

Claude không nên đọc PRD rồi tạo toàn bộ ứng dụng trong một lần. Hãy làm
theo quy trình sau.

## 16.1. Trước khi coding

1.  Đọc toàn bộ PRD.
2.  Tóm tắt các yêu cầu và các điểm còn mơ hồ.
3.  Kiểm tra repository hiện tại; không ghi đè cấu trúc có sẵn nếu chưa
    hiểu.
4.  Kiểm tra phiên bản Rust, Android toolchain, Xcode/iOS toolchain và
    các thư viện.
5.  Đánh giá các lựa chọn UI/FFI.
6.  Đề xuất kiến trúc cụ thể, kèm ưu/nhược điểm.
7.  Tạo ADR cho quyết định quan trọng.
8.  Lập implementation plan chia thành task nhỏ.

Nếu thiếu thông tin quan trọng, hỏi người dùng trước khi quyết định. Với
lựa chọn có thể đảo ngược và rủi ro thấp, có thể đề xuất default nhưng
phải ghi rõ giả định.

## 16.2. Quy tắc coding

-   Rust core phải độc lập tối đa với UI.
-   Không để business logic quan trọng chỉ tồn tại ở Swift/Kotlin.
-   Không để Rust gọi trực tiếp platform API.
-   Không dùng `unwrap()`/`expect()` trong đường chạy có thể nhận input
    từ người dùng hoặc qua FFI nếu có thể phát sinh lỗi.
-   Không để panic vượt qua FFI boundary.
-   Không hardcode chuỗi hiển thị; dùng localization keys.
-   Không hardcode biểu giá, tỷ giá hoặc thuế nếu dữ liệu có thể thay
    đổi.
-   Không thêm dependency chỉ vì tiện; đánh giá maintenance, license,
    footprint và cross-compilation.
-   Không triển khai chức năng giả hoặc nút bấm chưa có hành vi.
-   Không tạo dữ liệu mẫu trong production.
-   Không gửi dữ liệu cá nhân lên cloud mặc định.
-   Không tự động xin toàn bộ quyền ngay khi khởi chạy.
-   Không tối ưu quá sớm; đo hiệu năng trước.
-   Mọi thay đổi schema phải có migration.
-   Mọi chức năng mới phải có test tương ứng.

## 16.3. Quy tắc làm việc theo từng task

Với mỗi task:

1.  Nêu mục tiêu và phạm vi.
2.  Liệt kê file/module sẽ thay đổi.
3.  Nêu giả định và rủi ro.
4.  Triển khai phần nhỏ, có thể kiểm thử.
5.  Chạy formatter, linter và test liên quan.
6.  Build target phù hợp.
7.  Báo cáo kết quả thực tế, không tuyên bố test pass nếu chưa chạy.
8.  Cập nhật tài liệu và checklist.
9.  Chờ xác nhận trước khi chuyển sang nhóm thay đổi lớn tiếp theo.

## 16.4. Thứ tự đầu tiên Claude cần thực hiện

**Task 1 -- Technical Architecture Proposal**

Chưa triển khai toàn bộ sản phẩm. Hãy đưa ra:

-   Kiến trúc Android/iOS phù hợp nhất với Rust core.
-   So sánh native UI với Tauri 2 hoặc lựa chọn cross-platform khác.
-   Phương án FFI và lý do chọn.
-   Cấu trúc monorepo.
-   Chiến lược SQLite/migration.
-   Chiến lược localization.
-   Chiến lược testing/CI.
-   Danh sách rủi ro và phương án giảm thiểu.
-   Ước lượng độ khó tương đối, không cần dự báo thời gian thiếu cơ sở.

**Task 2 -- Minimal Vertical Slice**

Sau khi kiến trúc được duyệt:

-   Tạo app shell Android/iOS.
-   Tích hợp Rust core qua FFI.
-   Tạo một tool đơn giản: Unit Converter.
-   Có input, validation, output.
-   Có test Rust.
-   Có localization vi/en.
-   Build và chạy trên cả hai nền tảng.
-   Ghi lại cách build trong README.

**Task 3 -- Tool Platform**

Sau khi vertical slice ổn định:

-   Tool Registry.
-   Tool metadata.
-   Tool execution contract.
-   Search.
-   Favorites/recent.
-   Error model.
-   Module registration.

Chỉ sau đó mới mở rộng các nhóm chức năng MVP.

------------------------------------------------------------------------

# 17. Câu hỏi cần chốt trước khi triển khai sâu

Các mục sau chưa được coi là quyết định cuối cùng:

1.  UI: native SwiftUI + Jetpack Compose, hay dùng framework
    cross-platform?
2.  Có chấp nhận hai lớp UI native để đổi lấy tích hợp OS tốt hơn không?
3.  Có cần tài khoản/cloud sync ngay từ đầu không? Khuyến nghị: không.
4.  Có cần family sharing trong MVP không? Khuyến nghị: chưa.
5.  Database có cần mã hóa toàn bộ ngay từ MVP không? Cần đánh giá
    threat model và phương án quản lý key.
6.  AI provider ưu tiên cloud API hay on-device model? Khuyến nghị:
    thiết kế abstraction trước, chưa bắt buộc tích hợp.
7.  Có cần hỗ trợ tablet/iPad ngay từ đầu không?
8.  Minimum OS versions nào phù hợp với thiết bị mục tiêu và các API cần
    dùng?
9.  Tên thương hiệu, icon và hệ thống thiết kế sẽ được chốt ở giai đoạn
    nào?

------------------------------------------------------------------------

# 18. Tiêu chí thành công của sản phẩm

AIO được xem là đi đúng hướng khi:

-   Người dùng tìm được công cụ cần thiết nhanh.
-   Công cụ hoạt động ổn định và có kết quả đáng tin cậy.
-   Các chức năng P0 hoạt động offline.
-   Dữ liệu cá nhân không bị gửi đi ngoài ý muốn.
-   Người dùng có thể quản lý tài sản, chi phí và công việc định kỳ mà
    không cần nhiều ứng dụng rời.
-   Các module có thể phát triển độc lập.
-   AI giúp giảm thao tác, không làm tăng độ phức tạp.
-   Android và iOS có trải nghiệm nhất quán nhưng vẫn tôn trọng đặc điểm
    từng nền tảng.

**Định hướng cuối cùng:** Xây dựng AIO như một nền tảng tiện ích có thể
mở rộng lâu dài, không phải một ứng dụng nhồi nhét thật nhiều
mini-tools. Ưu tiên chất lượng Rust core, kiến trúc module,
offline-first, quyền riêng tư và khả năng tích hợp workflow.
