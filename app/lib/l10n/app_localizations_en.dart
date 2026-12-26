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

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get close => 'Close';

  @override
  String get continueAction => 'Continue';

  @override
  String get deleteTitle => 'Delete this item?';

  @override
  String get deleteBody => 'This cannot be undone.';

  @override
  String get notSet => 'Not set';

  @override
  String get none => 'None';

  @override
  String get note => 'Note';

  @override
  String get name => 'Name';

  @override
  String get today => 'Today';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get searchHint => 'Search tools';

  @override
  String get searchEmpty => 'No matching tool';

  @override
  String get sectionUpcoming => 'Upcoming';

  @override
  String get sectionFavorites => 'Favorites';

  @override
  String get sectionRecent => 'Recent';

  @override
  String get categoryHome => 'Home';

  @override
  String get categoryMoney => 'Money';

  @override
  String get categoryCalculate => 'Calculate';

  @override
  String get categoryConvert => 'Convert units';

  @override
  String get categoryScan => 'Scan and create codes';

  @override
  String get settings => 'Settings';

  @override
  String get errRequired => 'This is required';

  @override
  String get errMustBePositive => 'Must be greater than 0';

  @override
  String get errNegative => 'Cannot be negative';

  @override
  String get errOutOfRange => 'This value is out of range';

  @override
  String get errInvalidDate => 'Invalid date';

  @override
  String get errDateOrder => 'This date must be after the start date';

  @override
  String get errFutureDate => 'The date cannot be in the future';

  @override
  String get errDuplicateDate => 'There is already an entry for this date';

  @override
  String get errReadingTooLow =>
      'Lower than the previous reading. If the meter was replaced, turn on \"New meter\".';

  @override
  String get errReadingTooHigh => 'Higher than the next reading';

  @override
  String get errInvalidTiers => 'Limits must increase';

  @override
  String get errInUse => 'This item is in use and cannot be deleted';

  @override
  String get errNotFound => 'This item no longer exists';

  @override
  String get errWeakPassword => 'Use at least 8 characters';

  @override
  String get errWrongPassword => 'Wrong password, or the file was changed';

  @override
  String get errBadBackup => 'This is not an AIO backup file';

  @override
  String get errNewerData =>
      'This data was created by a newer version of AIO. Please update the app.';

  @override
  String get errStorage =>
      'Data could not be saved. Check the free space on your device.';

  @override
  String get errTriangle => 'These sides do not form a triangle';

  @override
  String get errDifferentKind =>
      'Only items of the same kind can be compared: weight, volume or count';

  @override
  String get toolDate => 'Date calculator';

  @override
  String get toolTimeZone => 'Time zones';

  @override
  String get toolArea => 'Area';

  @override
  String get toolVolume => 'Volume';

  @override
  String get toolEnergy => 'Appliance energy';

  @override
  String get toolElectricityBill => 'Electricity bill';

  @override
  String get toolLoan => 'Loan calculator';

  @override
  String get toolCompound => 'Compound interest';

  @override
  String get toolUnitPrice => 'Compare prices';

  @override
  String get toolElectricity => 'Electricity tracker';

  @override
  String get toolWater => 'Water tracker';

  @override
  String get toolAssets => 'Assets and warranties';

  @override
  String get toolMaintenance => 'Maintenance';

  @override
  String get toolExpenses => 'Income and expenses';

  @override
  String get toolQrScan => 'Scan QR code';

  @override
  String get toolQrCreate => 'Create QR code';

  @override
  String get kwDate =>
      'days between add subtract weeks months years age countdown working days calendar khoang cach ngay';

  @override
  String get kwTimeZone => 'world clock hours difference abroad mui gio';

  @override
  String get kwArea =>
      'square meter m2 room floor tile paint wall circle triangle rectangle perimeter dien tich';

  @override
  String get kwVolume =>
      'cubic meter m3 liter tank box room cylinder sphere wall the tich';

  @override
  String get kwEnergy =>
      'power watt kwh air conditioner fridge device cost per month dien nang';

  @override
  String get kwElectricityBill => 'kwh evn tier price cost tien dien';

  @override
  String get kwLoan =>
      'bank mortgage installment interest rate house car debt khoan vay';

  @override
  String get kwCompound => 'savings deposit invest interest growth lai kep';

  @override
  String get kwUnitPrice =>
      'price per unit cheaper supermarket shopping so sanh gia';

  @override
  String get kwElectricity => 'meter reading kwh usage bill cong to dien';

  @override
  String get kwWater => 'meter reading usage bill cubic dong ho nuoc';

  @override
  String get kwAssets =>
      'inventory device furniture warranty expiry serial purchase tai san bao hanh';

  @override
  String get kwMaintenance =>
      'schedule clean air conditioner filter replace repair remind oil bao tri';

  @override
  String get kwExpenses =>
      'spending money salary budget category ledger chi tieu';

  @override
  String get kwQrScan => 'scanner barcode camera read quet ma';

  @override
  String get kwQrCreate => 'generate qr link wifi text tao ma';

  @override
  String get kwConvert => 'convert to into change doi don vi';

  @override
  String get kwLength =>
      'meter m cm mm km feet foot ft inch in yard mile nautical';

  @override
  String get kwMass => 'weight kg gram g ton pound lb ounce oz gold';

  @override
  String get kwAreaUnit => 'm2 hectare ha acre km2 sao';

  @override
  String get kwVolumeUnit =>
      'liter ml gallon cup tablespoon teaspoon tbsp tsp m3';

  @override
  String get kwTemperature => 'degree fahrenheit celsius kelvin fever';

  @override
  String get kwPressure => 'bar psi pa atm tire pump mmhg blood';

  @override
  String get kwSpeed => 'velocity km/h m/s mph knot';

  @override
  String get kwEnergyUnit => 'kwh calorie kcal joule btu';

  @override
  String get kwData => 'storage byte kb mb gb tb gib bit';

  @override
  String get dateModeDifference => 'Difference';

  @override
  String get dateModeAdd => 'Add, subtract';

  @override
  String get dateStart => 'From';

  @override
  String get dateEnd => 'To';

  @override
  String get dateIncludeEnd => 'Include the last day';

  @override
  String get dateWeekdays => 'Monday to Friday, holidays not removed';

  @override
  String get dateAdd => 'Add';

  @override
  String get dateSubtract => 'Subtract';

  @override
  String get dateAmount => 'Amount';

  @override
  String get dateUnit => 'Unit';

  @override
  String get unitDay => 'Days';

  @override
  String get unitWeek => 'Weeks';

  @override
  String get unitMonth => 'Months';

  @override
  String get unitYear => 'Years';

  @override
  String get zoneAt => 'Date and time';

  @override
  String get zoneFrom => 'In';

  @override
  String get zoneTo => 'Time in';

  @override
  String get zoneSame => 'Same time';

  @override
  String get shape => 'Shape';

  @override
  String get shapeRectangle => 'Rectangle';

  @override
  String get shapeTriangle => 'Triangle';

  @override
  String get shapeTrapezoid => 'Trapezoid';

  @override
  String get shapeCircle => 'Circle';

  @override
  String get shapeRoom => 'Room';

  @override
  String get shapeBox => 'Box or tank';

  @override
  String get shapeCylinder => 'Cylinder';

  @override
  String get shapeSphere => 'Sphere';

  @override
  String get dimLength => 'Length';

  @override
  String get dimWidth => 'Width';

  @override
  String get dimHeight => 'Height';

  @override
  String get dimSideA => 'Side a';

  @override
  String get dimSideB => 'Side b';

  @override
  String get dimSideC => 'Side c';

  @override
  String get dimBaseA => 'Longer base';

  @override
  String get dimBaseB => 'Shorter base';

  @override
  String get dimDiameter => 'Diameter';

  @override
  String get lengthUnit => 'Unit';

  @override
  String get measureArea => 'Area';

  @override
  String get measurePerimeter => 'Perimeter';

  @override
  String get measureFloor => 'Floor';

  @override
  String get measureWalls => 'Four walls';

  @override
  String get measureVolume => 'Volume';

  @override
  String get measureSurface => 'Surface area';

  @override
  String get noteRoom =>
      'Wall area includes doors and windows. Allow extra for waste when buying tiles or paint.';

  @override
  String get energyWatts => 'Power';

  @override
  String get energyHours => 'Hours per day';

  @override
  String get energyDays => 'Days per month';

  @override
  String get energyCount => 'Number of devices';

  @override
  String get energyMonthlyUse => 'Household use per month';

  @override
  String get energyMonthlyUseHelp =>
      'Enter this to see how much your bill goes up';

  @override
  String get energyExtraCost => 'Added to your monthly bill, VAT included';

  @override
  String get energyNote =>
      'Devices that cycle on and off, such as air conditioners and fridges, usually use less than this.';

  @override
  String get hoursShort => 'h';

  @override
  String get billUse => 'Electricity used';

  @override
  String get billHouseholds => 'Households sharing the meter';

  @override
  String get billTotal => 'Total';

  @override
  String get billSubtotal => 'Subtotal';

  @override
  String get billNote =>
      'Based on Vietnam\'s official household prices for one full month. Your actual bill may differ slightly.';

  @override
  String get loanPrincipal => 'Loan amount';

  @override
  String get loanRate => 'Interest rate per year';

  @override
  String get loanMonths => 'Term';

  @override
  String get monthsShort => 'months';

  @override
  String get loanAnnuity => 'Equal payments';

  @override
  String get loanEqualPrincipal => 'Reducing balance';

  @override
  String get loanMonthly => 'Monthly payment';

  @override
  String get loanFirst => 'First month';

  @override
  String get loanLast => 'Last month';

  @override
  String get loanInterest => 'Total interest';

  @override
  String get loanPaid => 'Total paid';

  @override
  String get loanSchedule => 'Payment schedule';

  @override
  String get loanBalance => 'Balance';

  @override
  String get loanPart => 'Principal';

  @override
  String get loanInterestShort => 'Interest';

  @override
  String get loanNote =>
      'Assumes a fixed rate and no fees. This is not financial advice.';

  @override
  String get growthPrincipal => 'Starting amount';

  @override
  String get growthMonthly => 'Monthly contribution';

  @override
  String get growthYears => 'Years';

  @override
  String get growthCompounds => 'Compounding';

  @override
  String get growthEveryMonth => 'Monthly';

  @override
  String get growthEveryQuarter => 'Quarterly';

  @override
  String get growthEveryHalf => 'Twice a year';

  @override
  String get growthEveryYear => 'Yearly';

  @override
  String get growthFinal => 'Final amount';

  @override
  String get growthContributed => 'Contributed';

  @override
  String get growthInterest => 'Interest';

  @override
  String get growthNote =>
      'Contributions are added at the end of each month. Tax and inflation are not included.';

  @override
  String get priceValue => 'Price';

  @override
  String get priceQuantity => 'Amount';

  @override
  String get priceAddItem => 'Add item';

  @override
  String get priceCheapest => 'Cheapest';

  @override
  String get priceRemove => 'Remove item';

  @override
  String get unitPiece => 'Piece';

  @override
  String get unitPieceShort => 'piece';

  @override
  String get meterAdd => 'Add meter';

  @override
  String get meterAddWater => 'Add water meter';

  @override
  String get meterEmpty =>
      'Add a meter and record it monthly. AIO works out your use and cost.';

  @override
  String get meterEdit => 'Meter details';

  @override
  String get meterTariff => 'Price plan';

  @override
  String get meterRemind => 'Remind me on day';

  @override
  String get meterRemindOff => 'No reminder';

  @override
  String get meterDeleteBody =>
      'All its readings will be deleted too. This cannot be undone.';

  @override
  String get readingAdd => 'Add reading';

  @override
  String get readingEdit => 'Edit reading';

  @override
  String get readingValue => 'Meter reading';

  @override
  String get readingDate => 'Date';

  @override
  String get readingIsStart => 'New meter';

  @override
  String get readingIsStartHelp =>
      'Turn on if the meter was replaced, so it is not compared with the old one';

  @override
  String get readingFirst => 'First reading';

  @override
  String get readingScan => 'Take a photo of the meter';

  @override
  String get readingPick => 'Choose the number on the meter';

  @override
  String get readingPickHelp =>
      'Check it against the meter. The scan can be wrong.';

  @override
  String get readingScanNone =>
      'No number found. Move closer and try again, or type it in.';

  @override
  String get readingFromScan => 'From photo';

  @override
  String get readingHistory => 'Readings';

  @override
  String get periodHistory => 'Use per period';

  @override
  String get periodDaily => 'Daily average';

  @override
  String get periodUnusual => 'Much higher than usual';

  @override
  String get periodNeedTwo => 'Two readings are needed to work out your use.';

  @override
  String get periodNoPrice => 'No price plan for this period';

  @override
  String get billDetails => 'Bill details';

  @override
  String get exportCsv => 'Export CSV file';

  @override
  String get exported => 'File saved';

  @override
  String get csvReadOn => 'Date';

  @override
  String get csvValue => 'Reading';

  @override
  String get csvUsed => 'Used';

  @override
  String get csvDays => 'Days';

  @override
  String get csvSubtotal => 'Before VAT';

  @override
  String get csvVat => 'VAT';

  @override
  String get csvTotal => 'Total';

  @override
  String get csvNote => 'Note';

  @override
  String get csvCategory => 'Category';

  @override
  String get csvAmount => 'Amount';

  @override
  String get tariffs => 'Price plans';

  @override
  String get tariffBuiltin => 'EVN household electricity';

  @override
  String get tariffNew => 'Create your own plan';

  @override
  String get tariffNewHelp => 'For landlord prices or water bills';

  @override
  String get tariffEdit => 'Your price plan';

  @override
  String get tariffEffective => 'Effective from';

  @override
  String get tariffVat => 'VAT';

  @override
  String get tariffTierLimit => 'Up to';

  @override
  String get tariffTierLast => 'Everything above';

  @override
  String get tariffTierPrice => 'Unit price';

  @override
  String get tariffAddTier => 'Add tier';

  @override
  String get tariffRemoveTier => 'Remove tier';

  @override
  String get tariffAddVersion => 'Add a new price period';

  @override
  String get tariffRemoveVersion => 'Remove this price period';

  @override
  String get tariffTiersHelp =>
      'Limits are per month. For a flat price, keep a single row.';

  @override
  String get assetAdd => 'Add asset';

  @override
  String get assetEdit => 'Asset details';

  @override
  String get assetEmpty =>
      'Keep your things, purchase dates and warranties in one place.';

  @override
  String get assetCategory => 'Type';

  @override
  String get assetCatAppliance => 'Appliance';

  @override
  String get assetCatElectronics => 'Electronics';

  @override
  String get assetCatFurniture => 'Furniture';

  @override
  String get assetCatVehicle => 'Vehicle';

  @override
  String get assetCatTool => 'Tool';

  @override
  String get assetCatOther => 'Other';

  @override
  String get assetLocation => 'Location';

  @override
  String get assetBrand => 'Brand';

  @override
  String get assetModel => 'Model';

  @override
  String get assetSerial => 'Serial number';

  @override
  String get assetSupplier => 'Bought from';

  @override
  String get assetPurchased => 'Purchase date';

  @override
  String get assetPrice => 'Price';

  @override
  String get assetWarrantyUntil => 'Warranty until';

  @override
  String get assetWarrantyExpired => 'Warranty expired';

  @override
  String get assetNoWarranty => 'No warranty date';

  @override
  String get assetDeleteBody =>
      'Its maintenance plan and repair history will be deleted too.';

  @override
  String get assetServiceCost => 'Total service cost';

  @override
  String get taskAdd => 'Add maintenance task';

  @override
  String get taskEdit => 'Maintenance task';

  @override
  String get taskEmpty =>
      'Add recurring jobs such as cleaning the air conditioner. AIO reminds you when they are due.';

  @override
  String get taskRepeat => 'Repeat';

  @override
  String get taskOnce => 'Once';

  @override
  String get taskNext => 'Next';

  @override
  String get taskAsset => 'Asset';

  @override
  String get taskFinished => 'Done';

  @override
  String get taskComplete => 'Mark as done';

  @override
  String get logAdd => 'Add repair';

  @override
  String get logTitle => 'What was done';

  @override
  String get logDate => 'Date';

  @override
  String get logCost => 'Cost';

  @override
  String get logProvider => 'Done by';

  @override
  String get logAddExpense => 'Add to expenses';

  @override
  String get logHistory => 'History';

  @override
  String get expenseAdd => 'Add entry';

  @override
  String get expenseEdit => 'Entry';

  @override
  String get expenseEmpty => 'No entries this month.';

  @override
  String get expenseOut => 'Expense';

  @override
  String get expenseIn => 'Income';

  @override
  String get expenseAmount => 'Amount';

  @override
  String get expenseDate => 'Date';

  @override
  String get expenseCategory => 'Category';

  @override
  String get expenseBalance => 'Balance';

  @override
  String get expenseByCategory => 'By category';

  @override
  String get expenseEntries => 'Entries';

  @override
  String get expensePrevMonth => 'Previous month';

  @override
  String get expenseNextMonth => 'Next month';

  @override
  String get categories => 'Categories';

  @override
  String get categoryAdd => 'Add category';

  @override
  String get catFood => 'Food';

  @override
  String get catTransport => 'Transport';

  @override
  String get catHome => 'Home';

  @override
  String get catUtilities => 'Utilities';

  @override
  String get catHealth => 'Health';

  @override
  String get catEducation => 'Education';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catLeisure => 'Leisure';

  @override
  String get catOtherExpense => 'Other expense';

  @override
  String get catSalary => 'Salary';

  @override
  String get catOtherIncome => 'Other income';

  @override
  String get qrText => 'Content';

  @override
  String get qrTextHelp => 'Text or link';

  @override
  String get qrScanHelp => 'Point the camera at a code';

  @override
  String get qrResult => 'Code content';

  @override
  String get qrCopy => 'Copy';

  @override
  String get qrAgain => 'Scan again';

  @override
  String get qrLinkWarning =>
      'This is a link. Only open it if you trust where the code came from.';

  @override
  String get qrSave => 'Save as PNG';

  @override
  String get cameraDenied =>
      'AIO cannot use the camera. Allow it in your device settings.';

  @override
  String get cameraUnavailable => 'The camera could not be opened';

  @override
  String remindMeter(String name) {
    return 'Record meter: $name';
  }

  @override
  String remindMaintenance(String name) {
    return 'Maintenance: $name';
  }

  @override
  String remindWarranty(String name) {
    return 'Warranty ending: $name';
  }

  @override
  String get notifyChannel => 'Home reminders';

  @override
  String get notifyTitle => 'Turn on reminders?';

  @override
  String get notifyBody =>
      'AIO sends a notification at 9 am on the day. It is created on your device, without the internet.';

  @override
  String get notifyLater => 'Not now';

  @override
  String get notifyEnable => 'Turn on';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsRemindersHelp => 'Meter readings, maintenance, warranties';

  @override
  String get settingsRemindersDenied =>
      'Notifications are blocked. Allow them in your device settings.';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsDataHelp =>
      'Your data is only on this device. Back it up before changing phones or uninstalling.';

  @override
  String get backupExport => 'Back up to a file';

  @override
  String get backupExportHelp => 'The file is encrypted with your password';

  @override
  String get backupImport => 'Restore from a file';

  @override
  String get backupImportHelp => 'Replaces all current data';

  @override
  String get backupPassword => 'Backup password';

  @override
  String get backupPasswordNew =>
      'If you forget this password, the file cannot be opened. Nobody can recover it for you.';

  @override
  String get backupPasswordRepeat => 'Repeat password';

  @override
  String get backupPasswordMismatch => 'The passwords do not match';

  @override
  String get backupImportTitle => 'Replace all data?';

  @override
  String get backupImportBody =>
      'The data on this device will be replaced with the data in the file.';

  @override
  String get backupImportAction => 'Restore';

  @override
  String get backupDone => 'Backup saved';

  @override
  String get backupRestored => 'Data restored';

  @override
  String get eraseAll => 'Delete all data';

  @override
  String get eraseAllBody =>
      'All meters, assets, expenses and settings will be permanently lost, including copies on this device.';

  @override
  String get eraseDone => 'All data deleted';

  @override
  String get about => 'About';

  @override
  String get aboutPrivacy =>
      'AIO does not connect to the internet, show ads or collect data.';

  @override
  String get licenses => 'Open source licenses';

  @override
  String dateTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String dateParts(int years, int months, int days) {
    return '$years y $months m $days d';
  }

  @override
  String dateWeekdayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count working days',
      one: '1 working day',
    );
    return '$_temp0';
  }

  @override
  String zoneAhead(String hours) {
    return '$hours ahead';
  }

  @override
  String zoneBehind(String hours) {
    return '$hours behind';
  }

  @override
  String billTier(int tier) {
    return 'Tier $tier';
  }

  @override
  String billVat(String percent) {
    return 'VAT $percent%';
  }

  @override
  String billFrom(String date) {
    return 'Prices from $date';
  }

  @override
  String loanMonth(int month) {
    return 'Month $month';
  }

  @override
  String growthYear(int year) {
    return 'Year $year';
  }

  @override
  String priceItem(int index) {
    return 'Item $index';
  }

  @override
  String priceMore(String percent) {
    return '$percent% more';
  }

  @override
  String periodRange(String from, String to, int days) {
    return '$from to $to, $days days';
  }

  @override
  String periodUp(String percent) {
    return 'Up $percent% from last period';
  }

  @override
  String periodDown(String percent) {
    return 'Down $percent% from last period';
  }

  @override
  String readingPrevious(String value, String date) {
    return 'Previous: $value on $date';
  }

  @override
  String assetWarrantyLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 of warranty left';
  }

  @override
  String taskEvery(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Every $months months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String dueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
    );
    return '$_temp0';
  }

  @override
  String dueLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String dayOfMonth(int day) {
    return 'Day $day';
  }

  @override
  String get errOdometer =>
      'The odometer does not fit with earlier or later entries';

  @override
  String get errInvalidFormat => 'This content is not in the right format';

  @override
  String get toolVehicles => 'Vehicles';

  @override
  String get toolFood => 'Food and expiry dates';

  @override
  String get toolShopping => 'Shopping list';

  @override
  String get toolRecurring => 'Recurring payments';

  @override
  String get toolDiscount => 'Discount calculator';

  @override
  String get toolSplitBill => 'Split a bill';

  @override
  String get toolTripCost => 'Trip cost';

  @override
  String get toolRecipe => 'Recipe scaler';

  @override
  String get toolImage => 'Resize and compress images';

  @override
  String get toolText => 'Text tools';

  @override
  String get toolPassword => 'Password generator';

  @override
  String get toolJson => 'JSON formatter';

  @override
  String get toolBase64 => 'Base64';

  @override
  String get toolHash => 'SHA hash';

  @override
  String get toolUuid => 'UUID generator';

  @override
  String get toolTimestamp => 'Unix timestamp';

  @override
  String get categoryData => 'Images, text and data';

  @override
  String get kwVehicles =>
      'car motorbike fuel petrol consumption mileage inspection insurance plate xe may';

  @override
  String get kwFood =>
      'fridge freezer expiry groceries waste milk meat thuc pham';

  @override
  String get kwShopping => 'groceries supermarket buy checklist di cho';

  @override
  String get kwRecurring =>
      'subscription rent internet monthly bills remind dinh ky';

  @override
  String get kwDiscount => 'sale percent off voucher coupon giam gia';

  @override
  String get kwSplitBill =>
      'restaurant friends each person tip share chia tien';

  @override
  String get kwTripCost => 'travel fuel toll distance per person xang';

  @override
  String get kwRecipe => 'cooking servings ingredients cong thuc';

  @override
  String get kwImage => 'resize shrink jpg png webp heic convert photo nen anh';

  @override
  String get kwText =>
      'count words characters uppercase lowercase accents sort lines van ban';

  @override
  String get kwPassword => 'random strong secure mat khau';

  @override
  String get kwJson => 'format validate pretty minify developer';

  @override
  String get kwBase64 => 'encode decode developer';

  @override
  String get kwHash => 'sha256 sha512 checksum developer';

  @override
  String get kwUuid => 'guid identifier random developer';

  @override
  String get kwTimestamp => 'epoch unix time seconds milliseconds developer';

  @override
  String get photos => 'Photos';

  @override
  String get photoAdd => 'Take photo';

  @override
  String get photoPick => 'Choose from gallery';

  @override
  String get photoRemove => 'Remove this photo';

  @override
  String get photoView => 'View photo';

  @override
  String get photoFailed => 'The photo could not be loaded';

  @override
  String get photoUnsaved => 'Photos are kept when you tap Save';

  @override
  String get lockSetting => 'App lock';

  @override
  String get lockSettingHelp =>
      'Ask for your fingerprint, face or screen lock when opening AIO';

  @override
  String get lockUnavailable => 'Set up a screen lock on your device first';

  @override
  String get lockReason => 'Unlock AIO';

  @override
  String get lockTitle => 'AIO is locked';

  @override
  String get lockOpen => 'Unlock';

  @override
  String get budget => 'Monthly budget';

  @override
  String get budgetHelp => 'Leave empty for no budget';

  @override
  String get recurringAdd => 'Add recurring payment';

  @override
  String get recurringEdit => 'Recurring payment';

  @override
  String get recurringEmpty =>
      'Add rent, internet or subscriptions. AIO reminds you when they are due and adds them to your records.';

  @override
  String get recurringNext => 'Next date';

  @override
  String get recurringMonthly => 'Fixed expenses per month';

  @override
  String get recurringRecord => 'Record';

  @override
  String get recurringSkip => 'Skip this time';

  @override
  String get recurringRecorded => 'Recorded';

  @override
  String remindRecurring(String name) {
    return 'Due: $name';
  }

  @override
  String remindInspection(String name) {
    return 'Inspection ending: $name';
  }

  @override
  String remindInsurance(String name) {
    return 'Vehicle insurance ending: $name';
  }

  @override
  String remindFood(String name) {
    return 'Expiring soon: $name';
  }

  @override
  String get vehicleAdd => 'Add vehicle';

  @override
  String get vehicleEdit => 'Vehicle details';

  @override
  String get vehicleEmpty =>
      'Add a vehicle to track fuel, consumption and paperwork dates.';

  @override
  String get vehiclePlate => 'License plate';

  @override
  String get vehicleEnergy => 'Energy';

  @override
  String get energyPetrol => 'Petrol';

  @override
  String get energyDiesel => 'Diesel';

  @override
  String get energyElectric => 'Electric';

  @override
  String get vehicleInspection => 'Inspection until';

  @override
  String get vehicleInsurance => 'Insurance until';

  @override
  String get vehicleService => 'Maintenance, repairs, photos';

  @override
  String get vehicleDeleteBody =>
      'Its fuel, maintenance and repair history will be deleted too.';

  @override
  String get vehicleAverage => 'Average consumption';

  @override
  String get vehicleCostPerKm => 'Fuel cost per km';

  @override
  String get vehicleTotalFuel => 'Total fuel cost';

  @override
  String get vehicleNeedTwoFull =>
      'Two full tanks are needed to work out consumption.';

  @override
  String get fuelAdd => 'Add fill-up';

  @override
  String get fuelEdit => 'Fill-up';

  @override
  String get fuelHistory => 'Fill-ups';

  @override
  String get fuelDate => 'Date';

  @override
  String get fuelOdometer => 'Odometer';

  @override
  String get fuelQuantity => 'Amount';

  @override
  String get fuelCost => 'Cost';

  @override
  String get fuelFull => 'Full tank';

  @override
  String get fuelFullHelp =>
      'Consumption is measured from one full tank to the next';

  @override
  String get foodAdd => 'Add food';

  @override
  String get foodEdit => 'Food item';

  @override
  String get foodEmpty =>
      'Add what is in your fridge with its expiry date. AIO reminds you 2 days before.';

  @override
  String get foodPlace => 'Where';

  @override
  String get placeFridge => 'Fridge';

  @override
  String get placeFreezer => 'Freezer';

  @override
  String get placePantry => 'Pantry';

  @override
  String get foodQuantity => 'Amount';

  @override
  String get foodExpires => 'Use by';

  @override
  String get foodEaten => 'Used up';

  @override
  String get foodWasted => 'Thrown away';

  @override
  String get foodUndo => 'Undo';

  @override
  String get foodSafety =>
      'Dates are only reminders. Throw food away if it smells or looks off, even before its date.';

  @override
  String get shoppingHint => 'What do you need?';

  @override
  String get shoppingEmpty => 'Your list is empty.';

  @override
  String get shoppingClear => 'Clear bought items';

  @override
  String get tripDistance => 'Distance';

  @override
  String get tripConsumption => 'Consumption per 100 km';

  @override
  String get tripFuelPrice => 'Fuel price';

  @override
  String get tripExtra => 'Tolls and parking';

  @override
  String get tripPeople => 'People';

  @override
  String get tripPerPerson => 'Per person';

  @override
  String get tripFuel => 'Fuel';

  @override
  String get tripTotal => 'Total cost';

  @override
  String get discountPrice => 'Original price';

  @override
  String get discountPercent => 'Discount';

  @override
  String get discountExtra => 'Extra discount on the reduced price';

  @override
  String get discountResult => 'You pay';

  @override
  String get discountSaved => 'You save';

  @override
  String get splitTotal => 'Bill total';

  @override
  String get splitTip => 'Tip';

  @override
  String get splitRound => 'Round up to';

  @override
  String get splitNoRound => 'No rounding';

  @override
  String get splitExtra => 'Left over';

  @override
  String get recipeServings => 'Recipe serves';

  @override
  String get recipeWanted => 'You need';

  @override
  String get recipeInput => 'Ingredients, one per line';

  @override
  String get recipeSample => '200 g beef\n1/2 tsp salt\n2 eggs';

  @override
  String get recipeNote =>
      'Only the number at the start of each line is scaled. Cooking times and temperatures do not scale.';

  @override
  String get peopleShort => 'people';

  @override
  String get imageChoose => 'Choose image';

  @override
  String get imageSize => 'Longest side';

  @override
  String get imageOriginalSize => 'Keep original';

  @override
  String get imageFormat => 'Format';

  @override
  String get imageQuality => 'Quality';

  @override
  String get imageBefore => 'Before';

  @override
  String get imageAfter => 'After';

  @override
  String get imageSave => 'Save image';

  @override
  String get imageFailed => 'This image could not be read';

  @override
  String get imagePrivacy =>
      'Location and camera details are removed from the new image.';

  @override
  String get imagePng =>
      'PNG keeps full quality, so the file may be larger than the original.';

  @override
  String get textInput => 'Text';

  @override
  String get textUpper => 'UPPERCASE';

  @override
  String get textLower => 'lowercase';

  @override
  String get textTitle => 'Title Case';

  @override
  String get textNoAccents => 'Remove accents';

  @override
  String get textTidy => 'Tidy spaces';

  @override
  String get textSort => 'Sort lines A to Z';

  @override
  String get textUnique => 'Remove duplicate lines';

  @override
  String get jsonPretty => 'Pretty';

  @override
  String get jsonCompact => 'Compact';

  @override
  String get base64Encode => 'Encode';

  @override
  String get base64Decode => 'Decode';

  @override
  String get base64Note => 'Base64 is not encryption. Anyone can decode it.';

  @override
  String get uuidRandom => 'Random (v4)';

  @override
  String get uuidOrdered => 'Time ordered (v7)';

  @override
  String get generateAgain => 'Generate another';

  @override
  String get passwordAgain => 'Generate another';

  @override
  String get passwordSymbols => 'Include symbols such as ! @ #';

  @override
  String get passwordNote =>
      'AIO does not keep this password. Save it in a password manager.';

  @override
  String get timestampInput => 'Timestamp or ISO time';

  @override
  String get timestampLocal => 'This device';

  @override
  String get timestampSeconds => 'Seconds';

  @override
  String get timestampMillis => 'Milliseconds';

  @override
  String budgetLeft(String left, String budget) {
    return '$left left of $budget';
  }

  @override
  String budgetOver(String over, String budget) {
    return '$over over the $budget budget';
  }

  @override
  String foodStats(int eaten, int wasted) {
    return 'Last 30 days: $eaten used up, $wasted thrown away';
  }

  @override
  String textCounts(int words, int characters, int noSpaces, int lines) {
    return '$words words, $characters characters ($noSpaces without spaces), $lines lines';
  }

  @override
  String jsonError(int line, int column) {
    return 'Invalid JSON at line $line, column $column';
  }

  @override
  String passwordLength(int length) {
    return 'Length: $length';
  }

  @override
  String get errPdfLocked => 'This PDF has a password or editing restrictions';

  @override
  String get errNoPages => 'At least one page must remain';

  @override
  String get errAlreadySmall => 'This file is already compact';

  @override
  String get toolOhm => 'Ohm\'s law';

  @override
  String get toolOcrText => 'Text from image';

  @override
  String get toolPdfMerge => 'Merge PDFs';

  @override
  String get toolPdfPages => 'Split, delete or rotate PDF pages';

  @override
  String get toolPdfCompress => 'Compress PDF';

  @override
  String get toolImagesToPdf => 'Images to PDF';

  @override
  String get toolCsv => 'CSV viewer';

  @override
  String get toolRegex => 'Regex tester';

  @override
  String get kwOhm => 'voltage current resistance power volt ampere watt ohm';

  @override
  String get kwOcrText => 'ocr recognize copy document photo scan';

  @override
  String get kwPdfMerge => 'join combine document file ghep';

  @override
  String get kwPdfPages => 'cut extract reorder document file tach';

  @override
  String get kwPdfCompress => 'reduce size smaller document scan file nen';

  @override
  String get kwImagesToPdf => 'scan photo paper jpg png document anh';

  @override
  String get kwCsv => 'table data spreadsheet open columns rows';

  @override
  String get kwRegex => 'regexp find replace pattern developer';

  @override
  String get ohmHelp =>
      'Fill in exactly two boxes and leave the other two empty.';

  @override
  String get ohmVolts => 'Voltage';

  @override
  String get ohmAmps => 'Current';

  @override
  String get ohmOhms => 'Resistance';

  @override
  String get ohmWatts => 'Power';

  @override
  String get ohmNote =>
      'Valid for DC circuits and purely resistive loads. Do not use it to size mains wiring or breakers.';

  @override
  String get ocrNone => 'No text was found. Try moving closer with more light.';

  @override
  String get ocrNote =>
      'The image is read on this device and not kept. Check numbers and accents.';

  @override
  String get pdfChoose => 'Choose PDF';

  @override
  String get pdfAdd => 'Add PDFs';

  @override
  String get pdfMergeAction => 'Merge and save';

  @override
  String get pdfMergeHelp =>
      'Choose two or more files, then put them in order.';

  @override
  String get pdfAction => 'Action';

  @override
  String get pdfKeep => 'Keep pages';

  @override
  String get pdfRemove => 'Delete pages';

  @override
  String get pdfRotateRight => 'Rotate right 90°';

  @override
  String get pdfRotateLeft => 'Rotate left 90°';

  @override
  String get pdfHalfTurn => 'Rotate 180°';

  @override
  String get pdfPages => 'Pages';

  @override
  String get pdfPagesHelp =>
      'For example: 1-3, 5, 8-. When keeping, pages follow the order you type.';

  @override
  String get pdfApply => 'Create new file';

  @override
  String get pdfNote =>
      'The original file is not changed. Merging, keeping or deleting pages drops the outline and fillable form fields.';

  @override
  String get pdfCompressNote =>
      'Only images lose quality; text stays sharp. Digital signatures in the file become invalid.';

  @override
  String get pdfLevel => 'Compression';

  @override
  String get pdfLevelLight => 'Light, sharper images';

  @override
  String get pdfLevelStrong => 'Strong, smaller file';

  @override
  String get imagesToPdfAdd => 'Choose images';

  @override
  String get imagesToPdfHelp => 'Each image becomes one A4 page.';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get removeItem => 'Remove from list';

  @override
  String get csvChoose => 'Choose CSV file';

  @override
  String get csvFilter => 'Filter rows';

  @override
  String get csvTooBig => 'The file is larger than 10 MB';

  @override
  String get csvHelp =>
      'Detects commas, semicolons, tabs and encoding. Tap a column title to sort, tap a row to see it in full.';

  @override
  String get regexPattern => 'Pattern';

  @override
  String get regexReplace => 'Replace with';

  @override
  String get regexReplaceHelp => 'Use \$1 for the first group';

  @override
  String get regexIgnoreCase => 'Ignore case';

  @override
  String get regexMultiLine => '^ and \$ match each line';

  @override
  String get regexReplaced => 'After replacing';

  @override
  String get regexNote =>
      'Lookaround and backreferences such as (?=a) or \\1 are not supported.';

  @override
  String get scanHistory => 'Scan history';

  @override
  String get scanHistoryHelp =>
      'Kept on this device for up to 90 days. Wi-Fi codes are never saved because they contain passwords. Turning this off erases the history.';

  @override
  String get scanHistoryEmpty => 'No codes saved yet.';

  @override
  String pageCount(int count) {
    return '$count pages';
  }

  @override
  String csvRows(int matched, int total) {
    return '$matched of $total rows';
  }

  @override
  String csvShown(int count) {
    return 'Showing the first $count rows. Filter to find others.';
  }

  @override
  String regexError(int at) {
    return 'The pattern has a mistake at character $at';
  }

  @override
  String regexCount(int count) {
    return '$count matches';
  }

  @override
  String regexMatchAt(int number) {
    return 'Match $number';
  }

  @override
  String fileSizes(String before, String after) {
    return '$before KB reduced to $after KB';
  }
}
