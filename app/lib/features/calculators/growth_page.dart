import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class GrowthPage extends StatefulWidget {
  const GrowthPage({super.key});

  @override
  State<GrowthPage> createState() => _GrowthPageState();
}

class _GrowthPageState extends State<GrowthPage> {
  final _fields = Fields({'rate': '6', 'years': '5'});
  int _compounds = 12;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String value(String id) => _fields.number(context, id);
    final (rows, raw) = compute(
      () => calculateGrowth(
        principal: value('principal'),
        monthly: value('monthly'),
        rate: value('rate'),
        years: value('years'),
        compoundsPerYear: _compounds,
      ),
    );
    // Chưa nhập khoản nào thì chưa phải lỗi.
    final untouched = value('principal').isEmpty && value('monthly').isEmpty;
    final error = untouched ? null : raw;
    Widget field(String id, String label, [String? suffix]) => NumberField(
      fields: _fields,
      id: id,
      label: label,
      suffix: suffix,
      error: error,
      onChanged: () => setState(() {}),
    );
    final last = rows?.last;
    return ToolScaffold(
      toolId: 'compound',
      title: l10n.toolCompound,
      children: [
        FormColumn(
          children: [
            field('principal', l10n.growthPrincipal, '₫'),
            field('monthly', l10n.growthMonthly, '₫'),
            field('rate', l10n.loanRate, '%'),
            field('years', l10n.growthYears),
            PickField(
              id: 'compounds',
              label: l10n.growthCompounds,
              value: _compounds,
              options: {
                12: l10n.growthEveryMonth,
                4: l10n.growthEveryQuarter,
                2: l10n.growthEveryHalf,
                1: l10n.growthEveryYear,
              },
              onChanged: (v) => setState(() => _compounds = v),
            ),
          ],
        ),
        ResultPanel(
          label: l10n.growthFinal,
          value: last == null ? null : context.money(last.balance),
          details: [
            if (last != null) ...[
              '${l10n.growthContributed}: ${context.money(last.contributed)}',
              '${l10n.growthInterest}: ${context.money(last.interest)}',
            ],
          ],
        ),
        NoteText(l10n.growthNote),
        const SizedBox(height: 16),
        for (final row in rows ?? const [])
          ValueRow(l10n.growthYear(row.year), context.money(row.balance)),
      ],
    );
  }
}
