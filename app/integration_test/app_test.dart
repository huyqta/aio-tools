import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:aio/bridge/api/documents.dart';
import 'package:aio/bridge/api/store.dart';
import 'package:aio/bridge/api/tools.dart';
import 'package:aio/bridge/third_party/aio_app/model.dart';
import 'package:aio/bridge/third_party/aio_store/records.dart';
import 'package:aio/features/qr/qr_create_page.dart';
import 'package:aio/main.dart' as app;
import 'package:aio/platform/authenticator.dart';
import 'package:aio/platform/images.dart';
import 'package:aio/platform/notifier.dart';
import 'package:aio/platform/scanner.dart';
import 'package:aio/shell/app_lock.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:path_provider/path_provider.dart';

/// Chạy trên thiết bị thật, emulator hoặc simulator. Chỉ kiểm tra những gì test thường
/// không làm được: đóng gói thư viện Rust, SQLite trong sandbox và các plugin hệ điều hành.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('mở app, đổi 5 feet sang cm', (tester) async {
    await app.main();
    await tester.pumpAndSettle();
    await eraseAll();
    await _type(tester, 'search', 'feet');
    await tester.tap(find.byKey(const ValueKey('result-unit.length')));
    await tester.pumpAndSettle();
    await _type(tester, 'input', '5');
    final result = tester.widget<Text>(find.byKey(const ValueKey('result')));
    expect(result.data, anyOf('152,4 cm', '152.4 cm'));
  });

  testWidgets('dữ liệu còn nguyên sau khi mở lại file', (tester) async {
    saveMeter(
      meter: const Meter(
        id: '',
        utility: Utility.electricity,
        name: 'Nhà',
        households: 1,
      ),
    );
    final directory = await getApplicationSupportDirectory();
    openStore(path: '${directory.path}/aio.db');
    expect(listMeters(utility: Utility.electricity).single.meter.name, 'Nhà');
  });

  testWidgets('sao lưu mã hóa rồi khôi phục', (tester) async {
    final file = await exportBackup(password: 'mật khẩu thử');
    await eraseAll();
    expect(listMeters(utility: Utility.electricity), isEmpty);
    await importBackup(file: file, password: 'mật khẩu thử');
    expect(listMeters(utility: Utility.electricity), hasLength(1));
    await eraseAll();
  });

  testWidgets('đặt lịch thông báo với hệ điều hành', (tester) async {
    final notifier = LocalNotifier();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final plugin = FlutterLocalNotificationsPlugin();
    await notifier.schedule([
      ScheduledNotice('Bảo trì: Vệ sinh', tomorrow),
      ScheduledNotice('Ghi chỉ số: Nhà', tomorrow),
    ], 'Nhắc việc nhà');
    expect(await plugin.pendingNotificationRequests(), hasLength(2));
    await notifier.schedule([], 'Nhắc việc nhà');
    expect(await plugin.pendingNotificationRequests(), isEmpty);
  });

  // ML Kit không có bản cho iOS simulator chạy trên chip Apple.
  final skipMlKit = !Platform.isAndroid;

  testWidgets('đọc số công tơ từ ảnh, không cần mạng', (tester) async {
    final path = await _write('meter.png', await _drawText('01350'));
    final lines = await readLines(path);
    expect(meterCandidates(lines: lines, previous: '1000'), contains('1350'));
  }, skip: skipMlKit);

  testWidgets('mã QR tự tạo quét lại ra đúng nội dung', (tester) async {
    const content = 'https://example.com/điện-nước?so=350';
    final path = await _write(
      'qr.png',
      await renderQrPng(qrMatrix(text: content)),
    );
    final controller = MobileScannerController(autoStart: false);
    final capture = await controller.analyzeImage(path);
    expect(capture?.barcodes.single.rawValue, content);
    await controller.dispose();
  }, skip: skipMlKit);

  testWidgets('thu nhỏ ảnh bằng bộ mã hóa của máy và đính kèm được', (
    tester,
  ) async {
    final source = Uint8List.fromList(await _drawText('01350'));
    const tools = SystemImages();
    for (final kind in ImageKind.values) {
      final small = await tools.encode(source, longestSide: 300, kind: kind);
      expect(await tools.size(small), (300, 150), reason: kind.name);
    }
    // Không phóng to ảnh nhỏ hơn giới hạn.
    final same = await tools.encode(source, longestSide: 4000);
    expect(await tools.size(same), (800, 400));

    addPhoto(ownerId: 'thử', jpeg: same);
    final photo = listPhotos(ownerId: 'thử').single;
    expect(await File(photo.path).length(), same.length);
    await eraseAll();
    expect(await File(photo.path).exists(), isFalse);
  });

  testWidgets('đọc được chữ tiếng Việt từ ảnh', (tester) async {
    final path = await _write('text.png', await _drawText('Tiền điện'));
    expect((await readLines(path)).join(' '), contains('Tiền điện'));
  }, skip: skipMlKit);

  testWidgets('tạo và chỉnh PDF từ ảnh của máy', (tester) async {
    final jpeg = await const SystemImages().encode(
      Uint8List.fromList(await _drawText('01350')),
    );
    final pdf = await imagesToPdf(images: [jpeg, jpeg]);
    final merged = await mergePdfs(files: [pdf, pdf]);
    final kept = await editPdf(
      file: merged,
      action: PageAction.keep,
      pages: '2-4',
    );
    expect(await pdfPageCount(file: kept), 3);
  });

  // Phải nằm cuối: tools/lock_test.sh dùng tiếp dữ liệu này để thử màn hình khóa.
  testWidgets('hỏi được hệ điều hành về khóa màn hình', (tester) async {
    // Emulator không đặt khóa; điều cần kiểm tra là plugin trả lời mà không lỗi.
    expect(await authenticator.isAvailable(), isA<bool>());
    setSetting(key: lockSetting, value: 'on');
  });
}

/// `tester.enterText` không hoạt động trong bản release.
Future<void> _type(WidgetTester tester, String key, String text) async {
  final field = tester.widget<TextField>(find.byKey(ValueKey(key)));
  field.controller!.text = text;
  field.onChanged!(text);
  await tester.pumpAndSettle();
}

Future<String> _write(String name, List<int> bytes) async {
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/$name');
  await file.writeAsBytes(bytes);
  return file.path;
}

Future<List<int>> _drawText(String text) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      const Rect.fromLTWH(0, 0, 800, 400),
      Paint()..color = Colors.white,
    );
  TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 160,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )
    ..layout()
    ..paint(canvas, const Offset(120, 100));
  final image = await recorder.endRecording().toImage(800, 400);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}
