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
import '../features/calculators/price_page.dart';
import '../features/calculators/shape_page.dart';
import '../features/calculators/time_zone_page.dart';
import '../features/converter/converter_page.dart';
import '../features/converter/labels.dart';
import '../features/expenses/expenses_page.dart';
import '../features/meters/meters_page.dart';
import '../features/qr/qr_create_page.dart';
import '../features/qr/qr_scan_page.dart';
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
  _ => id,
};

SearchEntry searchEntry(String id, ToolView view) =>
    SearchEntry(id: id, name: view.title, keywords: view.keywords);
