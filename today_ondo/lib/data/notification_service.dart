import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hive/hive.dart';
import 'package:timezone/data/latest_10y.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'ai_service.dart';
import 'app_locale.dart';

class NotificationService {
  NotificationService._();

  static final _plugin = FlutterLocalNotificationsPlugin();

  static Box get _box => Hive.box('prefs');

  static bool get isEnabled => _box.get('notif_enabled', defaultValue: false) as bool;
  static int get savedHour => _box.get('notif_hour', defaultValue: 21) as int;
  static int get savedMinute => _box.get('notif_minute', defaultValue: 0) as int;

  static Future<void> init() async {
    tz.initializeTimeZones();
    final tzName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(tzName));

    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(const InitializationSettings(iOS: ios));
    if (isEnabled) await _scheduleAll(savedHour, savedMinute);
  }

  static Future<bool> requestPermission() async {
    return await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true) ??
        false;
  }

  static Future<void> enable(int h, int m) async {
    await _box.put('notif_enabled', true);
    await _box.put('notif_hour', h);
    await _box.put('notif_minute', m);
    await _scheduleAll(h, m);
  }

  static Future<void> disable() async {
    await _box.put('notif_enabled', false);
    await _plugin.cancelAll();
  }

  static Future<void> updateTime(int h, int m) async {
    await _box.put('notif_hour', h);
    await _box.put('notif_minute', m);
    if (isEnabled) await _scheduleAll(h, m);
  }

  static const _ko = [
    '오늘의 온도를 기록해봐요. 나를 아는 작은 습관이 돼요.',
    '지금 이 감정, 잊기 전에 적어봐요.',
    '오늘 하루 어땠어요? 나를 위해 한 줄만 써봐요.',
    '감정을 기록하면 나를 더 잘 알게 돼요.',
    '오늘의 온도는 몇 도인가요? 지금 기록해봐요.',
    '나에게 오늘 어땠는지 물어봐요.',
    '하루가 지나기 전에 오늘을 기록해봐요.',
  ];

  static const _en = [
    "Record today's temperature — a small habit of knowing yourself.",
    "Your current feeling — write it down before it fades.",
    'How was your day? Write just one line for yourself.',
    'Recording emotions helps you understand yourself better.',
    "What's your temperature today? Record it now.",
    'Ask yourself how today went.',
    'Record today before the day is over.',
  ];

  // 7일치 요일별 알림 등록, matchDateTimeComponents.dayOfWeekAndTime으로 매주 반복
  static Future<void> _scheduleAll(int h, int m) async {
    await _plugin.cancelAll();
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      final isSunday = weekday == DateTime.sunday;
      final String body;
      if (isSunday) {
        final quotes = S.isEn ? AiService.sundayQuotesEn : AiService.sundayQuotesKo;
        final weekIndex = DateTime.now().millisecondsSinceEpoch ~/ (7 * 24 * 60 * 60 * 1000);
        body = quotes[weekIndex % quotes.length];
      } else {
        final msgs = S.isEn ? _en : _ko;
        body = msgs[(weekday - 1) % msgs.length];
      }

      await _plugin.zonedSchedule(
        weekday,
        S.isEn ? "Today's Ondo" : '오늘의 온도',
        body,
        _nextWeekdayTime(weekday, h, m),
        const NotificationDetails(
          iOS: DarwinNotificationDetails(presentSound: true),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  static tz.TZDateTime _nextWeekdayTime(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    while (scheduled.weekday != weekday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
