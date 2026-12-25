import 'package:intl/intl.dart';

/// Chuyển số giữa định dạng của người dùng và dạng chuẩn của Rust core
/// (dấu chấm thập phân, không phân nhóm). Lớp này không quyết định số có hợp lệ
/// hay không: nếu không hiểu, nó trả nguyên văn để core báo lỗi.
class LocaleNumber {
  LocaleNumber(String locale) : this._(NumberFormat.decimalPattern(locale));

  LocaleNumber._(NumberFormat format)
    : _decimal = format.symbols.DECIMAL_SEP,
      _group = format.symbols.GROUP_SEP;

  final String _decimal;
  final String _group;

  static final _spaces = RegExp(r'[\s\u00a0\u202f]');
  static final _digits = RegExp(r'^\d+$');

  String toCanonical(String input) {
    final text = input.replaceAll(_spaces, '').replaceAll('−', '-');
    final negative = text.startsWith('-');
    final body = negative ? text.substring(1) : text;
    final canonical = _canonicalBody(body);
    if (canonical == null) return text;
    return negative ? '-$canonical' : canonical;
  }

  String? _canonicalBody(String body) {
    final parts = body.split(_decimal);
    if (parts.length > 2 || body == _decimal) return null;

    if (parts.length == 2) {
      final integer = parts[0].isEmpty ? '0' : _ungroup(parts[0]);
      if (integer == null) return null;
      // "5," là trạng thái đang gõ dở, coi như 5.
      if (parts[1].isEmpty) return integer;
      return _digits.hasMatch(parts[1]) ? '$integer.${parts[1]}' : null;
    }

    final grouped = _ungroup(body);
    if (grouped != null) return grouped;

    // Người Việt hay gõ "1.5" dù dấu thập phân chuẩn là dấu phẩy. Một dấu nhóm
    // duy nhất mà không tạo thành nhóm 3 chữ số thì chỉ có thể là dấu thập phân.
    final pieces = body.split(_group);
    if (pieces.length != 2 || !_digits.hasMatch(pieces[1])) return null;
    if (pieces[0].isEmpty) return '0.${pieces[1]}';
    return _digits.hasMatch(pieces[0]) ? '${pieces[0]}.${pieces[1]}' : null;
  }

  /// Bỏ dấu phân nhóm nếu các nhóm đúng quy cách, ví dụ "1.234.567".
  String? _ungroup(String text) {
    if (_digits.hasMatch(text)) return text;
    final groups = text.split(_group);
    final first = groups.first;
    // "0.500" là 0,5 chứ không phải 500.
    if (groups.length < 2 ||
        first.length > 3 ||
        first.startsWith('0') ||
        !_digits.hasMatch(first)) {
      return null;
    }
    final rest = groups.skip(1);
    if (rest.any((g) => g.length != 3 || !_digits.hasMatch(g))) return null;
    return groups.join();
  }

  /// Hiển thị `digits × 10^exponent`, trong đó `digits` ở dạng chuẩn.
  String format(String digits, {int exponent = 0}) {
    final negative = digits.startsWith('-');
    final parts = (negative ? digits.substring(1) : digits).split('.');
    final integer = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => _group,
    );
    final number = [
      if (negative) '−',
      integer,
      if (parts.length == 2) '$_decimal${parts[1]}',
    ].join();
    return exponent == 0 ? number : '$number × 10${_superscript(exponent)}';
  }

  static String _superscript(int value) {
    const digits = '⁰¹²³⁴⁵⁶⁷⁸⁹';
    final power = value.abs().toString().split('').map((d) {
      return digits[int.parse(d)];
    }).join();
    return value < 0 ? '⁻$power' : power;
  }
}
