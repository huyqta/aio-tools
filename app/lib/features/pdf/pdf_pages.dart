import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../bridge/api/documents.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/busy.dart';
import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../platform/files.dart';
import '../../platform/images.dart';

const _pdf = ['pdf'];

Future<void> _savePdf(BuildContext context, String name, Uint8List pdf) async {
  final saved = await files.save(name, pdf, 'application/pdf');
  if (saved && context.mounted) showMessage(context, context.l10n.exported);
}

/// Tên file kết quả: giữ tên gốc để người dùng nhận ra.
String _rename(String name, String suffix) =>
    '${name.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), '')}-$suffix.pdf';

class _Pdf {
  const _Pdf(this.file, this.pages);

  final PickedFile file;
  final int pages;
}

Future<_Pdf> _inspect(PickedFile file) async =>
    _Pdf(file, await pdfPageCount(file: file.bytes));

/// Danh sách có thể đổi thứ tự bằng nút bấm, dùng được với trình đọc màn hình.
class _OrderedList<T> extends StatelessWidget {
  const _OrderedList({
    required this.items,
    required this.tile,
    required this.onChanged,
  });

  final List<T> items;
  final Widget Function(T item, Widget buttons) tile;
  final VoidCallback onChanged;

  void _move(int from, int to) {
    items.insert(to, items.removeAt(from));
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        for (final (i, item) in items.indexed)
          tile(
            item,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: ValueKey('up-$i'),
                  icon: const Icon(Icons.arrow_upward),
                  tooltip: l10n.moveUp,
                  onPressed: i == 0 ? null : () => _move(i, i - 1),
                ),
                IconButton(
                  key: ValueKey('down-$i'),
                  icon: const Icon(Icons.arrow_downward),
                  tooltip: l10n.moveDown,
                  onPressed: i == items.length - 1
                      ? null
                      : () => _move(i, i + 1),
                ),
                IconButton(
                  key: ValueKey('remove-$i'),
                  icon: const Icon(Icons.close),
                  tooltip: l10n.removeItem,
                  onPressed: () {
                    items.removeAt(i);
                    onChanged();
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class PdfMergePage extends StatefulWidget {
  const PdfMergePage({super.key});

  @override
  State<PdfMergePage> createState() => _PdfMergePageState();
}

class _PdfMergePageState extends State<PdfMergePage> with BusyState {
  final _items = <_Pdf>[];

  Future<void> _add() => run(() async {
    for (final file in await files.pick(_pdf, multiple: true)) {
      // Từng file một, để file hỏng không làm mất các file đã đọc được.
      final pdf = await _inspect(file);
      if (mounted) setState(() => _items.add(pdf));
    }
  });

  Future<void> _merge() => run(() async {
    final merged = await mergePdfs(
      files: [for (final p in _items) p.file.bytes],
    );
    if (!mounted) return;
    await _savePdf(context, 'aio-${todayIso()}.pdf', merged);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ToolScaffold(
      toolId: 'pdf_merge',
      title: l10n.toolPdfMerge,
      children: [
        FormColumn(
          children: [
            Text(l10n.pdfMergeHelp),
            OutlinedButton.icon(
              key: const ValueKey('add'),
              icon: const Icon(Icons.add),
              label: Text(l10n.pdfAdd),
              onPressed: busy ? null : _add,
            ),
            if (busy) const LinearProgressIndicator(),
          ],
        ),
        _OrderedList(
          items: _items,
          onChanged: () => setState(() {}),
          tile: (pdf, buttons) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                title: Text(pdf.file.name),
                subtitle: Text(l10n.pageCount(pdf.pages)),
              ),
              Align(alignment: Alignment.centerRight, child: buttons),
            ],
          ),
        ),
        if (_items.length > 1)
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              key: const ValueKey('merge'),
              onPressed: busy ? null : _merge,
              child: Text(l10n.pdfMergeAction),
            ),
          ),
        NoteText(l10n.pdfNote),
      ],
    );
  }
}

class PdfEditPage extends StatefulWidget {
  const PdfEditPage({super.key});

  @override
  State<PdfEditPage> createState() => _PdfEditPageState();
}

class _PdfEditPageState extends State<PdfEditPage> with BusyState {
  final _fields = Fields({'pages': ''});
  _Pdf? _source;
  PageAction _action = PageAction.keep;
  AppError? _error;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _choose() => run(() async {
    final file = (await files.pick(_pdf)).firstOrNull;
    if (file == null) return;
    final pdf = await _inspect(file);
    if (!mounted) return;
    setState(() {
      _source = pdf;
      _error = null;
      _fields['pages'].clear();
    });
  });

