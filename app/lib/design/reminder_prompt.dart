import 'package:material_ui/material_ui.dart';

import '../bridge/api/store.dart' as store;
import '../platform/notifier.dart';
import 'errors.dart';
import 'formats.dart';

/// Hỏi bật thông báo vào đúng lúc người dùng vừa tạo thứ cần nhắc, và chỉ hỏi một lần.
Future<void> offerReminders(BuildContext context) async {
  if (store.getSetting(key: remindersSetting) != null) return;
  final l10n = context.l10n;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.notifyTitle),
      content: Text(l10n.notifyBody),
      actions: [
        TextButton(
          key: const ValueKey('notify-later'),
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.notifyLater),
        ),
        FilledButton(
          key: const ValueKey('notify-enable'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.notifyEnable),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  await setReminders(context, yes ?? false);
}

/// Trả về trạng thái thật sau khi hỏi quyền của hệ điều hành.
Future<bool> setReminders(BuildContext context, bool enabled) async {
  final l10n = context.l10n;
  final granted = enabled && await notifier.requestPermission();
  if (!context.mounted) return granted;
  attempt(
    context,
    () =>
        store.setSetting(key: remindersSetting, value: granted ? 'on' : 'off'),
  );
  if (enabled && !granted) showMessage(context, l10n.settingsRemindersDenied);
  await syncReminders(l10n);
  return granted;
}
