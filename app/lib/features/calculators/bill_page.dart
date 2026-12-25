import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class ElectricityBillPage extends StatefulWidget {
  const ElectricityBillPage({super.key});

  @override
  State<ElectricityBillPage> createState() => _ElectricityBillPageState();
}

class _ElectricityBillPageState extends State<ElectricityBillPage> {
  final _fields = Fields({'households': '1'});

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (bill, error) = compute(
      () => estimateElectricity(
        kwh: _fields.number(context, 'kwh'),
        households: _fields.number(context, 'households'),
        today: todayIso(),
      ),
    );
    return ToolScaffold(
      toolId: 'electricity_bill',
      title: l10n.toolElectricityBill,
      children: [
        FormColumn(
          children: [
            NumberField(
              fields: _fields,
              id: 'kwh',
              label: l10n.billUse,
              suffix: 'kWh',
              error: error,
              onChanged: () => setState(() {}),
            ),
            NumberField(
              fields: _fields,
              id: 'households',
              label: l10n.billHouseholds,
              error: error,
              onChanged: () => setState(() {}),
            ),
          ],
        ),
        ResultPanel(
          label: l10n.billTotal,
          value: bill == null ? null : context.money(bill.total),
        ),
        if (bill != null) ...[
          const SizedBox(height: 8),
          BillBreakdown(bill: bill, unit: 'kWh'),
        ],
        NoteText(l10n.billNote),
      ],
    );
  }
}

/// Từng bậc giá, tiền trước thuế, VAT và tổng.
class BillBreakdown extends StatelessWidget {
  const BillBreakdown({super.key, required this.bill, required this.unit});

  final BillView bill;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final split = bill.lines.map((l) => l.effectiveFrom).toSet().length > 1;
    String? current;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in bill.lines) ...[
          // Kỳ vắt qua ngày đổi giá: tách rõ từng đợt giá.
          if (split && line.effectiveFrom != current)
            SectionTitle(
              l10n.billFrom(context.date(current = line.effectiveFrom)),
            ),
          ValueRow(
            '${l10n.billTier(line.tier)}: ${context.number(line.quantity)} $unit × ${context.number(line.price)}',
            context.money(line.amount),
          ),
        ],
        const Divider(),
        ValueRow(l10n.billSubtotal, context.money(bill.subtotal)),
        ValueRow(
          l10n.billVat(context.number(bill.vatPercent)),
          context.money(bill.vat),
        ),
        ValueRow(l10n.billTotal, context.money(bill.total), strong: true),
      ],
    );
  }
}
