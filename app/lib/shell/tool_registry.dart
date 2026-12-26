import 'package:material_ui/material_ui.dart';

import '../bridge/api/unit_converter.dart';
import '../bridge/third_party/aio_app/model.dart';
import '../bridge/third_party/aio_store/records.dart';
import '../features/assets/assets_page.dart';
import '../features/assets/maintenance_page.dart';
import '../features/calculators/bill_page.dart';
import '../features/calculators/date_page.dart';
import '../features/calculators/energy_page.dart';
import '../features/calculators/growth_page.dart';
import '../features/calculators/loan_page.dart';
import '../features/calculators/ohm_page.dart';
import '../features/calculators/price_page.dart';
import '../features/calculators/shape_page.dart';
import '../features/calculators/shopping_math_pages.dart';
import '../features/calculators/time_zone_page.dart';
import '../features/converter/converter_page.dart';
import '../features/converter/labels.dart';
import '../features/data/csv_page.dart';
import '../features/data/image_page.dart';
import '../features/data/ocr_page.dart';
import '../features/data/regex_page.dart';
import '../features/data/text_pages.dart';
import '../features/expenses/expenses_page.dart';
import '../features/expenses/recurring_page.dart';
import '../features/food/food_page.dart';
import '../features/food/recipe_page.dart';
import '../features/food/shopping_page.dart';
import '../features/meters/meters_page.dart';
import '../features/pdf/pdf_pages.dart';
import '../features/qr/qr_create_page.dart';
import '../features/qr/qr_scan_page.dart';
import '../features/vehicles/vehicles_page.dart';
import '../l10n/app_localizations.dart';

/// Phần hiển thị của một công cụ trong danh mục của core.
class ToolView {
  const ToolView(this.icon, this.title, this.keywords, this.open);

  final IconData icon;
  final String title;
  final String keywords;
  final WidgetBuilder open;
}

