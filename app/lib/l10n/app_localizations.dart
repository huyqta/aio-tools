import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In vi, this message translates to:
  /// **'AIO'**
  String get appTitle;

  /// No description provided for @inputLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị'**
  String get inputLabel;

  /// No description provided for @fromLabel.
  ///
  /// In vi, this message translates to:
  /// **'Từ'**
  String get fromLabel;

  /// No description provided for @toLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sang'**
  String get toLabel;

  /// No description provided for @swapTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Đảo chiều'**
  String get swapTooltip;

  /// No description provided for @copyTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép kết quả'**
  String get copyTooltip;

  /// No description provided for @copied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép'**
  String get copied;

  /// No description provided for @clearTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Xóa giá trị'**
  String get clearTooltip;

  /// No description provided for @resultHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập một số để xem kết quả'**
  String get resultHint;

  /// No description provided for @allUnitsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Các đơn vị khác'**
  String get allUnitsTitle;

  /// No description provided for @errorInvalidNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số không hợp lệ. Ví dụ đúng: {example}'**
  String errorInvalidNumber(String example);

  /// No description provided for @errorNumberTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Số quá dài'**
  String get errorNumberTooLong;

  /// No description provided for @errorNegative.
  ///
  /// In vi, this message translates to:
  /// **'Đại lượng này không nhận số âm'**
  String get errorNegative;

  /// No description provided for @errorAbsoluteZero.
  ///
  /// In vi, this message translates to:
  /// **'Thấp hơn độ không tuyệt đối (−273,15 °C)'**
  String get errorAbsoluteZero;

  /// No description provided for @errorOutOfRange.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả quá lớn để hiển thị'**
  String get errorOutOfRange;

  /// No description provided for @errorUnexpected.
  ///
  /// In vi, this message translates to:
  /// **'Không đổi được đơn vị này'**
  String get errorUnexpected;

  /// No description provided for @startupError.
  ///
  /// In vi, this message translates to:
  /// **'AIO không khởi động được. Hãy cài lại ứng dụng.'**
  String get startupError;

  /// No description provided for @noteMass.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ và lượng theo quy ước ngành vàng: 1 lượng = 10 chỉ = 37,5 g.'**
  String get noteMass;

  /// No description provided for @noteArea.
  ///
  /// In vi, this message translates to:
  /// **'Sào Bắc Bộ = 360 m². Sào ở miền Trung và công ở miền Nam có diện tích khác.'**
  String get noteArea;

  /// No description provided for @noteVolume.
  ///
  /// In vi, this message translates to:
  /// **'Thìa, cốc và gallon theo chuẩn Mỹ. Không dùng để đổi thể tích sang khối lượng.'**
  String get noteVolume;

  /// No description provided for @noteEnergy.
  ///
  /// In vi, this message translates to:
  /// **'cal và kcal là calo nhiệt hóa học (4,184 J). BTU theo chuẩn quốc tế IT.'**
  String get noteEnergy;

  /// No description provided for @noteData.
  ///
  /// In vi, this message translates to:
  /// **'kB, MB, GB, TB tính theo 1000. KiB, MiB, GiB, TiB tính theo 1024.'**
  String get noteData;

  /// No description provided for @quantityLength.
  ///
  /// In vi, this message translates to:
  /// **'Chiều dài'**
  String get quantityLength;

  /// No description provided for @quantityMass.
  ///
  /// In vi, this message translates to:
  /// **'Khối lượng'**
  String get quantityMass;

  /// No description provided for @quantityArea.
  ///
  /// In vi, this message translates to:
  /// **'Diện tích'**
  String get quantityArea;

  /// No description provided for @quantityVolume.
  ///
  /// In vi, this message translates to:
  /// **'Thể tích'**
  String get quantityVolume;

  /// No description provided for @quantityTemperature.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệt độ'**
  String get quantityTemperature;

  /// No description provided for @quantityPressure.
  ///
  /// In vi, this message translates to:
  /// **'Áp suất'**
  String get quantityPressure;

  /// No description provided for @quantitySpeed.
  ///
  /// In vi, this message translates to:
  /// **'Tốc độ'**
  String get quantitySpeed;

  /// No description provided for @quantityEnergy.
  ///
  /// In vi, this message translates to:
  /// **'Năng lượng'**
  String get quantityEnergy;

  /// No description provided for @quantityData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu'**
  String get quantityData;

  /// No description provided for @unitMillimeter.
  ///
  /// In vi, this message translates to:
  /// **'Milimét'**
  String get unitMillimeter;

  /// No description provided for @unitCentimeter.
  ///
  /// In vi, this message translates to:
  /// **'Xentimét'**
  String get unitCentimeter;

  /// No description provided for @unitMeter.
  ///
  /// In vi, this message translates to:
  /// **'Mét'**
  String get unitMeter;

  /// No description provided for @unitKilometer.
  ///
  /// In vi, this message translates to:
  /// **'Kilômét'**
  String get unitKilometer;

  /// No description provided for @unitInch.
  ///
  /// In vi, this message translates to:
  /// **'Inch'**
  String get unitInch;

  /// No description provided for @unitFoot.
  ///
  /// In vi, this message translates to:
  /// **'Feet'**
  String get unitFoot;

  /// No description provided for @unitYard.
  ///
  /// In vi, this message translates to:
  /// **'Yard'**
  String get unitYard;

  /// No description provided for @unitMile.
  ///
  /// In vi, this message translates to:
  /// **'Dặm Anh'**
  String get unitMile;

  /// No description provided for @unitNauticalMile.
  ///
  /// In vi, this message translates to:
  /// **'Hải lý'**
  String get unitNauticalMile;

  /// No description provided for @unitMilligram.
  ///
  /// In vi, this message translates to:
  /// **'Miligam'**
  String get unitMilligram;

  /// No description provided for @unitGram.
  ///
  /// In vi, this message translates to:
  /// **'Gam'**
  String get unitGram;

  /// No description provided for @unitKilogram.
  ///
  /// In vi, this message translates to:
  /// **'Kilôgam'**
  String get unitKilogram;

  /// No description provided for @unitTonne.
  ///
  /// In vi, this message translates to:
  /// **'Tấn'**
  String get unitTonne;

  /// No description provided for @unitOunce.
  ///
  /// In vi, this message translates to:
  /// **'Ounce'**
  String get unitOunce;

  /// No description provided for @unitPound.
  ///
  /// In vi, this message translates to:
  /// **'Pound'**
  String get unitPound;

  /// No description provided for @unitChiVang.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ (vàng)'**
  String get unitChiVang;

  /// No description provided for @unitLuongVang.
  ///
  /// In vi, this message translates to:
  /// **'Lượng, cây (vàng)'**
  String get unitLuongVang;

  /// No description provided for @unitSquareCentimeter.
  ///
  /// In vi, this message translates to:
  /// **'Xentimét vuông'**
  String get unitSquareCentimeter;

  /// No description provided for @unitSquareMeter.
  ///
  /// In vi, this message translates to:
  /// **'Mét vuông'**
  String get unitSquareMeter;

  /// No description provided for @unitHectare.
  ///
  /// In vi, this message translates to:
  /// **'Hécta'**
  String get unitHectare;

  /// No description provided for @unitSquareKilometer.
  ///
  /// In vi, this message translates to:
  /// **'Kilômét vuông'**
  String get unitSquareKilometer;

  /// No description provided for @unitSquareFoot.
  ///
  /// In vi, this message translates to:
  /// **'Foot vuông'**
  String get unitSquareFoot;

  /// No description provided for @unitAcre.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu Anh'**
  String get unitAcre;

  /// No description provided for @unitSaoBacBo.
  ///
  /// In vi, this message translates to:
  /// **'Sào Bắc Bộ'**
  String get unitSaoBacBo;

  /// No description provided for @unitMilliliter.
  ///
  /// In vi, this message translates to:
  /// **'Mililít'**
  String get unitMilliliter;

  /// No description provided for @unitLiter.
  ///
  /// In vi, this message translates to:
  /// **'Lít'**
  String get unitLiter;

  /// No description provided for @unitCubicMeter.
  ///
  /// In vi, this message translates to:
  /// **'Mét khối'**
  String get unitCubicMeter;

  /// No description provided for @unitUsTeaspoon.
  ///
  /// In vi, this message translates to:
  /// **'Thìa cà phê (Mỹ)'**
  String get unitUsTeaspoon;

  /// No description provided for @unitUsTablespoon.
  ///
  /// In vi, this message translates to:
  /// **'Thìa canh (Mỹ)'**
  String get unitUsTablespoon;

  /// No description provided for @unitUsFluidOunce.
  ///
  /// In vi, this message translates to:
  /// **'Ounce chất lỏng (Mỹ)'**
  String get unitUsFluidOunce;

  /// No description provided for @unitUsCup.
  ///
  /// In vi, this message translates to:
  /// **'Cốc (Mỹ)'**
  String get unitUsCup;

  /// No description provided for @unitUsGallon.
  ///
  /// In vi, this message translates to:
  /// **'Gallon (Mỹ)'**
  String get unitUsGallon;

  /// No description provided for @unitCubicFoot.
  ///
  /// In vi, this message translates to:
  /// **'Foot khối'**
  String get unitCubicFoot;

  /// No description provided for @unitCelsius.
  ///
  /// In vi, this message translates to:
  /// **'Độ C'**
  String get unitCelsius;

  /// No description provided for @unitFahrenheit.
  ///
  /// In vi, this message translates to:
  /// **'Độ F'**
  String get unitFahrenheit;

  /// No description provided for @unitKelvin.
  ///
  /// In vi, this message translates to:
  /// **'Kelvin'**
  String get unitKelvin;

  /// No description provided for @unitPascal.
  ///
  /// In vi, this message translates to:
  /// **'Pascal'**
  String get unitPascal;

  /// No description provided for @unitKilopascal.
  ///
  /// In vi, this message translates to:
  /// **'Kilopascal'**
  String get unitKilopascal;

  /// No description provided for @unitMegapascal.
  ///
  /// In vi, this message translates to:
  /// **'Megapascal'**
  String get unitMegapascal;

  /// No description provided for @unitBar.
  ///
  /// In vi, this message translates to:
  /// **'Bar'**
  String get unitBar;

  /// No description provided for @unitAtmosphere.
  ///
  /// In vi, this message translates to:
  /// **'Atmosphere'**
  String get unitAtmosphere;

  /// No description provided for @unitPsi.
  ///
  /// In vi, this message translates to:
  /// **'Pound trên inch vuông'**
  String get unitPsi;

  /// No description provided for @unitMmhg.
  ///
  /// In vi, this message translates to:
  /// **'Milimét thủy ngân'**
  String get unitMmhg;

  /// No description provided for @unitMeterPerSecond.
  ///
  /// In vi, this message translates to:
  /// **'Mét trên giây'**
  String get unitMeterPerSecond;

  /// No description provided for @unitKilometerPerHour.
  ///
  /// In vi, this message translates to:
  /// **'Kilômét trên giờ'**
  String get unitKilometerPerHour;

  /// No description provided for @unitMilePerHour.
  ///
  /// In vi, this message translates to:
  /// **'Dặm Anh trên giờ'**
  String get unitMilePerHour;

  /// No description provided for @unitFootPerSecond.
  ///
  /// In vi, this message translates to:
  /// **'Foot trên giây'**
  String get unitFootPerSecond;

  /// No description provided for @unitKnot.
  ///
  /// In vi, this message translates to:
  /// **'Hải lý trên giờ'**
  String get unitKnot;

  /// No description provided for @unitJoule.
  ///
  /// In vi, this message translates to:
  /// **'Jun'**
  String get unitJoule;

  /// No description provided for @unitKilojoule.
  ///
  /// In vi, this message translates to:
  /// **'Kilôjun'**
  String get unitKilojoule;

  /// No description provided for @unitWattHour.
  ///
  /// In vi, this message translates to:
  /// **'Oát giờ'**
  String get unitWattHour;

  /// No description provided for @unitKilowattHour.
  ///
  /// In vi, this message translates to:
  /// **'Kilôoát giờ (số điện)'**
  String get unitKilowattHour;

  /// No description provided for @unitCalorie.
  ///
  /// In vi, this message translates to:
  /// **'Calo'**
  String get unitCalorie;

  /// No description provided for @unitKilocalorie.
  ///
  /// In vi, this message translates to:
  /// **'Kilôcalo'**
  String get unitKilocalorie;

  /// No description provided for @unitBtu.
  ///
  /// In vi, this message translates to:
  /// **'BTU'**
  String get unitBtu;

  /// No description provided for @unitBit.
  ///
  /// In vi, this message translates to:
  /// **'Bit'**
  String get unitBit;

  /// No description provided for @unitByte.
  ///
  /// In vi, this message translates to:
  /// **'Byte'**
  String get unitByte;

  /// No description provided for @unitKilobyte.
  ///
  /// In vi, this message translates to:
  /// **'Kilobyte'**
  String get unitKilobyte;

  /// No description provided for @unitMegabyte.
  ///
  /// In vi, this message translates to:
  /// **'Megabyte'**
  String get unitMegabyte;

  /// No description provided for @unitGigabyte.
  ///
  /// In vi, this message translates to:
  /// **'Gigabyte'**
  String get unitGigabyte;

  /// No description provided for @unitTerabyte.
  ///
  /// In vi, this message translates to:
  /// **'Terabyte'**
  String get unitTerabyte;

  /// No description provided for @unitKibibyte.
  ///
  /// In vi, this message translates to:
  /// **'Kibibyte'**
  String get unitKibibyte;

  /// No description provided for @unitMebibyte.
  ///
  /// In vi, this message translates to:
  /// **'Mebibyte'**
  String get unitMebibyte;

  /// No description provided for @unitGibibyte.
  ///
  /// In vi, this message translates to:
  /// **'Gibibyte'**
  String get unitGibibyte;

  /// No description provided for @unitTebibyte.
  ///
  /// In vi, this message translates to:
  /// **'Tebibyte'**
  String get unitTebibyte;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get add;

  /// No description provided for @close.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get close;

  /// No description provided for @continueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get continueAction;

  /// No description provided for @deleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa mục này?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Không thể hoàn tác.'**
  String get deleteBody;

  /// No description provided for @notSet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn'**
  String get notSet;

  /// No description provided for @none.
  ///
  /// In vi, this message translates to:
  /// **'Không có'**
  String get none;

  /// No description provided for @note.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get note;

  /// No description provided for @name.
  ///
  /// In vi, this message translates to:
  /// **'Tên'**
  String get name;

  /// No description provided for @today.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get today;

  /// No description provided for @favoriteAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào yêu thích'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ khỏi yêu thích'**
  String get favoriteRemove;

  /// No description provided for @searchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm công cụ'**
  String get searchHint;

  /// No description provided for @searchEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy công cụ phù hợp'**
  String get searchEmpty;

  /// No description provided for @sectionUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới'**
  String get sectionUpcoming;

  /// No description provided for @sectionFavorites.
  ///
  /// In vi, this message translates to:
  /// **'Yêu thích'**
  String get sectionFavorites;

  /// No description provided for @sectionRecent.
  ///
  /// In vi, this message translates to:
  /// **'Gần đây'**
  String get sectionRecent;

  /// No description provided for @categoryHome.
  ///
  /// In vi, this message translates to:
  /// **'Nhà cửa'**
  String get categoryHome;

  /// No description provided for @categoryMoney.
  ///
  /// In vi, this message translates to:
  /// **'Tiền bạc'**
  String get categoryMoney;

  /// No description provided for @categoryCalculate.
  ///
  /// In vi, this message translates to:
  /// **'Tính toán'**
  String get categoryCalculate;

  /// No description provided for @categoryConvert.
  ///
  /// In vi, this message translates to:
  /// **'Đổi đơn vị'**
  String get categoryConvert;

  /// No description provided for @categoryScan.
  ///
  /// In vi, this message translates to:
  /// **'Quét và tạo mã'**
  String get categoryScan;

  /// No description provided for @settings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settings;

  /// No description provided for @errRequired.
  ///
  /// In vi, this message translates to:
  /// **'Cần nhập mục này'**
  String get errRequired;

  /// No description provided for @errMustBePositive.
  ///
  /// In vi, this message translates to:
  /// **'Phải lớn hơn 0'**
  String get errMustBePositive;

  /// No description provided for @errNegative.
  ///
  /// In vi, this message translates to:
  /// **'Không được âm'**
  String get errNegative;

  /// No description provided for @errOutOfRange.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị nằm ngoài khoảng cho phép'**
  String get errOutOfRange;

  /// No description provided for @errInvalidDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày không hợp lệ'**
  String get errInvalidDate;

  /// No description provided for @errDateOrder.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này phải sau ngày bắt đầu'**
  String get errDateOrder;

  /// No description provided for @errFutureDate.
  ///
  /// In vi, this message translates to:
  /// **'Không được chọn ngày trong tương lai'**
  String get errFutureDate;

  /// No description provided for @errDuplicateDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này đã có dữ liệu'**
  String get errDuplicateDate;

  /// No description provided for @errReadingTooLow.
  ///
  /// In vi, this message translates to:
  /// **'Nhỏ hơn lần ghi trước. Nếu vừa thay công tơ, bật \"Công tơ mới\".'**
  String get errReadingTooLow;

  /// No description provided for @errReadingTooHigh.
  ///
  /// In vi, this message translates to:
  /// **'Lớn hơn lần ghi sau đó'**
  String get errReadingTooHigh;

  /// No description provided for @errInvalidTiers.
  ///
  /// In vi, this message translates to:
  /// **'Các mức phải tăng dần'**
  String get errInvalidTiers;

  /// No description provided for @errInUse.
  ///
  /// In vi, this message translates to:
  /// **'Mục này đang được dùng nên chưa xóa được'**
  String get errInUse;

  /// No description provided for @errNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Mục này không còn tồn tại'**
  String get errNotFound;

  /// No description provided for @errWeakPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu cần ít nhất 8 ký tự'**
  String get errWeakPassword;

  /// No description provided for @errWrongPassword.
  ///
  /// In vi, this message translates to:
  /// **'Sai mật khẩu, hoặc file đã bị thay đổi'**
  String get errWrongPassword;

  /// No description provided for @errBadBackup.
  ///
  /// In vi, this message translates to:
  /// **'Đây không phải file sao lưu của AIO'**
  String get errBadBackup;

  /// No description provided for @errNewerData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu được tạo bởi phiên bản AIO mới hơn. Hãy cập nhật ứng dụng.'**
  String get errNewerData;

  /// No description provided for @errStorage.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được dữ liệu. Hãy kiểm tra dung lượng trống.'**
  String get errStorage;

  /// No description provided for @errTriangle.
  ///
  /// In vi, this message translates to:
  /// **'Ba cạnh này không tạo thành tam giác'**
  String get errTriangle;

  /// No description provided for @errDifferentKind.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ so sánh được cùng loại: khối lượng, thể tích hoặc số lượng'**
  String get errDifferentKind;

  /// No description provided for @toolDate.
  ///
  /// In vi, this message translates to:
  /// **'Tính ngày'**
  String get toolDate;

  /// No description provided for @toolTimeZone.
  ///
  /// In vi, this message translates to:
  /// **'Đổi múi giờ'**
  String get toolTimeZone;

  /// No description provided for @toolArea.
  ///
  /// In vi, this message translates to:
  /// **'Tính diện tích'**
  String get toolArea;

  /// No description provided for @toolVolume.
  ///
  /// In vi, this message translates to:
  /// **'Tính thể tích'**
  String get toolVolume;

  /// No description provided for @toolEnergy.
  ///
  /// In vi, this message translates to:
  /// **'Điện năng thiết bị'**
  String get toolEnergy;

  /// No description provided for @toolElectricityBill.
  ///
  /// In vi, this message translates to:
  /// **'Tính tiền điện'**
  String get toolElectricityBill;

  /// No description provided for @toolLoan.
  ///
  /// In vi, this message translates to:
  /// **'Tính khoản vay'**
  String get toolLoan;

  /// No description provided for @toolCompound.
  ///
  /// In vi, this message translates to:
  /// **'Tính lãi kép'**
  String get toolCompound;

  /// No description provided for @toolUnitPrice.
  ///
  /// In vi, this message translates to:
  /// **'So sánh giá'**
  String get toolUnitPrice;

  /// No description provided for @toolElectricity.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi điện'**
  String get toolElectricity;

  /// No description provided for @toolWater.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi nước'**
  String get toolWater;

  /// No description provided for @toolAssets.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản và bảo hành'**
  String get toolAssets;

  /// No description provided for @toolMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì định kỳ'**
  String get toolMaintenance;

  /// No description provided for @toolExpenses.
  ///
  /// In vi, this message translates to:
  /// **'Thu chi'**
  String get toolExpenses;

  /// No description provided for @toolQrScan.
  ///
  /// In vi, this message translates to:
  /// **'Quét mã QR'**
  String get toolQrScan;

  /// No description provided for @toolQrCreate.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mã QR'**
  String get toolQrCreate;

  /// No description provided for @kwDate.
  ///
  /// In vi, this message translates to:
  /// **'khoảng cách số ngày cộng trừ tháng tuần năm đếm ngược tuổi ngày làm việc lịch days between age countdown'**
  String get kwDate;

  /// No description provided for @kwTimeZone.
  ///
  /// In vi, this message translates to:
  /// **'giờ quốc tế nước ngoài chênh lệch mỹ nhật hàn úc timezone world clock'**
  String get kwTimeZone;

  /// No description provided for @kwArea.
  ///
  /// In vi, this message translates to:
  /// **'mét vuông m2 phòng sàn nhà gạch lát sơn tường hình tròn tam giác chữ nhật chu vi mặt bằng'**
  String get kwArea;

  /// No description provided for @kwVolume.
  ///
  /// In vi, this message translates to:
  /// **'mét khối m3 lít bể nước thùng hộp phòng hình trụ cầu tường'**
  String get kwVolume;

  /// No description provided for @kwEnergy.
  ///
  /// In vi, this message translates to:
  /// **'công suất oát watt kwh máy lạnh tủ lạnh thiết bị tốn điện mỗi tháng'**
  String get kwEnergy;

  /// No description provided for @kwElectricityBill.
  ///
  /// In vi, this message translates to:
  /// **'hóa đơn số điện kwh evn bậc thang giá điện bao nhiêu tiền'**
  String get kwElectricityBill;

  /// No description provided for @kwLoan.
  ///
  /// In vi, this message translates to:
  /// **'vay ngân hàng trả góp lãi suất mua nhà mua xe dư nợ gốc thế chấp'**
  String get kwLoan;

  /// No description provided for @kwCompound.
  ///
  /// In vi, this message translates to:
  /// **'tiết kiệm gửi ngân hàng đầu tư lãi suất tích lũy'**
  String get kwCompound;

  /// No description provided for @kwUnitPrice.
  ///
  /// In vi, this message translates to:
  /// **'giá mỗi đơn vị rẻ hơn siêu thị đơn giá mua sắm'**
  String get kwUnitPrice;

  /// No description provided for @kwElectricity.
  ///
  /// In vi, this message translates to:
  /// **'ghi số điện công tơ đồng hồ điện chỉ số kwh hóa đơn tiêu thụ'**
  String get kwElectricity;

  /// No description provided for @kwWater.
  ///
  /// In vi, this message translates to:
  /// **'ghi số nước đồng hồ nước chỉ số khối m3 hóa đơn tiêu thụ'**
  String get kwWater;

  /// No description provided for @kwAssets.
  ///
  /// In vi, this message translates to:
  /// **'đồ đạc thiết bị nội thất hạn bảo hành serial kiểm kê ngày mua máy lạnh tủ lạnh'**
  String get kwAssets;

  /// No description provided for @kwMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'lịch vệ sinh máy lạnh thay lọc nước cần định kỳ sửa chữa nhắc bao giờ thay dầu'**
  String get kwMaintenance;

  /// No description provided for @kwExpenses.
  ///
  /// In vi, this message translates to:
  /// **'chi tiêu tiền thu nhập lương sổ ngân sách danh mục mua'**
  String get kwExpenses;

  /// No description provided for @kwQrScan.
  ///
  /// In vi, this message translates to:
  /// **'máy quét mã vạch barcode camera đọc'**
  String get kwQrScan;

  /// No description provided for @kwQrCreate.
  ///
  /// In vi, this message translates to:
  /// **'sinh mã qr wifi đường dẫn liên kết văn bản'**
  String get kwQrCreate;

  /// No description provided for @kwConvert.
  ///
  /// In vi, this message translates to:
  /// **'đổi chuyển sang ra quy đổi'**
  String get kwConvert;

  /// No description provided for @kwLength.
  ///
  /// In vi, this message translates to:
  /// **'mét m cm mm km feet foot ft inch in yard dặm mile hải lý'**
  String get kwLength;

  /// No description provided for @kwMass.
  ///
  /// In vi, this message translates to:
  /// **'cân nặng kg kí gam g tấn pound lb ounce oz lượng chỉ vàng cây'**
  String get kwMass;

  /// No description provided for @kwAreaUnit.
  ///
  /// In vi, this message translates to:
  /// **'m2 hecta ha sào mẫu acre km2'**
  String get kwAreaUnit;

  /// No description provided for @kwVolumeUnit.
  ///
  /// In vi, this message translates to:
  /// **'lít ml gallon cốc thìa cup tbsp tsp m3 khối'**
  String get kwVolumeUnit;

  /// No description provided for @kwTemperature.
  ///
  /// In vi, this message translates to:
  /// **'nhiệt độ độ c độ f fahrenheit celsius kelvin sốt'**
  String get kwTemperature;

  /// No description provided for @kwPressure.
  ///
  /// In vi, this message translates to:
  /// **'áp suất bar psi pa atm lốp xe bơm mmhg huyết áp'**
  String get kwPressure;

  /// No description provided for @kwSpeed.
  ///
  /// In vi, this message translates to:
  /// **'vận tốc km/h m/s mph knot'**
  String get kwSpeed;

  /// No description provided for @kwEnergyUnit.
  ///
  /// In vi, this message translates to:
  /// **'kwh calo kcal jun joule btu'**
  String get kwEnergyUnit;

  /// No description provided for @kwData.
  ///
  /// In vi, this message translates to:
  /// **'dung lượng byte kb mb gb tb gib bit'**
  String get kwData;

  /// No description provided for @dateModeDifference.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng cách'**
  String get dateModeDifference;

  /// No description provided for @dateModeAdd.
  ///
  /// In vi, this message translates to:
  /// **'Cộng, trừ'**
  String get dateModeAdd;

  /// No description provided for @dateStart.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get dateStart;

  /// No description provided for @dateEnd.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get dateEnd;

  /// No description provided for @dateIncludeEnd.
  ///
  /// In vi, this message translates to:
  /// **'Tính cả ngày cuối'**
  String get dateIncludeEnd;

  /// No description provided for @dateWeekdays.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Hai đến thứ Sáu, chưa trừ ngày lễ'**
  String get dateWeekdays;

  /// No description provided for @dateAdd.
  ///
  /// In vi, this message translates to:
  /// **'Cộng'**
  String get dateAdd;

  /// No description provided for @dateSubtract.
  ///
  /// In vi, this message translates to:
  /// **'Trừ'**
  String get dateSubtract;

  /// No description provided for @dateAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng'**
  String get dateAmount;

  /// No description provided for @dateUnit.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị'**
  String get dateUnit;

  /// No description provided for @unitDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get unitDay;

  /// No description provided for @unitWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần'**
  String get unitWeek;

  /// No description provided for @unitMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get unitMonth;

  /// No description provided for @unitYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm'**
  String get unitYear;

  /// No description provided for @zoneAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm'**
  String get zoneAt;

  /// No description provided for @zoneFrom.
  ///
  /// In vi, this message translates to:
  /// **'Ở'**
  String get zoneFrom;

  /// No description provided for @zoneTo.
  ///
  /// In vi, this message translates to:
  /// **'Là mấy giờ ở'**
  String get zoneTo;

  /// No description provided for @zoneSame.
  ///
  /// In vi, this message translates to:
  /// **'Cùng giờ'**
  String get zoneSame;

  /// No description provided for @shape.
  ///
  /// In vi, this message translates to:
  /// **'Hình'**
  String get shape;

  /// No description provided for @shapeRectangle.
  ///
  /// In vi, this message translates to:
  /// **'Hình chữ nhật'**
  String get shapeRectangle;

  /// No description provided for @shapeTriangle.
  ///
  /// In vi, this message translates to:
  /// **'Tam giác'**
  String get shapeTriangle;

  /// No description provided for @shapeTrapezoid.
  ///
  /// In vi, this message translates to:
  /// **'Hình thang'**
  String get shapeTrapezoid;

  /// No description provided for @shapeCircle.
  ///
  /// In vi, this message translates to:
  /// **'Hình tròn'**
  String get shapeCircle;

  /// No description provided for @shapeRoom.
  ///
  /// In vi, this message translates to:
  /// **'Căn phòng'**
  String get shapeRoom;

  /// No description provided for @shapeBox.
  ///
  /// In vi, this message translates to:
  /// **'Hình hộp, thùng, bể'**
  String get shapeBox;

  /// No description provided for @shapeCylinder.
  ///
  /// In vi, this message translates to:
  /// **'Hình trụ, bồn tròn'**
  String get shapeCylinder;

  /// No description provided for @shapeSphere.
  ///
  /// In vi, this message translates to:
  /// **'Hình cầu'**
  String get shapeSphere;

  /// No description provided for @dimLength.
  ///
  /// In vi, this message translates to:
  /// **'Chiều dài'**
  String get dimLength;

  /// No description provided for @dimWidth.
  ///
  /// In vi, this message translates to:
  /// **'Chiều rộng'**
  String get dimWidth;

  /// No description provided for @dimHeight.
  ///
  /// In vi, this message translates to:
  /// **'Chiều cao'**
  String get dimHeight;

  /// No description provided for @dimSideA.
  ///
  /// In vi, this message translates to:
  /// **'Cạnh a'**
  String get dimSideA;

  /// No description provided for @dimSideB.
  ///
  /// In vi, this message translates to:
  /// **'Cạnh b'**
  String get dimSideB;

  /// No description provided for @dimSideC.
  ///
  /// In vi, this message translates to:
  /// **'Cạnh c'**
  String get dimSideC;

  /// No description provided for @dimBaseA.
  ///
  /// In vi, this message translates to:
  /// **'Đáy lớn'**
  String get dimBaseA;

  /// No description provided for @dimBaseB.
  ///
  /// In vi, this message translates to:
  /// **'Đáy nhỏ'**
  String get dimBaseB;

  /// No description provided for @dimDiameter.
  ///
  /// In vi, this message translates to:
  /// **'Đường kính'**
  String get dimDiameter;

  /// No description provided for @lengthUnit.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị đo'**
  String get lengthUnit;

  /// No description provided for @measureArea.
  ///
  /// In vi, this message translates to:
  /// **'Diện tích'**
  String get measureArea;

  /// No description provided for @measurePerimeter.
  ///
  /// In vi, this message translates to:
  /// **'Chu vi'**
  String get measurePerimeter;

  /// No description provided for @measureFloor.
  ///
  /// In vi, this message translates to:
  /// **'Sàn'**
  String get measureFloor;

  /// No description provided for @measureWalls.
  ///
  /// In vi, this message translates to:
  /// **'Bốn bức tường'**
  String get measureWalls;

  /// No description provided for @measureVolume.
  ///
  /// In vi, this message translates to:
  /// **'Thể tích'**
  String get measureVolume;

  /// No description provided for @measureSurface.
  ///
  /// In vi, this message translates to:
  /// **'Diện tích bề mặt'**
  String get measureSurface;

  /// No description provided for @noteRoom.
  ///
  /// In vi, this message translates to:
  /// **'Diện tích tường chưa trừ cửa. Khi mua gạch hoặc sơn, nên cộng thêm hao hụt.'**
  String get noteRoom;

  /// No description provided for @energyWatts.
  ///
  /// In vi, this message translates to:
  /// **'Công suất'**
  String get energyWatts;

  /// No description provided for @energyHours.
  ///
  /// In vi, this message translates to:
  /// **'Số giờ dùng mỗi ngày'**
  String get energyHours;

  /// No description provided for @energyDays.
  ///
  /// In vi, this message translates to:
  /// **'Số ngày dùng mỗi tháng'**
  String get energyDays;

  /// No description provided for @energyCount.
  ///
  /// In vi, this message translates to:
  /// **'Số thiết bị'**
  String get energyCount;

  /// No description provided for @energyMonthlyUse.
  ///
  /// In vi, this message translates to:
  /// **'Cả nhà đang dùng mỗi tháng'**
  String get energyMonthlyUse;

  /// No description provided for @energyMonthlyUseHelp.
  ///
  /// In vi, this message translates to:
  /// **'Nhập để biết hóa đơn tăng bao nhiêu'**
  String get energyMonthlyUseHelp;

  /// No description provided for @energyExtraCost.
  ///
  /// In vi, this message translates to:
  /// **'Hóa đơn tăng thêm mỗi tháng, gồm VAT'**
  String get energyExtraCost;

  /// No description provided for @energyNote.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị có chế độ tự ngắt như máy lạnh, tủ lạnh thường dùng ít hơn con số này.'**
  String get energyNote;

  /// No description provided for @hoursShort.
  ///
  /// In vi, this message translates to:
  /// **'giờ'**
  String get hoursShort;

  /// No description provided for @billUse.
  ///
  /// In vi, this message translates to:
  /// **'Điện tiêu thụ'**
  String get billUse;

  /// No description provided for @billHouseholds.
  ///
  /// In vi, this message translates to:
  /// **'Số hộ dùng chung công tơ'**
  String get billHouseholds;

  /// No description provided for @billTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tiền'**
  String get billTotal;

  /// No description provided for @billSubtotal.
  ///
  /// In vi, this message translates to:
  /// **'Tiền điện'**
  String get billSubtotal;

  /// No description provided for @billNote.
  ///
  /// In vi, this message translates to:
  /// **'Theo giá bán lẻ điện sinh hoạt của Bộ Công Thương, cho đúng một tháng. Hóa đơn thật có thể chênh nhẹ.'**
  String get billNote;

  /// No description provided for @loanPrincipal.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền vay'**
  String get loanPrincipal;

  /// No description provided for @loanRate.
  ///
  /// In vi, this message translates to:
  /// **'Lãi suất mỗi năm'**
  String get loanRate;

  /// No description provided for @loanMonths.
  ///
  /// In vi, this message translates to:
  /// **'Thời hạn'**
  String get loanMonths;

  /// No description provided for @monthsShort.
  ///
  /// In vi, this message translates to:
  /// **'tháng'**
  String get monthsShort;

  /// No description provided for @loanAnnuity.
  ///
  /// In vi, this message translates to:
  /// **'Trả đều mỗi tháng'**
  String get loanAnnuity;

  /// No description provided for @loanEqualPrincipal.
  ///
  /// In vi, this message translates to:
  /// **'Dư nợ giảm dần'**
  String get loanEqualPrincipal;

  /// No description provided for @loanMonthly.
  ///
  /// In vi, this message translates to:
  /// **'Trả mỗi tháng'**
  String get loanMonthly;

  /// No description provided for @loanFirst.
  ///
  /// In vi, this message translates to:
  /// **'Tháng đầu'**
  String get loanFirst;

  /// No description provided for @loanLast.
  ///
  /// In vi, this message translates to:
  /// **'Tháng cuối'**
  String get loanLast;

  /// No description provided for @loanInterest.
  ///
  /// In vi, this message translates to:
  /// **'Tổng lãi'**
  String get loanInterest;

  /// No description provided for @loanPaid.
  ///
  /// In vi, this message translates to:
  /// **'Tổng phải trả'**
  String get loanPaid;

  /// No description provided for @loanSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trả nợ'**
  String get loanSchedule;

  /// No description provided for @loanBalance.
  ///
  /// In vi, this message translates to:
  /// **'Còn nợ'**
  String get loanBalance;

  /// No description provided for @loanPart.
  ///
  /// In vi, this message translates to:
  /// **'Gốc'**
  String get loanPart;

  /// No description provided for @loanInterestShort.
  ///
  /// In vi, this message translates to:
  /// **'Lãi'**
  String get loanInterestShort;

  /// No description provided for @loanNote.
  ///
  /// In vi, this message translates to:
  /// **'Tính với lãi suất cố định, chưa gồm phí. Đây không phải lời khuyên tài chính.'**
  String get loanNote;

  /// No description provided for @growthPrincipal.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền ban đầu'**
  String get growthPrincipal;

  /// No description provided for @growthMonthly.
  ///
  /// In vi, this message translates to:
  /// **'Góp thêm mỗi tháng'**
  String get growthMonthly;

  /// No description provided for @growthYears.
  ///
  /// In vi, this message translates to:
  /// **'Số năm'**
  String get growthYears;

  /// No description provided for @growthCompounds.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lãi vào gốc'**
  String get growthCompounds;

  /// No description provided for @growthEveryMonth.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi tháng'**
  String get growthEveryMonth;

  /// No description provided for @growthEveryQuarter.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi quý'**
  String get growthEveryQuarter;

  /// No description provided for @growthEveryHalf.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi 6 tháng'**
  String get growthEveryHalf;

  /// No description provided for @growthEveryYear.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi năm'**
  String get growthEveryYear;

  /// No description provided for @growthFinal.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền cuối cùng'**
  String get growthFinal;

  /// No description provided for @growthContributed.
  ///
  /// In vi, this message translates to:
  /// **'Đã góp'**
  String get growthContributed;

  /// No description provided for @growthInterest.
  ///
  /// In vi, this message translates to:
  /// **'Tiền lãi'**
  String get growthInterest;

  /// No description provided for @growthNote.
  ///
  /// In vi, this message translates to:
  /// **'Khoản góp được cộng vào cuối tháng. Chưa trừ thuế và lạm phát.'**
  String get growthNote;

  /// No description provided for @priceValue.
  ///
  /// In vi, this message translates to:
  /// **'Giá'**
  String get priceValue;

  /// No description provided for @priceQuantity.
  ///
  /// In vi, this message translates to:
  /// **'Lượng'**
  String get priceQuantity;

  /// No description provided for @priceAddItem.
  ///
  /// In vi, this message translates to:
  /// **'Thêm sản phẩm'**
  String get priceAddItem;

  /// No description provided for @priceCheapest.
  ///
  /// In vi, this message translates to:
  /// **'Rẻ nhất'**
  String get priceCheapest;

  /// No description provided for @priceRemove.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ sản phẩm'**
  String get priceRemove;

  /// No description provided for @unitPiece.
  ///
  /// In vi, this message translates to:
  /// **'Cái'**
  String get unitPiece;

  /// No description provided for @unitPieceShort.
  ///
  /// In vi, this message translates to:
  /// **'cái'**
  String get unitPieceShort;

  /// No description provided for @meterAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm công tơ'**
  String get meterAdd;

  /// No description provided for @meterAddWater.
  ///
  /// In vi, this message translates to:
  /// **'Thêm đồng hồ nước'**
  String get meterAddWater;

  /// No description provided for @meterEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Thêm công tơ, ghi chỉ số mỗi tháng, AIO tính lượng dùng và tiền.'**
  String get meterEmpty;

  /// No description provided for @meterEdit.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin công tơ'**
  String get meterEdit;

  /// No description provided for @meterTariff.
  ///
  /// In vi, this message translates to:
  /// **'Biểu giá'**
  String get meterTariff;

  /// No description provided for @meterRemind.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc ghi chỉ số vào ngày'**
  String get meterRemind;

  /// No description provided for @meterRemindOff.
  ///
  /// In vi, this message translates to:
  /// **'Không nhắc'**
  String get meterRemindOff;

  /// No description provided for @meterDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Mọi chỉ số đã ghi cũng bị xóa. Không thể hoàn tác.'**
  String get meterDeleteBody;

  /// No description provided for @readingAdd.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chỉ số'**
  String get readingAdd;

  /// No description provided for @readingEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa chỉ số'**
  String get readingEdit;

  /// No description provided for @readingValue.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số trên công tơ'**
  String get readingValue;

  /// No description provided for @readingDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày ghi'**
  String get readingDate;

  /// No description provided for @readingIsStart.
  ///
  /// In vi, this message translates to:
  /// **'Công tơ mới'**
  String get readingIsStart;

  /// No description provided for @readingIsStartHelp.
  ///
  /// In vi, this message translates to:
  /// **'Bật khi vừa thay công tơ, để không trừ với số cũ'**
  String get readingIsStartHelp;

  /// No description provided for @readingFirst.
  ///
  /// In vi, this message translates to:
  /// **'Lần ghi đầu tiên'**
  String get readingFirst;

  /// No description provided for @readingScan.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh công tơ'**
  String get readingScan;

  /// No description provided for @readingPick.
  ///
  /// In vi, this message translates to:
  /// **'Chọn đúng số trên công tơ'**
  String get readingPick;

  /// No description provided for @readingPickHelp.
  ///
  /// In vi, this message translates to:
  /// **'Hãy so lại với công tơ. Máy đọc có thể sai.'**
  String get readingPickHelp;

  /// No description provided for @readingScanNone.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được số nào. Hãy chụp gần và rõ hơn, hoặc nhập tay.'**
  String get readingScanNone;

  /// No description provided for @readingFromScan.
  ///
  /// In vi, this message translates to:
  /// **'Đọc từ ảnh'**
  String get readingFromScan;

  /// No description provided for @readingHistory.
  ///
  /// In vi, this message translates to:
  /// **'Các lần ghi'**
  String get readingHistory;

  /// No description provided for @periodHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lượng dùng các kỳ'**
  String get periodHistory;

  /// No description provided for @periodDaily.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình mỗi ngày'**
  String get periodDaily;

  /// No description provided for @periodUnusual.
  ///
  /// In vi, this message translates to:
  /// **'Cao hơn hẳn các kỳ trước'**
  String get periodUnusual;

  /// No description provided for @periodNeedTwo.
  ///
  /// In vi, this message translates to:
  /// **'Cần hai lần ghi để tính lượng dùng.'**
  String get periodNeedTwo;

  /// No description provided for @periodNoPrice.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có biểu giá cho kỳ này'**
  String get periodNoPrice;

  /// No description provided for @billDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết tiền'**
  String get billDetails;

  /// No description provided for @exportCsv.
  ///
  /// In vi, this message translates to:
  /// **'Xuất file CSV'**
  String get exportCsv;

  /// No description provided for @exported.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu file'**
  String get exported;

  /// No description provided for @csvReadOn.
  ///
  /// In vi, this message translates to:
  /// **'Ngày ghi'**
  String get csvReadOn;

  /// No description provided for @csvValue.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số'**
  String get csvValue;

  /// No description provided for @csvUsed.
  ///
  /// In vi, this message translates to:
  /// **'Lượng dùng'**
  String get csvUsed;

  /// No description provided for @csvDays.
  ///
  /// In vi, this message translates to:
  /// **'Số ngày'**
  String get csvDays;

  /// No description provided for @csvSubtotal.
  ///
  /// In vi, this message translates to:
  /// **'Tiền trước VAT'**
  String get csvSubtotal;

  /// No description provided for @csvVat.
  ///
  /// In vi, this message translates to:
  /// **'VAT'**
  String get csvVat;

  /// No description provided for @csvTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tiền'**
  String get csvTotal;

  /// No description provided for @csvNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get csvNote;

  /// No description provided for @csvCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get csvCategory;

  /// No description provided for @csvAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get csvAmount;

  /// No description provided for @tariffs.
  ///
  /// In vi, this message translates to:
  /// **'Biểu giá'**
  String get tariffs;

  /// No description provided for @tariffBuiltin.
  ///
  /// In vi, this message translates to:
  /// **'Điện sinh hoạt EVN'**
  String get tariffBuiltin;

  /// No description provided for @tariffNew.
  ///
  /// In vi, this message translates to:
  /// **'Tạo biểu giá riêng'**
  String get tariffNew;

  /// No description provided for @tariffNewHelp.
  ///
  /// In vi, this message translates to:
  /// **'Dùng khi chủ nhà thu giá riêng, hoặc cho tiền nước'**
  String get tariffNewHelp;

  /// No description provided for @tariffEdit.
  ///
  /// In vi, this message translates to:
  /// **'Biểu giá riêng'**
  String get tariffEdit;

  /// No description provided for @tariffEffective.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng từ ngày'**
  String get tariffEffective;

  /// No description provided for @tariffVat.
  ///
  /// In vi, this message translates to:
  /// **'VAT'**
  String get tariffVat;

  /// No description provided for @tariffTierLimit.
  ///
  /// In vi, this message translates to:
  /// **'Đến mức'**
  String get tariffTierLimit;

  /// No description provided for @tariffTierLast.
  ///
  /// In vi, this message translates to:
  /// **'Phần còn lại'**
  String get tariffTierLast;

  /// No description provided for @tariffTierPrice.
  ///
  /// In vi, this message translates to:
  /// **'Đơn giá'**
  String get tariffTierPrice;

  /// No description provided for @tariffAddTier.
  ///
  /// In vi, this message translates to:
  /// **'Thêm bậc'**
  String get tariffAddTier;

  /// No description provided for @tariffRemoveTier.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ bậc'**
  String get tariffRemoveTier;

  /// No description provided for @tariffAddVersion.
  ///
  /// In vi, this message translates to:
  /// **'Thêm đợt giá mới'**
  String get tariffAddVersion;

  /// No description provided for @tariffRemoveVersion.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ đợt giá này'**
  String get tariffRemoveVersion;

  /// No description provided for @tariffTiersHelp.
  ///
  /// In vi, this message translates to:
  /// **'Mức tính cho một tháng. Giá đồng hạng thì chỉ cần một dòng.'**
  String get tariffTiersHelp;

  /// No description provided for @assetAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài sản'**
  String get assetAdd;

  /// No description provided for @assetEdit.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin tài sản'**
  String get assetEdit;

  /// No description provided for @assetEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Lưu đồ đạc, ngày mua và hạn bảo hành để khỏi lục tìm giấy tờ.'**
  String get assetEmpty;

  /// No description provided for @assetCategory.
  ///
  /// In vi, this message translates to:
  /// **'Loại'**
  String get assetCategory;

  /// No description provided for @assetCatAppliance.
  ///
  /// In vi, this message translates to:
  /// **'Điện máy'**
  String get assetCatAppliance;

  /// No description provided for @assetCatElectronics.
  ///
  /// In vi, this message translates to:
  /// **'Điện tử'**
  String get assetCatElectronics;

  /// No description provided for @assetCatFurniture.
  ///
  /// In vi, this message translates to:
  /// **'Nội thất'**
  String get assetCatFurniture;

  /// No description provided for @assetCatVehicle.
  ///
  /// In vi, this message translates to:
  /// **'Xe cộ'**
  String get assetCatVehicle;

  /// No description provided for @assetCatTool.
  ///
  /// In vi, this message translates to:
  /// **'Dụng cụ'**
  String get assetCatTool;

  /// No description provided for @assetCatOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get assetCatOther;

  /// No description provided for @assetLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí'**
  String get assetLocation;

  /// No description provided for @assetBrand.
  ///
  /// In vi, this message translates to:
  /// **'Thương hiệu'**
  String get assetBrand;

  /// No description provided for @assetModel.
  ///
  /// In vi, this message translates to:
  /// **'Model'**
  String get assetModel;

  /// No description provided for @assetSerial.
  ///
  /// In vi, this message translates to:
  /// **'Số serial'**
  String get assetSerial;

  /// No description provided for @assetSupplier.
  ///
  /// In vi, this message translates to:
  /// **'Nơi mua'**
  String get assetSupplier;

  /// No description provided for @assetPurchased.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mua'**
  String get assetPurchased;

  /// No description provided for @assetPrice.
  ///
  /// In vi, this message translates to:
  /// **'Giá mua'**
  String get assetPrice;

  /// No description provided for @assetWarrantyUntil.
  ///
  /// In vi, this message translates to:
  /// **'Bảo hành đến'**
  String get assetWarrantyUntil;

  /// No description provided for @assetWarrantyExpired.
  ///
  /// In vi, this message translates to:
  /// **'Đã hết bảo hành'**
  String get assetWarrantyExpired;

  /// No description provided for @assetNoWarranty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi hạn bảo hành'**
  String get assetNoWarranty;

  /// No description provided for @assetDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Lịch bảo trì và lịch sử sửa chữa của tài sản này cũng bị xóa.'**
  String get assetDeleteBody;

  /// No description provided for @assetServiceCost.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi phí bảo trì, sửa chữa'**
  String get assetServiceCost;

  /// No description provided for @taskAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm việc bảo trì'**
  String get taskAdd;

  /// No description provided for @taskEdit.
  ///
  /// In vi, this message translates to:
  /// **'Việc bảo trì'**
  String get taskEdit;

  /// No description provided for @taskEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Thêm việc lặp lại như vệ sinh máy lạnh hay thay lõi lọc nước. AIO sẽ nhắc khi đến hạn.'**
  String get taskEmpty;

  /// No description provided for @taskRepeat.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại'**
  String get taskRepeat;

  /// No description provided for @taskOnce.
  ///
  /// In vi, this message translates to:
  /// **'Một lần'**
  String get taskOnce;

  /// No description provided for @taskNext.
  ///
  /// In vi, this message translates to:
  /// **'Lần tới'**
  String get taskNext;

  /// No description provided for @taskAsset.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản'**
  String get taskAsset;

  /// No description provided for @taskFinished.
  ///
  /// In vi, this message translates to:
  /// **'Đã xong'**
  String get taskFinished;

  /// No description provided for @taskComplete.
  ///
  /// In vi, this message translates to:
  /// **'Đã làm xong'**
  String get taskComplete;

  /// No description provided for @logAdd.
  ///
  /// In vi, this message translates to:
  /// **'Ghi sửa chữa'**
  String get logAdd;

  /// No description provided for @logTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get logTitle;

  /// No description provided for @logDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày làm'**
  String get logDate;

  /// No description provided for @logCost.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí'**
  String get logCost;

  /// No description provided for @logProvider.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị thực hiện'**
  String get logProvider;

  /// No description provided for @logAddExpense.
  ///
  /// In vi, this message translates to:
  /// **'Ghi vào sổ thu chi'**
  String get logAddExpense;

  /// No description provided for @logHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get logHistory;

  /// No description provided for @expenseAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản thu chi'**
  String get expenseAdd;

  /// No description provided for @expenseEdit.
  ///
  /// In vi, this message translates to:
  /// **'Khoản thu chi'**
  String get expenseEdit;

  /// No description provided for @expenseEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản nào trong tháng này.'**
  String get expenseEmpty;

  /// No description provided for @expenseOut.
  ///
  /// In vi, this message translates to:
  /// **'Chi'**
  String get expenseOut;

  /// No description provided for @expenseIn.
  ///
  /// In vi, this message translates to:
  /// **'Thu'**
  String get expenseIn;

  /// No description provided for @expenseAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get expenseAmount;

  /// No description provided for @expenseDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get expenseDate;

  /// No description provided for @expenseCategory.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get expenseCategory;

  /// No description provided for @expenseBalance.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại'**
  String get expenseBalance;

  /// No description provided for @expenseByCategory.
  ///
  /// In vi, this message translates to:
  /// **'Theo danh mục'**
  String get expenseByCategory;

  /// No description provided for @expenseEntries.
  ///
  /// In vi, this message translates to:
  /// **'Các khoản'**
  String get expenseEntries;

  /// No description provided for @expensePrevMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get expensePrevMonth;

  /// No description provided for @expenseNextMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get expenseNextMonth;

  /// No description provided for @categories.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get categories;

  /// No description provided for @categoryAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm danh mục'**
  String get categoryAdd;

  /// No description provided for @catFood.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get catFood;

  /// No description provided for @catTransport.
  ///
  /// In vi, this message translates to:
  /// **'Đi lại'**
  String get catTransport;

  /// No description provided for @catHome.
  ///
  /// In vi, this message translates to:
  /// **'Nhà cửa'**
  String get catHome;

  /// No description provided for @catUtilities.
  ///
  /// In vi, this message translates to:
  /// **'Điện, nước, mạng'**
  String get catUtilities;

  /// No description provided for @catHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get catHealth;

  /// No description provided for @catEducation.
  ///
  /// In vi, this message translates to:
  /// **'Học hành'**
  String get catEducation;

  /// No description provided for @catShopping.
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm'**
  String get catShopping;

  /// No description provided for @catLeisure.
  ///
  /// In vi, this message translates to:
  /// **'Giải trí'**
  String get catLeisure;

  /// No description provided for @catOtherExpense.
  ///
  /// In vi, this message translates to:
  /// **'Chi khác'**
  String get catOtherExpense;

  /// No description provided for @catSalary.
  ///
  /// In vi, this message translates to:
  /// **'Lương'**
  String get catSalary;

  /// No description provided for @catOtherIncome.
  ///
  /// In vi, this message translates to:
  /// **'Thu khác'**
  String get catOtherIncome;

  /// No description provided for @qrText.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get qrText;

  /// No description provided for @qrTextHelp.
  ///
  /// In vi, this message translates to:
  /// **'Văn bản hoặc đường dẫn'**
  String get qrTextHelp;

  /// No description provided for @qrScanHelp.
  ///
  /// In vi, this message translates to:
  /// **'Đưa mã vào giữa khung hình'**
  String get qrScanHelp;

  /// No description provided for @qrResult.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung mã'**
  String get qrResult;

  /// No description provided for @qrCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get qrCopy;

  /// No description provided for @qrAgain.
  ///
  /// In vi, this message translates to:
  /// **'Quét tiếp'**
  String get qrAgain;

  /// No description provided for @qrLinkWarning.
  ///
  /// In vi, this message translates to:
  /// **'Đây là đường dẫn. Chỉ mở nếu bạn tin nơi đặt mã này.'**
  String get qrLinkWarning;

  /// No description provided for @qrSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ảnh PNG'**
  String get qrSave;

  /// No description provided for @cameraDenied.
  ///
  /// In vi, this message translates to:
  /// **'AIO chưa được dùng camera. Hãy cấp quyền trong cài đặt của máy.'**
  String get cameraDenied;

  /// No description provided for @cameraUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được camera trên máy này'**
  String get cameraUnavailable;

  /// No description provided for @remindMeter.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chỉ số: {name}'**
  String remindMeter(String name);

  /// No description provided for @remindMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì: {name}'**
  String remindMaintenance(String name);

  /// No description provided for @remindWarranty.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết bảo hành: {name}'**
  String remindWarranty(String name);

  /// No description provided for @notifyChannel.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc việc nhà'**
  String get notifyChannel;

  /// No description provided for @notifyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bật thông báo nhắc việc?'**
  String get notifyTitle;

  /// No description provided for @notifyBody.
  ///
  /// In vi, this message translates to:
  /// **'AIO gửi thông báo lúc 9 giờ sáng vào ngày cần làm. Thông báo được tạo ngay trên máy, không qua Internet.'**
  String get notifyBody;

  /// No description provided for @notifyLater.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get notifyLater;

  /// No description provided for @notifyEnable.
  ///
  /// In vi, this message translates to:
  /// **'Bật'**
  String get notifyEnable;

  /// No description provided for @settingsReminders.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nhắc việc'**
  String get settingsReminders;

  /// No description provided for @settingsRemindersHelp.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chỉ số, bảo trì, hết bảo hành'**
  String get settingsRemindersHelp;

  /// No description provided for @settingsRemindersDenied.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đang chặn thông báo của AIO. Hãy cho phép trong cài đặt của máy.'**
  String get settingsRemindersDenied;

  /// No description provided for @settingsData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu'**
  String get settingsData;

  /// No description provided for @settingsDataHelp.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu chỉ nằm trên máy này. Hãy sao lưu trước khi đổi máy hoặc gỡ ứng dụng.'**
  String get settingsDataHelp;

  /// No description provided for @backupExport.
  ///
  /// In vi, this message translates to:
  /// **'Sao lưu ra file'**
  String get backupExport;

  /// No description provided for @backupExportHelp.
  ///
  /// In vi, this message translates to:
  /// **'File được mã hóa bằng mật khẩu của bạn'**
  String get backupExportHelp;

  /// No description provided for @backupImport.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục từ file'**
  String get backupImport;

  /// No description provided for @backupImportHelp.
  ///
  /// In vi, this message translates to:
  /// **'Thay toàn bộ dữ liệu hiện có'**
  String get backupImportHelp;

  /// No description provided for @backupPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu sao lưu'**
  String get backupPassword;

  /// No description provided for @backupPasswordNew.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu này thì không mở lại được file. Không ai khôi phục giúp bạn được.'**
  String get backupPasswordNew;

  /// No description provided for @backupPasswordRepeat.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu'**
  String get backupPasswordRepeat;

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Hai mật khẩu không giống nhau'**
  String get backupPasswordMismatch;

  /// No description provided for @backupImportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay toàn bộ dữ liệu?'**
  String get backupImportTitle;

  /// No description provided for @backupImportBody.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu hiện có trên máy sẽ được thay bằng dữ liệu trong file.'**
  String get backupImportBody;

  /// No description provided for @backupImportAction.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục'**
  String get backupImportAction;

  /// No description provided for @backupDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao lưu'**
  String get backupDone;

  /// No description provided for @backupRestored.
  ///
  /// In vi, this message translates to:
  /// **'Đã khôi phục dữ liệu'**
  String get backupRestored;

  /// No description provided for @eraseAll.
  ///
  /// In vi, this message translates to:
  /// **'Xóa toàn bộ dữ liệu'**
  String get eraseAll;

  /// No description provided for @eraseAllBody.
  ///
  /// In vi, this message translates to:
  /// **'Mọi công tơ, tài sản, thu chi và cài đặt sẽ mất vĩnh viễn, kể cả các bản sao trên máy này.'**
  String get eraseAllBody;

  /// No description provided for @eraseDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa toàn bộ dữ liệu'**
  String get eraseDone;

  /// No description provided for @about.
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu'**
  String get about;

  /// No description provided for @aboutPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'AIO không kết nối Internet, không có quảng cáo và không thu thập dữ liệu.'**
  String get aboutPrivacy;

  /// No description provided for @licenses.
  ///
  /// In vi, this message translates to:
  /// **'Giấy phép mã nguồn mở'**
  String get licenses;

  /// No description provided for @dateTotal.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, other{{count} ngày}}'**
  String dateTotal(int count);

  /// No description provided for @dateParts.
  ///
  /// In vi, this message translates to:
  /// **'{years} năm {months} tháng {days} ngày'**
  String dateParts(int years, int months, int days);

  /// No description provided for @dateWeekdayCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày làm việc'**
  String dateWeekdayCount(int count);

  /// No description provided for @zoneAhead.
  ///
  /// In vi, this message translates to:
  /// **'Nhanh hơn {hours}'**
  String zoneAhead(String hours);

  /// No description provided for @zoneBehind.
  ///
  /// In vi, this message translates to:
  /// **'Chậm hơn {hours}'**
  String zoneBehind(String hours);

  /// No description provided for @billTier.
  ///
  /// In vi, this message translates to:
  /// **'Bậc {tier}'**
  String billTier(int tier);

  /// No description provided for @billVat.
  ///
  /// In vi, this message translates to:
  /// **'VAT {percent}%'**
  String billVat(String percent);

  /// No description provided for @billFrom.
  ///
  /// In vi, this message translates to:
  /// **'Giá từ {date}'**
  String billFrom(String date);

  /// No description provided for @loanMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}'**
  String loanMonth(int month);

  /// No description provided for @growthYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm {year}'**
  String growthYear(int year);

  /// No description provided for @priceItem.
  ///
  /// In vi, this message translates to:
  /// **'Sản phẩm {index}'**
  String priceItem(int index);

  /// No description provided for @priceMore.
  ///
  /// In vi, this message translates to:
  /// **'Đắt hơn {percent}%'**
  String priceMore(String percent);

  /// No description provided for @periodRange.
  ///
  /// In vi, this message translates to:
  /// **'{from} đến {to}, {days} ngày'**
  String periodRange(String from, String to, int days);

  /// No description provided for @periodUp.
  ///
  /// In vi, this message translates to:
  /// **'Tăng {percent}% so với kỳ trước'**
  String periodUp(String percent);

  /// No description provided for @periodDown.
  ///
  /// In vi, this message translates to:
  /// **'Giảm {percent}% so với kỳ trước'**
  String periodDown(String percent);

  /// No description provided for @readingPrevious.
  ///
  /// In vi, this message translates to:
  /// **'Lần trước: {value} ngày {date}'**
  String readingPrevious(String value, String date);

  /// No description provided for @assetWarrantyLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn bảo hành {days} ngày'**
  String assetWarrantyLeft(int days);

  /// No description provided for @taskEvery.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi {months} tháng'**
  String taskEvery(int months);

  /// No description provided for @dueIn.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày'**
  String dueIn(int days);

  /// No description provided for @dueLate.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn {days} ngày'**
  String dueLate(int days);

  /// No description provided for @dayOfMonth.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day}'**
  String dayOfMonth(int day);

  /// No description provided for @errOdometer.
  ///
  /// In vi, this message translates to:
  /// **'Số km không khớp với các lần đổ trước hoặc sau'**
  String get errOdometer;

  /// No description provided for @errInvalidFormat.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung không đúng định dạng'**
  String get errInvalidFormat;

  /// No description provided for @toolVehicles.
  ///
  /// In vi, this message translates to:
  /// **'Xe cộ'**
  String get toolVehicles;

  /// No description provided for @toolFood.
  ///
  /// In vi, this message translates to:
  /// **'Thực phẩm và hạn dùng'**
  String get toolFood;

  /// No description provided for @toolShopping.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách mua sắm'**
  String get toolShopping;

  /// No description provided for @toolRecurring.
  ///
  /// In vi, this message translates to:
  /// **'Khoản định kỳ'**
  String get toolRecurring;

  /// No description provided for @toolDiscount.
  ///
  /// In vi, this message translates to:
  /// **'Tính giá sau giảm'**
  String get toolDiscount;

  /// No description provided for @toolSplitBill.
  ///
  /// In vi, this message translates to:
  /// **'Chia hóa đơn'**
  String get toolSplitBill;

  /// No description provided for @toolTripCost.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí chuyến đi'**
  String get toolTripCost;

  /// No description provided for @toolRecipe.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh định lượng món ăn'**
  String get toolRecipe;

  /// No description provided for @toolImage.
  ///
  /// In vi, this message translates to:
  /// **'Thu nhỏ và nén ảnh'**
  String get toolImage;

  /// No description provided for @toolText.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý văn bản'**
  String get toolText;

  /// No description provided for @toolPassword.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mật khẩu'**
  String get toolPassword;

  /// No description provided for @toolJson.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng JSON'**
  String get toolJson;

  /// No description provided for @toolBase64.
  ///
  /// In vi, this message translates to:
  /// **'Base64'**
  String get toolBase64;

  /// No description provided for @toolHash.
  ///
  /// In vi, this message translates to:
  /// **'Mã băm SHA'**
  String get toolHash;

  /// No description provided for @toolUuid.
  ///
  /// In vi, this message translates to:
  /// **'Tạo UUID'**
  String get toolUuid;

  /// No description provided for @toolTimestamp.
  ///
  /// In vi, this message translates to:
  /// **'Đổi Unix timestamp'**
  String get toolTimestamp;

  /// No description provided for @categoryData.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh, văn bản và dữ liệu'**
  String get categoryData;

  /// No description provided for @kwVehicles.
  ///
  /// In vi, this message translates to:
  /// **'ô tô xe máy xăng dầu đổ nhiên liệu tiêu hao lít trên 100km đăng kiểm bảo hiểm biển số'**
  String get kwVehicles;

  /// No description provided for @kwFood.
  ///
  /// In vi, this message translates to:
  /// **'tủ lạnh tủ đông hết hạn đồ ăn sữa thịt bảo quản lãng phí'**
  String get kwFood;

  /// No description provided for @kwShopping.
  ///
  /// In vi, this message translates to:
  /// **'đi chợ siêu thị cần mua ghi nhớ'**
  String get kwShopping;

  /// No description provided for @kwRecurring.
  ///
  /// In vi, this message translates to:
  /// **'thuê bao đăng ký netflix tiền nhà internet mỗi tháng trả góp hóa đơn nhắc'**
  String get kwRecurring;

  /// No description provided for @kwDiscount.
  ///
  /// In vi, this message translates to:
  /// **'khuyến mãi sale phần trăm mã giảm giá voucher'**
  String get kwDiscount;

  /// No description provided for @kwSplitBill.
  ///
  /// In vi, this message translates to:
  /// **'chia tiền ăn nhà hàng bạn bè mỗi người tip'**
  String get kwSplitBill;

  /// No description provided for @kwTripCost.
  ///
  /// In vi, this message translates to:
  /// **'đi xa xăng cầu đường phí quãng đường mỗi người'**
  String get kwTripCost;

  /// No description provided for @kwRecipe.
  ///
  /// In vi, this message translates to:
  /// **'nấu ăn công thức khẩu phần số người nguyên liệu'**
  String get kwRecipe;

  /// No description provided for @kwImage.
  ///
  /// In vi, this message translates to:
  /// **'resize giảm dung lượng jpg png webp heic đổi định dạng chụp hình'**
  String get kwImage;

  /// No description provided for @kwText.
  ///
  /// In vi, this message translates to:
  /// **'đếm từ ký tự chữ hoa chữ thường bỏ dấu sắp xếp dòng'**
  String get kwText;

  /// No description provided for @kwPassword.
  ///
  /// In vi, this message translates to:
  /// **'ngẫu nhiên bảo mật mạnh password'**
  String get kwPassword;

  /// No description provided for @kwJson.
  ///
  /// In vi, this message translates to:
  /// **'format validate kiểm tra làm đẹp lập trình'**
  String get kwJson;

  /// No description provided for @kwBase64.
  ///
  /// In vi, this message translates to:
  /// **'encode decode mã hóa giải mã lập trình'**
  String get kwBase64;

  /// No description provided for @kwHash.
  ///
  /// In vi, this message translates to:
  /// **'sha256 sha512 checksum kiểm tra lập trình'**
  String get kwHash;

  /// No description provided for @kwUuid.
  ///
  /// In vi, this message translates to:
  /// **'guid mã định danh ngẫu nhiên lập trình'**
  String get kwUuid;

  /// No description provided for @kwTimestamp.
  ///
  /// In vi, this message translates to:
  /// **'epoch unix thời gian giây mili giây lập trình'**
  String get kwTimestamp;

  /// No description provided for @photos.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh'**
  String get photos;

  /// No description provided for @photoAdd.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get photoAdd;

  /// No description provided for @photoPick.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh có sẵn'**
  String get photoPick;

  /// No description provided for @photoRemove.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ ảnh này'**
  String get photoRemove;

  /// No description provided for @photoView.
  ///
  /// In vi, this message translates to:
  /// **'Xem ảnh'**
  String get photoView;

  /// No description provided for @photoFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lấy được ảnh'**
  String get photoFailed;

  /// No description provided for @photoUnsaved.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh được lưu khi bấm Lưu'**
  String get photoUnsaved;

  /// No description provided for @lockSetting.
  ///
  /// In vi, this message translates to:
  /// **'Khóa ứng dụng'**
  String get lockSetting;

  /// No description provided for @lockSettingHelp.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi vân tay, khuôn mặt hoặc mã mở máy khi mở AIO'**
  String get lockSettingHelp;

  /// No description provided for @lockUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Hãy đặt khóa màn hình cho máy trước'**
  String get lockUnavailable;

  /// No description provided for @lockReason.
  ///
  /// In vi, this message translates to:
  /// **'Mở khóa AIO'**
  String get lockReason;

  /// No description provided for @lockTitle.
  ///
  /// In vi, this message translates to:
  /// **'AIO đang khóa'**
  String get lockTitle;

  /// No description provided for @lockOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở khóa'**
  String get lockOpen;

  /// No description provided for @budget.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức mỗi tháng'**
  String get budget;

  /// No description provided for @budgetHelp.
  ///
  /// In vi, this message translates to:
  /// **'Để trống nếu không muốn đặt hạn mức'**
  String get budgetHelp;

  /// No description provided for @recurringAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản định kỳ'**
  String get recurringAdd;

  /// No description provided for @recurringEdit.
  ///
  /// In vi, this message translates to:
  /// **'Khoản định kỳ'**
  String get recurringEdit;

  /// No description provided for @recurringEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tiền nhà, Internet, thuê bao… AIO nhắc khi đến kỳ và ghi vào sổ giúp bạn.'**
  String get recurringEmpty;

  /// No description provided for @recurringNext.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ tới'**
  String get recurringNext;

  /// No description provided for @recurringMonthly.
  ///
  /// In vi, this message translates to:
  /// **'Khoản chi cố định mỗi tháng'**
  String get recurringMonthly;

  /// No description provided for @recurringRecord.
  ///
  /// In vi, this message translates to:
  /// **'Ghi vào sổ'**
  String get recurringRecord;

  /// No description provided for @recurringSkip.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua kỳ này'**
  String get recurringSkip;

  /// No description provided for @recurringRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi vào sổ'**
  String get recurringRecorded;

  /// No description provided for @remindRecurring.
  ///
  /// In vi, this message translates to:
  /// **'Đến kỳ: {name}'**
  String remindRecurring(String name);

  /// No description provided for @remindInspection.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết đăng kiểm: {name}'**
  String remindInspection(String name);

  /// No description provided for @remindInsurance.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết bảo hiểm xe: {name}'**
  String remindInsurance(String name);

  /// No description provided for @remindFood.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết hạn: {name}'**
  String remindFood(String name);

  /// No description provided for @vehicleAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm xe'**
  String get vehicleAdd;

  /// No description provided for @vehicleEdit.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin xe'**
  String get vehicleEdit;

  /// No description provided for @vehicleEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Thêm xe để ghi các lần đổ xăng, xem mức tiêu hao và được nhắc hạn đăng kiểm, bảo hiểm.'**
  String get vehicleEmpty;

  /// No description provided for @vehiclePlate.
  ///
  /// In vi, this message translates to:
  /// **'Biển số'**
  String get vehiclePlate;

  /// No description provided for @vehicleEnergy.
  ///
  /// In vi, this message translates to:
  /// **'Nhiên liệu'**
  String get vehicleEnergy;

  /// No description provided for @energyPetrol.
  ///
  /// In vi, this message translates to:
  /// **'Xăng'**
  String get energyPetrol;

  /// No description provided for @energyDiesel.
  ///
  /// In vi, this message translates to:
  /// **'Dầu'**
  String get energyDiesel;

  /// No description provided for @energyElectric.
  ///
  /// In vi, this message translates to:
  /// **'Điện'**
  String get energyElectric;

  /// No description provided for @vehicleInspection.
  ///
  /// In vi, this message translates to:
  /// **'Hạn đăng kiểm'**
  String get vehicleInspection;

  /// No description provided for @vehicleInsurance.
  ///
  /// In vi, this message translates to:
  /// **'Hạn bảo hiểm'**
  String get vehicleInsurance;

  /// No description provided for @vehicleService.
  ///
  /// In vi, this message translates to:
  /// **'Bảo trì, sửa chữa, ảnh'**
  String get vehicleService;

  /// No description provided for @vehicleDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử đổ xăng, bảo trì và sửa chữa của xe cũng bị xóa.'**
  String get vehicleDeleteBody;

  /// No description provided for @vehicleAverage.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu hao trung bình'**
  String get vehicleAverage;

  /// No description provided for @vehicleCostPerKm.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí nhiên liệu mỗi km'**
  String get vehicleCostPerKm;

  /// No description provided for @vehicleTotalFuel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng tiền nhiên liệu'**
  String get vehicleTotalFuel;

  /// No description provided for @vehicleNeedTwoFull.
  ///
  /// In vi, this message translates to:
  /// **'Cần hai lần đổ đầy bình để tính mức tiêu hao.'**
  String get vehicleNeedTwoFull;

  /// No description provided for @fuelAdd.
  ///
  /// In vi, this message translates to:
  /// **'Ghi lần đổ'**
  String get fuelAdd;

  /// No description provided for @fuelEdit.
  ///
  /// In vi, this message translates to:
  /// **'Lần đổ'**
  String get fuelEdit;

  /// No description provided for @fuelHistory.
  ///
  /// In vi, this message translates to:
  /// **'Các lần đổ'**
  String get fuelHistory;

  /// No description provided for @fuelDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đổ'**
  String get fuelDate;

  /// No description provided for @fuelOdometer.
  ///
  /// In vi, this message translates to:
  /// **'Số km trên đồng hồ'**
  String get fuelOdometer;

  /// No description provided for @fuelQuantity.
  ///
  /// In vi, this message translates to:
  /// **'Lượng đổ'**
  String get fuelQuantity;

  /// No description provided for @fuelCost.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get fuelCost;

  /// No description provided for @fuelFull.
  ///
  /// In vi, this message translates to:
  /// **'Đổ đầy bình'**
  String get fuelFull;

  /// No description provided for @fuelFullHelp.
  ///
  /// In vi, this message translates to:
  /// **'Mức tiêu hao tính từ lần đầy bình này đến lần đầy bình sau'**
  String get fuelFullHelp;

  /// No description provided for @foodAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm thực phẩm'**
  String get foodAdd;

  /// No description provided for @foodEdit.
  ///
  /// In vi, this message translates to:
  /// **'Thực phẩm'**
  String get foodEdit;

  /// No description provided for @foodEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Thêm đồ trong tủ lạnh cùng hạn dùng. AIO nhắc trước 2 ngày.'**
  String get foodEmpty;

  /// No description provided for @foodPlace.
  ///
  /// In vi, this message translates to:
  /// **'Nơi để'**
  String get foodPlace;

  /// No description provided for @placeFridge.
  ///
  /// In vi, this message translates to:
  /// **'Ngăn mát'**
  String get placeFridge;

  /// No description provided for @placeFreezer.
  ///
  /// In vi, this message translates to:
  /// **'Ngăn đông'**
  String get placeFreezer;

  /// No description provided for @placePantry.
  ///
  /// In vi, this message translates to:
  /// **'Tủ bếp'**
  String get placePantry;

  /// No description provided for @foodQuantity.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng'**
  String get foodQuantity;

  /// No description provided for @foodExpires.
  ///
  /// In vi, this message translates to:
  /// **'Hạn dùng'**
  String get foodExpires;

  /// No description provided for @foodEaten.
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng hết'**
  String get foodEaten;

  /// No description provided for @foodWasted.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ đi'**
  String get foodWasted;

  /// No description provided for @foodUndo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get foodUndo;

  /// No description provided for @foodSafety.
  ///
  /// In vi, this message translates to:
  /// **'Hạn dùng chỉ để nhắc. Thực phẩm có mùi hoặc màu lạ thì nên bỏ, kể cả khi còn hạn.'**
  String get foodSafety;

  /// No description provided for @shoppingHint.
  ///
  /// In vi, this message translates to:
  /// **'Cần mua gì?'**
  String get shoppingHint;

  /// No description provided for @shoppingEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách đang trống.'**
  String get shoppingEmpty;

  /// No description provided for @shoppingClear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa các món đã mua'**
  String get shoppingClear;

  /// No description provided for @tripDistance.
  ///
  /// In vi, this message translates to:
  /// **'Quãng đường'**
  String get tripDistance;

  /// No description provided for @tripConsumption.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu hao trên 100 km'**
  String get tripConsumption;

  /// No description provided for @tripFuelPrice.
  ///
  /// In vi, this message translates to:
  /// **'Giá nhiên liệu'**
  String get tripFuelPrice;

  /// No description provided for @tripExtra.
  ///
  /// In vi, this message translates to:
  /// **'Cầu đường, gửi xe'**
  String get tripExtra;

  /// No description provided for @tripPeople.
  ///
  /// In vi, this message translates to:
  /// **'Số người'**
  String get tripPeople;

  /// No description provided for @tripPerPerson.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người'**
  String get tripPerPerson;

  /// No description provided for @tripFuel.
  ///
  /// In vi, this message translates to:
  /// **'Nhiên liệu'**
  String get tripFuel;

  /// No description provided for @tripTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi phí'**
  String get tripTotal;

  /// No description provided for @discountPrice.
  ///
  /// In vi, this message translates to:
  /// **'Giá gốc'**
  String get discountPrice;

  /// No description provided for @discountPercent.
  ///
  /// In vi, this message translates to:
  /// **'Giảm'**
  String get discountPercent;

  /// No description provided for @discountExtra.
  ///
  /// In vi, this message translates to:
  /// **'Giảm thêm trên giá đã giảm'**
  String get discountExtra;

  /// No description provided for @discountResult.
  ///
  /// In vi, this message translates to:
  /// **'Giá phải trả'**
  String get discountResult;

  /// No description provided for @discountSaved.
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm'**
  String get discountSaved;

  /// No description provided for @splitTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hóa đơn'**
  String get splitTotal;

  /// No description provided for @splitTip.
  ///
  /// In vi, this message translates to:
  /// **'Tiền tip'**
  String get splitTip;

  /// No description provided for @splitRound.
  ///
  /// In vi, this message translates to:
  /// **'Làm tròn lên'**
  String get splitRound;

  /// No description provided for @splitNoRound.
  ///
  /// In vi, this message translates to:
  /// **'Không làm tròn'**
  String get splitNoRound;

  /// No description provided for @splitExtra.
  ///
  /// In vi, this message translates to:
  /// **'Dư ra'**
  String get splitExtra;

  /// No description provided for @recipeServings.
  ///
  /// In vi, this message translates to:
  /// **'Công thức cho'**
  String get recipeServings;

  /// No description provided for @recipeWanted.
  ///
  /// In vi, this message translates to:
  /// **'Cần nấu cho'**
  String get recipeWanted;

  /// No description provided for @recipeInput.
  ///
  /// In vi, this message translates to:
  /// **'Nguyên liệu, mỗi dòng một thứ'**
  String get recipeInput;

  /// No description provided for @recipeSample.
  ///
  /// In vi, this message translates to:
  /// **'200 g thịt bò\n1/2 thìa muối\n2 quả trứng'**
  String get recipeSample;

  /// No description provided for @recipeNote.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ nhân số ở đầu dòng. Thời gian và nhiệt độ nấu không tăng theo tỷ lệ.'**
  String get recipeNote;

  /// No description provided for @peopleShort.
  ///
  /// In vi, this message translates to:
  /// **'người'**
  String get peopleShort;

  /// No description provided for @imageChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh'**
  String get imageChoose;

  /// No description provided for @imageSize.
  ///
  /// In vi, this message translates to:
  /// **'Cạnh dài nhất'**
  String get imageSize;

  /// No description provided for @imageOriginalSize.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên'**
  String get imageOriginalSize;

  /// No description provided for @imageFormat.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng'**
  String get imageFormat;

  /// No description provided for @imageQuality.
  ///
  /// In vi, this message translates to:
  /// **'Chất lượng'**
  String get imageQuality;

  /// No description provided for @imageBefore.
  ///
  /// In vi, this message translates to:
  /// **'Trước'**
  String get imageBefore;

  /// No description provided for @imageAfter.
  ///
  /// In vi, this message translates to:
  /// **'Sau'**
  String get imageAfter;

  /// No description provided for @imageSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ảnh'**
  String get imageSave;

  /// No description provided for @imageFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được ảnh này'**
  String get imageFailed;

  /// No description provided for @imagePrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí chụp và thông tin máy ảnh được gỡ khỏi ảnh mới.'**
  String get imagePrivacy;

  /// No description provided for @imagePng.
  ///
  /// In vi, this message translates to:
  /// **'PNG không giảm chất lượng, nên file có thể lớn hơn ảnh gốc.'**
  String get imagePng;

  /// No description provided for @textInput.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get textInput;

  /// No description provided for @textUpper.
  ///
  /// In vi, this message translates to:
  /// **'CHỮ HOA'**
  String get textUpper;

  /// No description provided for @textLower.
  ///
  /// In vi, this message translates to:
  /// **'chữ thường'**
  String get textLower;

  /// No description provided for @textTitle.
  ///
  /// In vi, this message translates to:
  /// **'Viết Hoa Đầu Từ'**
  String get textTitle;

  /// No description provided for @textNoAccents.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ dấu'**
  String get textNoAccents;

  /// No description provided for @textTidy.
  ///
  /// In vi, this message translates to:
  /// **'Dọn khoảng trắng'**
  String get textTidy;

  /// No description provided for @textSort.
  ///
  /// In vi, this message translates to:
  /// **'Xếp dòng A đến Z'**
  String get textSort;

  /// No description provided for @textUnique.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ dòng trùng'**
  String get textUnique;

  /// No description provided for @jsonPretty.
  ///
  /// In vi, this message translates to:
  /// **'Dễ đọc'**
  String get jsonPretty;

  /// No description provided for @jsonCompact.
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn'**
  String get jsonCompact;

  /// No description provided for @base64Encode.
  ///
  /// In vi, this message translates to:
  /// **'Mã hóa'**
  String get base64Encode;

  /// No description provided for @base64Decode.
  ///
  /// In vi, this message translates to:
  /// **'Giải mã'**
  String get base64Decode;

  /// No description provided for @base64Note.
  ///
  /// In vi, this message translates to:
  /// **'Base64 không phải là bảo mật. Ai cũng giải mã được.'**
  String get base64Note;

  /// No description provided for @uuidRandom.
  ///
  /// In vi, this message translates to:
  /// **'Ngẫu nhiên (v4)'**
  String get uuidRandom;

  /// No description provided for @uuidOrdered.
  ///
  /// In vi, this message translates to:
  /// **'Theo thời gian (v7)'**
  String get uuidOrdered;

  /// No description provided for @generateAgain.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mã khác'**
  String get generateAgain;

  /// No description provided for @passwordAgain.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mật khẩu khác'**
  String get passwordAgain;

  /// No description provided for @passwordSymbols.
  ///
  /// In vi, this message translates to:
  /// **'Có ký hiệu như ! @ #'**
  String get passwordSymbols;

  /// No description provided for @passwordNote.
  ///
  /// In vi, this message translates to:
  /// **'AIO không lưu mật khẩu này. Hãy cất vào trình quản lý mật khẩu.'**
  String get passwordNote;

  /// No description provided for @timestampInput.
  ///
  /// In vi, this message translates to:
  /// **'Timestamp hoặc thời điểm ISO'**
  String get timestampInput;

  /// No description provided for @timestampLocal.
  ///
  /// In vi, this message translates to:
  /// **'Giờ trên máy này'**
  String get timestampLocal;

  /// No description provided for @timestampSeconds.
  ///
  /// In vi, this message translates to:
  /// **'Giây'**
  String get timestampSeconds;

  /// No description provided for @timestampMillis.
  ///
  /// In vi, this message translates to:
  /// **'Mili giây'**
  String get timestampMillis;

  /// No description provided for @budgetLeft.
  ///
  /// In vi, this message translates to:
  /// **'Còn {left} trong hạn mức {budget}'**
  String budgetLeft(String left, String budget);

  /// No description provided for @budgetOver.
  ///
  /// In vi, this message translates to:
  /// **'Vượt {over} so với hạn mức {budget}'**
  String budgetOver(String over, String budget);

  /// No description provided for @foodStats.
  ///
  /// In vi, this message translates to:
  /// **'30 ngày qua: dùng hết {eaten}, bỏ đi {wasted}'**
  String foodStats(int eaten, int wasted);

  /// No description provided for @textCounts.
  ///
  /// In vi, this message translates to:
  /// **'{words} từ, {characters} ký tự ({noSpaces} không tính khoảng trắng), {lines} dòng'**
  String textCounts(int words, int characters, int noSpaces, int lines);

  /// No description provided for @jsonError.
  ///
  /// In vi, this message translates to:
  /// **'JSON sai ở dòng {line}, cột {column}'**
  String jsonError(int line, int column);

  /// No description provided for @passwordLength.
  ///
  /// In vi, this message translates to:
  /// **'Độ dài: {length}'**
  String passwordLength(int length);

  /// No description provided for @errPdfLocked.
  ///
  /// In vi, this message translates to:
  /// **'PDF này có mật khẩu hoặc bị giới hạn quyền chỉnh sửa'**
  String get errPdfLocked;

  /// No description provided for @errNoPages.
  ///
  /// In vi, this message translates to:
  /// **'Phải còn lại ít nhất một trang'**
  String get errNoPages;

  /// No description provided for @errAlreadySmall.
  ///
  /// In vi, this message translates to:
  /// **'File này đã gọn, nén thêm không nhỏ hơn đáng kể'**
  String get errAlreadySmall;

  /// No description provided for @toolOhm.
  ///
  /// In vi, this message translates to:
  /// **'Định luật Ohm'**
  String get toolOhm;

  /// No description provided for @toolOcrText.
  ///
  /// In vi, this message translates to:
  /// **'Lấy chữ từ ảnh'**
  String get toolOcrText;

  /// No description provided for @toolPdfMerge.
  ///
  /// In vi, this message translates to:
  /// **'Ghép PDF'**
  String get toolPdfMerge;

  /// No description provided for @toolPdfPages.
  ///
  /// In vi, this message translates to:
  /// **'Tách, xóa, xoay trang PDF'**
  String get toolPdfPages;

  /// No description provided for @toolPdfCompress.
  ///
  /// In vi, this message translates to:
  /// **'Nén PDF'**
  String get toolPdfCompress;

  /// No description provided for @toolImagesToPdf.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh thành PDF'**
  String get toolImagesToPdf;

  /// No description provided for @toolCsv.
  ///
  /// In vi, this message translates to:
  /// **'Xem file CSV'**
  String get toolCsv;

  /// No description provided for @toolRegex.
  ///
  /// In vi, this message translates to:
  /// **'Thử biểu thức chính quy'**
  String get toolRegex;

  /// No description provided for @kwOhm.
  ///
  /// In vi, this message translates to:
  /// **'điện áp dòng điện điện trở công suất vôn ampe watt'**
  String get kwOhm;

  /// No description provided for @kwOcrText.
  ///
  /// In vi, this message translates to:
  /// **'ocr nhận dạng chữ chép văn bản chụp tài liệu'**
  String get kwOcrText;

  /// No description provided for @kwPdfMerge.
  ///
  /// In vi, this message translates to:
  /// **'nối gộp kết hợp tài liệu file'**
  String get kwPdfMerge;

  /// No description provided for @kwPdfPages.
  ///
  /// In vi, this message translates to:
  /// **'cắt trích sắp xếp thứ tự tài liệu file'**
  String get kwPdfPages;

  /// No description provided for @kwPdfCompress.
  ///
  /// In vi, this message translates to:
  /// **'giảm dung lượng nhỏ tài liệu scan file'**
  String get kwPdfCompress;

  /// No description provided for @kwImagesToPdf.
  ///
  /// In vi, this message translates to:
  /// **'scan chụp giấy tờ jpg png tài liệu'**
  String get kwImagesToPdf;

  /// No description provided for @kwCsv.
  ///
  /// In vi, this message translates to:
  /// **'bảng dữ liệu excel mở cột dòng'**
  String get kwCsv;

  /// No description provided for @kwRegex.
  ///
  /// In vi, this message translates to:
  /// **'regexp tìm thay thế mẫu lập trình'**
  String get kwRegex;

  /// No description provided for @ohmHelp.
  ///
  /// In vi, this message translates to:
  /// **'Nhập đúng hai ô, để trống hai ô còn lại.'**
  String get ohmHelp;

  /// No description provided for @ohmVolts.
  ///
  /// In vi, this message translates to:
  /// **'Điện áp'**
  String get ohmVolts;

  /// No description provided for @ohmAmps.
  ///
  /// In vi, this message translates to:
  /// **'Dòng điện'**
  String get ohmAmps;

  /// No description provided for @ohmOhms.
  ///
  /// In vi, this message translates to:
  /// **'Điện trở'**
  String get ohmOhms;

  /// No description provided for @ohmWatts.
  ///
  /// In vi, this message translates to:
  /// **'Công suất'**
  String get ohmWatts;

  /// No description provided for @ohmNote.
  ///
  /// In vi, this message translates to:
  /// **'Đúng cho mạch một chiều và tải thuần trở. Không dùng để chọn dây hoặc cầu dao cho điện lưới.'**
  String get ohmNote;

  /// No description provided for @ocrNone.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được chữ nào. Thử chụp gần hơn và đủ sáng.'**
  String get ocrNone;

  /// No description provided for @ocrNote.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh được đọc ngay trên máy và không được lưu. Hãy kiểm tra lại số và dấu.'**
  String get ocrNote;

  /// No description provided for @pdfChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn file PDF'**
  String get pdfChoose;

  /// No description provided for @pdfAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm file PDF'**
  String get pdfAdd;

  /// No description provided for @pdfMergeAction.
  ///
  /// In vi, this message translates to:
  /// **'Ghép và lưu'**
  String get pdfMergeAction;

  /// No description provided for @pdfMergeHelp.
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ hai file trở lên, rồi sắp theo thứ tự muốn ghép.'**
  String get pdfMergeHelp;

  /// No description provided for @pdfAction.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm'**
  String get pdfAction;

  /// No description provided for @pdfKeep.
  ///
  /// In vi, this message translates to:
  /// **'Giữ lại các trang'**
  String get pdfKeep;

  /// No description provided for @pdfRemove.
  ///
  /// In vi, this message translates to:
  /// **'Xóa các trang'**
  String get pdfRemove;

  /// No description provided for @pdfRotateRight.
  ///
  /// In vi, this message translates to:
  /// **'Xoay phải 90°'**
  String get pdfRotateRight;

  /// No description provided for @pdfRotateLeft.
  ///
  /// In vi, this message translates to:
  /// **'Xoay trái 90°'**
  String get pdfRotateLeft;

  /// No description provided for @pdfHalfTurn.
  ///
  /// In vi, this message translates to:
  /// **'Xoay 180°'**
  String get pdfHalfTurn;

  /// No description provided for @pdfPages.
  ///
  /// In vi, this message translates to:
  /// **'Các trang'**
  String get pdfPages;

  /// No description provided for @pdfPagesHelp.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: 1-3, 5, 8-. Khi giữ lại, trang ra theo đúng thứ tự bạn ghi.'**
  String get pdfPagesHelp;

  /// No description provided for @pdfApply.
  ///
  /// In vi, this message translates to:
  /// **'Tạo file mới'**
  String get pdfApply;

  /// No description provided for @pdfNote.
  ///
  /// In vi, this message translates to:
  /// **'File gốc không bị thay đổi. Khi ghép, giữ hoặc xóa trang, mục lục và ô nhập của biểu mẫu không được mang theo.'**
  String get pdfNote;

  /// No description provided for @pdfCompressNote.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ ảnh trong file bị giảm chất lượng, chữ vẫn nét. Chữ ký số trong file sẽ mất hiệu lực.'**
  String get pdfCompressNote;

  /// No description provided for @pdfLevel.
  ///
  /// In vi, this message translates to:
  /// **'Mức nén'**
  String get pdfLevel;

  /// No description provided for @pdfLevelLight.
  ///
  /// In vi, this message translates to:
  /// **'Nhẹ, ảnh nét'**
  String get pdfLevelLight;

  /// No description provided for @pdfLevelStrong.
  ///
  /// In vi, this message translates to:
  /// **'Mạnh, file nhỏ'**
  String get pdfLevelStrong;

  /// No description provided for @imagesToPdfAdd.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh'**
  String get imagesToPdfAdd;

  /// No description provided for @imagesToPdfHelp.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ảnh thành một trang A4.'**
  String get imagesToPdfHelp;

  /// No description provided for @moveUp.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển lên'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển xuống'**
  String get moveDown;

  /// No description provided for @removeItem.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ khỏi danh sách'**
  String get removeItem;

  /// No description provided for @csvChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn file CSV'**
  String get csvChoose;

  /// No description provided for @csvFilter.
  ///
  /// In vi, this message translates to:
  /// **'Lọc dòng'**
  String get csvFilter;

  /// No description provided for @csvTooBig.
  ///
  /// In vi, this message translates to:
  /// **'File lớn quá 10 MB'**
  String get csvTooBig;

  /// No description provided for @csvHelp.
  ///
  /// In vi, this message translates to:
  /// **'Tự nhận dấu phẩy, chấm phẩy, tab và bảng mã. Chạm tiêu đề cột để sắp xếp, chạm một dòng để xem đủ.'**
  String get csvHelp;

  /// No description provided for @regexPattern.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu'**
  String get regexPattern;

  /// No description provided for @regexReplace.
  ///
  /// In vi, this message translates to:
  /// **'Thay bằng'**
  String get regexReplace;

  /// No description provided for @regexReplaceHelp.
  ///
  /// In vi, this message translates to:
  /// **'Dùng \$1 cho nhóm thứ nhất'**
  String get regexReplaceHelp;

  /// No description provided for @regexIgnoreCase.
  ///
  /// In vi, this message translates to:
  /// **'Không phân biệt hoa thường'**
  String get regexIgnoreCase;

  /// No description provided for @regexMultiLine.
  ///
  /// In vi, this message translates to:
  /// **'^ và \$ khớp từng dòng'**
  String get regexMultiLine;

  /// No description provided for @regexReplaced.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi thay'**
  String get regexReplaced;

  /// No description provided for @regexNote.
  ///
  /// In vi, this message translates to:
  /// **'Không hỗ trợ lookaround và tham chiếu ngược như (?=a) hay \\1.'**
  String get regexNote;

  /// No description provided for @scanHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử quét'**
  String get scanHistory;

  /// No description provided for @scanHistoryHelp.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trên máy tối đa 90 ngày. Mã Wi-Fi không được lưu vì chứa mật khẩu. Tắt sẽ xóa lịch sử.'**
  String get scanHistoryHelp;

  /// No description provided for @scanHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có mã nào được lưu.'**
  String get scanHistoryEmpty;

  /// No description provided for @pageCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} trang'**
  String pageCount(int count);

  /// No description provided for @csvRows.
  ///
  /// In vi, this message translates to:
  /// **'{matched} trên {total} dòng'**
  String csvRows(int matched, int total);

  /// No description provided for @csvShown.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ hiện {count} dòng đầu. Hãy lọc để tìm dòng khác.'**
  String csvShown(int count);

  /// No description provided for @regexError.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu sai ở ký tự thứ {at}'**
  String regexError(int at);

  /// No description provided for @regexCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} kết quả'**
  String regexCount(int count);

  /// No description provided for @regexMatchAt.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả {number}'**
  String regexMatchAt(int number);

  /// No description provided for @fileSizes.
  ///
  /// In vi, this message translates to:
  /// **'{before} KB giảm còn {after} KB'**
  String fileSizes(String before, String after);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
