import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'locale_number.dart';

/// Ngày theo dạng `YYYY-MM-DD` mà core dùng.
String isoDate(DateTime day) => DateFormat('yyyy-MM-dd', 'en').format(day);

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
