import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../design/photo_field.dart';
import '../../design/reminder_prompt.dart';
import '../../l10n/app_localizations.dart';
import 'asset_edit_page.dart';
import 'assets_page.dart';
import 'service_log_page.dart';
import 'task_edit_page.dart';

class AssetPage extends StatefulWidget {
  const AssetPage({super.key, required this.id});

  final String id;

  @override
  State<AssetPage> createState() => _AssetPageState();
}

class _AssetPageState extends State<AssetPage> {
  late AssetDetail _detail = _load();

  AssetDetail _load() => store.assetDetail(id: widget.id, today: todayIso());

  Future<void> _open(Widget page) async {
    await openPage(context, page);
    if (!mounted) return;
    final (detail, _) = compute(_load);
    if (detail == null) {
      Navigator.pop(context);
      return;
    }
    setState(() => _detail = detail);
    if (detail.tasks.any((t) => t.nextOn != null)) {
      await offerReminders(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asset = _detail.asset.asset;
    final photos =
        compute(() => store.listPhotos(ownerId: asset.id)).$1 ??
        const <PhotoFile>[];
    final facts = {
      l10n.assetCategory: assetCategoryLabel(l10n, asset.category),
      l10n.assetLocation: asset.location,
      l10n.assetBrand: asset.brand,
      l10n.assetModel: asset.model,
      l10n.assetSerial: asset.serial,
      l10n.assetSupplier: asset.supplier,
      if (asset.purchasedOn case final d?) l10n.assetPurchased: context.date(d),
      if (asset.price case final p?) l10n.assetPrice: context.money(p),
      if (asset.warrantyUntil case final d?)
        l10n.assetWarrantyUntil: context.date(d),
      l10n.note: asset.note,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(asset.name),
        actions: [
          IconButton(
            key: const ValueKey('edit'),
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.edit,
            onPressed: () => _open(AssetEditPage(asset: asset)),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            ResultBanner(text: warrantyText(l10n, _detail.asset)),
            for (final f in facts.entries)
              if (f.value.isNotEmpty) ValueRow(f.key, f.value),
            if (photos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in photos)
                      PhotoThumbnail(image: FileImage(File(p.path))),
                  ],
                ),
              ),
            SectionTitle(l10n.toolMaintenance),
            for (final t in _detail.tasks)
              TaskTile(
                task: t,
                onOpen: () => _open(TaskEditPage(task: t)),
                onDone: () => _open(ServiceLogPage(task: t)),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: OutlinedButton.icon(
                key: const ValueKey('add-task'),
                icon: const Icon(Icons.add),
                label: Text(l10n.taskAdd),
                onPressed: () => _open(TaskEditPage(assetId: asset.id)),
              ),
            ),
            SectionTitle(l10n.logHistory),
            if (_detail.totalCost > 0)
              ValueRow(
                l10n.assetServiceCost,
                context.money(_detail.totalCost),
                strong: true,
              ),
            for (final log in _detail.logs)
              ListTile(
                key: ValueKey('log-${log.title}'),
                title: Text(log.title),
                subtitle: Text(
                  [
                    context.date(log.doneOn),
                    if (log.cost case final c?) context.money(c),
                    if (log.provider.isNotEmpty) log.provider,
                  ].join(', '),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(ServiceLogPage(log: log)),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: OutlinedButton.icon(
                key: const ValueKey('add-log'),
                icon: const Icon(Icons.build_outlined),
                label: Text(l10n.logAdd),
                onPressed: () => _open(ServiceLogPage(assetId: asset.id)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dải màu báo trạng thái chính của màn hình.
class ResultBanner extends StatelessWidget {
  const ResultBanner({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.primaryContainer,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: colors.onPrimaryContainer),
      ),
    );
  }
}

String dueText(AppLocalizations l10n, int daysLeft) => switch (daysLeft) {
  0 => l10n.today,
  < 0 => l10n.dueLate(-daysLeft),
  _ => l10n.dueIn(daysLeft),
};

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onOpen,
    required this.onDone,
    this.assetName,
  });

  final MaintenanceTask task;
  final String? assetName;
  final VoidCallback onOpen;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final next = task.nextOn;
    final late_ = next != null && next.compareTo(todayIso()) < 0;
    return ListTile(
      key: ValueKey('task-${task.name}'),
      title: Text(task.name),
      subtitle: Text(
        [
          ?assetName,
          next == null
              ? l10n.taskFinished
              : '${l10n.taskNext}: ${context.date(next)}',
          if (task.everyMonths case final m?) l10n.taskEvery(m),
        ].join(', '),
        style: late_
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
      ),
      trailing: next == null
          ? null
          : IconButton(
              key: ValueKey('done-${task.name}'),
              icon: const Icon(Icons.check_circle_outline),
              tooltip: l10n.taskComplete,
              onPressed: onDone,
            ),
      onTap: onOpen,
    );
  }
}
