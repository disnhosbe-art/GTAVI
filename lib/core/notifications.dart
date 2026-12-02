import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppNotifications {
  AppNotifications._();
  static final instance = AppNotifications._();

  final _plugin = FlutterLocalNotificationsPlugin();
  static const _key = 'notifications_enabled';

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
  }

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  /// Kayt-lb l-permission, o ila t9bblha kay-sjjel true.
  Future<bool> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    if (!value) {
      await prefs.setBool(_key, false);
      await _plugin.cancelAll();
      return false;
    }

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    final granted = (await android?.requestNotificationsPermission()) ??
        (await ios?.requestPermissions(alert: true, badge: true, sound: true)) ??
        false;

    await prefs.setBool(_key, granted);
    if (granted) await showTest();
    return granted;
  }

  Future<void> showTest() => _plugin.show(
    1,
    'GTA VI Companion',
    'Notifications are on!',
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'general',
        'General',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
  );
}