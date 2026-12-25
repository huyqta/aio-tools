import 'package:aio/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Chạy trên thiết bị thật, emulator hoặc simulator: xác nhận thư viện Rust được
/// đóng gói đúng và gọi được từ app hoàn chỉnh.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('mở app, đổi 5 feet sang cm', (tester) async {
    await app.main();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quantity-length')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('input')), '5');
    await tester.pumpAndSettle();
    final result = tester.widget<Text>(find.byKey(const ValueKey('result')));
    expect(result.data, anyOf('152,4 cm', '152.4 cm'));
  });
}
