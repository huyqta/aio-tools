import 'package:aio/shell/app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/core.dart';

/// Các test này chạy qua thư viện Rust thật, không dùng bản giả.
void main() {
  // Chạm trượt phải làm test hỏng, không chỉ in cảnh báo.
  WidgetController.hitTestWarningShouldBeFatal = true;
  setUpAll(loadCore);

  final input = find.byKey(const ValueKey('input'));

  Future<void> open(WidgetTester tester, String locale, String quantity) async {
    await tester.pumpWidget(AioApp(locale: Locale(locale)));
    final tile = find.byKey(ValueKey('quantity-$quantity'));
    await tester.scrollUntilVisible(tile, 100);
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
  }

  String result(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const ValueKey('result'))).data!;

  testWidgets('đổi 5 feet sang cm bằng tiếng Việt', (tester) async {
    await open(tester, 'vi', 'length');
    expect(find.text('Chiều dài'), findsOneWidget);
    await tester.enterText(input, '5');
    await tester.pump();
    expect(result(tester), '152,4 cm');
  });

  testWidgets('đổi 5 feet sang cm bằng tiếng Anh', (tester) async {
    await open(tester, 'en', 'length');
    expect(find.text('Length'), findsOneWidget);
    await tester.enterText(input, '5');
    await tester.pump();
    expect(result(tester), '152.4 cm');
  });

  testWidgets('nhắc lại số đã hiểu khi có dấu phân nhóm', (tester) async {
    await open(tester, 'vi', 'length');
    await tester.enterText(input, '1.500');
    await tester.pump();
    expect(find.text('1.500 ft ='), findsOneWidget);
    expect(result(tester), '45.720 cm');
  });

  testWidgets('đảo chiều đổi cả hai ô chọn và kết quả', (tester) async {
    await open(tester, 'en', 'temperature');
    await tester.enterText(input, '100');
    await tester.tap(find.byKey(const ValueKey('swap')));
    await tester.pump();
    expect(result(tester), '212 °F');
  });

  testWidgets('chạm vào một dòng để chọn làm đơn vị đích', (tester) async {
    await open(tester, 'en', 'length');
    final row = find.byKey(const ValueKey('row-millimeter'));
    await tester.scrollUntilVisible(
      row,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(result(tester), '304.8 mm');
  });

  testWidgets('hiển thị lỗi thay vì kết quả cũ', (tester) async {
    await open(tester, 'vi', 'length');
    const cases = {
      'abc': 'Số không hợp lệ. Ví dụ đúng: 1.234,5',
      '-1': 'Đại lượng này không nhận số âm',
    };
    for (final MapEntry(key: text, value: message) in cases.entries) {
      await tester.enterText(input, text);
      await tester.pump();
      expect(find.text(message), findsOneWidget);
      expect(find.byKey(const ValueKey('result')), findsNothing);
    }
  });

  testWidgets('ô trống chỉ hiện gợi ý, không báo lỗi', (tester) async {
    await open(tester, 'vi', 'length');
    await tester.enterText(input, '');
    await tester.pump();
    expect(find.text('Nhập một số để xem kết quả'), findsOneWidget);
    expect(tester.widget<TextField>(input).decoration!.errorText, isNull);
  });

  testWidgets('chặn nhiệt độ dưới độ không tuyệt đối', (tester) async {
    await open(tester, 'en', 'temperature');
    await tester.enterText(input, '-500');
    await tester.pump();
    expect(find.textContaining('Below absolute zero'), findsOneWidget);
  });

  testWidgets('sao chép kết quả vào clipboard', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await open(tester, 'vi', 'length');
    await tester.tap(find.byTooltip('Sao chép kết quả'));
    await tester.pump();
    expect(copied, '30,48');
  });

  for (final brightness in Brightness.values) {
    testWidgets('không vỡ bố cục: 320dp, chữ 200%, $brightness', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher
        ..textScaleFactorTestValue = 2
        ..platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final handle = tester.ensureSemantics();

      await open(tester, 'vi', 'volume');
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