  Future<void> _apply(_Pdf source) => run(() async {
    try {
      final result = await editPdf(
        file: source.file.bytes,
        action: _action,
        pages: _fields.text('pages'),
      );
      if (!mounted) return;
      await _savePdf(context, _rename(source.file.name, 'aio'), result);
    } on AppError catch (e) {
      if (mounted) setState(() => _error = e);
      rethrow;
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final source = _source;
    return ToolScaffold(
      toolId: 'pdf_pages',
      title: l10n.toolPdfPages,
      children: [
        FormColumn(
          children: [
            OutlinedButton.icon(
              key: const ValueKey('choose'),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(l10n.pdfChoose),
              onPressed: busy ? null : _choose,
            ),
            if (busy) const LinearProgressIndicator(),
            if (source != null) ...[
              Text('${source.file.name}, ${l10n.pageCount(source.pages)}'),
              PickField(
                id: 'action',
                label: l10n.pdfAction,
                value: _action,
                options: {
                  for (final a in PageAction.values)
                    a: switch (a) {
                      PageAction.keep => l10n.pdfKeep,
                      PageAction.remove => l10n.pdfRemove,
                      PageAction.rotateRight => l10n.pdfRotateRight,
                      PageAction.rotateLeft => l10n.pdfRotateLeft,
                      PageAction.halfTurn => l10n.pdfHalfTurn,
                    },
                },
                onChanged: (v) => setState(() => _action = v),
              ),
              PlainTextField(
                fields: _fields,
                id: 'pages',
                label: l10n.pdfPages,
                helper: l10n.pdfPagesHelp,
                raw: true,
                error: _error,
                onChanged: () => setState(() => _error = null),
              ),
              FilledButton(
                key: const ValueKey('apply'),
                onPressed: busy ? null : () => _apply(source),
                child: Text(l10n.pdfApply),
              ),
            ],
          ],
        ),
        NoteText(l10n.pdfNote),
      ],
    );
  }
}

class PdfCompressPage extends StatefulWidget {
  const PdfCompressPage({super.key});

  @override
  State<PdfCompressPage> createState() => _PdfCompressPageState();
}

class _PdfCompressPageState extends State<PdfCompressPage> with BusyState {
  PickedFile? _source;
  Uint8List? _result;
  bool _strong = false;

  Future<void> _choose() async {
    PickedFile? file;
    await run(() async {
      file = (await files.pick(_pdf)).firstOrNull;
    });
    if (file == null || !mounted) return;
    setState(() => _source = file);
    await _compress();
  }

  Future<void> _compress() async {
    final source = _source;
    if (source == null) return;
    setState(() => _result = null);
    await run(() async {
      final result = await compressPdf(
        file: source.bytes,
        longestSide: _strong ? 1200 : 2000,
        quality: _strong ? 55 : 75,
      );
      if (mounted) setState(() => _result = result);
    });
  }

  String _kb(int bytes) => context.number((bytes / 1024).toStringAsFixed(0));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final source = _source;
    final result = _result;
    return ToolScaffold(
      toolId: 'pdf_compress',
      title: l10n.toolPdfCompress,
      children: [
        FormColumn(
          children: [
            PickField(
              id: 'level',
              label: l10n.pdfLevel,
              value: _strong,
              options: {false: l10n.pdfLevelLight, true: l10n.pdfLevelStrong},
              onChanged: (v) {
                if (busy) return;
                setState(() => _strong = v);
                _compress();
              },
            ),
            OutlinedButton.icon(
              key: const ValueKey('choose'),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(l10n.pdfChoose),
              onPressed: busy ? null : _choose,
            ),
            if (busy) const LinearProgressIndicator(),
            if (source != null) Text(source.name),
            if (source != null && result != null) ...[
              Text(
                l10n.fileSizes(_kb(source.bytes.length), _kb(result.length)),
                key: const ValueKey('sizes'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              FilledButton.icon(
                key: const ValueKey('save-pdf'),
                icon: const Icon(Icons.file_download_outlined),
                label: Text(l10n.save),
                onPressed: () =>
                    _savePdf(context, _rename(source.name, 'nho'), result),
              ),
            ],
          ],
        ),
        NoteText(l10n.pdfCompressNote),
      ],
    );
  }
}

class ImagesToPdfPage extends StatefulWidget {
  const ImagesToPdfPage({super.key});

  @override
  State<ImagesToPdfPage> createState() => _ImagesToPdfPageState();
}

class _ImagesToPdfPageState extends State<ImagesToPdfPage> with BusyState {
  /// Khoảng 200 dpi trên giấy A4: chữ in vẫn rõ khi in lại.
  static const _longestSide = 2400;

  final _items = <Uint8List>[];

  Future<void> _add({required bool camera}) => run(() async {
    final picked = camera
        ? [?await images.pick(camera: true)]
        : await images.pickMany();
    for (final image in picked) {
      final jpeg = await images.encode(image, longestSide: _longestSide);
      if (mounted) setState(() => _items.add(jpeg));
    }
  }, failed: context.l10n.imageFailed);

  Future<void> _create() => run(() async {
    final pdf = await imagesToPdf(images: _items);
    if (mounted) await _savePdf(context, 'aio-${todayIso()}.pdf', pdf);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ToolScaffold(
      toolId: 'images_to_pdf',
      title: l10n.toolImagesToPdf,
      children: [
        FormColumn(
          children: [
            Text(l10n.imagesToPdfHelp),
            OutlinedButton.icon(
              key: const ValueKey('camera'),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(l10n.photoAdd),
              onPressed: busy ? null : () => _add(camera: true),
            ),
            OutlinedButton.icon(
              key: const ValueKey('add'),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.imagesToPdfAdd),
              onPressed: busy ? null : () => _add(camera: false),
            ),
            if (busy) const LinearProgressIndicator(),
          ],
        ),
        _OrderedList(
          items: _items,
          onChanged: () => setState(() {}),
          tile: (jpeg, buttons) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.memory(
                  jpeg,
                  width: 72,
                  height: 96,
                  cacheWidth: 216,
                  fit: BoxFit.cover,
                ),
                buttons,
              ],
            ),
          ),
        ),
        if (_items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              key: const ValueKey('create'),
              onPressed: busy ? null : _create,
              child: Text(l10n.pdfApply),
            ),
          ),
      ],
    );
  }
}
