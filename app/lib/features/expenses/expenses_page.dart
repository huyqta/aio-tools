import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../design/photo_field.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/files.dart';
import '../assets/asset_edit_page.dart';

/// Tên danh mục có sẵn; `null` nếu [id] là danh mục tự tạo.
String? builtinCategoryLabel(AppLocalizations l10n, String id) => switch (id) {
  'food' => l10n.catFood,
  'transport' => l10n.catTransport,
  'home' => l10n.catHome,
  'utilities' => l10n.catUtilities,
  'health' => l10n.catHealth,
  'education' => l10n.catEducation,
  'shopping' => l10n.catShopping,
  'leisure' => l10n.catLeisure,
  'other_expense' => l10n.catOtherExpense,
  'salary' => l10n.catSalary,
  'other_income' => l10n.catOtherIncome,
  _ => null,
};

String categoryLabel(AppLocalizations l10n, CategoryView c) =>
    c.isBuiltin ? builtinCategoryLabel(l10n, c.id) ?? c.id : c.name;

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  Future<void> _open(Widget page) async {
    await openPage(context, page);
    if (mounted) setState(() {});
  }

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  Future<void> _export(List<CategoryView> categories) async {
    final l10n = context.l10n;
    final builtin = categories.where((c) => c.isBuiltin).toList();
    final csv = store.exportExpensesCsv(
      headers: [
        l10n.expenseDate,
        l10n.csvCategory,
        l10n.csvAmount,
        l10n.csvNote,
      ],
      categoryIds: [for (final c in builtin) c.id],
      categoryNames: [for (final c in builtin) categoryLabel(l10n, c)],
    );
    final saved = await saveCsv('aio-${todayIso()}', csv);
    if (saved && mounted) showMessage(context, l10n.exported);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (summary, _) = compute(
      () => store.monthSummary(month: isoDate(_month).substring(0, 7)),
    );
    final categories =
        compute(store.listCategories).$1 ?? const <CategoryView>[];
    final names = {for (final c in categories) c.id: categoryLabel(l10n, c)};
    final spending = [
      for (final c in summary?.byCategory ?? const <CategoryTotal>[])
        if (!c.isIncome) c,
    ];
    return ToolScaffold(
      toolId: 'expenses',
      title: l10n.toolExpenses,
      actions: [
        IconButton(
          key: const ValueKey('categories'),
          icon: const Icon(Icons.category_outlined),
          tooltip: l10n.categories,
          onPressed: () => _open(const CategoriesPage()),
        ),
        IconButton(
          key: const ValueKey('export'),
          icon: const Icon(Icons.file_download_outlined),
          tooltip: l10n.exportCsv,
          onPressed: () => _export(categories),
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add'),
        icon: const Icon(Icons.add),
        label: Text(l10n.expenseAdd),
        onPressed: () => _open(const TransactionPage()),
      ),
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              tooltip: l10n.expensePrevMonth,
              onPressed: () => _move(-1),
            ),
            Expanded(
              child: Text(
                context.monthName(_month),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              tooltip: l10n.expenseNextMonth,
              onPressed: () => _move(1),
            ),
          ],
        ),
        if (summary == null || summary.transactions.isEmpty)
          EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            text: l10n.expenseEmpty,
          ),
        if (summary != null &&
            (summary.transactions.isNotEmpty ||
                summary.byCategory.isNotEmpty)) ...[
          ResultPanel(
            label: l10n.expenseOut,
            value: context.money(summary.expense),
            details: [
              if (summary.income > 0) ...[
                '${l10n.expenseIn}: ${context.money(summary.income)}',
                '${l10n.expenseBalance}: ${context.money(summary.income - summary.expense)}',
              ],
            ],
          ),
          if (spending.isNotEmpty) ...[
            SectionTitle(l10n.expenseByCategory),
            for (final c in spending)
              _CategoryBar(
                name: names[c.categoryId] ?? c.categoryId,
                total: c,
                expense: summary.expense,
              ),
          ],
          if (summary.transactions.isNotEmpty)
            SectionTitle(l10n.expenseEntries),
          for (final t in summary.transactions)
            ListTile(
              key: ValueKey('transaction-${t.note}'),
              title: TitleWithAmount(
                names[t.categoryId] ?? t.categoryId,
                '${t.isIncome ? '+' : '−'}${context.money(t.amount)}',
              ),
              subtitle: Text(
                [
                  context.date(t.happenedOn),
                  if (t.note.isNotEmpty) t.note,
                ].join(', '),
              ),
              onTap: () => _open(TransactionPage(transaction: t)),
            ),
        ],
      ],
    );
  }
}

