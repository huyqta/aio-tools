import 'dart:io';

import 'package:aio/bridge/api/store.dart';
import 'package:aio/bridge/frb_generated.dart';
import 'package:aio/l10n/app_localizations.dart';
import 'package:aio/platform/authenticator.dart';
import 'package:aio/platform/files.dart';
import 'package:aio/platform/images.dart';
import 'package:aio/platform/notifier.dart';
import 'package:aio/platform/scanner.dart';
import 'package:aio/shell/app.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Nạp thư viện Rust thật mà `flutter test` vừa biên dịch qua hook/build.dart.
/// App đã đóng gói tự tìm được thư viện; `flutter test` thì cần chỉ đường dẫn.
Future<void> loadCore() {
  final os = Platform.operatingSystem;
  final file = switch (os) {
    'windows' => 'aio_ffi.dll',
    'macos' => 'aio_ffi.framework/aio_ffi',
    _ => 'libaio_ffi.so',
  };
  final path = '${Directory.current.path}/build/native_assets/$os/$file';
  // Chạm trượt phải làm test hỏng, không chỉ in cảnh báo.
  WidgetController.hitTestWarningShouldBeFatal = true;
  return RustLib.init(externalLibrary: ExternalLibrary.open(path));
}

class FakeNotifier implements Notifier {
  bool granted = true;
  List<ScheduledNotice> scheduled = [];

  @override
  Future<bool> requestPermission() async => granted;

  @override
  Future<void> schedule(List<ScheduledNotice> items, String channel) async =>
      scheduled = items;
}

class FakeFiles implements FileAccess {
  String? name;
  Uint8List? bytes;

  @override
  Future<bool> save(String name, Uint8List bytes, String mimeType) async {
    this.name = name;
    this.bytes = bytes;
    return true;
  }

  @override
  Future<Uint8List?> open() async => bytes;

  /// Trả về cho lần chọn file tiếp theo.
  List<PickedFile> next = [];

  @override
  Future<List<PickedFile>> pick(
    List<String> extensions, {
    bool multiple = false,
  }) async => next;
}

class FakeTextScanner implements TextScanner {
  FakeTextScanner(this.lines);

  final List<String>? lines;

  @override
  Future<List<String>?> scan({bool camera = true}) async => lines;
}

class FakeAuthenticator implements Authenticator {
  bool available = true;
  bool accepts = true;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(AppLocalizations l10n) async => accepts;
}

/// Trả lại nguyên ảnh đã đặt sẵn, không qua bộ mã hóa của hệ điều hành.
class FakeImages implements ImageTools {
  Uint8List? next;
  int? lastSide;

  @override
  Future<Uint8List?> pick({required bool camera}) async => next;

  @override
  Future<List<Uint8List>> pickMany() async => [?next, ?next];

  @override
  Future<(int, int)> size(Uint8List image) async => (1, 1);

  @override
  Future<Uint8List> encode(
    Uint8List image, {
    int? longestSide,
    ImageKind kind = ImageKind.jpeg,
    int quality = 80,
  }) async {
    lastSide = longestSide;
    return image;
  }
}

late FakeAuthenticator fakeAuthenticator;
late FakeImages fakeImages;
late FakeNotifier fakeNotifier;
late FakeFiles fakeFiles;

/// SQLite thật trên file tạm mới cho mỗi test; hệ điều hành thì thay bằng bản giả.
void useFreshStore() {
  late Directory directory;
  setUp(() {
    directory = Directory.systemTemp.createTempSync('aio-test');
    openStore(path: '${directory.path}/aio.db');
    notifier = fakeNotifier = FakeNotifier();
    files = fakeFiles = FakeFiles();
    images = fakeImages = FakeImages();
    authenticator = fakeAuthenticator = FakeAuthenticator();
  });
  tearDown(() => directory.deleteSync(recursive: true));
}

Finder keyed(String key) => find.byKey(ValueKey(key));

/// Vùng cuộn của trang trên cùng, không phải vùng cuộn bên trong ô nhập.
Finder get _page => find
    .byWidgetPredicate(
      (w) =>
          w is Scrollable &&
          w.axisDirection == AxisDirection.down &&
          w.restorationId != 'editable',
    )
    .last;

extension Steps on WidgetTester {
  Future<void> startApp([String locale = 'vi']) async {
    await pumpWidget(AioApp(key: UniqueKey(), locale: Locale(locale)));
    await pumpAndSettle();
  }

  /// Cuộn tới rồi chạm.
  Future<void> go(String key) async {
    final target = keyed(key);
    if (target.evaluate().isEmpty) {
      await scrollUntilVisible(target, 150, scrollable: _page);
    }
    await ensureVisible(target);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> fill(String field, String text) async {
    final target = keyed(field);
    if (target.evaluate().isEmpty) {
      await scrollUntilVisible(target, 150, scrollable: _page);
    }
    await enterText(target, text);
    await pumpAndSettle();
  }

  Future<void> openTool(String id, [String locale = 'vi']) async {
    await startApp(locale);
    await scrollUntilVisible(keyed('tool-$id'), 200, scrollable: _page);
    await go('tool-$id');
  }

  String get result => widget<Text>(keyed('result')).data!;

  /// Chạm nút khởi động việc nền của Rust rồi chờ xong. `pumpAndSettle` không chờ được
  /// luồng nền, và thanh tiến trình quay mãi sẽ làm nó hết giờ.
  Future<void> goAndWait(String key) async {
    final target = keyed(key);
    if (target.evaluate().isEmpty) {
      await scrollUntilVisible(target, 150, scrollable: _page);
    }
    await ensureVisible(target);
    await pumpAndSettle();
    await tap(target);
    await settleWork();
  }

  Future<void> settleWork() async {
    await pump();
    for (var i = 0; i < 200; i++) {
      await runAsync(() => Future<void>.delayed(_step));
      await pump();
      if (find.byType(LinearProgressIndicator).evaluate().isEmpty) break;
    }
    await pumpAndSettle();
  }

  static const _step = Duration(milliseconds: 20);

  Future<void> back() async {
    // pageBack() chỉ tìm nút có nhãn tiếng Anh.
    await tap(find.byType(BackButton).last);
    await pumpAndSettle();
  }
}

/// Bọc một màn hình không mở được trong test vì nằm sau camera.
class MaterialAppForTest extends StatelessWidget {
  const MaterialAppForTest({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}
