import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../design/photo_field.dart';
import 'asset_edit_page.dart';

/// Ghi một lần bảo trì ([task]) hoặc sửa chữa ([assetId]), hay sửa bản ghi cũ ([log]).
class ServiceLogPage extends StatefulWidget {
  const ServiceLogPage({super.key, this.task, this.assetId, this.log});

  final MaintenanceTask? task;
  final String? assetId;
  final ServiceLog? log;

  @override
  State<ServiceLogPage> createState() => _ServiceLogPageState();
}

class _ServiceLogPageState extends State<ServiceLogPage> {
  late final _fields = Fields({
    'title': widget.log?.title ?? widget.task?.name ?? '',
    'provider': widget.log?.provider ?? '',
    'note': widget.log?.note ?? '',
  });
  late String _doneOn = widget.log?.doneOn ?? todayIso();
  bool _addExpense = false;
  late final _photos = PhotoDraft(widget.log?.id);
  AppError? _error;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cost = widget.log?.cost;
    if (_filled || cost == null) return;
    _filled = true;
    _fields['cost'].text = context.number('$cost');
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() {
    final id = store.logService(
      log: ServiceLog(
        id: widget.log?.id ?? '',
        assetId: widget.log?.assetId ?? widget.task?.assetId ?? widget.assetId,
        taskId: widget.log?.taskId ?? widget.task?.id,
        title: _fields.text('title'),
        doneOn: _doneOn,
        cost: readMoney(context, _fields, 'cost'),
        provider: _fields.text('provider'),
        note: _fields.text('note'),
      ),
      addExpense: _addExpense,
      today: todayIso(),
    );
    _photos.commit(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final log = widget.log;
    return EditScaffold(
      title: widget.task != null ? l10n.taskComplete : l10n.logAdd,
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: log == null ? null : () => store.deleteServiceLog(id: log.id),
      children: [
        PlainTextField(
          fields: _fields,
          id: 'title',
          label: l10n.logTitle,
          error: _error,
        ),
        DateField(
          id: 'done_on',
          label: l10n.logDate,
          value: _doneOn,
          lastDate: DateTime.now(),
          error: _error,
          onChanged: (d) => setState(() => _doneOn = d!),
        ),
        NumberField(
          fields: _fields,
          id: 'cost',
          label: l10n.logCost,
          suffix: '₫',
          error: _error,
          onChanged: () => setState(() => _error = null),
        ),
        // Sửa bản ghi cũ thì không ghi chi tiêu lần nữa.
        if (log == null)
          SwitchListTile(
            key: const ValueKey('add-expense'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.logAddExpense),
            value: _addExpense,
            onChanged: (v) => setState(() => _addExpense = v),
          ),
        PlainTextField(
          fields: _fields,
          id: 'provider',
          label: l10n.logProvider,
        ),
        PlainTextField(
          fields: _fields,
          id: 'note',
          label: l10n.note,
          maxLines: 4,
        ),
        PhotoField(draft: _photos),
      ],
    );
  }
}
