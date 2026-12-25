import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'bridge/api/store.dart';
import 'bridge/frb_generated.dart';
import 'shell/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await RustLib.init();
    final directory = await getApplicationSupportDirectory();
    openStore(path: '${directory.path}/aio.db');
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
