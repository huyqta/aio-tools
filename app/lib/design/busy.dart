import 'package:material_ui/material_ui.dart';

import '../bridge/third_party/aio_app/model.dart';
import 'errors.dart';
import 'formats.dart';

/// Việc chạy nền: có thanh tiến trình, và lỗi luôn được báo cho người dùng.
mixin BusyState<T extends StatefulWidget> on State<T> {
  bool busy = false;

  /// Trả về `false` nếu có lỗi. [failed] thay cho câu báo lỗi chung.
  Future<bool> run(Future<void> Function() work, {String? failed}) async {
    final l10n = context.l10n;
    setState(() => busy = true);
    String? problem;
    try {
      await work();
    } on AppError catch (e) {
      problem = errorText(l10n, e.code);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'aio'),
      );
      problem = failed ?? l10n.errInvalidFormat;
    }
    if (!mounted) return false;
    setState(() => busy = false);
    if (problem != null) showMessage(context, problem);
    return problem == null;
  }
}
