import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../bridge/api/store.dart' as store;
import '../bridge/third_party/aio_app/model.dart';
import '../design/formats.dart';
import '../platform/authenticator.dart';

const lockSetting = 'app_lock';

/// Rời ứng dụng một lát, như chuyển sang chụp ảnh hóa đơn, thì không phải mở khóa lại.
const lockGrace = Duration(seconds: 30);

bool get lockEnabled {
  try {
    return store.getSetting(key: lockSetting) == 'on';
  } on AppError {
    return false;
  }
}

/// Trạng thái khóa. Được đăng ký trước Navigator, để nút quay lại không điều khiển được
/// các màn hình đang bị che.
class AppLock extends ChangeNotifier with WidgetsBindingObserver {
  AppLock() {
    WidgetsBinding.instance.addObserver(this);
  }

  bool locked = lockEnabled;
  DateTime? _leftAt;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _leftAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final leftAt = _leftAt;
      _leftAt = null;
      if (leftAt == null || locked || !lockEnabled) return;
      final away = DateTime.now().difference(leftAt);
      // Âm nghĩa là đồng hồ bị chỉnh lùi, nên cũng khóa.
      if (away >= lockGrace || away.isNegative) {
        FocusManager.instance.primaryFocus?.unfocus();
        locked = true;
        notifyListeners();
      }
    }
  }

  @override
  Future<bool> didPopRoute() async {
    if (locked) await SystemNavigator.pop();
    return locked;
  }

  void unlock() {
    locked = false;
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// Che toàn bộ ứng dụng khi đang khóa; các màn hình bên dưới giữ nguyên nội dung đang nhập.
class LockGate extends StatelessWidget {
  const LockGate({super.key, required this.lock, required this.child});

  final AppLock lock;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: lock,
    builder: (context, child) => Stack(
      children: [
        Offstage(offstage: lock.locked, child: child),
        if (lock.locked) _LockPage(onUnlocked: lock.unlock),
      ],
    ),
    child: child,
  );
}

class _LockPage extends StatefulWidget {
  const _LockPage({required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  State<_LockPage> createState() => _LockPageState();
}

class _LockPageState extends State<_LockPage> {
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
  }

  Future<void> _ask() async {
    if (_asking || !mounted) return;
    _asking = true;
    // Máy đã bỏ khóa màn hình thì không còn gì để hỏi; giữ khóa sẽ làm mất dữ liệu vĩnh viễn.
    final open =
        !await authenticator.isAvailable() ||
        (mounted && await authenticator.authenticate(context.l10n));
    _asking = false;
    if (open && mounted) widget.onUnlocked();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          const Icon(Icons.lock_outline, size: 48),
          Text(
            context.l10n.lockTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          FilledButton(
            key: const ValueKey('unlock'),
            onPressed: _ask,
            child: Text(context.l10n.lockOpen),
          ),
        ],
      ),
    ),
  );
}
