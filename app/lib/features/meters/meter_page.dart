import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/errors.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../design/reminder_prompt.dart';
import '../../platform/files.dart';
import '../calculators/bill_page.dart';
import 'meter_edit_page.dart';
import 'meters_page.dart';
import 'reading_page.dart';

class MeterPage extends StatefulWidget {
  const MeterPage({super.key, required this.id});

  final String id;

  @override
  State<MeterPage> createState() => _MeterPageState();
}

class _MeterPageState extends State<MeterPage> {
  late MeterDetail _detail = store.meterDetail(id: widget.id);

  @override
  void initState() {
    super.initState();
    if (_detail.meter.remindDay != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) offerReminders(context);
      });
    }
  }

  Future<void> _open(Widget page) async {
    await openPage(context, page);
    if (!mounted) return;
    final (detail, _) = compute(() => store.meterDetail(id: widget.id));
    // Công tơ vừa bị xóa ở màn hình sửa.
    if (detail == null) {
      Navigator.pop(context);
      return;
    }
    setState(() => _detail = detail);
    if (detail.meter.remindDay != null) await offerReminders(context);
  }

  Future<void> _export() async {
    final l10n = context.l10n;
    final csv = store.exportMeterCsv(
      id: widget.id,
      headers: [
        l10n.csvReadOn,
        l10n.csvValue,
        l10n.csvUsed,
        l10n.csvDays,
        l10n.csvSubtotal,
        l10n.csvVat,
        l10n.csvTotal,
        l10n.csvNote,
      ],
    );
    final saved = await saveCsv('aio-${todayIso()}', csv);
    if (saved && mounted) showMessage(context, l10n.exported);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meter = _detail.meter;
    final unit = meterUnit(meter.utility);
    final latest = _detail.periods.firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(meter.name),
        actions: [
          IconButton(
            key: const ValueKey('export'),
            icon: const Icon(Icons.file_download_outlined),
            tooltip: l10n.exportCsv,
            onPressed: _detail.readings.isEmpty ? null : _export,
          ),
          IconButton(
            key: const ValueKey('edit'),
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.edit,
            onPressed: () =>
                _open(MeterEditPage(utility: meter.utility, meter: meter)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-reading'),
        icon: const Icon(Icons.add),
        label: Text(l10n.readingAdd),
        onPressed: () => _open(ReadingPage(detail: _detail)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            if (latest == null)
              EmptyState(icon: Icons.speed, text: l10n.periodNeedTwo)
            else ...[
              _latest(context, latest, unit),
              if (latest.bill case final bill?)
                ExpansionTile(
                  key: const ValueKey('bill'),
                  title: Text(l10n.billDetails),
                  childrenPadding: const EdgeInsets.only(bottom: 16),
                  children: [BillBreakdown(bill: bill, unit: unit)],
                ),
              if (_detail.periods.length > 1) ...[
                SectionTitle(l10n.periodHistory),
                _PeriodBars(periods: _detail.periods, unit: unit),
              ],
            ],
            if (_detail.readings.isNotEmpty) SectionTitle(l10n.readingHistory),
            for (final r in _detail.readings)
              ListTile(
                key: ValueKey('reading-${r.readOn}'),
                title: Text('${context.number(r.value)} $unit'),
                subtitle: Text(
                  [
                    context.date(r.readOn),
                    if (r.isStart) l10n.readingIsStart,
                    if (r.source == ReadingSource.ocr) l10n.readingFromScan,
                    if (r.note.isNotEmpty) r.note,
                  ].join(', '),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(ReadingPage(detail: _detail, reading: r)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _latest(BuildContext context, MeterPeriod p, String unit) {
    final l10n = context.l10n;
    final used = '${context.number(p.used)} $unit';
    final change = p.changePercent;
    return ResultPanel(
      label: l10n.periodRange(
        context.date(p.fromDay),
        context.date(p.toDay),
        p.days,
      ),
      value: p.bill == null ? used : context.money(p.bill!.total),
      details: [
        if (p.bill != null) used else l10n.periodNoPrice,
        '${l10n.periodDaily}: ${context.number(p.dailyAverage)} $unit',
        if (change != null && change != '0')
          change.startsWith('-')
              ? l10n.periodDown(context.number(change.substring(1)))
              : l10n.periodUp(context.number(change)),
        if (p.isUnusual) l10n.periodUnusual,
      ],
    );
  }
}

/// Lượng dùng từng kỳ. Mỗi dòng có số cụ thể, nên không phụ thuộc vào màu hay độ dài.
class _PeriodBars extends StatelessWidget {
  const _PeriodBars({required this.periods, required this.unit});

  final List<MeterPeriod> periods;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final shown = periods.take(12).toList();
    final values = [for (final p in shown) double.tryParse(p.used) ?? 0];
    final largest = values.reduce((a, b) => a > b ? a : b);
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (final (i, p) in shown.indexed)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Text(
                  [
                    '${context.date(p.toDay)}: ${context.number(p.used)} $unit',
                    if (p.bill != null) context.money(p.bill!.total),
                    if (p.isUnusual) context.l10n.periodUnusual,
                  ].join(', '),
                ),
                LinearProgressIndicator(
                  value: largest == 0 ? 0 : values[i] / largest,
                  minHeight: 10,
                  color: p.isUnusual ? colors.error : colors.primary,
                  backgroundColor: colors.surfaceContainerHighest,
                  semanticsLabel: '',
                ),
              ],
            ),
        ],
      ),
    );
  }
}
