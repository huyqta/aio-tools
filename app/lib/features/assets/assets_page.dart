import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../l10n/app_localizations.dart';
import 'asset_edit_page.dart';
import 'asset_page.dart';

const assetCategories = [
  'appliance',
  'electronics',
  'furniture',
  'vehicle',
  'tool',
  'other',
];

String assetCategoryLabel(AppLocalizations l10n, String id) => switch (id) {
  'appliance' => l10n.assetCatAppliance,
  'electronics' => l10n.assetCatElectronics,
  'furniture' => l10n.assetCatFurniture,
  'vehicle' => l10n.assetCatVehicle,
  'tool' => l10n.assetCatTool,
  _ => l10n.assetCatOther,
};

String warrantyText(AppLocalizations l10n, AssetView a) =>
    switch (a.warrantyDaysLeft) {
      null => l10n.assetNoWarranty,
      < 0 => l10n.assetWarrantyExpired,
      final days => l10n.assetWarrantyLeft(days),
    };

class AssetsPage extends StatefulWidget {
  const AssetsPage({super.key});

  @override
  State<AssetsPage> createState() => _AssetsPageState();
}

class _AssetsPageState extends State<AssetsPage> {
  Future<void> _open(Widget page) async {
    await openPage(context, page);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (assets, _) = compute(() => store.listAssets(today: todayIso()));
    return ToolScaffold(
      toolId: 'assets',
      title: l10n.toolAssets,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add'),
        icon: const Icon(Icons.add),
        label: Text(l10n.assetAdd),
        onPressed: () => _open(const AssetEditPage()),
      ),
      children: [
        if (assets == null || assets.isEmpty)
          EmptyState(icon: Icons.inventory_2_outlined, text: l10n.assetEmpty),
        for (final a in assets ?? const <AssetView>[])
          ListTile(
            key: ValueKey('asset-${a.asset.name}'),
            title: Text(a.asset.name),
            subtitle: Text(
              [
                if (a.asset.location.isNotEmpty) a.asset.location,
                warrantyText(l10n, a),
              ].join('\n'),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(AssetPage(id: a.asset.id)),
          ),
      ],
    );
  }
}