/// `null` nếu core có công cụ mà ứng dụng chưa biết; `test/registry_test.dart` chặn việc đó.
ToolView? toolView(AppLocalizations l, String id) {
  if (id.startsWith('unit.')) return _converter(l, id.substring(5));
  return switch (id) {
    'electricity' => ToolView(
      Icons.electric_meter_outlined,
      l.toolElectricity,
      l.kwElectricity,
      (_) => const MetersPage(utility: Utility.electricity),
    ),
    'water' => ToolView(
      Icons.water_drop_outlined,
      l.toolWater,
      l.kwWater,
      (_) => const MetersPage(utility: Utility.water),
    ),
    'assets' => ToolView(
      Icons.inventory_2_outlined,
      l.toolAssets,
      l.kwAssets,
      (_) => const AssetsPage(),
    ),
    'maintenance' => ToolView(
      Icons.event_repeat,
      l.toolMaintenance,
      l.kwMaintenance,
      (_) => const MaintenancePage(),
    ),
    'expenses' => ToolView(
      Icons.account_balance_wallet_outlined,
      l.toolExpenses,
      l.kwExpenses,
      (_) => const ExpensesPage(),
    ),
    'electricity_bill' => ToolView(
      Icons.receipt_long_outlined,
      l.toolElectricityBill,
      l.kwElectricityBill,
      (_) => const ElectricityBillPage(),
    ),
    'loan' => ToolView(
      Icons.account_balance_outlined,
      l.toolLoan,
      l.kwLoan,
      (_) => const LoanPage(),
    ),
    'compound' => ToolView(
      Icons.trending_up,
      l.toolCompound,
      l.kwCompound,
      (_) => const GrowthPage(),
    ),
    'unit_price' => ToolView(
      Icons.price_check,
      l.toolUnitPrice,
      l.kwUnitPrice,
      (_) => const PricePage(),
    ),
    'energy' => ToolView(
      Icons.power_outlined,
      l.toolEnergy,
      l.kwEnergy,
      (_) => const EnergyPage(),
    ),
    'date' => ToolView(
      Icons.date_range_outlined,
      l.toolDate,
      l.kwDate,
      (_) => const DatePage(),
    ),
    'time_zone' => ToolView(
      Icons.public,
      l.toolTimeZone,
      l.kwTimeZone,
      (_) => const TimeZonePage(),
    ),
    'area' => ToolView(
      Icons.square_foot,
      l.toolArea,
      l.kwArea,
      (_) => const ShapePage(solid: false),
    ),
    'volume' => ToolView(
      Icons.view_in_ar_outlined,
      l.toolVolume,
      l.kwVolume,
      (_) => const ShapePage(solid: true),
    ),
    'qr_scan' => ToolView(
      Icons.qr_code_scanner,
      l.toolQrScan,
      l.kwQrScan,
      (_) => const QrScanPage(),
    ),
    'qr_create' => ToolView(
      Icons.qr_code_2,
      l.toolQrCreate,
      l.kwQrCreate,
      (_) => const QrCreatePage(),
    ),
    'vehicles' => ToolView(
      Icons.directions_car_outlined,
      l.toolVehicles,
      l.kwVehicles,
      (_) => const VehiclesPage(),
    ),
    'food' => ToolView(
      Icons.kitchen_outlined,
      l.toolFood,
      l.kwFood,
      (_) => const FoodPage(),
    ),
    'shopping' => ToolView(
      Icons.shopping_cart_outlined,
      l.toolShopping,
      l.kwShopping,
      (_) => const ShoppingPage(),
    ),
    'recurring' => ToolView(
      Icons.autorenew,
      l.toolRecurring,
      l.kwRecurring,
      (_) => const RecurringPage(),
    ),
    'discount' => ToolView(
      Icons.percent,
      l.toolDiscount,
      l.kwDiscount,
      (_) => const DiscountPage(),
    ),
    'split_bill' => ToolView(
      Icons.groups_outlined,
      l.toolSplitBill,
      l.kwSplitBill,
      (_) => const SplitBillPage(),
    ),
    'trip_cost' => ToolView(
      Icons.route_outlined,
      l.toolTripCost,
      l.kwTripCost,
      (_) => const TripCostPage(),
    ),
    'recipe' => ToolView(
      Icons.restaurant_outlined,
      l.toolRecipe,
      l.kwRecipe,
      (_) => const RecipePage(),
    ),
    'image' => ToolView(
      Icons.photo_size_select_large_outlined,
      l.toolImage,
      l.kwImage,
      (_) => const ImagePage(),
    ),
    'text' => ToolView(
      Icons.text_fields,
      l.toolText,
      l.kwText,
      (_) => const TextPage(),
    ),
    'password' => ToolView(
      Icons.password,
      l.toolPassword,
      l.kwPassword,
      (_) => const PasswordPage(),
    ),
    'json' => ToolView(
      Icons.data_object,
      l.toolJson,
      l.kwJson,
      (_) => const JsonPage(),
    ),
    'base64' => ToolView(
      Icons.swap_horiz,
      l.toolBase64,
      l.kwBase64,
      (_) => const Base64Page(),
    ),
    'hash' => ToolView(
      Icons.fingerprint,
      l.toolHash,
      l.kwHash,
      (_) => const HashPage(),
    ),
    'uuid' => ToolView(
      Icons.tag,
      l.toolUuid,
      l.kwUuid,
      (_) => const UuidPage(),
    ),
    'timestamp' => ToolView(
      Icons.schedule,
      l.toolTimestamp,
      l.kwTimestamp,
      (_) => const TimestampPage(),
    ),
    'ohm' => ToolView(
      Icons.electrical_services,
      l.toolOhm,
      l.kwOhm,
      (_) => const OhmPage(),
    ),
    'ocr_text' => ToolView(
      Icons.document_scanner_outlined,
      l.toolOcrText,
      l.kwOcrText,
      (_) => const OcrPage(),
    ),
    'pdf_merge' => ToolView(
      Icons.merge,
      l.toolPdfMerge,
      l.kwPdfMerge,
      (_) => const PdfMergePage(),
    ),
    'pdf_pages' => ToolView(
      Icons.picture_as_pdf_outlined,
      l.toolPdfPages,
      l.kwPdfPages,
      (_) => const PdfEditPage(),
    ),
    'pdf_compress' => ToolView(
      Icons.compress,
      l.toolPdfCompress,
      l.kwPdfCompress,
      (_) => const PdfCompressPage(),
    ),
    'images_to_pdf' => ToolView(
      Icons.collections_outlined,
      l.toolImagesToPdf,
      l.kwImagesToPdf,
      (_) => const ImagesToPdfPage(),
    ),
    'csv' => ToolView(
      Icons.table_chart_outlined,
      l.toolCsv,
      l.kwCsv,
      (_) => const CsvPage(),
    ),
    'regex' => ToolView(
      Icons.find_replace,
      l.toolRegex,
      l.kwRegex,
      (_) => const RegexPage(),
    ),
    _ => null,
  };
}

ToolView? _converter(AppLocalizations l, String quantityId) {
  final title = quantityLabel(l, quantityId);
  final (icon, keywords) = switch (quantityId) {
    'length' => (Icons.straighten, l.kwLength),
    'mass' => (Icons.scale_outlined, l.kwMass),
    'area' => (Icons.crop_square, l.kwAreaUnit),
    'volume' => (Icons.local_drink_outlined, l.kwVolumeUnit),
    'temperature' => (Icons.thermostat, l.kwTemperature),
    'pressure' => (Icons.compress, l.kwPressure),
    'speed' => (Icons.speed, l.kwSpeed),
    'energy' => (Icons.bolt, l.kwEnergyUnit),
    'data' => (Icons.storage, l.kwData),
    _ => (null, ''),
  };
  if (title == null || icon == null) return null;
  return ToolView(
    icon,
    title,
    '${l.kwConvert} $keywords',
    (_) => ConverterPage(
      quantity: listQuantities().firstWhere((q) => q.id == quantityId),
    ),
  );
}

String categoryTitle(AppLocalizations l, String id) => switch (id) {
  'home' => l.categoryHome,
  'money' => l.categoryMoney,
  'calculate' => l.categoryCalculate,
  'convert' => l.categoryConvert,
  'scan' => l.categoryScan,
  'data' => l.categoryData,
  _ => id,
};

SearchEntry searchEntry(String id, ToolView view) =>
    SearchEntry(id: id, name: view.title, keywords: view.keywords);
