import 'package:aio/bridge/api/tools.dart';
import 'package:aio/features/calculators/shape_page.dart';
import 'package:aio/l10n/app_localizations.dart';
import 'package:aio/shell/tool_registry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/core.dart';

void main() {
  setUpAll(loadCore);

  for (final code in ['vi', 'en']) {
    final l10n = lookupAppLocalizations(Locale(code));

    test('mọi công cụ, hình và kích thước của core đều có tên ($code)', () {
      for (final t in listTools()) {
        expect(toolView(l10n, t.id), isNotNull, reason: t.id);
        expect(categoryTitle(l10n, t.category), isNot(t.category));
      }
      for (final s in listShapes()) {
        expect(shapeLabel(l10n, s.id), isNotNull, reason: s.id);
        for (final d in s.dimensions) {
          expect(dimensionLabel(l10n, d), isNotNull, reason: d);
        }
      }
    });
  }

  List<String> search(String locale, String query) {
    final l10n = lookupAppLocalizations(Locale(locale));
    return searchTools(
      query: query,
      entries: [
        for (final t in listTools()) searchEntry(t.id, toolView(l10n, t.id)!),
      ],
    );
  }

  test('các câu ví dụ trong PRD ra đúng công cụ với từ khóa thật', () {
    const cases = {
      'tính gạch lát phòng 20 mét vuông': 'area',
      'đổi 5 feet sang cm': 'unit.length',
      'máy lạnh bao giờ cần vệ sinh': 'maintenance',
      'tính điện 350 số': 'electricity_bill',
      'bao hanh': 'assets',
      'cong to': 'electricity',
      'kg': 'unit.mass',
      'nhiệt': 'unit.temperature',
      'quét mã': 'qr_scan',
      'lãi kép': 'compound',
      'chi tiêu': 'expenses',
      'đổ xăng': 'vehicles',
      'đồ ăn hết hạn': 'food',
      'đi chợ': 'shopping',
      'tiền nhà': 'recurring',
      'chia tiền ăn': 'split_bill',
      'giảm dung lượng ảnh': 'image',
      'đếm từ': 'text',
      'ghép pdf': 'pdf_merge',
      'giảm dung lượng pdf': 'pdf_compress',
      'chép chữ từ ảnh': 'ocr_text',
      'điện trở': 'ohm',
    };
    cases.forEach((query, id) {
      expect(search('vi', query).firstOrNull, id, reason: query);
    });
    const english = {
      'convert 5 feet to cm': 'unit.length',
      'warranty': 'assets',
      'loan': 'loan',
      'fahrenheit': 'unit.temperature',
    };
    english.forEach((query, id) {
      expect(search('en', query).firstOrNull, id, reason: query);
    });
  });
}