/// Có hạn mức thì thanh cho biết đã dùng bao nhiêu hạn mức; không thì là tỷ trọng trong tháng.
class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.name,
    required this.total,
    required this.expense,
  });

  final String name;
  final CategoryTotal total;
  final int expense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final budget = total.budget;
    final left = (budget ?? 0) - total.amount;
    final over = budget != null && left < 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text('$name: ${context.money(total.amount)}'),
          LinearProgressIndicator(
            value: (total.amount / (budget ?? expense)).clamp(0, 1),
            minHeight: 8,
            color: over ? colors.error : null,
            semanticsLabel: '',
          ),
          if (budget != null)
            Text(
              over
                  ? l10n.budgetOver(context.money(-left), context.money(budget))
                  : l10n.budgetLeft(context.money(left), context.money(budget)),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: over ? colors.error : null),
            ),
        ],
      ),
    );
  }
}

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key, this.transaction});

  final Transaction? transaction;

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  late final _fields = Fields({'note': widget.transaction?.note ?? ''});
  late bool _income = widget.transaction?.isIncome ?? false;
  late String _category = widget.transaction?.categoryId ?? 'food';
  late String _day = widget.transaction?.happenedOn ?? todayIso();
  late final _photos = PhotoDraft(widget.transaction?.id);
  AppError? _error;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final transaction = widget.transaction;
    if (_filled || transaction == null) return;
    _filled = true;
    _fields['amount'].text = context.number('${transaction.amount}');
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() {
    final id = store.saveTransaction(
      transaction: Transaction(
        id: widget.transaction?.id ?? '',
        isIncome: _income,
        amount: requireWhole(context, _fields, 'amount'),
        categoryId: _category,
        happenedOn: _day,
        note: _fields.text('note'),
      ),
    );
    _photos.commit(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final transaction = widget.transaction;
    final categories =
        compute(store.listCategories).$1 ?? const <CategoryView>[];
    return EditScaffold(
      title: transaction == null ? l10n.expenseAdd : l10n.expenseEdit,
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: transaction == null
          ? null
          : () => store.deleteTransaction(id: transaction.id),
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
        NumberField(
          fields: _fields,
          id: 'amount',
          label: l10n.expenseAmount,
          suffix: '₫',
          error: _error,
          showRequired: true,
          autofocus: transaction == null,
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
        DateField(
          id: 'happened_on',
          label: l10n.expenseDate,
          value: _day,
          error: _error,
          onChanged: (d) => setState(() => _day = d!),
        ),
        PlainTextField(
          fields: _fields,
          id: 'note',
          label: l10n.note,
          maxLines: 3,
        ),
        PhotoField(draft: _photos),
      ],
    );
  }
}

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  Future<void> _edit([CategoryView? category]) async {
    await openPage(context, _CategoryEditPage(category: category));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categories =
        compute(store.listCategories).$1 ?? const <CategoryView>[];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.categories)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-category'),
        icon: const Icon(Icons.add),
        label: Text(l10n.categoryAdd),
        onPressed: _edit,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            for (final c in categories)
              ListTile(
                title: Text(categoryLabel(l10n, c)),
                key: ValueKey('category-${c.id}'),
                subtitle: Text(
                  c.budget == null
                      ? (c.isIncome ? l10n.expenseIn : l10n.expenseOut)
                      : '${l10n.budget}: ${context.money(c.budget!)}',
                ),
                // Danh mục thu có sẵn thì không có gì để sửa.
                trailing: c.isBuiltin && c.isIncome
                    ? null
                    : const Icon(Icons.chevron_right),
                onTap: c.isBuiltin && c.isIncome ? null : () => _edit(c),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryEditPage extends StatefulWidget {
  const _CategoryEditPage({this.category});

  final CategoryView? category;

  @override
  State<_CategoryEditPage> createState() => _CategoryEditPageState();
}

class _CategoryEditPageState extends State<_CategoryEditPage> {
  late final _fields = Fields({'name': widget.category?.name ?? ''});
  late bool _income = widget.category?.isIncome ?? false;
  AppError? _error;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final budget = widget.category?.budget;
    if (_filled || budget == null) return;
    _filled = true;
    _fields['amount'].text = context.number('$budget');
  }

  void _save() {
    // Đọc hạn mức trước, để số sai không để lại danh mục mới lưu dở.
    final budget = _income ? null : readMoney(context, _fields, 'amount');
    if (budget != null && budget <= 0) {
      throw const AppError(code: ErrorCode.mustBePositive, field: 'amount');
    }
    final category = widget.category;
    final id = category != null && category.isBuiltin
        ? category.id
        : store.saveCategory(
            category: Category(
              id: category?.id ?? '',
              name: _fields.text('name'),
              isIncome: _income,
            ),
          );
    store.setBudget(categoryId: id, amount: budget);
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final category = widget.category;
    return EditScaffold(
      title: category == null
          ? l10n.categoryAdd
          : categoryLabel(l10n, category),
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: category == null || category.isBuiltin
          ? null
          : () => store.deleteCategory(id: category.id),
      children: [
        if (category == null || !category.isBuiltin)
          PlainTextField(
            fields: _fields,
            id: 'name',
            label: l10n.name,
            error: _error,
          ),
        // Đổi loại của danh mục đang dùng sẽ làm sai các khoản cũ.
        if (category == null)
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.expenseOut)),
              ButtonSegment(value: true, label: Text(l10n.expenseIn)),
            ],
            selected: {_income},
            onSelectionChanged: (s) => setState(() => _income = s.first),
          ),
        if (!_income)
          NumberField(
            fields: _fields,
            id: 'amount',
            label: l10n.budget,
            suffix: '₫',
            helper: l10n.budgetHelp,
            error: _error,
            onChanged: () => setState(() => _error = null),
          ),
      ],
    );
  }
}
