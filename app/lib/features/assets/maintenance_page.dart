import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../design/reminder_prompt.dart';
import 'asset_page.dart';
import 'service_log_page.dart';
import 'task_edit_page.dart';

class MaintenancePage extends StatefulWidget {
  const MaintenancePage({super.key});

  @override
  State<MaintenancePage> createState() => _MaintenancePageState();
}

class _MaintenancePageState extends State<MaintenancePage> {
  Future<void> _open(Widget page) async {
    await openPage(context, page);
    if (!mounted) return;
    setState(() {});
    final (tasks, _) = compute(store.listTasks);
    if (tasks?.any((t) => t.nextOn != null) ?? false) {
      await offerReminders(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (tasks, _) = compute(store.listTasks);
    final (assets, _) = compute(() => store.listAssets(today: todayIso()));
    final names = {
      for (final a in assets ?? const <AssetView>[]) a.asset.id: a.asset.name,
    };
    return ToolScaffold(
      toolId: 'maintenance',
      title: l10n.toolMaintenance,
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add'),
        icon: const Icon(Icons.add),
        label: Text(l10n.taskAdd),
        onPressed: () => _open(const TaskEditPage()),
      ),
      children: [
        if (tasks == null || tasks.isEmpty)
          EmptyState(icon: Icons.event_repeat, text: l10n.taskEmpty),
        for (final t in tasks ?? const <MaintenanceTask>[])
          TaskTile(
            task: t,
            assetName: names[t.assetId],
            onOpen: () => _open(TaskEditPage(task: t)),
            onDone: () => _open(ServiceLogPage(task: t)),
          ),
      ],
    );
  }
}
