import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class TaskEditPage extends StatefulWidget {
  const TaskEditPage({super.key, this.task, this.assetId});

  final MaintenanceTask? task;
  final String? assetId;

  @override
  State<TaskEditPage> createState() => _TaskEditPageState();
}

class _TaskEditPageState extends State<TaskEditPage> {
  late final _fields = Fields({
    'name': widget.task?.name ?? '',
    'note': widget.task?.note ?? '',
  });
  late int? _every = widget.task == null ? 6 : widget.task!.everyMonths;
  late String? _next = widget.task?.nextOn;
  late String? _asset = widget.task?.assetId ?? widget.assetId;
  AppError? _error;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() {
    store.saveTask(
      task: MaintenanceTask(
        id: widget.task?.id ?? '',
        assetId: _asset,
        name: _fields.text('name'),
        everyMonths: _every,
        nextOn: _next,
        note: _fields.text('note'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final task = widget.task;
    final (assets, _) = compute(() => store.listAssets(today: todayIso()));
    return EditScaffold(
      title: task == null ? l10n.taskAdd : l10n.taskEdit,
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: task == null ? null : () => store.deleteTask(id: task.id),
      children: [
        PlainTextField(
          fields: _fields,
          id: 'name',
          label: l10n.logTitle,
          error: _error,
        ),
        PickField<int?>(
          id: 'every',
          label: l10n.taskRepeat,
          value: _every,
          options: {
            null: l10n.taskOnce,
            for (final m in {1, 2, 3, 4, 6, 12, 24, 36, ?_every})
              m: l10n.taskEvery(m),
          },
          onChanged: (v) => setState(() => _every = v),
        ),
        DateField(
          id: 'next_on',
          label: l10n.taskNext,
          value: _next,
          error: _error,
          onChanged: (d) => setState(() {
            _next = d;
            _error = null;
          }),
        ),
        PickField<String?>(
          id: 'asset',
          label: l10n.taskAsset,
          value: _asset,
          options: {
            null: l10n.none,
            for (final a in assets ?? const <AssetView>[])
              a.asset.id: a.asset.name,
          },
          onChanged: (v) => setState(() => _asset = v),
        ),
        PlainTextField(
          fields: _fields,
          id: 'note',
          label: l10n.note,
          maxLines: 4,
        ),
      ],
    );
  }
}
