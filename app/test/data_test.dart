import 'dart:convert';

import 'package:aio/bridge/api/store.dart';
import 'package:aio/bridge/third_party/aio_store/records.dart';
import 'package:aio/design/formats.dart';
import 'package:aio/platform/scanner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/core.dart';

String daysAgo(int days) {
  final now = DateTime.now();
  return isoDate(DateTime(now.year, now.month, now.day - days));
}

String addMeter({int? remindDay}) => saveMeter(
  meter: Meter(
    id: '',
    utility: Utility.electricity,
    name: 'Nhà',
    tariffId: 'vn-evn-residential',
    households: 1,
    remindDay: remindDay,
  ),
);

void addReading(String meter, int ago, String value) => saveReading(
  reading: Reading(
    id: '',
    meterId: meter,
    readOn: daysAgo(ago),
    value: value,
    isStart: false,
    source: ReadingSource.manual,
    note: '',
  ),
  today: todayIso(),
);

void main() {
  setUpAll(loadCore);
  useFreshStore();

  testWidgets('tìm kiếm, yêu thích và gần đây', (tester) async {
    await tester.startApp();
    await tester.fill('search', 'khoan vay');
    await tester.go('result-loan');
    await tester.go('favorite');
    await tester.back();
    await tester.fill('search', '');
    expect(keyed('favorite-loan'), findsOneWidget);
    expect(find.text('Gần đây'), findsNothing);
    await tester.go('favorite-loan');
    await tester.go('favorite');
    await tester.back();
    expect(keyed('favorite-loan'), findsNothing);
    expect(keyed('recent-loan'), findsOneWidget);
    await tester.fill('search', 'xyzzy');
    expect(find.text('Không tìm thấy công cụ phù hợp'), findsOneWidget);
  });

  testWidgets('theo dõi điện từ đầu đến khi có tiền', (tester) async {
    await tester.openTool('electricity');
    await tester.go('add');
    await tester.go('save');
    expect(find.text('Cần nhập mục này'), findsWidgets);
    await tester.fill('field-name', 'Nhà');
    await tester.go('save');
    await tester.go('meter-Nhà');

    await tester.go('add-reading');
    await tester.fill('field-value', '1.000');
    await tester.go('save');
    addReading(
      listMeters(utility: Utility.electricity).single.meter.id,
      30,
      '650',
    );
    await tester.back();
    await tester.go('meter-Nhà');
    expect(tester.result, endsWith('₫'));
    expect(find.text('350 kWh'), findsOneWidget);
    expect(find.text('Chi tiết tiền'), findsOneWidget);

    // Ghi trùng ngày và ghi lùi đều bị chặn.
    await tester.go('add-reading');
    await tester.fill('field-value', '900');
    await tester.go('save');
    expect(find.text('Ngày này đã có dữ liệu'), findsWidgets);
  });

  testWidgets('đọc chỉ số từ ảnh luôn cần người dùng chọn', (tester) async {
    final meter = addMeter();
    addReading(meter, 30, '1000');
    textScanner = FakeTextScanner(['EMIC 2019', '0 1 3 5 0']);
    await tester.openTool('electricity');
    await tester.go('meter-Nhà');
    await tester.go('add-reading');
    await tester.go('scan');
    TextField value() => tester.widget<TextField>(keyed('field-value'));
    expect(value().controller!.text, isEmpty);
    await tester.go('candidate-1350');
    expect(value().controller!.text, '1.350');
    await tester.go('save');
    final saved = meterDetail(id: meter).readings.first;
    expect((saved.value, saved.source), ('1350', ReadingSource.ocr));

    textScanner = FakeTextScanner([]);
    await tester.go('reading-${saved.readOn}');
    await tester.go('scan');
    expect(find.textContaining('Không đọc được số nào'), findsOneWidget);
  });

  testWidgets('biểu giá riêng của chủ nhà', (tester) async {
    await tester.openTool('water');
    await tester.go('add');
    await tester.fill('field-name', 'Trọ');
    await tester.go('new-tariff');
    await tester.fill('field-name', 'Chủ trọ');
    await tester.fill('price0-0', '15.000');
    await tester.go('add-tier0');
    await tester.fill('limit0-0', '10');
    await tester.fill('price0-0', '10.000');
    await tester.go('save');
    expect(find.text('Chủ trọ'), findsOneWidget);
    await tester.go('save');
    final meter = listMeters(utility: Utility.water).single.meter;
    addReading(meter.id, 30, '100');
    addReading(meter.id, 0, '112');
    await tester.go('meter-Trọ');
    // 10 × 10.000 + 2 × 15.000, không VAT.
    expect(tester.result, '130.000 ₫');
  });

  testWidgets('xuất CSV và xóa công tơ', (tester) async {
    final meter = addMeter();
    addReading(meter, 30, '1000');
    addReading(meter, 0, '1100');
    await tester.openTool('electricity');
    await tester.go('meter-Nhà');
    await tester.go('export');
    final csv = utf8.decode(fakeFiles.bytes!);
    expect(csv, contains('Ngày ghi,Chỉ số,Lượng dùng'));
    expect(csv, contains('${daysAgo(0)},1100,100,30,'));
    await tester.go('edit');
    await tester.go('delete');
    await tester.go('confirm');
    expect(find.textContaining('Thêm công tơ, ghi chỉ số'), findsOneWidget);
    expect(listMeters(utility: Utility.electricity), isEmpty);
  });

  testWidgets('tài sản, bảo trì, nhắc việc và chi phí nối với nhau', (
    tester,
  ) async {
    await tester.openTool('assets');
    await tester.go('add');
    await tester.fill('field-name', 'Máy lạnh');
    await tester.fill('field-price', '12.000.000');
    await tester.go('save');
    await tester.go('asset-Máy lạnh');
    expect(find.text('Chưa ghi hạn bảo hành'), findsOneWidget);

    await tester.go('add-task');
    await tester.fill('field-name', 'Vệ sinh');
    await tester.go('date-next_on');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.go('save');
    // Có việc cần nhắc thì mới hỏi bật thông báo.
    await tester.go('notify-enable');
    expect(getSetting(key: 'reminders'), 'on');

    await tester.go('done-Vệ sinh');
    await tester.fill('field-cost', '300.000');
    await tester.go('add-expense');
    await tester.go('save');
    expect(find.text('300.000 ₫'), findsOneWidget);
    expect(find.textContaining('Mỗi 6 tháng'), findsOneWidget);
    final summary = monthSummary(month: todayIso().substring(0, 7));
    expect(summary.expense, 300000);

    await tester.back();
    await tester.back();
    expect(listTasks().single.nextOn!.compareTo(todayIso()), greaterThan(0));
    expect(fakeNotifier.scheduled.map((n) => n.title), ['Bảo trì: Vệ sinh']);
    expect(fakeNotifier.scheduled.single.at.hour, 9);
  });

  testWidgets('việc đến hạn hiện trên màn hình chính', (tester) async {
    saveTask(
      task: MaintenanceTask(
        id: '',
        name: 'Thay lõi lọc',
        everyMonths: 3,
        nextOn: daysAgo(2),
        note: '',
      ),
    );
    await tester.startApp();
    expect(find.text('Sắp tới'), findsOneWidget);
    expect(find.textContaining('Quá hạn 2 ngày'), findsOneWidget);
    await tester.go('reminder-Thay lõi lọc');
    expect(keyed('done-Thay lõi lọc'), findsOneWidget);
  });

  testWidgets('từ chối quyền thông báo thì ứng dụng vẫn chạy', (tester) async {
    await tester.startApp();
    fakeNotifier.granted = false;
    await tester.go('settings');
    await tester.go('reminders');
    expect(find.textContaining('đang chặn thông báo'), findsOneWidget);
    expect(getSetting(key: 'reminders'), 'off');
  });

  testWidgets('ghi thu chi, danh mục riêng và xuất CSV', (tester) async {
    await tester.openTool('expenses');
    expect(find.text('Chưa có khoản nào trong tháng này.'), findsOneWidget);
    await tester.go('categories');
    await tester.go('add-category');
    await tester.fill('field-name', 'Thú cưng');
    await tester.go('save');
    await tester.back();

    await tester.go('add');
    await tester.go('save');
    expect(find.text('Cần nhập mục này'), findsWidgets);
    await tester.fill('field-amount', '50.000,5');
    await tester.go('save');
    expect(find.textContaining('Số không hợp lệ'), findsWidgets);
    await tester.fill('field-amount', '50.000');
    await tester.tap(keyed('pick-category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thú cưng').last);
    await tester.pumpAndSettle();
    await tester.fill('field-note', 'cát mèo');
    await tester.go('save');
    expect(tester.result, '50.000 ₫');
    await tester.go('export');
    expect(utf8.decode(fakeFiles.bytes!), contains('Thú cưng,-50000,cát mèo'));
  });

  testWidgets('sao lưu, xóa sạch rồi khôi phục', (tester) async {
    addMeter();
    await tester.startApp();
    await tester.go('settings');

    // Argon2 chạy ở luồng nền của Rust, nên phải chờ bằng thời gian thật.
    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(finder, findsOneWidget);
    }

    await tester.go('backup-export');
    await tester.fill('field-password', 'ngắn');
    await tester.tap(keyed('password-ok'));
    await tester.pumpAndSettle();
    expect(find.text('Mật khẩu cần ít nhất 8 ký tự'), findsOneWidget);
    await tester.fill('field-password', 'mật khẩu dài');
    await tester.fill('field-repeat', 'mật khẩu dài');
    await tester.tap(keyed('password-ok'));
    await waitFor(find.text('Đã sao lưu'));
    expect(fakeFiles.name, endsWith('.aiobak'));

    await tester.tap(keyed('erase'));
    await tester.pumpAndSettle();
    await tester.tap(keyed('confirm'));
    await waitFor(find.text('Đã xóa toàn bộ dữ liệu'));
    expect(listMeters(utility: Utility.electricity), isEmpty);

    Future<void> restore(String password) async {
      await tester.tap(keyed('backup-import'));
      await tester.pumpAndSettle();
      await tester.fill('field-password', password);
      await tester.tap(keyed('password-ok'));
      await tester.pumpAndSettle();
      await tester.tap(keyed('confirm'));
    }

    await restore('sai mật khẩu');
    await waitFor(find.textContaining('Sai mật khẩu'));
    await restore('mật khẩu dài');
    await waitFor(find.text('Đã khôi phục dữ liệu'));
    expect(listMeters(utility: Utility.electricity).single.meter.name, 'Nhà');
  });
}
