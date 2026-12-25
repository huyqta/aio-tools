import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import 'tariffs_page.dart';

class MeterEditPage extends StatefulWidget {
  const MeterEditPage({super.key, required this.utility, this.meter});

  final Utility utility;
  final Meter? meter;

  @override
  State<MeterEditPage> createState() => _MeterEditPageState();
}

class _MeterEditPageState extends State<MeterEditPage> {
  late final _fields = Fields({
    'name': widget.meter?.name ?? '',
    'households': '${widget.meter?.households ?? 1}',
  });
  late String? _tariff = widget.meter == null
      ? _tariffs.where((t) => t.isBuiltin).firstOrNull?.id
      : widget.meter!.tariffId;
  late int? _remindDay = widget.meter?.remindDay;
  late List<TariffView> _tariffs = _load();
  AppError? _error;

  List<TariffView> _load() =>
      compute(() => store.listTariffs(utility: widget.utility)).$1 ?? const [];

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() {
    store.saveMeter(
      meter: Meter(
        id: widget.meter?.id ?? '',
        utility: widget.utility,
        name: _fields.text('name'),
        tariffId: _tariff,
        households: int.tryParse(_fields.number(context, 'households')) ?? 0,
        remindDay: _remindDay,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meter = widget.meter;
    return EditScaffold(
      title: meter != null
          ? l10n.meterEdit
          : widget.utility == Utility.electricity
          ? l10n.meterAdd
          : l10n.meterAddWater,
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: meter == null ? null : () => store.deleteMeter(id: meter.id),
      deleteBody: l10n.meterDeleteBody,
      children: [
        PlainTextField(
          fields: _fields,
          id: 'name',
          label: l10n.name,
          error: _error,
        ),
        PickField<String?>(
          id: 'tariff',
          label: l10n.meterTariff,
          value: _tariff,
          options: {
            for (final t in _tariffs) t.id: tariffName(l10n, t),
            null: l10n.none,
          },
          onChanged: (v) => setState(() => _tariff = v),
        ),
        OutlinedButton.icon(
          key: const ValueKey('new-tariff'),
          icon: const Icon(Icons.add),
          label: Text(l10n.tariffNew),
          onPressed: () async {
            final before = _tariffs.map((t) => t.id).toSet();
            await openPage(context, TariffEditPage(utility: widget.utility));
            if (!mounted) return;
            setState(() {
              _tariffs = _load();
              // Vừa tạo xong thì chọn luôn.
              _tariff =
                  _tariffs
                      .where((t) => !before.contains(t.id))
                      .firstOrNull
                      ?.id ??
                  _tariff;
            });
          },
        ),
        NumberField(
          fields: _fields,
          id: 'households',
          label: l10n.billHouseholds,
          error: _error,
          onChanged: () => setState(() => _error = null),
        ),
        PickField<int?>(
          id: 'remind',
          label: l10n.meterRemind,
          value: _remindDay,
          options: {
            null: l10n.meterRemindOff,
            for (var d = 1; d <= 31; d++) d: l10n.dayOfMonth(d),
          },
          onChanged: (v) => setState(() => _remindDay = v),
        ),
      ],
    );
  }
}
