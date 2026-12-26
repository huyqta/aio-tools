import 'dart:convert';

import 'package:aio/bridge/api/store.dart';
import 'package:aio/bridge/third_party/aio_store/records.dart';
import 'package:aio/design/formats.dart';
import 'package:aio/shell/app_lock.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

import 'support/core.dart';

/// Ảnh PNG 1×1.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

String _day(int fromNow) {
  final now = DateTime.now();
  return isoDate(DateTime(now.year, now.month, now.day + fromNow));
}

void main() {
  setUpAll(loadCore);
  useFreshStore();

  testWidgets('hạn mức hiện ở sổ thu chi và báo khi vượt', (tester) async {
    await tester.openTool('expenses');
    await tester.go('categories');
    await tester.go('category-food');
    await tester.fill('field-amount', '100.000');
    await tester.go('save');
    expect(find.text('Hạn mức mỗi tháng: 100.000 ₫'), findsOneWidget);
    await tester.back();
    expect(find.text('Còn 100.000 ₫ trong hạn mức 100.000 ₫'), findsOneWidget);
    await tester.go('add');
    await tester.fill('field-amount', '130.000');
    await tester.go('save');
    expect(find.text('Vượt 30.000 ₫ so với hạn mức 100.000 ₫'), findsOneWidget);
  });

  testWidgets('khoản định kỳ chỉ vào sổ khi người dùng xác nhận', (
    tester,
  ) async {
    await tester.openTool('recurring');
    await tester.go('add');
    await tester.fill('field-note', 'Internet');
    await tester.fill('field-amount', '250.000');
    await tester.go('save');
    await tester.go('notify-later');
    String month() => _day(0).substring(0, 7);
    expect(monthSummary(month: month()).transactions, isEmpty);
    expect(tester.result, '250.000 ₫');
    await tester.go('record-Internet');
    expect(monthSummary(month: month()).expense, 250000);
    expect(keyed('record-Internet'), findsNothing);
  });

  testWidgets('xe: đổ xăng, mức tiêu hao và số km sai', (tester) async {
    await tester.openTool('vehicles');
    await tester.go('add');
    await tester.fill('field-name', 'Vision');
    await tester.go('save');
    await tester.go('vehicle-Vision');

    Future<void> fill(String km, String liters) async {
      await tester.go('add-fuel');
      await tester.fill('field-odometer', km);
      await tester.fill('field-quantity', liters);
      await tester.fill('field-cost', '80.000');
    }

    await fill('1.000', '4');
    await tester.go('save');
    expect(find.textContaining('Cần hai lần đổ đầy'), findsOneWidget);
    await fill('1.200', '4,5');
    await tester.go('add-expense');
    await tester.go('save');
    expect(tester.result, '2,25 L/100 km');
    expect(monthSummary(month: _day(0).substring(0, 7)).expense, 80000);

    final id = listVehicles().single.vehicle.id;
    saveFuel(
      log: FuelLog(
        id: '',
        vehicleId: id,
        filledOn: _day(-10),
        odometer: 900,
        quantity: '3',
        cost: 0,
        isFull: false,
      ),
      addExpense: false,
      today: _day(0),
    );
    await fill('800', '1');
    await tester.go('save');
    expect(find.textContaining('Số km không khớp'), findsWidgets);
  });

  testWidgets('thực phẩm: nhắc hạn, đánh dấu và hoàn tác', (tester) async {
    saveFood(
      item: FoodItem(
        id: '',
        name: 'Sữa',
        place: FoodPlace.fridge,
        quantity: '1 hộp',
        expiresOn: _day(1),
      ),
    );
    await tester.startApp();
    expect(find.text('Sắp hết hạn: Sữa'), findsOneWidget);
    await tester.go('reminder-Sữa');
    await tester.go('wasted-Sữa');
    expect(keyed('food-Sữa'), findsNothing);
    expect(listFood(today: _day(0)).wasted, 1);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(keyed('food-Sữa'), findsOneWidget);
    await tester.go('add');
    await tester.fill('field-name', 'Trứng');
    await tester.go('save');
    expect(find.text('Cần nhập mục này'), findsWidgets);
  });

  testWidgets('danh sách mua sắm', (tester) async {
    await tester.openTool('shopping');
    for (final name in ['Gạo', 'Trứng']) {
      await tester.fill('field-name', name);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Gạo'));
    await tester.pumpAndSettle();
    await tester.go('clear-bought');
    expect(listShopping().single.name, 'Trứng');
  });

  testWidgets('các phép tính mua sắm và nấu ăn', (tester) async {
    await tester.openTool('discount');
    await tester.fill('field-price', '500.000');
    await tester.fill('field-percent', '20');
    await tester.fill('field-extra_percent', '10');
    expect(tester.result, '360.000 ₫');
    await tester.openTool('split_bill');
    await tester.fill('field-total', '1.000.000');
    await tester.fill('field-people', '3');
    expect(tester.result, '334.000 ₫');
    await tester.openTool('trip_cost');
    await tester.fill('field-distance', '300');
    await tester.fill('field-per_100km', '7');
    await tester.fill('field-fuel_price', '20.000');
    expect(tester.result, '420.000 ₫');
    await tester.openTool('recipe');
    await tester.fill('field-text', '1/2 thìa muối\nTiêu');
    expect(tester.result, '0,75 thìa muối\nTiêu');
  });

  testWidgets('công cụ văn bản và dữ liệu', (tester) async {
    await tester.openTool('text');
    await tester.fill('field-text', 'Xin chào\nbạn');
    expect(
      find.text('3 từ, 11 ký tự (10 không tính khoảng trắng), 2 dòng'),
      findsOneWidget,
    );
    await tester.go('operation-removeAccents');
    expect(tester.result, 'Xin chao\nban');
    await tester.openTool('json');
    await tester.fill('field-text', '{"a":[1,2]}');
    expect(tester.result, '{\n  "a": [\n    1,\n    2\n  ]\n}');
    await tester.fill('field-text', '{\n"a":}');
    expect(find.text('JSON sai ở dòng 2, cột 5'), findsOneWidget);
    await tester.openTool('base64');
    await tester.fill('field-text', 'AIO');
    expect(tester.result, 'QUlP');
    await tester.openTool('hash');
    await tester.fill('field-text', 'abc');
    expect(tester.result, startsWith('ba7816bf'));
    await tester.openTool('timestamp');
    await tester.fill('field-text', '1700000000');
    expect(find.text('2023-11-14T22:13:20.000Z'), findsOneWidget);
    await tester.openTool('password');
    final first = tester.result;
    expect(first, hasLength(16));
    await tester.go('again');
    expect(tester.result, isNot(first));
    await tester.openTool('uuid');
    expect(tester.result, hasLength(36));
  });

  testWidgets('ảnh hóa đơn chỉ được lưu cùng khoản chi', (tester) async {
    fakeImages.next = _pixel;
    await tester.openTool('expenses');
    await tester.go('add');
    await tester.fill('field-amount', '50.000');
    await tester.fill('field-note', 'Chợ');
    await tester.go('photo-camera');
    expect(find.byTooltip('Bỏ ảnh này'), findsOneWidget);
    await tester.go('save');
    final id = monthSummary(month: _day(0).substring(0, 7))
        .transactions
        .single
        .id;
    expect(listPhotos(ownerId: id), hasLength(1));

    await tester.go('transaction-Chợ');
    await tester.ensureVisible(find.byTooltip('Bỏ ảnh này'));
    await tester.tap(find.byTooltip('Bỏ ảnh này'));
    await tester.pumpAndSettle();
    expect(listPhotos(ownerId: id), hasLength(1));
    await tester.go('save');
    expect(listPhotos(ownerId: id), isEmpty);
  });

  testWidgets('nén ảnh và lưu theo định dạng đã chọn', (tester) async {
    fakeImages.next = _pixel;
    await tester.openTool('image');
    await tester.go('choose-image');
    expect(fakeImages.lastSide, 1600);
    await tester.go('pick-format');
    await tester.tap(find.text('WEBP').last);
    await tester.pumpAndSettle();
    await tester.go('save-image');
    expect(fakeFiles.name, endsWith('.webp'));
  });

  testWidgets('khóa ứng dụng', (tester) async {
    await tester.startApp();
    await tester.go('settings');
    fakeAuthenticator.available = false;
    await tester.go('app-lock');
    expect(lockEnabled, isFalse);
    fakeAuthenticator.available = true;
    fakeAuthenticator.accepts = false;
    await tester.go('app-lock');
    expect(lockEnabled, isFalse);
    fakeAuthenticator.accepts = true;
    await tester.go('app-lock');
    expect(lockEnabled, isTrue);

    // Mở lại ứng dụng: sai vân tay thì vẫn che, đúng mới vào được.
    fakeAuthenticator.accepts = false;
    await tester.startApp();
    expect(keyed('unlock'), findsOneWidget);
    expect(keyed('search'), findsNothing);
    fakeAuthenticator.accepts = true;
    await tester.go('unlock');
    expect(keyed('search'), findsOneWidget);

    // Máy đã bỏ khóa màn hình thì không nhốt người dùng ở ngoài.
    fakeAuthenticator.available = false;
    await tester.startApp();
    expect(keyed('search'), findsOneWidget);
  });

  testWidgets('các màn hình có dữ liệu không vỡ ở 320dp, chữ 200%', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    setBudget(categoryId: 'home', amount: 1000000);
    saveRecurring(
      recurring: const Recurring(
        id: '',
        isIncome: false,
        amount: 12500000,
        categoryId: 'home',
        note: 'Tiền thuê căn hộ',
        startOn: '',
        everyMonths: 1,
        handled: 0,
      ),
      nextOn: _day(0),
    );
    saveFood(
      item: FoodItem(
        id: '',
        name: 'Thịt bò xay cấp đông',
        place: FoodPlace.freezer,
        quantity: '500 g',
        expiresOn: _day(-1),
      ),
    );
    final vehicle = saveVehicle(
      vehicle: Vehicle(
        id: '',
        assetId: '',
        plate: '59A1-234.56',
        energy: VehicleEnergy.petrol,
        inspectionUntil: _day(5),
      ),
      name: 'Xe máy đi làm',
    );
    for (final (km, day) in [(1000, -9), (1200, -1)]) {
      saveFuel(
        log: FuelLog(
          id: '',
          vehicleId: vehicle,
          filledOn: _day(day),
          odometer: km,
          quantity: '4.5',
          cost: 95000,
          isFull: true,
        ),
        addExpense: true,
        today: _day(0),
      );
    }
    await tester.startApp();
    await tester.go('reminder-Xe máy đi làm');
    expect(tester.takeException(), isNull);
    for (final id in ['expenses', 'recurring', 'food']) {
      await tester.openTool(id);
      expect(tester.takeException(), isNull, reason: id);
    }
    await tester.openTool('vehicles');
    await tester.go('vehicle-Xe máy đi làm');
    await tester.go('fuel-1200');
    expect(tester.takeException(), isNull);
  });
}
