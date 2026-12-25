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
  String get converterTitle => 'Đổi đơn vị';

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
}
