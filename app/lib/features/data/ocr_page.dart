import 'package:material_ui/material_ui.dart';

import '../../design/busy.dart';
import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../platform/scanner.dart';

class OcrPage extends StatefulWidget {
  const OcrPage({super.key});

  @override
  State<OcrPage> createState() => _OcrPageState();
}

class _OcrPageState extends State<OcrPage> with BusyState {
  final _fields = Fields({'text': ''});

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _scan({required bool camera}) => run(() async {
    final lines = await textScanner.scan(camera: camera);
    if (lines == null || !mounted) return;
    if (lines.isEmpty) {
      showMessage(context, context.l10n.ocrNone);
      return;
    }
    // Chụp nhiều trang thì nối tiếp, không làm mất phần đã đọc và đã sửa.
    final old = _fields.text('text').trimRight();
    setState(
      () => _fields['text'].text = [
        if (old.isNotEmpty) '$old\n',
        ...lines,
      ].join('\n'),
    );
  }, failed: context.l10n.photoFailed);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = _fields.text('text');
    return ToolScaffold(
      toolId: 'ocr_text',
      title: l10n.toolOcrText,
      actions: [if (text.isNotEmpty) CopyButton(text)],
      children: [
        FormColumn(
          children: [
            OutlinedButton.icon(
              key: const ValueKey('camera'),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(l10n.photoAdd),
              onPressed: busy ? null : () => _scan(camera: true),
            ),
            OutlinedButton.icon(
              key: const ValueKey('gallery'),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.photoPick),
              onPressed: busy ? null : () => _scan(camera: false),
            ),
            if (busy) const LinearProgressIndicator(),
            PlainTextField(
              fields: _fields,
              id: 'text',
              label: l10n.textInput,
              maxLines: 20,
              onChanged: () => setState(() {}),
            ),
          ],
        ),
        NoteText(l10n.ocrNote),
      ],
    );
  }
}
