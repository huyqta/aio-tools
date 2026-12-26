import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class DiscountPage extends StatefulWidget {
  const DiscountPage({super.key});

  @override
  State<DiscountPage> createState() => _DiscountPageState();
}

class _DiscountPageState extends State<DiscountPage> {
  final _fields = Fields({});

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (r, error) = compute(
      () => discount(
        price: _fields.number(context, 'price'),
        percent: _fields.number(context, 'percent'),
        extraPercent: _fields.number(context, 'extra_percent'),
      ),
    );
    Widget field(String id, String label, String suffix) => NumberField(
      fields: _fields,
      id: id,
      label: label,
      suffix: suffix,
      error: error,
      onChanged: () => setState(() {}),
    );
    return ToolScaffold(
      toolId: 'discount',
      title: l10n.toolDiscount,
      children: [
        FormColumn(
          children: [
            field('price', l10n.discountPrice, '₫'),
            field('percent', l10n.discountPercent, '%'),
            field('extra_percent', l10n.discountExtra, '%'),
          ],
        ),
        ResultPanel(
          label: l10n.discountResult,
          value: r == null ? null : context.money(r.price),
          details: [
            if (r != null) '${l10n.discountSaved}: ${context.money(r.saved)}',
          ],
        ),
      ],
    );
  }
}

class SplitBillPage extends StatefulWidget {
  const SplitBillPage({super.key});

  @override
  State<SplitBillPage> createState() => _SplitBillPageState();
}

class _SplitBillPageState extends State<SplitBillPage> {
  final _fields = Fields({'people': '2'});
  int _roundTo = 1000;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (r, error) = compute(
      () => splitBill(
        total: _fields.number(context, 'total'),
        tipPercent: _fields.number(context, 'tip'),
        people: _fields.number(context, 'people'),
        roundTo: _roundTo,
      ),
    );
    Widget field(String id, String label, String? suffix) => NumberField(
      fields: _fields,
      id: id,
      label: label,
      suffix: suffix,
      error: error,
      onChanged: () => setState(() {}),
    );
    return ToolScaffold(
      toolId: 'split_bill',
      title: l10n.toolSplitBill,
      children: [
        FormColumn(
          children: [
            field('total', l10n.splitTotal, '₫'),
            field('people', l10n.tripPeople, null),
            field('tip', l10n.splitTip, '%'),
            PickField(
              id: 'round',
              label: l10n.splitRound,
              value: _roundTo,
              options: {
                0: l10n.splitNoRound,
                for (final n in [1000, 5000, 10000]) n: context.money(n),
              },
              onChanged: (v) => setState(() => _roundTo = v),
            ),
          ],
        ),
        ResultPanel(
          label: l10n.tripPerPerson,
          value: r == null ? null : context.money(r.perPerson),
          details: [
            if (r != null) ...[
              '${l10n.splitTotal}: ${context.money(r.total)}',
              if (r.extra != '0')
                '${l10n.splitExtra}: ${context.money(r.extra)}',
            ],
          ],
        ),
      ],
    );
  }
}

class TripCostPage extends StatefulWidget {
  const TripCostPage({super.key});

  @override
  State<TripCostPage> createState() => _TripCostPageState();
}

class _TripCostPageState extends State<TripCostPage> {
  final _fields = Fields({'people': '1'});

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (TripCost? r, error) = compute(
      () => tripCost(
        distance: _fields.number(context, 'distance'),
        per100Km: _fields.number(context, 'per_100km'),
        fuelPrice: _fields.number(context, 'fuel_price'),
        extra: _fields.number(context, 'extra'),
        people: _fields.number(context, 'people'),
      ),
    );
    Widget field(String id, String label, String? suffix) => NumberField(
      fields: _fields,
      id: id,
      label: label,
      suffix: suffix,
      error: error,
      onChanged: () => setState(() {}),
    );
    return ToolScaffold(
      toolId: 'trip_cost',
      title: l10n.toolTripCost,
      children: [
        FormColumn(
          children: [
            field('distance', l10n.tripDistance, 'km'),
            field('per_100km', l10n.tripConsumption, 'L'),
            field('fuel_price', l10n.tripFuelPrice, '₫/L'),
            field('extra', l10n.tripExtra, '₫'),
            field('people', l10n.tripPeople, null),
          ],
        ),
        ResultPanel(
          label: l10n.tripTotal,
          value: r == null ? null : context.money(r.total),
          details: [
            if (r != null) ...[
              '${l10n.tripFuel}: ${context.money(r.fuel)}',
              '${l10n.tripPerPerson}: ${context.money(r.perPerson)}',
            ],
          ],
        ),
      ],
    );
  }
}
