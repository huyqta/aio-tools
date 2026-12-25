import 'package:aio/bridge/api/tools.dart' show listTools;
import 'package:aio/design/formats.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/core.dart';

void main() {
  setUpAll(loadCore);
  useFreshStore();

  testWidgets('cộng 30 ngày', (tester) async {
    await tester.openTool('date');
    expect(tester.result, '0 ngày');
    await tester.tap(find.text('Cộng, trừ'));
    await tester.pumpAndSettle();
    final expected = DateTime.now();
    final day = DateTime(expected.year, expected.month, expected.day + 30);
    final context = tester.element(keyed('result'));
    expect(tester.result, context.date(isoDate(day)));
  });

  testWidgets('múi giờ Việt Nam và New York', (tester) async {
    await tester.openTool('time_zone');
    // Lệch 11 hoặc 12 giờ tùy giờ mùa hè.
    expect(find.textContaining(RegExp('Chậm hơn 1[12] giờ')), findsOneWidget);
  });

  testWidgets('diện tích và thể tích', (tester) async {
    await tester.openTool('area');
    await tester.fill('field-length', '5');
    await tester.fill('field-width', '4,5');
    expect(tester.result, '22,5 m²');

    await tester.openTool('volume');
    await tester.fill('field-length', '5');
    await tester.fill('field-width', '4');
    expect(keyed('result'), findsNothing);
    await tester.fill('field-height', '3');
    expect(find.textContaining('54 m²'), findsOneWidget);
    expect(find.textContaining('60.000 l'), findsOneWidget);
  });

  testWidgets('ba cạnh không tạo thành tam giác', (tester) async {
    await tester.openTool('area');
    await tester.tap(find.text('Hình chữ nhật'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tam giác').last);
    await tester.pumpAndSettle();
    await tester.fill('field-side_a', '1');
    await tester.fill('field-side_b', '2');
    await tester.fill('field-side_c', '9');
    expect(find.text('Ba cạnh này không tạo thành tam giác'), findsOneWidget);
  });

  testWidgets('điện năng thiết bị', (tester) async {
    await tester.openTool('energy');
    await tester.fill('field-watts', '1.500');
    await tester.fill('field-hours', '2');
    expect(tester.result, '90 kWh');
    await tester.fill('field-monthly_use', '200');
    expect(find.textContaining('Hóa đơn tăng thêm'), findsOneWidget);
    await tester.fill('field-hours', '25');
    expect(find.text('Giá trị nằm ngoài khoảng cho phép'), findsOneWidget);
  });

  testWidgets('tiền điện 350 số, có từng bậc', (tester) async {
    await tester.openTool('electricity_bill');
    await tester.fill('field-kwh', '350');
    // VAT đổi từ 8% sang 10% vào 01/01/2027.
    final late_ = DateTime.now().isAfter(DateTime(2027));
    expect(tester.result, late_ ? '938.410 ₫' : '921.348 ₫');
    expect(find.textContaining('Bậc 3: 150 kWh × 2.894'), findsOneWidget);
    expect(find.text('853.100 ₫'), findsOneWidget);
  });

  testWidgets('khoản vay dư nợ giảm dần', (tester) async {
    await tester.openTool('loan');
    await tester.fill('field-principal', '120.000.000');
    await tester.fill('field-rate', '12');
    await tester.tap(find.text('Dư nợ giảm dần'));
    await tester.pumpAndSettle();
    expect(tester.result, '11.200.000 ₫');
    expect(find.text('Tổng lãi: 7.800.000 ₫'), findsOneWidget);
  });

  testWidgets('lãi kép với khoản góp hằng tháng', (tester) async {
    await tester.openTool('compound', 'en');
    expect(find.text('Must be greater than 0'), findsNothing);
    await tester.fill('field-monthly', '1,000,000');
    await tester.fill('field-years', '1');
    expect(tester.result, '12,335,562 ₫');
  });

  testWidgets('so sánh giá, thêm và bỏ sản phẩm', (tester) async {
    await tester.openTool('unit_price');
    await tester.fill('field-price0', '45.000');
    await tester.fill('field-quantity0', '900');
    await tester.fill('field-price1', '55.000');
    await tester.fill('field-quantity1', '1000');
    String rank(int i) => tester.widget<Text>(keyed('rank-$i')).data!;
    expect(rank(0), '50.000 ₫/kg. Rẻ nhất');
    expect(rank(1), '55.000 ₫/kg. Đắt hơn 10%');
    await tester.go('add-item');
    await tester.fill('field-price2', '10.000');
    await tester.fill('field-quantity2', '500');
    expect(rank(2), contains('Rẻ nhất'));
    // Bỏ sản phẩm đầu thì các dòng sau dồn lên đúng giá trị.
    await tester.ensureVisible(find.byTooltip('Bỏ sản phẩm').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bỏ sản phẩm').first);
    await tester.pumpAndSettle();
    expect(rank(0), startsWith('55.000 ₫/kg'));
    expect(rank(1), contains('Rẻ nhất'));
  });

  testWidgets('tạo mã QR và lưu PNG', (tester) async {
    await tester.openTool('qr_create');
    expect(keyed('qr'), findsNothing);
    await tester.fill('field-text', 'https://example.com');
    expect(keyed('qr'), findsOneWidget);
    await tester.ensureVisible(keyed('save-qr'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(keyed('save-qr'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    expect(fakeFiles.name, endsWith('.png'));
    expect(fakeFiles.bytes!.sublist(1, 4), 'PNG'.codeUnits);
  });

  group('không vỡ bố cục và dùng được với trình đọc màn hình:', () {
    // Quét QR cần camera thật, được kiểm tra trên thiết bị.
    const skipped = {'qr_scan'};
    for (final brightness in Brightness.values) {
      testWidgets('320dp, chữ 200%, $brightness', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 640)
          ..devicePixelRatio = 1;
        tester.platformDispatcher
          ..textScaleFactorTestValue = 2
          ..platformBrightnessTestValue = brightness;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final semantics = tester.ensureSemantics();
        for (final t in listTools()) {
          if (skipped.contains(t.id)) continue;
          await tester.openTool(t.id);
          expect(tester.takeException(), isNull, reason: t.id);
          for (final rule in [
            androidTapTargetGuideline,
            labeledTapTargetGuideline,
            textContrastGuideline,
          ]) {
            await expectLater(tester, meetsGuideline(rule), reason: t.id);
          }
        }
        semantics.dispose();
      });
    }
  });
}
