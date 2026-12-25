import 'package:flutter_rust_bridge_hooks/flutter_rust_bridge_hooks.dart';

/// Biên dịch crate aio-ffi cho đúng nền tảng đích mỗi khi Flutter build hoặc test.
void main(List<String> args) async {
  await build(args, (input, output) async {
    await const FlutterRustBridgeNativeAssetsBuilder(
      assetName: 'bridge/frb_generated.io.dart',
      cratePath: '../crates/aio-ffi',
    ).run(input: input, output: output);
  });
}
