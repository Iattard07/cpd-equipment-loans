import 'package:equipment_loan_v1_starter_app/model/loan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

final notifications = FlutterLocalNotificationsPlugin();
const demoReminder = false;

Future<void> setupReminders() async {
  const settings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestSoundPermission: false,
      requestBadgePermission: false,
    ),
  );
  await notifications.initialize(settings: settings);
}

DateTime reminderTime(Loan loan) {
  if (demoReminder) return DateTime.now().add(const Duration(seconds: 30));
  return loan.dueDateTime.subtract(const Duration(hours: 1));
}

Future<String?> setReminder(Loan loan, String name) async {
  final android = notifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  final ios = notifications
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  bool exact = true;
  if (android != null) {
    final allowed = await android.requestNotificationsPermission();
    if (allowed == false) return 'Notifications are off. No reminder set.';
    if (await android.canScheduleExactNotifications() == false) {
      exact = await android.requestExactAlarmsPermission() == true;
    }
  }
  if (ios != null) {
    final allowed = await ios.requestPermissions(alert: true, sound: true);
    if (allowed == false) return 'Notifications are off. No reminder set.';
  }

  const details = NotificationDetails(
    android: AndroidNotificationDetails(
      'loan_reminders',
      'Loan reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  await notifications.zonedSchedule(
    id: loan.reminderId,
    title: 'Equipment due soon',
    body: demoReminder ? 'Reminder for $name' : '$name is due in one hour.',
    scheduledDate: tz.TZDateTime.from(reminderTime(loan), tz.UTC),
    notificationDetails: details,
    androidScheduleMode: exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle,
  );
  if (!exact) return 'Exact alarms are off. The reminder might arrive late.';
  return null;
}
