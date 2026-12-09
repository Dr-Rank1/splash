import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/game_models.dart';

/// Opt-in local reminders (daily play + streak-at-risk). No-ops safely in tests.
class NotificationScheduler {
  NotificationScheduler._();
  static final NotificationScheduler instance = NotificationScheduler._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _tzReady = false;

  static const _dailyId = 4101;
  static const _streakId = 4102;
  static const _channelId = 'splash_retention';
  static const _channelName = 'Splash reminders';

  Future<void> ensureInitialized() async {
    if (_ready || kIsWeb) return;
    try {
      if (!_tzReady) {
        tzdata.initializeTimeZones();
        tz.setLocalLocation(tz.local);
        _tzReady = true;
      }
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        settings: const InitializationSettings(android: android, iOS: ios),
      );
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          importance: Importance.defaultImportance,
        ),
      );
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  /// Requests Android 13+ POST_NOTIFICATIONS when enabling. Returns false if denied.
  Future<bool> requestPermissionIfNeeded() async {
    await ensureInitialized();
    if (!_ready || kIsWeb) return false;
    try {
      if (Platform.isAndroid) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await android?.requestNotificationsPermission();
        return granted ?? false;
      }
      if (Platform.isIOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> syncFromProgress(
    PlayerProgress progress, {
    required String dailyTitle,
    required String dailyBody,
    required String streakTitle,
    required String streakBody,
  }) async {
    await ensureInitialized();
    if (!_ready || kIsWeb) return;
    await cancelScheduled();
    if (!progress.notificationsEnabled) return;

    final hour = progress.notificationHour.clamp(0, 23);
    final minute = progress.notificationMinute.clamp(0, 59);

    await _zonedDaily(
      id: _dailyId,
      title: dailyTitle,
      body: dailyBody,
      hour: hour,
      minute: minute,
    );

    var streakHour = hour - 2;
    final streakMinute = minute;
    if (streakHour < 0) {
      streakHour += 24;
    }
    await _zonedDaily(
      id: _streakId,
      title: streakTitle,
      body: streakBody,
      hour: streakHour,
      minute: streakMinute,
    );
  }

  Future<void> cancelScheduled() async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: _dailyId);
      await _plugin.cancel(id: _streakId);
    } catch (_) {}
  }

  Future<void> _zonedDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var when = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (!when.isAfter(now)) {
        when = when.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: when,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: 'Opt-in Splash! play reminders',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Scheduling can fail on desktop / missing TZ data — stay silent.
    }
  }
}
