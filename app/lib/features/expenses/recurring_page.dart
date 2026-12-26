import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../design/reminder_prompt.dart';
import '../assets/asset_edit_page.dart';
import '../assets/asset_page.dart';
import 'expenses_page.dart';

class RecurringPage extends StatefulWidget {
  const RecurringPage({super.key});

  @override
  State<RecurringPage> createState() => _RecurringPageState();
}

class _RecurringPageState extends State<RecurringPage> {
  Future<void> _edit([RecurringView? view]) async {
    final saved = await openPage(context, _RecurringEditPage(view: view));
    if (!mounted) return;
    setState(() {});
    if (saved) await offerReminders(context);
  }

  void _settle(RecurringView v, {required bool record}) {
    final done = attempt(
      context,
      () => store.settleRecurring(id: v.recurring.id, record: record),
    );
    if (!done) return;
    setState(() {});
    if (record) showMessage(context, context.l10n.recurringRecorded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (list, _) = compute(() => store.listRecurring(today: todayIso()));
    final items = list?.items ?? const <RecurringView>[];
    return ToolScaffold(
      toolId: 'recurring',
      title: l10n.toolRecurring,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add'),
        icon: const Icon(Icons.add),
        label: Text(l10n.recurringAdd),
        onPressed: _edit,
      ),
      children: [
        if (items.isEmpty)
          EmptyState(icon: Icons.autorenew, text: l10n.recurringEmpty)
        else
          ResultPanel(
            label: l10n.recurringMonthly,
            value: context.money(list!.monthlyExpense),
          ),
        for (final v in items) ...[
          ListTile(
            key: ValueKey('recurring-${v.recurring.note}'),
            title: TitleWithAmount(
              v.recurring.note,
              '${v.recurring.isIncome ? '+' : '−'}${context.money(v.recurring.amount)}',
            ),
            subtitle: Text(
              '${dueText(l10n, v.daysLeft)}, ${context.date(v.nextOn)}',
              style: v.daysLeft < 0
                  ? TextStyle(color: Theme.of(context).colorScheme.error)
                  : null,
            ),
            onTap: () => _edit(v),
          ),
          // Chỉ hỏi khi đã đến kỳ; tiền không bao giờ tự vào sổ.
          if (v.daysLeft <= 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  FilledButton.tonal(
                    key: ValueKey('record-${v.recurring.note}'),
                    onPressed: () => _settle(v, record: true),
                    child: Text(l10n.recurringRecord),
                  ),
                  TextButton(
                    key: ValueKey('skip-${v.recurring.note}'),
                    onPressed: () => _settle(v, record: false),
                    child: Text(l10n.recurringSkip),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _RecurringEditPage extends StatefulWidget {
  const _RecurringEditPage({this.view});

  final RecurringView? view;

  @override
  State<_RecurringEditPage> createState() => _RecurringEditPageState();
}

class _RecurringEditPageState extends State<_RecurringEditPage> {
  late final _old = widget.view?.recurring;
  late final _fields = Fields({'note': _old?.note ?? ''});
  late bool _income = _old?.isIncome ?? false;
  late String _category = _old?.categoryId ?? 'home';
  late int _every = _old?.everyMonths ?? 1;
  late String _next = widget.view?.nextOn ?? todayIso();
  AppError? _error;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final old = _old;
    if (_filled || old == null) return;
    _filled = true;
    _fields['amount'].text = context.number('${old.amount}');
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() => store.saveRecurring(
    recurring: Recurring(
      id: _old?.id ?? '',
      isIncome: _income,
      amount: requireWhole(context, _fields, 'amount'),
      categoryId: _category,
      note: _fields.text('note'),
      startOn: '',
      everyMonths: _every,
      handled: 0,
    ),
    nextOn: _next,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categories =
        compute(store.listCategories).$1 ?? const <CategoryView>[];
    return EditScaffold(
      title: _old == null ? l10n.recurringAdd : l10n.recurringEdit,
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: _old == null ? null : () => store.deleteRecurring(id: _old.id),
      children: [
        SegmentedButton<bool>(
          key: const ValueKey('kind'),
          segments: [
            ButtonSegment(value: false, label: Text(l10n.expenseOut)),
            ButtonSegment(value: true, label: Text(l10n.expenseIn)),
          ],
          selected: {_income},
          onSelectionChanged: (s) => setState(() {
            _income = s.first;
            _category = categories.firstWhere((c) => c.isIncome == _income).id;
          }),
        ),
        PlainTextField(
          fields: _fields,
          id: 'note',
          label: l10n.name,
          error: _error,
        ),
        NumberField(
          fields: _fields,
          id: 'amount',
          label: l10n.expenseAmount,
          suffix: '₫',
          error: _error,
          showRequired: true,
          onChanged: () => setState(() => _error = null),
        ),
        PickField(
          id: 'category',
          label: l10n.expenseCategory,
          value: _category,
          errorMessage: _error?.field == 'category' ? l10n.errRequired : null,
          options: {
            for (final c in categories)
              if (c.isIncome == _income) c.id: categoryLabel(l10n, c),
          },
          onChanged: (v) => setState(() => _category = v),
        ),
        PickField(
          id: 'every',
          label: l10n.taskRepeat,
          value: _every,
          options: {
            for (final m in {1, 2, 3, 4, 6, 12, 24, _every})
              m: l10n.taskEvery(m),
          },
          onChanged: (v) => setState(() => _every = v),
        ),
        DateField(
          id: 'next_on',
          label: l10n.recurringNext,
          value: _next,
          error: _error,
          onChanged: (d) => setState(() => _next = d!),
        ),
      ],
    );
  }
}
