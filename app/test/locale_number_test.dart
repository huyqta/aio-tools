import 'package:aio/design/locale_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final vi = LocaleNumber('vi');
  final en = LocaleNumber('en');

  void check(LocaleNumber locale, Map<String, String> cases) {
    cases.forEach((input, expected) {
      expect(locale.toCanonical(input), expected, reason: 'nhập "$input"');
    });
  }

  test('đọc số kiểu Việt', () {
    check(vi, {
      '5': '5',
      '1,5': '1.5',
      '1.234,5': '1234.5',
      '1.500': '1500',
      '1.234.567': '1234567',
      '1 234,5': '1234.5',
      '5,': '5',
      ',5': '0.5',
      '-40': '-40',
      '−40': '-40',
    });
  });

  test('chấp nhận dấu chấm thập phân khi gõ kiểu Việt mà không gây nhầm', () {
    check(vi, {
      '1.5': '1.5',
      '0.500': '0.500',
      '12.3456': '12.3456',
      '.5': '0.5',
    });
  });

  test('đọc số kiểu Anh', () {
    check(en, {
      '1.5': '1.5',
      '1,234.5': '1234.5',
      '1,500': '1500',
      '1,5': '1.5',
      '1.500': '1.500',
    });
  });

  test('giữ nguyên văn khi không hiểu, để core báo lỗi', () {
    check(vi, {
      'abc': 'abc',
      '1.2.3': '1.2.3',
      '1.23,5': '1.23,5',
      '1,2,3': '1,2,3',
      '': '',
      '-': '-',
      ',': ',',
    });
    check(en, {'1,23.5': '1,23.5'});
  });

  test('hiển thị theo locale', () {
    expect(vi.format('1234567.25'), '1.234.567,25');
    expect(en.format('1234567.25'), '1,234,567.25');
    expect(vi.format('-40'), '−40');
    expect(vi.format('999'), '999');
    expect(vi.format('1.5', exponent: -12), '1,5 × 10⁻¹²');
    expect(en.format('2', exponent: 15), '2 × 10¹⁵');
  });
}
