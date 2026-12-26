import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../bridge/api/store.dart' as store;
import '../../design/errors.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import 'scan_history_page.dart';

class QrScanPage extends StatefulWidget {
  const QrScanPage({super.key});

  @override
  State<QrScanPage> createState() => _QrScanPageState();
}

class _QrScanPageState extends State<QrScanPage> {
  String? _content;
  bool _paused = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = _content;
    return ToolScaffold(
      toolId: 'qr_scan',
      title: l10n.toolQrScan,
      actions: [
        IconButton(
          key: const ValueKey('history'),
          icon: const Icon(Icons.history),
          tooltip: l10n.scanHistory,
          onPressed: () async {
            // Tắt camera khi rời trang quét.
            setState(() => _paused = true);
            await openPage(context, const ScanHistoryPage());
            if (mounted) setState(() => _paused = false);
          },
        ),
      ],
      children: [
        if (content == null && !_paused) ...[
          // Camera chỉ bật khi đang quét; có kết quả là widget bị gỡ và camera tắt.
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.55,
            child: MobileScanner(
              onDetect: (capture) {
                final value = capture.barcodes.firstOrNull?.rawValue;
                if (value != null && mounted) {
                  setState(() => _content = value);
                  attempt(context, () => store.recordScan(content: value));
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
        ] else if (content != null)
          QrContent(
            content: content,
            onAgain: () => setState(() => _content = null),
          ),
      ],
    );
  }
}

class QrContent extends StatelessWidget {
  const QrContent({super.key, required this.content, this.onAgain});

  final String content;

  /// `null` khi xem lại từ lịch sử.
  final VoidCallback? onAgain;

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
          if (onAgain != null)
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
