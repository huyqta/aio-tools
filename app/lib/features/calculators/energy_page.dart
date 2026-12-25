import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class EnergyPage extends StatefulWidget {
  const EnergyPage({super.key});

  @override
  State<EnergyPage> createState() => _EnergyPageState();
}

class _EnergyPageState extends State<EnergyPage> {
  final _fields = Fields({
    'watts': '1000',
    'hours': '8',
    'days': '30',
    'count': '1',
  });

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String value(String id) => _fields.number(context, id);
    final (r, error) = compute(
      () => applianceEnergy(
        watts: value('watts'),
        hours: value('hours'),
        days: value('days'),
        count: value('count'),
        monthlyUse: value('monthly_use'),
        today: todayIso(),
      ),
    );
    Widget field(String id, String label, {String? suffix, String? helper}) =>
        NumberField(
          fields: _fields,
          id: id,
          label: label,
          suffix: suffix,
          helper: helper,
          error: error,
          onChanged: () => setState(() {}),
        );
    return ToolScaffold(
      toolId: 'energy',
      title: l10n.toolEnergy,
      children: [
        FormColumn(
          children: [
            field('watts', l10n.energyWatts, suffix: 'W'),
            field('hours', l10n.energyHours, suffix: l10n.hoursShort),
            field('days', l10n.energyDays),
            field('count', l10n.energyCount),
            field(
              'monthly_use',
              l10n.energyMonthlyUse,
              suffix: 'kWh',
              helper: l10n.energyMonthlyUseHelp,
            ),
          ],
        ),
        ResultPanel(
          value: r == null ? null : '${context.number(r.kwhPerMonth)} kWh',
          details: [
            if (r?.extraCost case final cost?)
              '${l10n.energyExtraCost}: ${context.money(cost)}',
          ],
        ),
        NoteText(l10n.energyNote),
      ],
    );
  }
}
