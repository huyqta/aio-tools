import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class PricePage extends StatefulWidget {
  const PricePage({super.key});

  @override
  State<PricePage> createState() => _PricePageState();
}

class _PricePageState extends State<PricePage> {
  static const _maxItems = 6;

  final _fields = Fields({});
  final _units = ['gram', 'gram'];

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _remove(int index) => setState(() {
    // Dồn các ô phía sau lên, vì ID ô nhập gắn với vị trí.
    for (var i = index; i < _units.length - 1; i++) {
      for (final id in ['price', 'quantity']) {
        _fields['$id$i'].text = _fields.text('$id${i + 1}');
      }
    }
    _units.removeAt(index);
    _fields['price${_units.length}'].clear();
    _fields['quantity${_units.length}'].clear();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (ranks, error) = compute(
      () => comparePrices(
        items: [
          for (var i = 0; i < _units.length; i++)
            PriceItem(
              price: _fields.number(context, 'price$i'),
              quantity: _fields.number(context, 'quantity$i'),
              unitId: _units[i],
            ),
        ],
      ),
    );
    return ToolScaffold(
      toolId: 'unit_price',
      title: l10n.toolUnitPrice,
      children: [
        for (var i = 0; i < _units.length; i++)
          _item(context, i, ranks?[i], error),
        if (_units.length < _maxItems)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              key: const ValueKey('add-item'),
              icon: const Icon(Icons.add),
              label: Text(l10n.priceAddItem),
              onPressed: () => setState(() => _units.add(_units.last)),
            ),
          ),
      ],
    );
  }

  Widget _item(BuildContext context, int i, PriceRank? rank, AppError? error) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final per = rank?.per == 'piece' ? l10n.unitPieceShort : rank?.per;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: rank?.isCheapest ?? false ? colors.primaryContainer : null,
      child: FormColumn(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.priceItem(i + 1),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (_units.length > 2)
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.priceRemove,
                  onPressed: () => _remove(i),
                ),
            ],
          ),
          NumberField(
            fields: _fields,
            id: 'price$i',
            label: l10n.priceValue,
            suffix: '₫',
            error: error,
            onChanged: () => setState(() {}),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: NumberField(
                  fields: _fields,
                  id: 'quantity$i',
                  label: l10n.priceQuantity,
                  error: error,
                  onChanged: () => setState(() {}),
                ),
              ),
              Expanded(
                child: PickField(
                  id: 'unit$i',
                  label: l10n.dateUnit,
                  value: _units[i],
                  errorMessage: error?.field == 'unit$i'
                      ? l10n.errDifferentKind
                      : null,
                  options: {
                    'gram': 'g',
                    'kilogram': 'kg',
                    'milliliter': 'ml',
                    'liter': 'l',
                    'piece': l10n.unitPiece,
                  },
                  onChanged: (v) => setState(() => _units[i] = v),
                ),
              ),
            ],
          ),
          if (rank != null)
            Semantics(
              liveRegion: true,
              child: Text(
                '${context.money(rank.unitPrice)}/$per. '
                '${rank.isCheapest ? l10n.priceCheapest : l10n.priceMore(context.number(rank.percentMore))}',
                key: ValueKey('rank-$i'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
        ],
      ),
    );
  }
}
