import 'dart:convert';
import 'dart:io';

import 'package:aio/bridge/api/documents.dart';
import 'package:aio/bridge/api/store.dart';
import 'package:aio/features/qr/scan_history_page.dart';
import 'package:aio/platform/files.dart';
import 'package:aio/platform/scanner.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/core.dart';

PickedFile _sample(String name) =>
    PickedFile(name, File('../testdata/pdf/$name').readAsBytesSync());

Future<int> _pages(WidgetTester tester) async =>
    (await tester.runAsync(() => pdfPageCount(file: fakeFiles.bytes!)))!;

void main() {
  setUpAll(loadCore);
  useFreshStore();

  testWidgets('ghép PDF, đổi thứ tự và bỏ bớt', (tester) async {
    await tester.openTool('pdf_merge');
    fakeFiles.next = [_sample('three-pages.pdf'), _sample('scan.pdf')];
    await tester.goAndWait('add');
    await tester.goAndWait('add');
    expect(find.text('3 trang'), findsNWidgets(2));
    await tester.go('remove-3');
    await tester.go('up-1');
    await tester.goAndWait('merge');
    expect(await _pages(tester), 7);
    expect(fakeFiles.name, endsWith('.pdf'));
  });

  testWidgets('file có mật khẩu được báo rõ', (tester) async {
    await tester.openTool('pdf_merge');
    fakeFiles.next = [_sample('locked.pdf')];
    await tester.goAndWait('add');
    expect(find.textContaining('có mật khẩu'), findsOneWidget);
    expect(keyed('merge'), findsNothing);
  });

  testWidgets('giữ và xóa trang PDF', (tester) async {
    await tester.openTool('pdf_pages');
    fakeFiles.next = [_sample('three-pages.pdf')];
    await tester.goAndWait('choose');
    await tester.fill('field-pages', '9');
    await tester.goAndWait('apply');
    expect(find.text('Giá trị nằm ngoài khoảng cho phép'), findsWidgets);
    expect(fakeFiles.bytes, isNull);
    await tester.fill('field-pages', '3, 1');
    await tester.goAndWait('apply');
    expect(await _pages(tester), 2);
    expect(fakeFiles.name, 'three-pages-aio.pdf');
  });

  testWidgets('nén PDF và báo khi không còn gì để nén', (tester) async {
    await tester.openTool('pdf_compress');
    fakeFiles.next = [_sample('scan.pdf')];
    await tester.goAndWait('choose');
    expect(find.textContaining('giảm còn'), findsOneWidget);
    await tester.go('save-pdf');
    expect(fakeFiles.bytes!.length, lessThan(300000));
  });

  testWidgets('ảnh thành PDF', (tester) async {
    fakeImages.next = File('../testdata/pdf/photo.jpg').readAsBytesSync();
    await tester.openTool('images_to_pdf');
    await tester.goAndWait('add');
    await tester.goAndWait('create');
    expect(await _pages(tester), 2);
  });

  testWidgets('xem, sắp xếp và lọc CSV', (tester) async {
    await tester.openTool('csv');
    fakeFiles.next = [
      PickedFile('gia.csv', utf8.encode('tên;giá\nTrứng;30\nGạo;9\nSữa;100')),
    ];
    await tester.goAndWait('open');
    double y(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(y('Trứng'), lessThan(y('Gạo')));
    await tester.goAndWait('column-1');
    expect(y('Gạo'), lessThan(y('Trứng')));
    expect(find.text('giá ↑'), findsOneWidget);
    await tester.enterText(keyed('field-filter'), 'SỮA');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.settleWork();
    expect(find.text('1 trên 3 dòng'), findsOneWidget);
    expect(find.text('Gạo'), findsNothing);
    await tester.tap(keyed('row-0'));
    await tester.pumpAndSettle();
    expect(find.text('100'), findsOneWidget);
  });

  testWidgets('biểu thức chính quy', (tester) async {
    await tester.openTool('regex');
    await tester.fill('field-text', '😀 a1 b22');
    await tester.fill('field-pattern', r'([a-z])(\d+)');
    expect(find.text('2 kết quả'), findsOneWidget);
    expect(find.text('Kết quả 2: b22'), findsOneWidget);
    await tester.fill('field-replacement', r'$2$1');
    await tester.go('result');
    expect(tester.result, '😀 1a 22b');
    await tester.fill('field-pattern', 'a(');
    expect(find.text('Mẫu sai ở ký tự thứ 2'), findsOneWidget);
  });

  testWidgets('định luật Ohm', (tester) async {
    await tester.openTool('ohm');
    await tester.fill('field-volts', '12');
    await tester.fill('field-ohms', '100');
    expect(tester.result, 'Dòng điện: 0,12 A\nCông suất: 1,44 W');
  });

  testWidgets('chữ đọc từ nhiều ảnh được nối tiếp', (tester) async {
    await tester.openTool('ocr_text');
    textScanner = FakeTextScanner(['Trang một']);
    await tester.goAndWait('camera');
    textScanner = FakeTextScanner(['Trang hai']);
    await tester.goAndWait('gallery');
    expect(find.text('Trang một\n\nTrang hai'), findsOneWidget);
  });

  testWidgets('lịch sử quét chỉ có khi người dùng bật', (tester) async {
    recordScan(content: 'trước khi bật');
    await tester.startApp();
    await tester.pumpWidget(MaterialAppForTest(child: const ScanHistoryPage()));
    await tester.pumpAndSettle();
    await tester.go('enable-history');
    recordScan(content: 'https://aio.vn');
    recordScan(content: 'WIFI:T:WPA;S:nha;P:bimat;;');
    expect(listScans().single.content, 'https://aio.vn');
    await tester.go('enable-history');
    expect(listScans(), isEmpty);
  });
}
