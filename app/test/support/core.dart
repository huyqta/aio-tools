import 'dart:io';

import 'package:aio/bridge/frb_generated.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';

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
  return RustLib.init(externalLibrary: ExternalLibrary.open(path));
}
