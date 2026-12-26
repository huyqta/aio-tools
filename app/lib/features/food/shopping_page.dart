import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/errors.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class ShoppingPage extends StatefulWidget {
  const ShoppingPage({super.key});

  @override
  State<ShoppingPage> createState() => _ShoppingPageState();
}

class _ShoppingPageState extends State<ShoppingPage> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _run(void Function() action) {
    if (attempt(context, action)) setState(() {});
  }

  void _add() {
    final name = _input.text;
    if (name.trim().isEmpty) return;
    _run(() {
      store.saveShopping(
        item: ShoppingItem(id: '', name: name, quantity: '', isDone: false),
      );
      _input.clear();
    });
    // Giữ bàn phím để nhập món tiếp theo.
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = compute(store.listShopping).$1 ?? const <ShoppingItem>[];
    return ToolScaffold(
      toolId: 'shopping',
      title: l10n.toolShopping,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            key: const ValueKey('field-name'),
            controller: _input,
            focusNode: _focus,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onEditingComplete: _add,
            decoration: InputDecoration(
              hintText: l10n.shoppingHint,
              suffixIcon: IconButton(
                key: const ValueKey('add'),
                icon: const Icon(Icons.add),
                tooltip: l10n.save,
                onPressed: _add,
              ),
            ),
          ),
        ),
        if (items.isEmpty)
          EmptyState(
            icon: Icons.shopping_cart_outlined,
            text: l10n.shoppingEmpty,
          ),
        for (final i in items)
          CheckboxListTile(
            key: ValueKey('item-${i.name}'),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              i.name,
              style: i.isDone
                  ? const TextStyle(decoration: TextDecoration.lineThrough)
                  : null,
            ),
            value: i.isDone,
            onChanged: (done) => _run(
              () => store.saveShopping(
                item: ShoppingItem(
                  id: i.id,
                  name: i.name,
                  quantity: i.quantity,
                  isDone: done!,
                ),
              ),
            ),
            secondary: IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.delete,
              onPressed: () => _run(() => store.deleteShopping(id: i.id)),
            ),
          ),
        if (items.any((i) => i.isDone))
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton(
              key: const ValueKey('clear-bought'),
              onPressed: () => _run(store.clearBought),
              child: Text(l10n.shoppingClear),
            ),
          ),
      ],
    );
  }
}
