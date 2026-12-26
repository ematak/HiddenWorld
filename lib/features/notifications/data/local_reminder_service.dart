import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/reminder_plan.dart';
import 'reminder_service.dart';

/// Reminders planned on the phone with flutter_local_notifications: no
/// server, and they survive a restart.
class LocalReminderService implements ReminderService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<bool>? _ready;

  static const _channel = AndroidNotificationDetails(
    'reminders',
    'Hatırlatmalar',
    channelDescription: 'Günlük hediye ve oyuna davet hatırlatmaları',
    icon: 'ic_notification',
    color: Color(0xFFE08A1E),
    styleInformation: BigTextStyleInformation(''),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<bool> _init() => _ready ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          // Permission is asked later, by askPermission, never at start.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      )
      // On iOS initialize answers whether it was granted permission, and
      // it asks for none here, so it always answers false: only a failure
      // means the plugin is not ready.
      .then(
        (_) => true,
        onError: (Object error) {
          debugPrint('Notifications not ready: $error');
          return false;
        },
      );

  @override
  Future<bool> allowed() async {
    if (!await _init()) return false;
    final ios = _ios;
    if (ios != null) {
      return (await ios.checkPermissions())?.isEnabled ?? false;
    }
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> askPermission() async {
    if (!await _init()) return false;
    final ios = _ios;
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> replan(List<PlannedReminder> plan) async {
    if (!await _init()) return;
    await _plugin.cancelAll();
    for (final reminder in plan) {
      try {
        await _plugin.zonedSchedule(
          id: reminder.id,
          // An instant: the plan is already in the player's local time.
          scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
          notificationDetails: const NotificationDetails(
            android: _channel,
            iOS: DarwinNotificationDetails(),
          ),
          // A few minutes late is fine; exact alarms need a permission.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: reminder.title,
          body: reminder.body,
        );
      } on Exception catch (error) {
        debugPrint('Reminder ${reminder.id} not planned: $error');
      }
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!await _init()) return;
    await _plugin.cancelAll();
  }
}
