import 'package:material_ui/material_ui.dart';

import '../../bridge/api/documents.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/busy.dart';
import '../../design/errors.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../platform/files.dart';

class CsvPage extends StatefulWidget {
  const CsvPage({super.key});

  @override
  State<CsvPage> createState() => _CsvPageState();
}

class _CsvPageState extends State<CsvPage> with BusyState {
  final _query = TextEditingController();
  late final bool _favorite = recordUse('csv');
  PickedFile? _file;
  CsvTable? _table;
  int? _sortBy;
  bool _descending = false;

  /// Tăng mỗi lần đọc, để kết quả lọc cũ về muộn không ghi đè kết quả mới.
  int _run = 0;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  // Nhận mọi loại file: nhiều ứng dụng Android gán sai kiểu cho CSV nên lọc sẽ làm mờ chúng.
  Future<void> _choose() => run(() async {
    final file = (await files.pick(const [])).firstOrNull;
    if (file == null) return;
    final CsvTable table;
    try {
      table = await readCsv(file: file.bytes, query: '', descending: false);
    } on AppError catch (e) {
      if (e.code != ErrorCode.outOfRange || !mounted) rethrow;
      showMessage(context, context.l10n.csvTooBig);
      return;
    }
    if (!mounted) return;
    setState(() {
      _query.clear();
      _file = file;
      _table = table;
      _sortBy = null;
      _descending = false;
    });
  });

  Future<void> _reload() async {
    final file = _file;
    if (file == null) return;
    final run = ++_run;
    await this.run(() async {
      final table = await readCsv(
        file: file.bytes,
        query: _query.text,
        sortBy: _sortBy,
        descending: _descending,
      );
      if (mounted && run == _run) setState(() => _table = table);
    });
  }

  void _sort(int column) {
    _descending = _sortBy == column && !_descending;
    _sortBy = column;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final table = _table;
    return Scaffold(
      appBar: AppBar(
        title: Text(_file?.name ?? l10n.toolCsv),
        actions: [
          IconButton(
            key: const ValueKey('choose'),
            icon: const Icon(Icons.folder_open),
            tooltip: l10n.csvChoose,
            onPressed: busy ? null : _choose,
          ),
          FavoriteButton(toolId: 'csv', initial: _favorite),
        ],
      ),
      body: SafeArea(
        child: table == null
            ? ListView(
                children: [
                  if (busy) const LinearProgressIndicator(),
                  EmptyState(
                    icon: Icons.table_chart_outlined,
                    text: l10n.csvHelp,
                  ),
                  Center(
                    child: FilledButton(
                      key: const ValueKey('open'),
                      onPressed: busy ? null : _choose,
                      child: Text(l10n.csvChoose),
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (busy) const LinearProgressIndicator(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: TextField(
                      key: const ValueKey('field-filter'),
                      controller: _query,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        labelText: l10n.csvFilter,
                        helperText: table.rows.length < table.matched
                            ? l10n.csvShown(table.rows.length)
                            : l10n.csvRows(table.matched, table.total),
                        helperMaxLines: 2,
                      ),
                      onSubmitted: (_) => _reload(),
                    ),
                  ),
                  Expanded(child: _grid(context, table)),
                ],
              ),
      ),
    );
  }

  Widget _grid(BuildContext context, CsvTable table) {
    const cellWidth = 160.0;
    // Chiều cao dòng theo cỡ chữ của máy.
    final height = MediaQuery.textScalerOf(context).scale(20) + 28;
    Widget cell(String text, {TextStyle? style}) => SizedBox(
      width: cellWidth,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          text.replaceAll('\n', ' '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: cellWidth * table.columns.length,
        child: Column(
          children: [
            SizedBox(
              height: height,
              child: Row(
                children: [
                  for (final (i, name) in table.columns.indexed)
                    InkWell(
                      key: ValueKey('column-$i'),
                      onTap: () => _sort(i),
                      child: SizedBox(
                        height: height,
                        child: Center(
                          child: cell(
                            '$name${_sortBy != i
                                ? ''
                                : _descending
                                ? ' ↓'
                                : ' ↑'}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: table.rows.length,
                itemExtent: height,
                itemBuilder: (context, row) => InkWell(
                  key: ValueKey('row-$row'),
                  onTap: () => openPage(
                    context,
                    _RowPage(columns: table.columns, cells: table.rows[row]),
                  ),
                  child: Row(
                    children: [for (final text in table.rows[row]) cell(text)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowPage extends StatelessWidget {
  const _RowPage({required this.columns, required this.cells});

  final List<String> columns;
  final List<String> cells;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: ListView.builder(
        itemCount: columns.length,
        itemBuilder: (context, i) => ListTile(
          title: Text(columns[i], style: Theme.of(context).textTheme.bodySmall),
          subtitle: Text(
            cells[i],
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          trailing: cells[i].isEmpty ? null : CopyButton(cells[i]),
        ),
      ),
    ),
  );
}
