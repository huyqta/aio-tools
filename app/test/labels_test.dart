import 'package:aio/bridge/api/unit_converter.dart';

import 'package:aio/features/converter/converter_page.dart';
import 'package:aio/features/converter/labels.dart';
import 'package:aio/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/core.dart';

void main() {
  setUpAll(loadCore);

  for (final code in ['vi', 'en']) {
    test('mọi đại lượng và đơn vị của core đều có tên ($code)', () {
      final l10n = lookupAppLocalizations(Locale(code));
      for (final q in listQuantities()) {
        expect(quantityLabel(l10n, q.id), isNotNull, reason: q.id);
        for (final u in q.units) {
          expect(unitLabel(l10n, u.id), isNotNull, reason: u.id);
        }
      }
    });
  }

  test('cặp đơn vị mặc định tồn tại trong core', () {
    for (final q in listQuantities()) {
      final ids = q.units.map((u) => u.id);
      final (from, to) = defaultUnits[q.id]!;
      expect(ids, containsAll([from, to]), reason: q.id);
    }
  });
}
