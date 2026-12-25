import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'locale_number.dart';

/// Ngày theo dạng `YYYY-MM-DD` mà core dùng.
///
/// Tự ghép chuỗi thay vì dùng DateFormat, vì DateFormat cần dữ liệu ngôn ngữ đã nạp.
String isoDate(DateTime day) =>
    '${'${day.year}'.padLeft(4, '0')}-${_two(day.month)}-${_two(day.day)}';

String isoMinute(DateTime at) =>
    '${isoDate(at)}T${_two(at.hour)}:${_two(at.minute)}';

String _two(int n) => '$n'.padLeft(2, '0');

String todayIso() => isoDate(DateTime.now());

extension Formats on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  LocaleNumber get numbers => LocaleNumber(l10n.localeName);

  /// Số dạng chuẩn thành dạng người dùng quen đọc.
  String number(String canonical) => numbers.format(canonical);

  String money(Object amount) => '${number('$amount')} ₫';

  String date(String iso) =>
      DateFormat.yMd(l10n.localeName).format(DateTime.parse(iso));

  String monthName(DateTime month) =>
      DateFormat.yMMMM(l10n.localeName).format(month);
}
