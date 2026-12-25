import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../bridge/api/tools.dart';
import '../../design/fields.dart';
import '../../design/formats.dart';
import '../../design/layout.dart';

/// Tên thành phố giữ nguyên ở cả hai ngôn ngữ, trừ khi tiếng Việt có tên quen dùng.
const _zones = {
  'Asia/Ho_Chi_Minh': ('Việt Nam', 'Vietnam'),
  'Asia/Bangkok': ('Bangkok', 'Bangkok'),
  'Asia/Singapore': ('Singapore', 'Singapore'),
  'Asia/Shanghai': ('Trung Quốc', 'China'),
  'Asia/Taipei': ('Đài Bắc', 'Taipei'),
  'Asia/Seoul': ('Hàn Quốc', 'South Korea'),
  'Asia/Tokyo': ('Nhật Bản', 'Japan'),
  'Asia/Kolkata': ('Ấn Độ', 'India'),
  'Asia/Dubai': ('Dubai', 'Dubai'),
  'Europe/Moscow': ('Moskva', 'Moscow'),
  'Europe/Berlin': ('Berlin', 'Berlin'),
  'Europe/Paris': ('Paris', 'Paris'),
  'Europe/London': ('London', 'London'),
  'UTC': ('UTC', 'UTC'),
  'America/New_York': ('New York', 'New York'),
  'America/Chicago': ('Chicago, Houston', 'Chicago, Houston'),
  'America/Denver': ('Denver', 'Denver'),
  'America/Los_Angeles': ('Los Angeles', 'Los Angeles'),
  'Australia/Sydney': ('Sydney, Melbourne', 'Sydney, Melbourne'),
  'Pacific/Auckland': ('New Zealand', 'New Zealand'),
};

class TimeZonePage extends StatefulWidget {
  const TimeZonePage({super.key});

  @override
  State<TimeZonePage> createState() => _TimeZonePageState();
}

class _TimeZonePageState extends State<TimeZonePage> {
  DateTime _at = DateTime.now();
  String _from = 'Asia/Ho_Chi_Minh';
  String _to = 'America/New_York';

  Future<void> _pick() async {
    final day = await showDatePicker(
      context: context,
      initialDate: _at,
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at),
    );
    if (time == null) return;
    setState(
      () =>
          _at = DateTime(day.year, day.month, day.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vietnamese = l10n.localeName == 'vi';
    final names = {
      for (final e in _zones.entries)
        e.key: vietnamese ? e.value.$1 : e.value.$2,
    };
    final display = DateFormat.yMMMEd(l10n.localeName).add_Hm();
    final (result, _) = compute(
      () => convertTimeZone(
        at: DateFormat("yyyy-MM-dd'T'HH:mm", 'en').format(_at),
        from: _from,
        to: _to,
      ),
    );
    return ToolScaffold(
      toolId: 'time_zone',
      title: l10n.toolTimeZone,
      children: [
        FormColumn(
          children: [
            InkWell(
              key: const ValueKey('at'),
              onTap: _pick,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.zoneAt,
                  suffixIcon: const Icon(Icons.schedule),
                ),
                child: Text(display.format(_at)),
              ),
            ),
            PickField(
              id: 'from',
              label: l10n.zoneFrom,
              value: _from,
              options: names,
              onChanged: (v) => setState(() => _from = v),
            ),
            PickField(
              id: 'to',
              label: l10n.zoneTo,
              value: _to,
              options: names,
              onChanged: (v) => setState(() => _to = v),
            ),
          ],
        ),
        ResultPanel(
          value: result == null
              ? null
              : display.format(DateTime.parse(result.localTime)),
          details: [
            if (result != null) _difference(context, result.differenceMinutes),
          ],
        ),
      ],
    );
  }

  String _difference(BuildContext context, int minutes) {
    final l10n = context.l10n;
    if (minutes == 0) return l10n.zoneSame;
    final span = minutes.abs();
    final rest = span % 60 == 0 ? '' : ' ${span % 60}m';
    final text = '${span ~/ 60} ${l10n.hoursShort}$rest';
    return minutes > 0 ? l10n.zoneAhead(text) : l10n.zoneBehind(text);
  }
}
