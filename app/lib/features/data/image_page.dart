import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../platform/files.dart';
import '../../platform/images.dart';

typedef _Encoded = ({Uint8List bytes, int width, int height});

class ImagePage extends StatefulWidget {
  const ImagePage({super.key});

  @override
  State<ImagePage> createState() => _ImagePageState();
}

class _ImagePageState extends State<ImagePage> {
  _Encoded? _source;
  _Encoded? _result;
  int? _side = 1600;
  ImageKind _kind = ImageKind.jpeg;
  double _quality = 80;
  bool _busy = false;

  /// Tăng mỗi lần đổi lựa chọn, để kết quả cũ về muộn không ghi đè kết quả mới.
  int _run = 0;

  Future<void> _guard(Future<void> Function() work) async {
    setState(() => _busy = true);
    try {
      await work();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'image'),
      );
      if (mounted) showMessage(context, context.l10n.imageFailed);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<_Encoded> _measure(Uint8List bytes) async {
    final (width, height) = await images.size(bytes);
    return (bytes: bytes, width: width, height: height);
  }

  Future<void> _choose() => _guard(() async {
    final bytes = await images.pick(camera: false);
    if (bytes == null) return;
    final source = await _measure(bytes);
    if (!mounted) return;
    setState(() {
      _source = source;
      _result = null;
    });
    await _encode();
  });

  Future<void> _encode() async {
    final source = _source;
    if (source == null) return;
    final run = ++_run;
    final result = await _measure(
      await images.encode(
        source.bytes,
        longestSide: _side,
        kind: _kind,
        quality: _quality.round(),
      ),
    );
    if (mounted && run == _run) setState(() => _result = result);
  }

  void _change(void Function() update) {
    setState(() {
      update();
      _result = null;
    });
    _guard(_encode);
  }

  Future<void> _save(Uint8List bytes) async {
    final saved = await files.save(
      'aio-${todayIso()}.${_kind.extension}',
      bytes,
      _kind.mimeType,
    );
    if (saved && mounted) showMessage(context, context.l10n.exported);
  }

  String _describe(_Encoded e) =>
      '${e.width} × ${e.height}, ${context.number((e.bytes.length / 1024).toStringAsFixed(0))} KB';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final source = _source;
    final result = _result;
    return ToolScaffold(
      toolId: 'image',
      title: l10n.toolImage,
      children: [
        FormColumn(
          children: [
            OutlinedButton.icon(
              key: const ValueKey('choose-image'),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.imageChoose),
              onPressed: _busy ? null : _choose,
            ),
            if (_busy) const LinearProgressIndicator(),
            if (source != null) ...[
              PickField<int?>(
                id: 'side',
                label: l10n.imageSize,
                value: _side,
                options: {
                  null: l10n.imageOriginalSize,
                  for (final n in [2400, 1600, 1200, 800, 400]) n: '$n px',
                },
                onChanged: (v) => _change(() => _side = v),
              ),
              PickField(
                id: 'format',
                label: l10n.imageFormat,
                value: _kind,
                options: {
                  for (final k in ImageKind.values) k: k.name.toUpperCase(),
                },
                onChanged: (v) => _change(() => _kind = v),
              ),
              if (_kind != ImageKind.png)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('${l10n.imageQuality}: ${_quality.round()}'),
                    Slider(
                      value: _quality,
                      min: 30,
                      max: 95,
                      divisions: 13,
                      label: '${_quality.round()}',
                      onChanged: (v) => setState(() => _quality = v),
                      onChangeEnd: (_) => _change(() {}),
                    ),
                  ],
                ),
            ],
          ],
        ),
        if (source != null) ...[
          const SizedBox(height: 8),
          ValueRow(l10n.imageBefore, _describe(source)),
          if (result != null)
            ValueRow(l10n.imageAfter, _describe(result), strong: true),
        ],
        if (result != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: Image.memory(result.bytes, gaplessPlayback: true),
                ),
                FilledButton.icon(
                  key: const ValueKey('save-image'),
                  icon: const Icon(Icons.file_download_outlined),
                  label: Text(l10n.imageSave),
                  onPressed: () => _save(result.bytes),
                ),
              ],
            ),
          ),
        if (_kind == ImageKind.png && source != null) NoteText(l10n.imagePng),
        NoteText(l10n.imagePrivacy),
      ],
    );
  }
}
