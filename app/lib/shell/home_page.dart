import 'package:material_ui/material_ui.dart';

import '../bridge/api/unit_converter.dart';
import '../features/converter/converter_page.dart';
import '../features/converter/labels.dart';
import '../l10n/app_localizations.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final quantities = listQuantities();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Semantics(
              header: true,
              child: Text(
                l10n.converterTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          for (final quantity in quantities)
            ListTile(
              key: ValueKey('quantity-${quantity.id}'),
              leading: Icon(_icon(quantity.id)),
              title: Text(quantityLabel(l10n, quantity.id) ?? quantity.id),
              subtitle: Text(
                quantity.units.map((u) => u.symbol).take(4).join(', '),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ConverterPage(quantity: quantity),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

IconData _icon(String quantityId) => switch (quantityId) {
  'length' => Icons.straighten,
  'mass' => Icons.scale,
  'area' => Icons.crop_square,
  'volume' => Icons.water_drop_outlined,
  'temperature' => Icons.thermostat,
  'pressure' => Icons.compress,
  'speed' => Icons.speed,
  'energy' => Icons.bolt,
  'data' => Icons.storage,
  _ => Icons.swap_horiz,
};
