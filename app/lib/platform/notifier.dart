import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../bridge/api/store.dart' as store;
import '../bridge/third_party/aio_app/model.dart';
import '../design/formats.dart';
import '../l10n/app_localizations.dart';

/// Đặt thông báo trên máy. Core quyết định nhắc gì, lớp này chỉ chuyển cho hệ điều hành.
abstract class Notifier {
  Future<bool> requestPermission();

  /// Thay toàn bộ lịch cũ bằng [items].
  Future<void> schedule(List<ScheduledNotice> items, String channelName);
}

class ScheduledNotice {
  const ScheduledNotice(this.title, this.at);

  final String title;
  final DateTime at;
}

class LocalNotifier implements Notifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<bool?>? _ready;

  Future<void> _init() async {
    await (_ready ??= _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    ));
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true) ??
        false;
  }

  @override
  Future<void> schedule(List<ScheduledNotice> items, String channelName) async {
    await _init();
    await _plugin.cancelAllPendingNotifications();
    for (final (id, item) in items.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: item.title,
        // Thời điểm tuyệt đối, nên múi giờ UTC ở đây không làm lệch giờ báo.
        scheduledDate: tz.TZDateTime.from(item.at, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails('reminders', channelName),
          iOS: const DarwinNotificationDetails(),
        ),
        // Nhắc việc nhà không cần đúng từng phút, nên không xin quyền báo thức chính xác.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}

/// Thay được trong test.
Notifier notifier = LocalNotifier();

const remindersSetting = 'reminders';
const _hour = 9;

/// iOS chỉ giữ 64 thông báo đang chờ.
const _maxNotices = 50;

bool get remindersEnabled {
  try {
    return store.getSetting(key: remindersSetting) == 'on';
  } on AppError {
    return false;
  }
}

String reminderTitle(AppLocalizations l10n, Reminder r) => switch (r.kind) {
  ReminderKind.meterReading => l10n.remindMeter(r.title),
  ReminderKind.maintenance => l10n.remindMaintenance(r.title),
  ReminderKind.warrantyEnding => l10n.remindWarranty(r.title),
  ReminderKind.recurringPayment => l10n.remindRecurring(r.title),
  ReminderKind.vehicleInspection => l10n.remindInspection(r.title),
  ReminderKind.vehicleInsurance => l10n.remindInsurance(r.title),
  ReminderKind.foodExpiring => l10n.remindFood(r.title),
};

/// Đặt lại toàn bộ lịch nhắc theo dữ liệu hiện tại.
Future<void> syncReminders(AppLocalizations l10n) async {
  try {
    final now = DateTime.now();
    final items = !remindersEnabled
        ? const <ScheduledNotice>[]
        : store
              .planReminders(today: todayIso())
              .map((r) {
                final day = DateTime.parse(r.notifyOn);
                return ScheduledNotice(
                  reminderTitle(l10n, r),
                  DateTime(day.year, day.month, day.day, _hour),
                );
              })
              .where((n) => n.at.isAfter(now))
              .take(_maxNotices)
              .toList();
    await notifier.schedule(items, l10n.notifyChannel);
  } catch (error, stack) {
    // Không đặt được lịch thì ứng dụng vẫn phải chạy bình thường.
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack, library: 'reminders'),
    );
  }
}
