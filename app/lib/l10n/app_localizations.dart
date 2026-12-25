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

  /// No description provided for @converterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi đơn vị'**
  String get converterTitle;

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
