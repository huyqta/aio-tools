import 'package:material_ui/material_ui.dart';

import '../../bridge/api/store.dart' as store;
import '../../bridge/api/tools.dart';
import '../../bridge/third_party/aio_app/model.dart';
import '../../bridge/third_party/aio_store/records.dart';
import '../../design/errors.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';
import '../../platform/scanner.dart';
import 'meters_page.dart';

class ReadingPage extends StatefulWidget {
  const ReadingPage({super.key, required this.detail, this.reading});

  final MeterDetail detail;
  final Reading? reading;

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage> {
  final _fields = Fields({});
  late String _readOn = widget.reading?.readOn ?? todayIso();
  late bool _isStart = widget.reading?.isStart ?? false;
  late ReadingSource _source = widget.reading?.source ?? ReadingSource.manual;
  AppError? _error;
  bool _filled = false;
  bool _scanning = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reading = widget.reading;
    if (_filled || reading == null) return;
    // Cần locale để viết số đúng kiểu, nên không điền được trong initState.
    _filled = true;
    _fields['value'].text = context.number(reading.value);
    _fields['note'].text = reading.note;
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Reading? get _previous => widget.detail.readings
      .where((r) => r.id != widget.reading?.id)
      .where((r) => r.readOn.compareTo(_readOn) < 0)
      .firstOrNull;

  void _save() {
    store.saveReading(
      reading: Reading(
        id: widget.reading?.id ?? '',
        meterId: widget.detail.meter.id,
        readOn: _readOn,
        value: _fields.number(context, 'value'),
        isStart: _isStart,
        source: _source,
        note: _fields.text('note'),
      ),
      today: todayIso(),
    );
  }

  Future<void> _scan() async {
    final l10n = context.l10n;
    setState(() => _scanning = true);
    List<String>? lines;
    try {
      lines = await textScanner.scan();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'ocr'),
      );
      if (mounted) showMessage(context, l10n.cameraUnavailable);
    }
    if (!mounted) return;
    setState(() => _scanning = false);
    if (lines == null) return;
    final candidates = meterCandidates(
      lines: lines,
      previous: _previous?.value,
    );
    if (candidates.isEmpty) {
      showMessage(context, l10n.readingScanNone);
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(l10n.readingPick),
                subtitle: Text(l10n.readingPickHelp),
              ),
              for (final c in candidates)
                ListTile(
                  key: ValueKey('candidate-$c'),
                  title: Text(
                    context.number(c),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  onTap: () => Navigator.pop(context, c),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _fields['value'].text = context.number(picked);
      _source = ReadingSource.ocr;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reading = widget.reading;
    final previous = _previous;
    return EditScaffold(
      title: reading == null ? l10n.readingAdd : l10n.readingEdit,
      onSave: _save,
      onError: (e) => setState(() => _error = e),
      onDelete: reading == null
          ? null
          : () => store.deleteReading(id: reading.id),
      children: [
        NumberField(
          fields: _fields,
          id: 'value',
          label: l10n.readingValue,
          suffix: meterUnit(widget.detail.meter.utility),
          helper: previous == null
              ? l10n.readingFirst
              : l10n.readingPrevious(
                  context.number(previous.value),
                  context.date(previous.readOn),
                ),
          error: _error,
          showRequired: true,
          autofocus: reading == null,
          onChanged: () => setState(() {
            _error = null;
            _source = ReadingSource.manual;
          }),
        ),
        OutlinedButton.icon(
          key: const ValueKey('scan'),
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(l10n.readingScan),
          onPressed: _scanning ? null : _scan,
        ),
        DateField(
          id: 'read_on',
          label: l10n.readingDate,
          value: _readOn,
          lastDate: DateTime.now(),
          error: _error,
          onChanged: (d) => setState(() {
            _readOn = d!;
            _error = null;
          }),
        ),
        if (previous != null)
          SwitchListTile(
            key: const ValueKey('is-start'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.readingIsStart),
            subtitle: Text(l10n.readingIsStartHelp),
            value: _isStart,
            onChanged: (v) => setState(() {
              _isStart = v;
              _error = null;
            }),
          ),
        PlainTextField(
          fields: _fields,
          id: 'note',
          label: l10n.note,
          maxLines: 3,
        ),
      ],
    );
  }
}
