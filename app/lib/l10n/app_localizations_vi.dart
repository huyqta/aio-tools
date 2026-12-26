// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'AIO';

  @override
  String get inputLabel => 'Giá trị';

  @override
  String get fromLabel => 'Từ';

  @override
  String get toLabel => 'Sang';

  @override
  String get swapTooltip => 'Đảo chiều';

  @override
  String get copyTooltip => 'Sao chép kết quả';

  @override
  String get copied => 'Đã sao chép';

  @override
  String get clearTooltip => 'Xóa giá trị';

  @override
  String get resultHint => 'Nhập một số để xem kết quả';

  @override
  String get allUnitsTitle => 'Các đơn vị khác';

  @override
  String errorInvalidNumber(String example) {
    return 'Số không hợp lệ. Ví dụ đúng: $example';
  }

  @override
  String get errorNumberTooLong => 'Số quá dài';

  @override
  String get errorNegative => 'Đại lượng này không nhận số âm';

  @override
  String get errorAbsoluteZero => 'Thấp hơn độ không tuyệt đối (−273,15 °C)';

  @override
  String get errorOutOfRange => 'Kết quả quá lớn để hiển thị';

  @override
  String get errorUnexpected => 'Không đổi được đơn vị này';

  @override
  String get startupError => 'AIO không khởi động được. Hãy cài lại ứng dụng.';

  @override
  String get noteMass =>
      'Chỉ và lượng theo quy ước ngành vàng: 1 lượng = 10 chỉ = 37,5 g.';

  @override
  String get noteArea =>
      'Sào Bắc Bộ = 360 m². Sào ở miền Trung và công ở miền Nam có diện tích khác.';

  @override
  String get noteVolume =>
      'Thìa, cốc và gallon theo chuẩn Mỹ. Không dùng để đổi thể tích sang khối lượng.';

  @override
  String get noteEnergy =>
      'cal và kcal là calo nhiệt hóa học (4,184 J). BTU theo chuẩn quốc tế IT.';

  @override
  String get noteData =>
      'kB, MB, GB, TB tính theo 1000. KiB, MiB, GiB, TiB tính theo 1024.';

  @override
  String get quantityLength => 'Chiều dài';

  @override
  String get quantityMass => 'Khối lượng';

  @override
  String get quantityArea => 'Diện tích';

  @override
  String get quantityVolume => 'Thể tích';

  @override
  String get quantityTemperature => 'Nhiệt độ';

  @override
  String get quantityPressure => 'Áp suất';

  @override
  String get quantitySpeed => 'Tốc độ';

  @override
  String get quantityEnergy => 'Năng lượng';

  @override
  String get quantityData => 'Dữ liệu';

  @override
  String get unitMillimeter => 'Milimét';

  @override
  String get unitCentimeter => 'Xentimét';

  @override
  String get unitMeter => 'Mét';

  @override
  String get unitKilometer => 'Kilômét';

  @override
  String get unitInch => 'Inch';

  @override
  String get unitFoot => 'Feet';

  @override
  String get unitYard => 'Yard';

  @override
  String get unitMile => 'Dặm Anh';

  @override
  String get unitNauticalMile => 'Hải lý';

  @override
  String get unitMilligram => 'Miligam';

  @override
  String get unitGram => 'Gam';

  @override
  String get unitKilogram => 'Kilôgam';

  @override
  String get unitTonne => 'Tấn';

  @override
  String get unitOunce => 'Ounce';

  @override
  String get unitPound => 'Pound';

  @override
  String get unitChiVang => 'Chỉ (vàng)';

  @override
  String get unitLuongVang => 'Lượng, cây (vàng)';

  @override
  String get unitSquareCentimeter => 'Xentimét vuông';

  @override
  String get unitSquareMeter => 'Mét vuông';

  @override
  String get unitHectare => 'Hécta';

  @override
  String get unitSquareKilometer => 'Kilômét vuông';

  @override
  String get unitSquareFoot => 'Foot vuông';

  @override
  String get unitAcre => 'Mẫu Anh';

  @override
  String get unitSaoBacBo => 'Sào Bắc Bộ';

  @override
  String get unitMilliliter => 'Mililít';

  @override
  String get unitLiter => 'Lít';

  @override
  String get unitCubicMeter => 'Mét khối';

  @override
  String get unitUsTeaspoon => 'Thìa cà phê (Mỹ)';

  @override
  String get unitUsTablespoon => 'Thìa canh (Mỹ)';

  @override
  String get unitUsFluidOunce => 'Ounce chất lỏng (Mỹ)';

  @override
  String get unitUsCup => 'Cốc (Mỹ)';

  @override
  String get unitUsGallon => 'Gallon (Mỹ)';

  @override
  String get unitCubicFoot => 'Foot khối';

  @override
  String get unitCelsius => 'Độ C';

  @override
  String get unitFahrenheit => 'Độ F';

  @override
  String get unitKelvin => 'Kelvin';

  @override
  String get unitPascal => 'Pascal';

  @override
  String get unitKilopascal => 'Kilopascal';

  @override
  String get unitMegapascal => 'Megapascal';

  @override
  String get unitBar => 'Bar';

  @override
  String get unitAtmosphere => 'Atmosphere';

  @override
  String get unitPsi => 'Pound trên inch vuông';

  @override
  String get unitMmhg => 'Milimét thủy ngân';

  @override
  String get unitMeterPerSecond => 'Mét trên giây';

  @override
  String get unitKilometerPerHour => 'Kilômét trên giờ';

  @override
  String get unitMilePerHour => 'Dặm Anh trên giờ';

  @override
  String get unitFootPerSecond => 'Foot trên giây';

  @override
  String get unitKnot => 'Hải lý trên giờ';

  @override
  String get unitJoule => 'Jun';

  @override
  String get unitKilojoule => 'Kilôjun';

  @override
  String get unitWattHour => 'Oát giờ';

  @override
  String get unitKilowattHour => 'Kilôoát giờ (số điện)';

  @override
  String get unitCalorie => 'Calo';

  @override
  String get unitKilocalorie => 'Kilôcalo';

  @override
  String get unitBtu => 'BTU';

  @override
  String get unitBit => 'Bit';

  @override
  String get unitByte => 'Byte';

  @override
  String get unitKilobyte => 'Kilobyte';

  @override
  String get unitMegabyte => 'Megabyte';

  @override
  String get unitGigabyte => 'Gigabyte';

  @override
  String get unitTerabyte => 'Terabyte';

  @override
  String get unitKibibyte => 'Kibibyte';

  @override
  String get unitMebibyte => 'Mebibyte';

  @override
  String get unitGibibyte => 'Gibibyte';

  @override
  String get unitTebibyte => 'Tebibyte';

  @override
  String get save => 'Lưu';

  @override
  String get delete => 'Xóa';

  @override
  String get cancel => 'Hủy';

  @override
  String get edit => 'Sửa';

  @override
  String get add => 'Thêm';

  @override
  String get close => 'Đóng';

  @override
  String get continueAction => 'Tiếp tục';

  @override
  String get deleteTitle => 'Xóa mục này?';

  @override
  String get deleteBody => 'Không thể hoàn tác.';

  @override
  String get notSet => 'Chưa chọn';

  @override
  String get none => 'Không có';

  @override
  String get note => 'Ghi chú';

  @override
  String get name => 'Tên';

  @override
  String get today => 'Hôm nay';

  @override
  String get favoriteAdd => 'Thêm vào yêu thích';

  @override
  String get favoriteRemove => 'Bỏ khỏi yêu thích';

  @override
  String get searchHint => 'Tìm công cụ';

  @override
  String get searchEmpty => 'Không tìm thấy công cụ phù hợp';

  @override
  String get sectionUpcoming => 'Sắp tới';

  @override
  String get sectionFavorites => 'Yêu thích';

  @override
  String get sectionRecent => 'Gần đây';

  @override
  String get categoryHome => 'Nhà cửa';

  @override
  String get categoryMoney => 'Tiền bạc';

  @override
  String get categoryCalculate => 'Tính toán';

  @override
  String get categoryConvert => 'Đổi đơn vị';

  @override
  String get categoryScan => 'Quét và tạo mã';

  @override
  String get settings => 'Cài đặt';

  @override
  String get errRequired => 'Cần nhập mục này';

  @override
  String get errMustBePositive => 'Phải lớn hơn 0';

  @override
  String get errNegative => 'Không được âm';

  @override
  String get errOutOfRange => 'Giá trị nằm ngoài khoảng cho phép';

  @override
  String get errInvalidDate => 'Ngày không hợp lệ';

  @override
  String get errDateOrder => 'Ngày này phải sau ngày bắt đầu';

  @override
  String get errFutureDate => 'Không được chọn ngày trong tương lai';

  @override
  String get errDuplicateDate => 'Ngày này đã có dữ liệu';

  @override
  String get errReadingTooLow =>
      'Nhỏ hơn lần ghi trước. Nếu vừa thay công tơ, bật \"Công tơ mới\".';

  @override
  String get errReadingTooHigh => 'Lớn hơn lần ghi sau đó';

  @override
  String get errInvalidTiers => 'Các mức phải tăng dần';

  @override
  String get errInUse => 'Mục này đang được dùng nên chưa xóa được';

  @override
  String get errNotFound => 'Mục này không còn tồn tại';

  @override
  String get errWeakPassword => 'Mật khẩu cần ít nhất 8 ký tự';

  @override
  String get errWrongPassword => 'Sai mật khẩu, hoặc file đã bị thay đổi';

  @override
  String get errBadBackup => 'Đây không phải file sao lưu của AIO';

  @override
  String get errNewerData =>
      'Dữ liệu được tạo bởi phiên bản AIO mới hơn. Hãy cập nhật ứng dụng.';

  @override
  String get errStorage =>
      'Không lưu được dữ liệu. Hãy kiểm tra dung lượng trống.';

  @override
  String get errTriangle => 'Ba cạnh này không tạo thành tam giác';

  @override
  String get errDifferentKind =>
      'Chỉ so sánh được cùng loại: khối lượng, thể tích hoặc số lượng';

  @override
  String get toolDate => 'Tính ngày';

  @override
  String get toolTimeZone => 'Đổi múi giờ';

  @override
  String get toolArea => 'Tính diện tích';

  @override
  String get toolVolume => 'Tính thể tích';

  @override
  String get toolEnergy => 'Điện năng thiết bị';

  @override
  String get toolElectricityBill => 'Tính tiền điện';

  @override
  String get toolLoan => 'Tính khoản vay';

  @override
  String get toolCompound => 'Tính lãi kép';

  @override
  String get toolUnitPrice => 'So sánh giá';

  @override
  String get toolElectricity => 'Theo dõi điện';

  @override
  String get toolWater => 'Theo dõi nước';

  @override
  String get toolAssets => 'Tài sản và bảo hành';

  @override
  String get toolMaintenance => 'Bảo trì định kỳ';

  @override
  String get toolExpenses => 'Thu chi';

  @override
  String get toolQrScan => 'Quét mã QR';

  @override
  String get toolQrCreate => 'Tạo mã QR';

  @override
  String get kwDate =>
      'khoảng cách số ngày cộng trừ tháng tuần năm đếm ngược tuổi ngày làm việc lịch days between age countdown';

  @override
  String get kwTimeZone =>
      'giờ quốc tế nước ngoài chênh lệch mỹ nhật hàn úc timezone world clock';

  @override
  String get kwArea =>
      'mét vuông m2 phòng sàn nhà gạch lát sơn tường hình tròn tam giác chữ nhật chu vi mặt bằng';

  @override
  String get kwVolume =>
      'mét khối m3 lít bể nước thùng hộp phòng hình trụ cầu tường';

  @override
  String get kwEnergy =>
      'công suất oát watt kwh máy lạnh tủ lạnh thiết bị tốn điện mỗi tháng';

  @override
  String get kwElectricityBill =>
      'hóa đơn số điện kwh evn bậc thang giá điện bao nhiêu tiền';

  @override
  String get kwLoan =>
      'vay ngân hàng trả góp lãi suất mua nhà mua xe dư nợ gốc thế chấp';

  @override
  String get kwCompound => 'tiết kiệm gửi ngân hàng đầu tư lãi suất tích lũy';

  @override
  String get kwUnitPrice => 'giá mỗi đơn vị rẻ hơn siêu thị đơn giá mua sắm';

  @override
  String get kwElectricity =>
      'ghi số điện công tơ đồng hồ điện chỉ số kwh hóa đơn tiêu thụ';

  @override
  String get kwWater =>
      'ghi số nước đồng hồ nước chỉ số khối m3 hóa đơn tiêu thụ';

  @override
  String get kwAssets =>
      'đồ đạc thiết bị nội thất hạn bảo hành serial kiểm kê ngày mua máy lạnh tủ lạnh';

  @override
  String get kwMaintenance =>
      'lịch vệ sinh máy lạnh thay lọc nước cần định kỳ sửa chữa nhắc bao giờ thay dầu';

  @override
  String get kwExpenses =>
      'chi tiêu tiền thu nhập lương sổ ngân sách danh mục mua';

  @override
  String get kwQrScan => 'máy quét mã vạch barcode camera đọc';

  @override
  String get kwQrCreate => 'sinh mã qr wifi đường dẫn liên kết văn bản';

  @override
  String get kwConvert => 'đổi chuyển sang ra quy đổi';

  @override
  String get kwLength =>
      'mét m cm mm km feet foot ft inch in yard dặm mile hải lý';

  @override
  String get kwMass =>
      'cân nặng kg kí gam g tấn pound lb ounce oz lượng chỉ vàng cây';

  @override
  String get kwAreaUnit => 'm2 hecta ha sào mẫu acre km2';

  @override
  String get kwVolumeUnit => 'lít ml gallon cốc thìa cup tbsp tsp m3 khối';

  @override
  String get kwTemperature =>
      'nhiệt độ độ c độ f fahrenheit celsius kelvin sốt';

  @override
  String get kwPressure => 'áp suất bar psi pa atm lốp xe bơm mmhg huyết áp';

  @override
  String get kwSpeed => 'vận tốc km/h m/s mph knot';

  @override
  String get kwEnergyUnit => 'kwh calo kcal jun joule btu';

  @override
  String get kwData => 'dung lượng byte kb mb gb tb gib bit';

  @override
  String get dateModeDifference => 'Khoảng cách';

  @override
  String get dateModeAdd => 'Cộng, trừ';

  @override
  String get dateStart => 'Từ ngày';

  @override
  String get dateEnd => 'Đến ngày';

  @override
  String get dateIncludeEnd => 'Tính cả ngày cuối';

  @override
  String get dateWeekdays => 'Thứ Hai đến thứ Sáu, chưa trừ ngày lễ';

  @override
  String get dateAdd => 'Cộng';

  @override
  String get dateSubtract => 'Trừ';

  @override
  String get dateAmount => 'Số lượng';

  @override
  String get dateUnit => 'Đơn vị';

  @override
  String get unitDay => 'Ngày';

  @override
  String get unitWeek => 'Tuần';

  @override
  String get unitMonth => 'Tháng';

  @override
  String get unitYear => 'Năm';

  @override
  String get zoneAt => 'Thời điểm';

  @override
  String get zoneFrom => 'Ở';

  @override
  String get zoneTo => 'Là mấy giờ ở';

  @override
  String get zoneSame => 'Cùng giờ';

  @override
  String get shape => 'Hình';

  @override
  String get shapeRectangle => 'Hình chữ nhật';

  @override
  String get shapeTriangle => 'Tam giác';

  @override
  String get shapeTrapezoid => 'Hình thang';

  @override
  String get shapeCircle => 'Hình tròn';

  @override
  String get shapeRoom => 'Căn phòng';

  @override
  String get shapeBox => 'Hình hộp, thùng, bể';

  @override
  String get shapeCylinder => 'Hình trụ, bồn tròn';

  @override
  String get shapeSphere => 'Hình cầu';

  @override
  String get dimLength => 'Chiều dài';

  @override
  String get dimWidth => 'Chiều rộng';

  @override
  String get dimHeight => 'Chiều cao';

  @override
  String get dimSideA => 'Cạnh a';

  @override
  String get dimSideB => 'Cạnh b';

  @override
  String get dimSideC => 'Cạnh c';

  @override
  String get dimBaseA => 'Đáy lớn';

  @override
  String get dimBaseB => 'Đáy nhỏ';

  @override
  String get dimDiameter => 'Đường kính';

  @override
  String get lengthUnit => 'Đơn vị đo';

  @override
  String get measureArea => 'Diện tích';

  @override
  String get measurePerimeter => 'Chu vi';

  @override
  String get measureFloor => 'Sàn';

  @override
  String get measureWalls => 'Bốn bức tường';

  @override
  String get measureVolume => 'Thể tích';

  @override
  String get measureSurface => 'Diện tích bề mặt';

  @override
  String get noteRoom =>
      'Diện tích tường chưa trừ cửa. Khi mua gạch hoặc sơn, nên cộng thêm hao hụt.';

  @override
  String get energyWatts => 'Công suất';

  @override
  String get energyHours => 'Số giờ dùng mỗi ngày';

  @override
  String get energyDays => 'Số ngày dùng mỗi tháng';

  @override
  String get energyCount => 'Số thiết bị';

  @override
  String get energyMonthlyUse => 'Cả nhà đang dùng mỗi tháng';

  @override
  String get energyMonthlyUseHelp => 'Nhập để biết hóa đơn tăng bao nhiêu';

  @override
  String get energyExtraCost => 'Hóa đơn tăng thêm mỗi tháng, gồm VAT';

  @override
  String get energyNote =>
      'Thiết bị có chế độ tự ngắt như máy lạnh, tủ lạnh thường dùng ít hơn con số này.';

  @override
  String get hoursShort => 'giờ';

  @override
  String get billUse => 'Điện tiêu thụ';

  @override
  String get billHouseholds => 'Số hộ dùng chung công tơ';

  @override
  String get billTotal => 'Tổng tiền';

  @override
  String get billSubtotal => 'Tiền điện';

  @override
  String get billNote =>
      'Theo giá bán lẻ điện sinh hoạt của Bộ Công Thương, cho đúng một tháng. Hóa đơn thật có thể chênh nhẹ.';

  @override
  String get loanPrincipal => 'Số tiền vay';

  @override
  String get loanRate => 'Lãi suất mỗi năm';

  @override
  String get loanMonths => 'Thời hạn';

  @override
  String get monthsShort => 'tháng';

  @override
  String get loanAnnuity => 'Trả đều mỗi tháng';

  @override
  String get loanEqualPrincipal => 'Dư nợ giảm dần';

  @override
  String get loanMonthly => 'Trả mỗi tháng';

  @override
  String get loanFirst => 'Tháng đầu';

  @override
  String get loanLast => 'Tháng cuối';

  @override
  String get loanInterest => 'Tổng lãi';

  @override
  String get loanPaid => 'Tổng phải trả';

  @override
  String get loanSchedule => 'Lịch trả nợ';

  @override
  String get loanBalance => 'Còn nợ';

  @override
  String get loanPart => 'Gốc';

  @override
  String get loanInterestShort => 'Lãi';

  @override
  String get loanNote =>
      'Tính với lãi suất cố định, chưa gồm phí. Đây không phải lời khuyên tài chính.';

  @override
  String get growthPrincipal => 'Số tiền ban đầu';

  @override
  String get growthMonthly => 'Góp thêm mỗi tháng';

  @override
  String get growthYears => 'Số năm';

  @override
  String get growthCompounds => 'Nhập lãi vào gốc';

  @override
  String get growthEveryMonth => 'Mỗi tháng';

  @override
  String get growthEveryQuarter => 'Mỗi quý';

  @override
  String get growthEveryHalf => 'Mỗi 6 tháng';

  @override
  String get growthEveryYear => 'Mỗi năm';

  @override
  String get growthFinal => 'Số tiền cuối cùng';

  @override
  String get growthContributed => 'Đã góp';

  @override
  String get growthInterest => 'Tiền lãi';

  @override
  String get growthNote =>
      'Khoản góp được cộng vào cuối tháng. Chưa trừ thuế và lạm phát.';

  @override
  String get priceValue => 'Giá';

  @override
  String get priceQuantity => 'Lượng';

  @override
  String get priceAddItem => 'Thêm sản phẩm';

  @override
  String get priceCheapest => 'Rẻ nhất';

  @override
  String get priceRemove => 'Bỏ sản phẩm';

  @override
  String get unitPiece => 'Cái';

  @override
  String get unitPieceShort => 'cái';

  @override
  String get meterAdd => 'Thêm công tơ';

  @override
  String get meterAddWater => 'Thêm đồng hồ nước';

  @override
  String get meterEmpty =>
      'Thêm công tơ, ghi chỉ số mỗi tháng, AIO tính lượng dùng và tiền.';

  @override
  String get meterEdit => 'Thông tin công tơ';

  @override
  String get meterTariff => 'Biểu giá';

  @override
  String get meterRemind => 'Nhắc ghi chỉ số vào ngày';

  @override
  String get meterRemindOff => 'Không nhắc';

  @override
  String get meterDeleteBody =>
      'Mọi chỉ số đã ghi cũng bị xóa. Không thể hoàn tác.';

  @override
  String get readingAdd => 'Ghi chỉ số';

  @override
  String get readingEdit => 'Sửa chỉ số';

  @override
  String get readingValue => 'Chỉ số trên công tơ';

  @override
  String get readingDate => 'Ngày ghi';

  @override
  String get readingIsStart => 'Công tơ mới';

  @override
  String get readingIsStartHelp =>
      'Bật khi vừa thay công tơ, để không trừ với số cũ';

  @override
  String get readingFirst => 'Lần ghi đầu tiên';

  @override
  String get readingScan => 'Chụp ảnh công tơ';

  @override
  String get readingPick => 'Chọn đúng số trên công tơ';

  @override
  String get readingPickHelp => 'Hãy so lại với công tơ. Máy đọc có thể sai.';

  @override
  String get readingScanNone =>
      'Không đọc được số nào. Hãy chụp gần và rõ hơn, hoặc nhập tay.';

  @override
  String get readingFromScan => 'Đọc từ ảnh';

  @override
  String get readingHistory => 'Các lần ghi';

  @override
  String get periodHistory => 'Lượng dùng các kỳ';

  @override
  String get periodDaily => 'Trung bình mỗi ngày';

  @override
  String get periodUnusual => 'Cao hơn hẳn các kỳ trước';

  @override
  String get periodNeedTwo => 'Cần hai lần ghi để tính lượng dùng.';

  @override
  String get periodNoPrice => 'Chưa có biểu giá cho kỳ này';

  @override
  String get billDetails => 'Chi tiết tiền';

  @override
  String get exportCsv => 'Xuất file CSV';

  @override
  String get exported => 'Đã lưu file';

  @override
  String get csvReadOn => 'Ngày ghi';

  @override
  String get csvValue => 'Chỉ số';

  @override
  String get csvUsed => 'Lượng dùng';

  @override
  String get csvDays => 'Số ngày';

  @override
  String get csvSubtotal => 'Tiền trước VAT';

  @override
  String get csvVat => 'VAT';

  @override
  String get csvTotal => 'Tổng tiền';

  @override
  String get csvNote => 'Ghi chú';

  @override
  String get csvCategory => 'Danh mục';

  @override
  String get csvAmount => 'Số tiền';

  @override
  String get tariffs => 'Biểu giá';

  @override
  String get tariffBuiltin => 'Điện sinh hoạt EVN';

  @override
  String get tariffNew => 'Tạo biểu giá riêng';

  @override
  String get tariffNewHelp =>
      'Dùng khi chủ nhà thu giá riêng, hoặc cho tiền nước';

  @override
  String get tariffEdit => 'Biểu giá riêng';

  @override
  String get tariffEffective => 'Áp dụng từ ngày';

  @override
  String get tariffVat => 'VAT';

  @override
  String get tariffTierLimit => 'Đến mức';

  @override
  String get tariffTierLast => 'Phần còn lại';

  @override
  String get tariffTierPrice => 'Đơn giá';

  @override
  String get tariffAddTier => 'Thêm bậc';

  @override
  String get tariffRemoveTier => 'Bỏ bậc';

  @override
  String get tariffAddVersion => 'Thêm đợt giá mới';

  @override
  String get tariffRemoveVersion => 'Bỏ đợt giá này';

  @override
  String get tariffTiersHelp =>
      'Mức tính cho một tháng. Giá đồng hạng thì chỉ cần một dòng.';

  @override
  String get assetAdd => 'Thêm tài sản';

  @override
  String get assetEdit => 'Thông tin tài sản';

  @override
  String get assetEmpty =>
      'Lưu đồ đạc, ngày mua và hạn bảo hành để khỏi lục tìm giấy tờ.';

  @override
  String get assetCategory => 'Loại';

  @override
  String get assetCatAppliance => 'Điện máy';

  @override
  String get assetCatElectronics => 'Điện tử';

  @override
  String get assetCatFurniture => 'Nội thất';

  @override
  String get assetCatVehicle => 'Xe cộ';

  @override
  String get assetCatTool => 'Dụng cụ';

  @override
  String get assetCatOther => 'Khác';

  @override
  String get assetLocation => 'Vị trí';

  @override
  String get assetBrand => 'Thương hiệu';

  @override
  String get assetModel => 'Model';

  @override
  String get assetSerial => 'Số serial';

  @override
  String get assetSupplier => 'Nơi mua';

  @override
  String get assetPurchased => 'Ngày mua';

  @override
  String get assetPrice => 'Giá mua';

  @override
  String get assetWarrantyUntil => 'Bảo hành đến';

  @override
  String get assetWarrantyExpired => 'Đã hết bảo hành';

  @override
  String get assetNoWarranty => 'Chưa ghi hạn bảo hành';

  @override
  String get assetDeleteBody =>
      'Lịch bảo trì và lịch sử sửa chữa của tài sản này cũng bị xóa.';

  @override
  String get assetServiceCost => 'Tổng chi phí bảo trì, sửa chữa';

  @override
  String get taskAdd => 'Thêm việc bảo trì';

  @override
  String get taskEdit => 'Việc bảo trì';

  @override
  String get taskEmpty =>
      'Thêm việc lặp lại như vệ sinh máy lạnh hay thay lõi lọc nước. AIO sẽ nhắc khi đến hạn.';

  @override
  String get taskRepeat => 'Lặp lại';

  @override
  String get taskOnce => 'Một lần';

  @override
  String get taskNext => 'Lần tới';

  @override
  String get taskAsset => 'Tài sản';

  @override
  String get taskFinished => 'Đã xong';

  @override
  String get taskComplete => 'Đã làm xong';

  @override
  String get logAdd => 'Ghi sửa chữa';

  @override
  String get logTitle => 'Nội dung';

  @override
  String get logDate => 'Ngày làm';

  @override
  String get logCost => 'Chi phí';

  @override
  String get logProvider => 'Đơn vị thực hiện';

  @override
  String get logAddExpense => 'Ghi vào sổ thu chi';

  @override
  String get logHistory => 'Lịch sử';

  @override
  String get expenseAdd => 'Thêm khoản thu chi';

  @override
  String get expenseEdit => 'Khoản thu chi';

  @override
  String get expenseEmpty => 'Chưa có khoản nào trong tháng này.';

  @override
  String get expenseOut => 'Chi';

  @override
  String get expenseIn => 'Thu';

  @override
  String get expenseAmount => 'Số tiền';

  @override
  String get expenseDate => 'Ngày';

  @override
  String get expenseCategory => 'Danh mục';

  @override
  String get expenseBalance => 'Còn lại';

  @override
  String get expenseByCategory => 'Theo danh mục';

  @override
  String get expenseEntries => 'Các khoản';

  @override
  String get expensePrevMonth => 'Tháng trước';

  @override
  String get expenseNextMonth => 'Tháng sau';

  @override
  String get categories => 'Danh mục';

  @override
  String get categoryAdd => 'Thêm danh mục';

  @override
  String get catFood => 'Ăn uống';

  @override
  String get catTransport => 'Đi lại';

  @override
  String get catHome => 'Nhà cửa';

  @override
  String get catUtilities => 'Điện, nước, mạng';

  @override
  String get catHealth => 'Sức khỏe';

  @override
  String get catEducation => 'Học hành';

  @override
  String get catShopping => 'Mua sắm';

  @override
  String get catLeisure => 'Giải trí';

  @override
  String get catOtherExpense => 'Chi khác';

  @override
  String get catSalary => 'Lương';

  @override
  String get catOtherIncome => 'Thu khác';

  @override
  String get qrText => 'Nội dung';

  @override
  String get qrTextHelp => 'Văn bản hoặc đường dẫn';

  @override
  String get qrScanHelp => 'Đưa mã vào giữa khung hình';

  @override
  String get qrResult => 'Nội dung mã';

  @override
  String get qrCopy => 'Sao chép';

  @override
  String get qrAgain => 'Quét tiếp';

  @override
  String get qrLinkWarning =>
      'Đây là đường dẫn. Chỉ mở nếu bạn tin nơi đặt mã này.';

  @override
  String get qrSave => 'Lưu ảnh PNG';

  @override
  String get cameraDenied =>
      'AIO chưa được dùng camera. Hãy cấp quyền trong cài đặt của máy.';

  @override
  String get cameraUnavailable => 'Không mở được camera trên máy này';

  @override
  String remindMeter(String name) {
    return 'Ghi chỉ số: $name';
  }

  @override
  String remindMaintenance(String name) {
    return 'Bảo trì: $name';
  }

  @override
  String remindWarranty(String name) {
    return 'Sắp hết bảo hành: $name';
  }

  @override
  String get notifyChannel => 'Nhắc việc nhà';

  @override
  String get notifyTitle => 'Bật thông báo nhắc việc?';

  @override
  String get notifyBody =>
      'AIO gửi thông báo lúc 9 giờ sáng vào ngày cần làm. Thông báo được tạo ngay trên máy, không qua Internet.';

  @override
  String get notifyLater => 'Để sau';

  @override
  String get notifyEnable => 'Bật';

  @override
  String get settingsReminders => 'Thông báo nhắc việc';

  @override
  String get settingsRemindersHelp => 'Ghi chỉ số, bảo trì, hết bảo hành';

  @override
  String get settingsRemindersDenied =>
      'Hệ thống đang chặn thông báo của AIO. Hãy cho phép trong cài đặt của máy.';

  @override
  String get settingsData => 'Dữ liệu';

  @override
  String get settingsDataHelp =>
      'Dữ liệu chỉ nằm trên máy này. Hãy sao lưu trước khi đổi máy hoặc gỡ ứng dụng.';

  @override
  String get backupExport => 'Sao lưu ra file';

  @override
  String get backupExportHelp => 'File được mã hóa bằng mật khẩu của bạn';

  @override
  String get backupImport => 'Khôi phục từ file';

  @override
  String get backupImportHelp => 'Thay toàn bộ dữ liệu hiện có';

  @override
  String get backupPassword => 'Mật khẩu sao lưu';

  @override
  String get backupPasswordNew =>
      'Quên mật khẩu này thì không mở lại được file. Không ai khôi phục giúp bạn được.';

  @override
  String get backupPasswordRepeat => 'Nhập lại mật khẩu';

  @override
  String get backupPasswordMismatch => 'Hai mật khẩu không giống nhau';

  @override
  String get backupImportTitle => 'Thay toàn bộ dữ liệu?';

  @override
  String get backupImportBody =>
      'Dữ liệu hiện có trên máy sẽ được thay bằng dữ liệu trong file.';

  @override
  String get backupImportAction => 'Khôi phục';

  @override
  String get backupDone => 'Đã sao lưu';

  @override
  String get backupRestored => 'Đã khôi phục dữ liệu';

  @override
  String get eraseAll => 'Xóa toàn bộ dữ liệu';

  @override
  String get eraseAllBody =>
      'Mọi công tơ, tài sản, thu chi và cài đặt sẽ mất vĩnh viễn, kể cả các bản sao trên máy này.';

  @override
  String get eraseDone => 'Đã xóa toàn bộ dữ liệu';

  @override
  String get about => 'Giới thiệu';

  @override
  String get aboutPrivacy =>
      'AIO không kết nối Internet, không có quảng cáo và không thu thập dữ liệu.';

  @override
  String get licenses => 'Giấy phép mã nguồn mở';

  @override
  String dateTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ngày',
    );
    return '$_temp0';
  }

  @override
  String dateParts(int years, int months, int days) {
    return '$years năm $months tháng $days ngày';
  }

  @override
  String dateWeekdayCount(int count) {
    return '$count ngày làm việc';
  }

  @override
  String zoneAhead(String hours) {
    return 'Nhanh hơn $hours';
  }

  @override
  String zoneBehind(String hours) {
    return 'Chậm hơn $hours';
  }

  @override
  String billTier(int tier) {
    return 'Bậc $tier';
  }

  @override
  String billVat(String percent) {
    return 'VAT $percent%';
  }

  @override
  String billFrom(String date) {
    return 'Giá từ $date';
  }

  @override
  String loanMonth(int month) {
    return 'Tháng $month';
  }

  @override
  String growthYear(int year) {
    return 'Năm $year';
  }

  @override
  String priceItem(int index) {
    return 'Sản phẩm $index';
  }

  @override
  String priceMore(String percent) {
    return 'Đắt hơn $percent%';
  }

  @override
  String periodRange(String from, String to, int days) {
    return '$from đến $to, $days ngày';
  }

  @override
  String periodUp(String percent) {
    return 'Tăng $percent% so với kỳ trước';
  }

  @override
  String periodDown(String percent) {
    return 'Giảm $percent% so với kỳ trước';
  }

  @override
  String readingPrevious(String value, String date) {
    return 'Lần trước: $value ngày $date';
  }

  @override
  String assetWarrantyLeft(int days) {
    return 'Còn bảo hành $days ngày';
  }

  @override
  String taskEvery(int months) {
    return 'Mỗi $months tháng';
  }

  @override
  String dueIn(int days) {
    return 'Còn $days ngày';
  }

  @override
  String dueLate(int days) {
    return 'Quá hạn $days ngày';
  }

  @override
  String dayOfMonth(int day) {
    return 'Ngày $day';
  }

  @override
  String get errOdometer => 'Số km không khớp với các lần đổ trước hoặc sau';

  @override
  String get errInvalidFormat => 'Nội dung không đúng định dạng';

  @override
  String get toolVehicles => 'Xe cộ';

  @override
  String get toolFood => 'Thực phẩm và hạn dùng';

  @override
  String get toolShopping => 'Danh sách mua sắm';

  @override
  String get toolRecurring => 'Khoản định kỳ';

  @override
  String get toolDiscount => 'Tính giá sau giảm';

  @override
  String get toolSplitBill => 'Chia hóa đơn';

  @override
  String get toolTripCost => 'Chi phí chuyến đi';

  @override
  String get toolRecipe => 'Chỉnh định lượng món ăn';

  @override
  String get toolImage => 'Thu nhỏ và nén ảnh';

  @override
  String get toolText => 'Xử lý văn bản';

  @override
  String get toolPassword => 'Tạo mật khẩu';

  @override
  String get toolJson => 'Định dạng JSON';

  @override
  String get toolBase64 => 'Base64';

  @override
  String get toolHash => 'Mã băm SHA';

  @override
  String get toolUuid => 'Tạo UUID';

  @override
  String get toolTimestamp => 'Đổi Unix timestamp';

  @override
  String get categoryData => 'Ảnh, văn bản và dữ liệu';

  @override
  String get kwVehicles =>
      'ô tô xe máy xăng dầu đổ nhiên liệu tiêu hao lít trên 100km đăng kiểm bảo hiểm biển số';

  @override
  String get kwFood =>
      'tủ lạnh tủ đông hết hạn đồ ăn sữa thịt bảo quản lãng phí';

  @override
  String get kwShopping => 'đi chợ siêu thị cần mua ghi nhớ';

  @override
  String get kwRecurring =>
      'thuê bao đăng ký netflix tiền nhà internet mỗi tháng trả góp hóa đơn nhắc';

  @override
  String get kwDiscount => 'khuyến mãi sale phần trăm mã giảm giá voucher';

  @override
  String get kwSplitBill => 'chia tiền ăn nhà hàng bạn bè mỗi người tip';

  @override
  String get kwTripCost => 'đi xa xăng cầu đường phí quãng đường mỗi người';

  @override
  String get kwRecipe => 'nấu ăn công thức khẩu phần số người nguyên liệu';

  @override
  String get kwImage =>
      'resize giảm dung lượng jpg png webp heic đổi định dạng chụp hình';

  @override
  String get kwText => 'đếm từ ký tự chữ hoa chữ thường bỏ dấu sắp xếp dòng';

  @override
  String get kwPassword => 'ngẫu nhiên bảo mật mạnh password';

  @override
  String get kwJson => 'format validate kiểm tra làm đẹp lập trình';

  @override
  String get kwBase64 => 'encode decode mã hóa giải mã lập trình';

  @override
  String get kwHash => 'sha256 sha512 checksum kiểm tra lập trình';

  @override
  String get kwUuid => 'guid mã định danh ngẫu nhiên lập trình';

  @override
  String get kwTimestamp => 'epoch unix thời gian giây mili giây lập trình';

  @override
  String get photos => 'Ảnh';

  @override
  String get photoAdd => 'Chụp ảnh';

  @override
  String get photoPick => 'Chọn ảnh có sẵn';

  @override
  String get photoRemove => 'Bỏ ảnh này';

  @override
  String get photoView => 'Xem ảnh';

  @override
  String get photoFailed => 'Không lấy được ảnh';

  @override
  String get photoUnsaved => 'Ảnh được lưu khi bấm Lưu';

  @override
  String get lockSetting => 'Khóa ứng dụng';

  @override
  String get lockSettingHelp =>
      'Hỏi vân tay, khuôn mặt hoặc mã mở máy khi mở AIO';

  @override
  String get lockUnavailable => 'Hãy đặt khóa màn hình cho máy trước';

  @override
  String get lockReason => 'Mở khóa AIO';

  @override
  String get lockTitle => 'AIO đang khóa';

  @override
  String get lockOpen => 'Mở khóa';

  @override
  String get budget => 'Hạn mức mỗi tháng';

  @override
  String get budgetHelp => 'Để trống nếu không muốn đặt hạn mức';

  @override
  String get recurringAdd => 'Thêm khoản định kỳ';

  @override
  String get recurringEdit => 'Khoản định kỳ';

  @override
  String get recurringEmpty =>
      'Thêm tiền nhà, Internet, thuê bao… AIO nhắc khi đến kỳ và ghi vào sổ giúp bạn.';

  @override
  String get recurringNext => 'Kỳ tới';

  @override
  String get recurringMonthly => 'Khoản chi cố định mỗi tháng';

  @override
  String get recurringRecord => 'Ghi vào sổ';

  @override
  String get recurringSkip => 'Bỏ qua kỳ này';

  @override
  String get recurringRecorded => 'Đã ghi vào sổ';

  @override
  String remindRecurring(String name) {
    return 'Đến kỳ: $name';
  }

  @override
  String remindInspection(String name) {
    return 'Sắp hết đăng kiểm: $name';
  }

  @override
  String remindInsurance(String name) {
    return 'Sắp hết bảo hiểm xe: $name';
  }

  @override
  String remindFood(String name) {
    return 'Sắp hết hạn: $name';
  }

  @override
  String get vehicleAdd => 'Thêm xe';

  @override
  String get vehicleEdit => 'Thông tin xe';

  @override
  String get vehicleEmpty =>
      'Thêm xe để ghi các lần đổ xăng, xem mức tiêu hao và được nhắc hạn đăng kiểm, bảo hiểm.';

  @override
  String get vehiclePlate => 'Biển số';

  @override
  String get vehicleEnergy => 'Nhiên liệu';

  @override
  String get energyPetrol => 'Xăng';

  @override
  String get energyDiesel => 'Dầu';

  @override
  String get energyElectric => 'Điện';

  @override
  String get vehicleInspection => 'Hạn đăng kiểm';

  @override
  String get vehicleInsurance => 'Hạn bảo hiểm';

  @override
  String get vehicleService => 'Bảo trì, sửa chữa, ảnh';

  @override
  String get vehicleDeleteBody =>
      'Lịch sử đổ xăng, bảo trì và sửa chữa của xe cũng bị xóa.';

  @override
  String get vehicleAverage => 'Tiêu hao trung bình';

  @override
  String get vehicleCostPerKm => 'Chi phí nhiên liệu mỗi km';

  @override
  String get vehicleTotalFuel => 'Tổng tiền nhiên liệu';

  @override
  String get vehicleNeedTwoFull =>
      'Cần hai lần đổ đầy bình để tính mức tiêu hao.';

  @override
  String get fuelAdd => 'Ghi lần đổ';

  @override
  String get fuelEdit => 'Lần đổ';

  @override
  String get fuelHistory => 'Các lần đổ';

  @override
  String get fuelDate => 'Ngày đổ';

  @override
  String get fuelOdometer => 'Số km trên đồng hồ';

  @override
  String get fuelQuantity => 'Lượng đổ';

  @override
  String get fuelCost => 'Số tiền';

  @override
  String get fuelFull => 'Đổ đầy bình';

  @override
  String get fuelFullHelp =>
      'Mức tiêu hao tính từ lần đầy bình này đến lần đầy bình sau';

  @override
  String get foodAdd => 'Thêm thực phẩm';

  @override
  String get foodEdit => 'Thực phẩm';

  @override
  String get foodEmpty =>
      'Thêm đồ trong tủ lạnh cùng hạn dùng. AIO nhắc trước 2 ngày.';

  @override
  String get foodPlace => 'Nơi để';

  @override
  String get placeFridge => 'Ngăn mát';

  @override
  String get placeFreezer => 'Ngăn đông';

  @override
  String get placePantry => 'Tủ bếp';

  @override
  String get foodQuantity => 'Số lượng';

  @override
  String get foodExpires => 'Hạn dùng';

  @override
  String get foodEaten => 'Đã dùng hết';

  @override
  String get foodWasted => 'Đã bỏ đi';

  @override
  String get foodUndo => 'Hoàn tác';

  @override
  String get foodSafety =>
      'Hạn dùng chỉ để nhắc. Thực phẩm có mùi hoặc màu lạ thì nên bỏ, kể cả khi còn hạn.';

  @override
  String get shoppingHint => 'Cần mua gì?';

  @override
  String get shoppingEmpty => 'Danh sách đang trống.';

  @override
  String get shoppingClear => 'Xóa các món đã mua';

  @override
  String get tripDistance => 'Quãng đường';

  @override
  String get tripConsumption => 'Tiêu hao trên 100 km';

  @override
  String get tripFuelPrice => 'Giá nhiên liệu';

  @override
  String get tripExtra => 'Cầu đường, gửi xe';

  @override
  String get tripPeople => 'Số người';

  @override
  String get tripPerPerson => 'Mỗi người';

  @override
  String get tripFuel => 'Nhiên liệu';

  @override
  String get tripTotal => 'Tổng chi phí';

  @override
  String get discountPrice => 'Giá gốc';

  @override
  String get discountPercent => 'Giảm';

  @override
  String get discountExtra => 'Giảm thêm trên giá đã giảm';

  @override
  String get discountResult => 'Giá phải trả';

  @override
  String get discountSaved => 'Tiết kiệm';

  @override
  String get splitTotal => 'Tổng hóa đơn';

  @override
  String get splitTip => 'Tiền tip';

  @override
  String get splitRound => 'Làm tròn lên';

  @override
  String get splitNoRound => 'Không làm tròn';

  @override
  String get splitExtra => 'Dư ra';

  @override
  String get recipeServings => 'Công thức cho';

  @override
  String get recipeWanted => 'Cần nấu cho';

  @override
  String get recipeInput => 'Nguyên liệu, mỗi dòng một thứ';

  @override
  String get recipeSample => '200 g thịt bò\n1/2 thìa muối\n2 quả trứng';

  @override
  String get recipeNote =>
      'Chỉ nhân số ở đầu dòng. Thời gian và nhiệt độ nấu không tăng theo tỷ lệ.';

  @override
  String get peopleShort => 'người';

  @override
  String get imageChoose => 'Chọn ảnh';

  @override
  String get imageSize => 'Cạnh dài nhất';

  @override
  String get imageOriginalSize => 'Giữ nguyên';

  @override
  String get imageFormat => 'Định dạng';

  @override
  String get imageQuality => 'Chất lượng';

  @override
  String get imageBefore => 'Trước';

  @override
  String get imageAfter => 'Sau';

  @override
  String get imageSave => 'Lưu ảnh';

  @override
  String get imageFailed => 'Không đọc được ảnh này';

  @override
  String get imagePrivacy =>
      'Vị trí chụp và thông tin máy ảnh được gỡ khỏi ảnh mới.';

  @override
  String get imagePng =>
      'PNG không giảm chất lượng, nên file có thể lớn hơn ảnh gốc.';

  @override
  String get textInput => 'Nội dung';

  @override
  String get textUpper => 'CHỮ HOA';

  @override
  String get textLower => 'chữ thường';

  @override
  String get textTitle => 'Viết Hoa Đầu Từ';

  @override
  String get textNoAccents => 'Bỏ dấu';

  @override
  String get textTidy => 'Dọn khoảng trắng';

  @override
  String get textSort => 'Xếp dòng A đến Z';

  @override
  String get textUnique => 'Bỏ dòng trùng';

  @override
  String get jsonPretty => 'Dễ đọc';

  @override
  String get jsonCompact => 'Thu gọn';

  @override
  String get base64Encode => 'Mã hóa';

  @override
  String get base64Decode => 'Giải mã';

  @override
  String get base64Note =>
      'Base64 không phải là bảo mật. Ai cũng giải mã được.';

  @override
  String get uuidRandom => 'Ngẫu nhiên (v4)';

  @override
  String get uuidOrdered => 'Theo thời gian (v7)';

  @override
  String get generateAgain => 'Tạo mã khác';

  @override
  String get passwordAgain => 'Tạo mật khẩu khác';

  @override
  String get passwordSymbols => 'Có ký hiệu như ! @ #';

  @override
  String get passwordNote =>
      'AIO không lưu mật khẩu này. Hãy cất vào trình quản lý mật khẩu.';

  @override
  String get timestampInput => 'Timestamp hoặc thời điểm ISO';

  @override
  String get timestampLocal => 'Giờ trên máy này';

  @override
  String get timestampSeconds => 'Giây';

  @override
  String get timestampMillis => 'Mili giây';

  @override
  String budgetLeft(String left, String budget) {
    return 'Còn $left trong hạn mức $budget';
  }

  @override
  String budgetOver(String over, String budget) {
    return 'Vượt $over so với hạn mức $budget';
  }

  @override
  String foodStats(int eaten, int wasted) {
    return '30 ngày qua: dùng hết $eaten, bỏ đi $wasted';
  }

  @override
  String textCounts(int words, int characters, int noSpaces, int lines) {
    return '$words từ, $characters ký tự ($noSpaces không tính khoảng trắng), $lines dòng';
  }

  @override
  String jsonError(int line, int column) {
    return 'JSON sai ở dòng $line, cột $column';
  }

  @override
  String passwordLength(int length) {
    return 'Độ dài: $length';
  }

  @override
  String get errPdfLocked =>
      'PDF này có mật khẩu hoặc bị giới hạn quyền chỉnh sửa';

  @override
  String get errNoPages => 'Phải còn lại ít nhất một trang';

  @override
  String get errAlreadySmall =>
      'File này đã gọn, nén thêm không nhỏ hơn đáng kể';

  @override
  String get toolOhm => 'Định luật Ohm';

  @override
  String get toolOcrText => 'Lấy chữ từ ảnh';

  @override
  String get toolPdfMerge => 'Ghép PDF';

  @override
  String get toolPdfPages => 'Tách, xóa, xoay trang PDF';

  @override
  String get toolPdfCompress => 'Nén PDF';

  @override
  String get toolImagesToPdf => 'Ảnh thành PDF';

  @override
  String get toolCsv => 'Xem file CSV';

  @override
  String get toolRegex => 'Thử biểu thức chính quy';

  @override
  String get kwOhm => 'điện áp dòng điện điện trở công suất vôn ampe watt';

  @override
  String get kwOcrText => 'ocr nhận dạng chữ chép văn bản chụp tài liệu';

  @override
  String get kwPdfMerge => 'nối gộp kết hợp tài liệu file';

  @override
  String get kwPdfPages => 'cắt trích sắp xếp thứ tự tài liệu file';

  @override
  String get kwPdfCompress => 'giảm dung lượng nhỏ tài liệu scan file';

  @override
  String get kwImagesToPdf => 'scan chụp giấy tờ jpg png tài liệu';

  @override
  String get kwCsv => 'bảng dữ liệu excel mở cột dòng';

  @override
  String get kwRegex => 'regexp tìm thay thế mẫu lập trình';

  @override
  String get ohmHelp => 'Nhập đúng hai ô, để trống hai ô còn lại.';

  @override
  String get ohmVolts => 'Điện áp';

  @override
  String get ohmAmps => 'Dòng điện';

  @override
  String get ohmOhms => 'Điện trở';

  @override
  String get ohmWatts => 'Công suất';

  @override
  String get ohmNote =>
      'Đúng cho mạch một chiều và tải thuần trở. Không dùng để chọn dây hoặc cầu dao cho điện lưới.';

  @override
  String get ocrNone => 'Không đọc được chữ nào. Thử chụp gần hơn và đủ sáng.';

  @override
  String get ocrNote =>
      'Ảnh được đọc ngay trên máy và không được lưu. Hãy kiểm tra lại số và dấu.';

  @override
  String get pdfChoose => 'Chọn file PDF';

  @override
  String get pdfAdd => 'Thêm file PDF';

  @override
  String get pdfMergeAction => 'Ghép và lưu';

  @override
  String get pdfMergeHelp =>
      'Chọn từ hai file trở lên, rồi sắp theo thứ tự muốn ghép.';

  @override
  String get pdfAction => 'Việc cần làm';

  @override
  String get pdfKeep => 'Giữ lại các trang';

  @override
  String get pdfRemove => 'Xóa các trang';

  @override
  String get pdfRotateRight => 'Xoay phải 90°';

  @override
  String get pdfRotateLeft => 'Xoay trái 90°';

  @override
  String get pdfHalfTurn => 'Xoay 180°';

  @override
  String get pdfPages => 'Các trang';

  @override
  String get pdfPagesHelp =>
      'Ví dụ: 1-3, 5, 8-. Khi giữ lại, trang ra theo đúng thứ tự bạn ghi.';

  @override
  String get pdfApply => 'Tạo file mới';

  @override
  String get pdfNote =>
      'File gốc không bị thay đổi. Khi ghép, giữ hoặc xóa trang, mục lục và ô nhập của biểu mẫu không được mang theo.';

  @override
  String get pdfCompressNote =>
      'Chỉ ảnh trong file bị giảm chất lượng, chữ vẫn nét. Chữ ký số trong file sẽ mất hiệu lực.';

  @override
  String get pdfLevel => 'Mức nén';

  @override
  String get pdfLevelLight => 'Nhẹ, ảnh nét';

  @override
  String get pdfLevelStrong => 'Mạnh, file nhỏ';

  @override
  String get imagesToPdfAdd => 'Chọn ảnh';

  @override
  String get imagesToPdfHelp => 'Mỗi ảnh thành một trang A4.';

  @override
  String get moveUp => 'Chuyển lên';

  @override
  String get moveDown => 'Chuyển xuống';

  @override
  String get removeItem => 'Bỏ khỏi danh sách';

  @override
  String get csvChoose => 'Chọn file CSV';

  @override
  String get csvFilter => 'Lọc dòng';

  @override
  String get csvTooBig => 'File lớn quá 10 MB';

  @override
  String get csvHelp =>
      'Tự nhận dấu phẩy, chấm phẩy, tab và bảng mã. Chạm tiêu đề cột để sắp xếp, chạm một dòng để xem đủ.';

  @override
  String get regexPattern => 'Mẫu';

  @override
  String get regexReplace => 'Thay bằng';

  @override
  String get regexReplaceHelp => 'Dùng \$1 cho nhóm thứ nhất';

  @override
  String get regexIgnoreCase => 'Không phân biệt hoa thường';

  @override
  String get regexMultiLine => '^ và \$ khớp từng dòng';

  @override
  String get regexReplaced => 'Sau khi thay';

  @override
  String get regexNote =>
      'Không hỗ trợ lookaround và tham chiếu ngược như (?=a) hay \\1.';

  @override
  String get scanHistory => 'Lịch sử quét';

  @override
  String get scanHistoryHelp =>
      'Lưu trên máy tối đa 90 ngày. Mã Wi-Fi không được lưu vì chứa mật khẩu. Tắt sẽ xóa lịch sử.';

  @override
  String get scanHistoryEmpty => 'Chưa có mã nào được lưu.';

  @override
  String pageCount(int count) {
    return '$count trang';
  }

  @override
  String csvRows(int matched, int total) {
    return '$matched trên $total dòng';
  }

  @override
  String csvShown(int count) {
    return 'Chỉ hiện $count dòng đầu. Hãy lọc để tìm dòng khác.';
  }

  @override
  String regexError(int at) {
    return 'Mẫu sai ở ký tự thứ $at';
  }

  @override
  String regexCount(int count) {
    return '$count kết quả';
  }

  @override
  String regexMatchAt(int number) {
    return 'Kết quả $number';
  }

  @override
  String fileSizes(String before, String after) {
    return '$before KB giảm còn $after KB';
  }
}
