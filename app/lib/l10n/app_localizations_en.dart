// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AIO';

  @override
  String get converterTitle => 'Unit converter';

  @override
  String get inputLabel => 'Value';

  @override
  String get fromLabel => 'From';

  @override
  String get toLabel => 'To';

  @override
  String get swapTooltip => 'Swap units';

  @override
  String get copyTooltip => 'Copy result';

  @override
  String get copied => 'Copied';

  @override
  String get clearTooltip => 'Clear value';

  @override
  String get resultHint => 'Enter a number to see the result';

  @override
  String get allUnitsTitle => 'Other units';

  @override
  String errorInvalidNumber(String example) {
    return 'That is not a valid number. Example: $example';
  }

  @override
  String get errorNumberTooLong => 'That number is too long';

  @override
  String get errorNegative => 'This quantity cannot be negative';

  @override
  String get errorAbsoluteZero => 'Below absolute zero (−273.15 °C)';

  @override
  String get errorOutOfRange => 'The result is too large to show';

  @override
  String get errorUnexpected => 'This unit cannot be converted';

  @override
  String get startupError => 'AIO could not start. Please reinstall the app.';

  @override
  String get noteMass =>
      'Chỉ and lượng are Vietnamese gold weights: 1 lượng = 10 chỉ = 37.5 g.';

  @override
  String get noteArea =>
      'Northern Vietnamese sào = 360 m². Other regions use different sizes.';

  @override
  String get noteVolume =>
      'Spoons, cups and gallons are US sizes. Volume cannot be converted to weight here.';

  @override
  String get noteEnergy =>
      'cal and kcal are thermochemical (4.184 J). BTU is the International Table unit.';

  @override
  String get noteData =>
      'kB, MB, GB, TB use 1000. KiB, MiB, GiB, TiB use 1024.';

  @override
  String get quantityLength => 'Length';

  @override
  String get quantityMass => 'Mass';

  @override
  String get quantityArea => 'Area';

  @override
  String get quantityVolume => 'Volume';

  @override
  String get quantityTemperature => 'Temperature';

  @override
  String get quantityPressure => 'Pressure';

  @override
  String get quantitySpeed => 'Speed';

  @override
  String get quantityEnergy => 'Energy';

  @override
  String get quantityData => 'Data';

  @override
  String get unitMillimeter => 'Millimeter';

  @override
  String get unitCentimeter => 'Centimeter';

  @override
  String get unitMeter => 'Meter';

  @override
  String get unitKilometer => 'Kilometer';

  @override
  String get unitInch => 'Inch';

  @override
  String get unitFoot => 'Foot';

  @override
  String get unitYard => 'Yard';

  @override
  String get unitMile => 'Mile';

  @override
  String get unitNauticalMile => 'Nautical mile';

  @override
  String get unitMilligram => 'Milligram';

  @override
  String get unitGram => 'Gram';

  @override
  String get unitKilogram => 'Kilogram';

  @override
  String get unitTonne => 'Tonne';

  @override
  String get unitOunce => 'Ounce';

  @override
  String get unitPound => 'Pound';

  @override
  String get unitChiVang => 'Chỉ (gold)';

  @override
  String get unitLuongVang => 'Lượng (gold)';

  @override
  String get unitSquareCentimeter => 'Square centimeter';

  @override
  String get unitSquareMeter => 'Square meter';

  @override
  String get unitHectare => 'Hectare';

  @override
  String get unitSquareKilometer => 'Square kilometer';

  @override
  String get unitSquareFoot => 'Square foot';

  @override
  String get unitAcre => 'Acre';

  @override
  String get unitSaoBacBo => 'Northern Vietnamese sào';

  @override
  String get unitMilliliter => 'Milliliter';

  @override
  String get unitLiter => 'Liter';

  @override
  String get unitCubicMeter => 'Cubic meter';

  @override
  String get unitUsTeaspoon => 'Teaspoon (US)';

  @override
  String get unitUsTablespoon => 'Tablespoon (US)';

  @override
  String get unitUsFluidOunce => 'Fluid ounce (US)';

  @override
  String get unitUsCup => 'Cup (US)';

  @override
  String get unitUsGallon => 'Gallon (US)';

  @override
  String get unitCubicFoot => 'Cubic foot';

  @override
  String get unitCelsius => 'Celsius';

  @override
  String get unitFahrenheit => 'Fahrenheit';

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
  String get unitPsi => 'Pound per square inch';

  @override
  String get unitMmhg => 'Millimeter of mercury';

  @override
  String get unitMeterPerSecond => 'Meter per second';

  @override
  String get unitKilometerPerHour => 'Kilometer per hour';

  @override
  String get unitMilePerHour => 'Mile per hour';

  @override
  String get unitFootPerSecond => 'Foot per second';

  @override
  String get unitKnot => 'Knot';

  @override
  String get unitJoule => 'Joule';

  @override
  String get unitKilojoule => 'Kilojoule';

  @override
  String get unitWattHour => 'Watt hour';

  @override
  String get unitKilowattHour => 'Kilowatt hour';

  @override
  String get unitCalorie => 'Calorie';

  @override
  String get unitKilocalorie => 'Kilocalorie';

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
