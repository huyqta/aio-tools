import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/errors.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import 'qr_scan_page.dart';

class ScanHistoryPage extends StatefulWidget {
  const ScanHistoryPage({super.key});

  @override
  State<ScanHistoryPage> createState() => _ScanHistoryPageState();
}

class _ScanHistoryPageState extends State<ScanHistoryPage> {
  void _run(void Function() action) {
    if (attempt(context, action)) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enabled = compute(store.scanHistoryEnabled).$1 ?? false;
    final scans = compute(store.listScans).$1 ?? const <Scan>[];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanHistory)),
      body: SafeArea(
        child: ListView(
          children: [
            SwitchListTile(
              key: const ValueKey('enable-history'),
              title: Text(l10n.scanHistory),
              subtitle: Text(l10n.scanHistoryHelp),
              value: enabled,
              onChanged: (on) => _run(() => store.setScanHistory(enabled: on)),
            ),
            if (enabled && scans.isEmpty)
              EmptyState(icon: Icons.history, text: l10n.scanHistoryEmpty),
            for (final s in scans)
              ListTile(
                key: ValueKey('scan-${s.content}'),
                title: Text(
                  s.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  context.date(isoDate(DateTime.parse(s.scannedAt).toLocal())),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.delete,
                  onPressed: () => _run(() => store.deleteScan(id: s.id)),
                ),
                onTap: () => openPage(
                  context,
                  Scaffold(
                    appBar: AppBar(),
                    body: ListView(children: [QrContent(content: s.content)]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
