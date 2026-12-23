import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:sante_faso/core/logging/safe_logger.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationPermissionStatus {
  const NotificationPermissionStatus({
    required this.notificationsEnabled,
    required this.exactAlarmsAllowed,
  });

  final bool notificationsEnabled;
  final bool exactAlarmsAllowed;

  bool get isFullyOperational => notificationsEnabled && exactAlarmsAllowed;
}

class ScheduledReminderPayload {
  const ScheduledReminderPayload({
    required this.notificationId,
    required this.scheduledAt,
    required this.payload,
  });

  final int notificationId;
  final DateTime scheduledAt;
  final String payload;
}

/// Abstraction du moteur de notifications locales.
/// RÈGLE STRICTE : jamais de nom de médicament, de dosage ni de pathologie dans
/// le texte visible sur l'écran verrouillé.
abstract interface class NotificationService {
  Future<void> initialize();
  Future<String> getLocalTimezoneId();
  Future<NotificationPermissionStatus> checkPermissions();
  Future<NotificationPermissionStatus> requestPermissions();
  Future<bool> sendTestNotification();
  Future<void> syncScheduledReminders(
    List<ScheduledReminderPayload> reminders,
  );
  Future<void> cancelAll();
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String reminderChannelId = 'sante_faso_reminders_v1';
  static const String reminderChannelName = 'Rappels de prise';
  static const String reminderChannelDescription =
      'Rappels discrets pour vos prises de médicaments.';

  static const String genericLockscreenTitle = 'SANTÉ+ FASO';
  static const String genericLockscreenBody =
      'Il est l\'heure de votre prise prévue. Ouvrez l\'application pour voir les détails.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  String _timezoneId = 'Africa/Ouagadougou';

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    await _refreshTimezone();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    );

    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
      SafeLogger.info('notifications', 'initialized');
    } catch (e) {
      SafeLogger.error('notifications', 'init_failed', e);
    }
  }

  Future<void> _refreshTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      _timezoneId = info.identifier;
      tz.setLocalLocation(tz.getLocation(_timezoneId));
    } catch (_) {
      _timezoneId = 'Africa/Ouagadougou';
      try {
        tz.setLocalLocation(tz.getLocation(_timezoneId));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
        _timezoneId = 'UTC';
      }
    }
  }

  @override
  Future<String> getLocalTimezoneId() async {
    await _refreshTimezone();
    return _timezoneId;
  }

  @override
  Future<NotificationPermissionStatus> checkPermissions() async {
    await initialize();
    if (Platform.isAndroid) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) {
        return const NotificationPermissionStatus(
          notificationsEnabled: false,
          exactAlarmsAllowed: false,
        );
      }
      final enabled = await android.areNotificationsEnabled() ?? true;
      final exact = await android.canScheduleExactNotifications() ?? true;
      return NotificationPermissionStatus(
        notificationsEnabled: enabled,
        exactAlarmsAllowed: exact,
      );
    }
    return const NotificationPermissionStatus(
      notificationsEnabled: true,
      exactAlarmsAllowed: true,
    );
  }

  @override
  Future<NotificationPermissionStatus> requestPermissions() async {
    await initialize();
    if (Platform.isAndroid) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        await android.requestNotificationsPermission();
        final exactAllowed =
            await android.canScheduleExactNotifications() ?? false;
        if (!exactAllowed) {
          await android.requestExactAlarmsPermission();
        }
      }
      return checkPermissions();
    }
    if (Platform.isIOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final granted =
          await ios?.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
      return NotificationPermissionStatus(
        notificationsEnabled: granted,
        exactAlarmsAllowed: granted,
      );
    }
    return const NotificationPermissionStatus(
      notificationsEnabled: true,
      exactAlarmsAllowed: true,
    );
  }

  NotificationDetails _privateNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        reminderChannelId,
        reminderChannelName,
        channelDescription: reminderChannelDescription,
        importance: Importance.max,
        priority: Priority.high,
        visibility: NotificationVisibility.private,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
      ),
    );
  }

  @override
  Future<bool> sendTestNotification() async {
    await initialize();
    final status = await checkPermissions();
    if (!status.notificationsEnabled) return false;
    try {
      await _plugin.show(
        id: 999001,
        title: genericLockscreenTitle,
        body:
            'Test réussi : vos rappels discrets fonctionnent sur ce téléphone.',
        notificationDetails: _privateNotificationDetails(),
        payload: 'test',
      );
      SafeLogger.info('notifications', 'test_sent');
      return true;
    } catch (e) {
      SafeLogger.error('notifications', 'test_failed', e);
      return false;
    }
  }

  @override
  Future<void> syncScheduledReminders(
    List<ScheduledReminderPayload> reminders,
  ) async {
    await initialize();
    await _refreshTimezone();
    final perms = await checkPermissions();
    if (!perms.notificationsEnabled) {
      SafeLogger.warn('notifications', 'sync_skipped_permission_denied');
      return;
    }

    try {
      await _plugin.cancelAllPendingNotifications();
    } catch (_) {
      await _plugin.cancelAll();
    }

    final scheduleMode = perms.exactAlarmsAllowed
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final now = tz.TZDateTime.now(tz.local);
    // Limite raisonnable (64 rappels glissants max pour respecter les quotas OS)
    final upcoming = reminders
        .where((r) => r.scheduledAt.isAfter(now))
        .take(64);

    for (final item in upcoming) {
      final tzDate = tz.TZDateTime.from(item.scheduledAt, tz.local);
      if (!tzDate.isAfter(now)) continue;
      try {
        await _plugin.zonedSchedule(
          id: item.notificationId,
          title: genericLockscreenTitle,
          body: genericLockscreenBody,
          scheduledDate: tzDate,
          notificationDetails: _privateNotificationDetails(),
          androidScheduleMode: scheduleMode,
          payload: item.payload,
        );
      } catch (e) {
        SafeLogger.error('notifications', 'schedule_item_failed', e);
      }
    }
    SafeLogger.info('notifications', 'sync_completed');
  }

  @override
  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (e) {
      SafeLogger.warn('notifications', 'cancel_all_failed');
    }
  }
}

/// Implémentation silencieuse pour tests unitaires/widgets.
class FakeNotificationService implements NotificationService {
  NotificationPermissionStatus status = const NotificationPermissionStatus(
    notificationsEnabled: true,
    exactAlarmsAllowed: true,
  );
  List<ScheduledReminderPayload> lastSynced = const [];
  int testNotificationCount = 0;
  int cancelAllCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<String> getLocalTimezoneId() async => 'Africa/Ouagadougou';

  @override
  Future<NotificationPermissionStatus> checkPermissions() async => status;

  @override
  Future<NotificationPermissionStatus> requestPermissions() async => status;

  @override
  Future<bool> sendTestNotification() async {
    if (!status.notificationsEnabled) return false;
    testNotificationCount++;
    return true;
  }

  @override
  Future<void> syncScheduledReminders(
    List<ScheduledReminderPayload> reminders,
  ) async {
    lastSynced = List<ScheduledReminderPayload>.unmodifiable(reminders);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    lastSynced = const [];
  }
}
