import 'package:material_ui/material_ui.dart';

import 'bridge/frb_generated.dart';
import 'shell/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await RustLib.init();
  } catch (error, stack) {
    // Không có core thì không công cụ nào chạy được: báo rõ thay vì màn hình trắng.
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
    runApp(const StartupErrorApp());
    return;
  }
  runApp(const AioApp());
}
