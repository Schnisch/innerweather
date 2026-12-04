import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Lokale Benachrichtigungen: tägliche Erinnerung (ID 1) und jährliche Geburtstage (IDs ab 1000).
class Reminder {
  static const _id = 1;
  static const _birthdayIds = 1000;
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // Berechtigung erst anfragen, wenn die Erinnerung eingeschaltet wird
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
    _ready = true;
  }

  /// Fragt die Benachrichtigungs-Berechtigung an. false = abgelehnt.
  static Future<bool> requestPermission() async {
    await _init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission() ??
        await ios?.requestPermissions(alert: true, sound: true, badge: true);
    return granted ?? true;
  }

  /// Plant (oder ersetzt) die tägliche Erinnerung um [hour]:[minute].
  static Future<void> schedule(int hour, int minute, String title, String body) async {
    await _init();
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: _id,
      scheduledDate: next,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('daily_reminder', 'Daily reminder'),
        iOS: DarwinNotificationDetails(),
      ),
      // shortcut: inexakt (bis ~15 Min. Verzögerung), spart die Exact-Alarm-Berechtigung; bei Bedarf auf exactAllowWhileIdle umstellen.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancel() async {
    await _init();
    await _plugin.cancel(id: _id);
  }

  /// Ersetzt alle Geburtstags-Erinnerungen; jede wiederholt sich jährlich zu Datum und Uhrzeit.
  static Future<void> scheduleBirthdays(List<({DateTime when, String title, String body})> birthdays) async {
    await cancelBirthdays();
    for (final (i, b) in birthdays.indexed) {
      await _plugin.zonedSchedule(
        id: _birthdayIds + i,
        scheduledDate: tz.TZDateTime.from(b.when, tz.local),
        title: b.title,
        body: b.body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('birthdays', 'Geburtstage'),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    }
  }

  /// Entfernt alle geplanten Geburtstags-Erinnerungen (die tägliche Erinnerung bleibt).
  static Future<void> cancelBirthdays() async {
    await _init();
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id >= _birthdayIds) await _plugin.cancel(id: pending.id);
    }
  }
}
