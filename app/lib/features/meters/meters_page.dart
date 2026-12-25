import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import 'meter_edit_page.dart';
import 'meter_page.dart';
import 'tariffs_page.dart';

String meterUnit(Utility utility) =>
    utility == Utility.electricity ? 'kWh' : 'm³';

class MetersPage extends StatefulWidget {
  const MetersPage({super.key, required this.utility});

  final Utility utility;

  @override
  State<MetersPage> createState() => _MetersPageState();
}

class _MetersPageState extends State<MetersPage> {
  Future<void> _open(Widget page) async {
    await openPage(context, page);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final electric = widget.utility == Utility.electricity;
    final (meters, _) = compute(
      () => store.listMeters(utility: widget.utility),
    );
    return ToolScaffold(
      toolId: electric ? 'electricity' : 'water',
      title: electric ? l10n.toolElectricity : l10n.toolWater,
      actions: [
        IconButton(
          key: const ValueKey('tariffs'),
          icon: const Icon(Icons.payments_outlined),
          tooltip: l10n.tariffs,
          onPressed: () => _open(TariffsPage(utility: widget.utility)),
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add'),
        icon: const Icon(Icons.add),
        label: Text(electric ? l10n.meterAdd : l10n.meterAddWater),
        onPressed: () => _open(MeterEditPage(utility: widget.utility)),
      ),
      children: [
        if (meters == null || meters.isEmpty)
          EmptyState(icon: Icons.speed, text: l10n.meterEmpty),
        for (final m in meters ?? const <MeterDetail>[])
          ListTile(
            key: ValueKey('meter-${m.meter.name}'),
            leading: Icon(electric ? Icons.bolt : Icons.water_drop_outlined),
            title: Text(m.meter.name),
            subtitle: Text(_summary(context, m)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(MeterPage(id: m.meter.id)),
          ),
      ],
    );
  }

  String _summary(BuildContext context, MeterDetail m) {
    final period = m.periods.firstOrNull;
    if (period != null) {
      final bill = period.bill;
      final used =
          '${context.number(period.used)} ${meterUnit(widget.utility)}';
      return bill == null ? used : '$used, ${context.money(bill.total)}';
    }
    final reading = m.readings.firstOrNull;
    return reading == null
        ? context.l10n.periodNeedTwo
        : '${context.number(reading.value)} (${context.date(reading.readOn)})';
  }
}
