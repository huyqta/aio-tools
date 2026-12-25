import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

class DatePage extends StatefulWidget {
  const DatePage({super.key});

  @override
  State<DatePage> createState() => _DatePageState();
}

class _DatePageState extends State<DatePage> {
  final _fields = Fields({'amount': '30'});
  bool _adding = false;
  String _start = todayIso();
  String _end = todayIso();
  bool _includeEnd = false;
  bool _subtract = false;
  String _unit = 'day';

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ToolScaffold(
      toolId: 'date',
      title: l10n.toolDate,
      children: [
        FormColumn(
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(l10n.dateModeDifference),
                ),
                ButtonSegment(value: true, label: Text(l10n.dateModeAdd)),
              ],
              selected: {_adding},
              onSelectionChanged: (s) => setState(() => _adding = s.first),
            ),
            DateField(
              id: 'start',
              label: l10n.dateStart,
              value: _start,
              onChanged: (d) => setState(() => _start = d!),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._adding ? _add(context) : _difference(context),
      ],
    );
  }

  List<Widget> _difference(BuildContext context) {
    final l10n = context.l10n;
    final (d, error) = compute(
      () => dateDifference(start: _start, end: _end, includeEnd: _includeEnd),
    );
    return [
      FormColumn(
        children: [
          DateField(
            id: 'end',
            label: l10n.dateEnd,
            value: _end,
            error: error,
            onChanged: (d) => setState(() => _end = d!),
          ),
        ],
      ),
      SwitchListTile(
        title: Text(l10n.dateIncludeEnd),
        value: _includeEnd,
        onChanged: (v) => setState(() => _includeEnd = v),
      ),
      ResultPanel(
        value: d == null ? null : l10n.dateTotal(d.totalDays),
        details: [
          if (d != null) ...[
            l10n.dateParts(d.years, d.months, d.days),
            l10n.dateWeekdayCount(d.weekdays),
          ],
        ],
      ),
      NoteText(l10n.dateWeekdays),
    ];
  }

  List<Widget> _add(BuildContext context) {
    final l10n = context.l10n;
    final (day, error) = compute(
      () => dateAdd(
        start: _start,
        amount: _fields.number(context, 'amount'),
        unit: _unit,
        subtract: _subtract,
      ),
    );
    return [
      FormColumn(
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.dateAdd)),
              ButtonSegment(value: true, label: Text(l10n.dateSubtract)),
            ],
            selected: {_subtract},
            onSelectionChanged: (s) => setState(() => _subtract = s.first),
          ),
          NumberField(
            fields: _fields,
            id: 'amount',
            label: l10n.dateAmount,
            error: error,
            onChanged: () => setState(() {}),
          ),
          PickField(
            id: 'unit',
            label: l10n.dateUnit,
            value: _unit,
            options: {
              'day': l10n.unitDay,
              'week': l10n.unitWeek,
              'month': l10n.unitMonth,
              'year': l10n.unitYear,
            },
            onChanged: (v) => setState(() => _unit = v),
          ),
        ],
      ),
      ResultPanel(value: day == null ? null : context.date(day)),
    ];
  }
}
