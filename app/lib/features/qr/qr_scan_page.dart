import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../design/errors.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class QrScanPage extends StatefulWidget {
  const QrScanPage({super.key});

  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  String? _content;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = _content;
    return ToolScaffold(
      toolId: 'qr_scan',
      title: l10n.toolQrScan,
      children: [
        if (content == null) ...[
          // Camera chỉ bật khi đang quét; có kết quả là widget bị gỡ và camera tắt.
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.55,
            child: MobileScanner(
              onDetect: (capture) {
                final value = capture.barcodes.firstOrNull?.rawValue;
                if (value != null && mounted) {
                  setState(() => _content = value);
                }
              },
              errorBuilder: (context, error) => EmptyState(
                icon: Icons.no_photography_outlined,
                text: error.errorCode == MobileScannerErrorCode.permissionDenied
                    ? l10n.cameraDenied
                    : l10n.cameraUnavailable,
              ),
            ),
          ),
          NoteText(l10n.qrScanHelp),
        ] else
          QrContent(
            content: content,
            onAgain: () => setState(() => _content = null),
          ),
      ],
    );
  }
}

class QrContent extends StatelessWidget {
  const QrContent({super.key, required this.content, required this.onAgain});

  final String content;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final link = RegExp('^https?://', caseSensitive: false).hasMatch(content);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(l10n.qrResult, style: Theme.of(context).textTheme.titleMedium),
          SelectableText(content, key: const ValueKey('qr-content')),
          if (link) Text(l10n.qrLinkWarning),
          FilledButton.icon(
            icon: const Icon(Icons.copy),
            label: Text(l10n.qrCopy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: content));
              if (context.mounted) showMessage(context, l10n.copied);
            },
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(l10n.qrAgain),
            onPressed: onAgain,
          ),
        ],
      ),
    );
  }
}
