import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../design/reminder_prompt.dart';
import '../../l10n/app_localizations.dart';
import '../assets/asset_page.dart';

String _placeLabel(AppLocalizations l10n, FoodPlace p) => switch (p) {
  FoodPlace.fridge => l10n.placeFridge,
  FoodPlace.freezer => l10n.placeFreezer,
  FoodPlace.pantry => l10n.placePantry,
};

class FoodPage extends StatefulWidget {
  const FoodPage({super.key});

  @override
  State<FoodPage> createState() => _FoodPageState();
}

class _FoodPageState extends State<FoodPage> {
  Future<void> _edit([FoodItem? item]) async {
    final saved = await openPage(context, _FoodEditPage(item: item));
    if (!mounted) return;
    setState(() {});
    if (saved) await offerReminders(context);
  }

  void _finish(FoodItem item, FoodOutcome? outcome) {
    final done = attempt(
      context,
      () => store.finishFood(id: item.id, outcome: outcome, today: todayIso()),
    );
    if (!done) return;
    setState(() {});
    if (outcome == null) return;
    final l10n = context.l10n;
    final text = outcome == FoodOutcome.eaten
        ? l10n.foodEaten
        : l10n.foodWasted;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text('$text: ${item.name}'),
          action: SnackBarAction(
            label: l10n.foodUndo,
            onPressed: () {
              if (mounted) _finish(item, null);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (list, _) = compute(() => store.listFood(today: todayIso()));
    final items = list?.items ?? const <FoodView>[];
    return ToolScaffold(
      toolId: 'food',
      title: l10n.toolFood,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add'),
        icon: const Icon(Icons.add),
        label: Text(l10n.foodAdd),
        onPressed: _edit,
      ),
      children: [
        if (items.isEmpty)
          EmptyState(icon: Icons.kitchen_outlined, text: l10n.foodEmpty),
        for (final f in items)
          ListTile(
            key: ValueKey('food-${f.item.name}'),
            title: Text(f.item.name),
            subtitle: Text(
              [
                '${dueText(l10n, f.daysLeft)}, ${context.date(f.item.expiresOn)}',
                [
                  _placeLabel(l10n, f.item.place),
                  if (f.item.quantity.isNotEmpty) f.item.quantity,
                ].join(', '),
              ].join('\n'),
              style: f.daysLeft < 0
                  ? TextStyle(color: Theme.of(context).colorScheme.error)
                  : null,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: ValueKey('eaten-${f.item.name}'),
                  icon: const Icon(Icons.check_circle_outline),
                  tooltip: l10n.foodEaten,
                  onPressed: () => _finish(f.item, FoodOutcome.eaten),
                ),
                IconButton(
                  key: ValueKey('wasted-${f.item.name}'),
                  icon: const Icon(Icons.delete_sweep_outlined),
                  tooltip: l10n.foodWasted,
                  onPressed: () => _finish(f.item, FoodOutcome.wasted),
                ),
              ],
            ),
            onTap: () => _edit(f.item),
          ),
        if (list != null && list.eaten + list.wasted > 0)
          NoteText(l10n.foodStats(list.eaten, list.wasted)),
        if (items.isNotEmpty) NoteText(l10n.foodSafety),
      ],
    );
  }
}

class _FoodEditPage extends StatefulWidget {
  const _FoodEditPage({this.item});

  final FoodItem? item;

  @override
  State<_FoodEditPage> createState() => _FoodEditPageState();
}

class _FoodEditPageState extends State<_FoodEditPage> {
  late final _fields = Fields({
    'name': widget.item?.name ?? '',
    'quantity': widget.item?.quantity ?? '',
  });
  late FoodPlace _place = widget.item?.place ?? FoodPlace.fridge;
  late String? _expires = widget.item?.expiresOn;
  AppError? _error;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() {
    final expires = _expires;
    if (expires == null) {
      throw const AppError(code: ErrorCode.required_, field: 'expires_on');
    }
    store.saveFood(
      item: FoodItem(
        id: widget.item?.id ?? '',
        name: _fields.text('name'),
        place: _place,
        quantity: _fields.text('quantity'),
        expiresOn: expires,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = widget.item;
    return EditScaffold(
      title: item == null ? l10n.foodAdd : l10n.foodEdit,
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: item == null ? null : () => store.deleteFood(id: item.id),
      children: [
        PlainTextField(
          fields: _fields,
          id: 'name',
          label: l10n.name,
          error: _error,
        ),
        DateField(
          id: 'expires_on',
          label: l10n.foodExpires,
          value: _expires,
          error: _error,
          onChanged: (d) => setState(() {
            _expires = d;
            _error = null;
          }),
        ),
        PickField(
          id: 'place',
          label: l10n.foodPlace,
          value: _place,
          options: {for (final p in FoodPlace.values) p: _placeLabel(l10n, p)},
          onChanged: (v) => setState(() => _place = v),
        ),
        PlainTextField(
          fields: _fields,
          id: 'quantity',
          label: l10n.foodQuantity,
        ),
      ],
    );
  }
}
