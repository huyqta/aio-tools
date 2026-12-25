import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../platform/files.dart';

class QrCreatePage extends StatefulWidget {
  const QrCreatePage({super.key});

  @override
  State<QrCreatePage> createState() => _QrCreatePageState();
}

class _QrCreatePageState extends State<QrCreatePage> {
  final _fields = Fields({'text': ''});

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _save(QrMatrix matrix) async {
    final png = await renderQrPng(matrix);
    final saved = await files.save('qr-${todayIso()}.png', png, 'image/png');
    if (saved && mounted) showMessage(context, context.l10n.exported);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (matrix, error) = compute(() => qrMatrix(text: _fields.text('text')));
    return ToolScaffold(
      toolId: 'qr_create',
      title: l10n.toolQrCreate,
      children: [
        FormColumn(
          children: [
            PlainTextField(
              fields: _fields,
              id: 'text',
              label: l10n.qrText,
              helper: l10n.qrTextHelp,
              maxLines: 5,
              error: error?.code == ErrorCode.required_ ? null : error,
              onChanged: () => setState(() {}),
            ),
            if (matrix != null) ...[
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Semantics(
                      image: true,
                      label: l10n.toolQrCreate,
                      child: CustomPaint(
                        key: const ValueKey('qr'),
                        painter: _QrPainter(matrix),
                      ),
                    ),
                  ),
                ),
              ),
              FilledButton.icon(
                key: const ValueKey('save-qr'),
                icon: const Icon(Icons.file_download_outlined),
                label: Text(l10n.qrSave),
                onPressed: () => _save(matrix),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Mã QR luôn đen trên nền trắng, kể cả ở giao diện tối, để máy quét đọc được.
class _QrPainter extends CustomPainter {
  const _QrPainter(this.matrix);

  /// Viền trắng 4 ô theo tiêu chuẩn QR.
  static const _quiet = 4;

  final QrMatrix matrix;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final cell = size.width / (matrix.size + _quiet * 2);
    final dark = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var y = 0; y < matrix.size; y++) {
      for (var x = 0; x < matrix.size; x++) {
        if (matrix.modules[y * matrix.size + x]) {
          canvas.drawRect(
            Rect.fromLTWH((x + _quiet) * cell, (y + _quiet) * cell, cell, cell),
            dark,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.matrix != matrix;
}

Future<Uint8List> renderQrPng(QrMatrix matrix) async {
  // Mỗi ô là số nguyên điểm ảnh để cạnh luôn sắc.
  final side = (matrix.size + 8) * 16;
  final recorder = ui.PictureRecorder();
  _QrPainter(matrix).paint(Canvas(recorder), Size.square(side.toDouble()));
  final image = await recorder.endRecording().toImage(side, side);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}
