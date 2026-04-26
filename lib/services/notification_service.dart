import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../config/constants.dart';

// Navigation payload structure
class NotificationPayload {
  final String action; // AppConfig.notifActionCourse or notifActionQuiz
  final String classId;
  final String subjectId;
  final String chapterId;

  const NotificationPayload({
    required this.action,
    required this.classId,
    required this.subjectId,
    required this.chapterId,
  });

  String encode() => '$action|$classId|$subjectId|$chapterId';

  static NotificationPayload? decode(String? raw) {
    if (raw == null) return null;
    final parts = raw.split('|');
    if (parts.length != 4) return null;
    return NotificationPayload(
      action: parts[0],
      classId: parts[1],
      subjectId: parts[2],
      chapterId: parts[3],
    );
  }
}

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _navigationController =
      StreamController<NotificationPayload>.broadcast();

  Stream<NotificationPayload> get navigationStream =>
      _navigationController.stream;

  Future<void> init() async {
    tz.initializeTimeZones();
    final timezoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneName));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onResponse,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundResponse,
    );

    // Create notification channel
    const channel = AndroidNotificationChannel(
      AppConfig.notifChannelId,
      AppConfig.notifChannelName,
      description: 'Rappels pour finir vos quizz',
      importance: Importance.high,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  void _onResponse(NotificationResponse response) {
    final payload = NotificationPayload.decode(response.payload);
    if (payload == null) return;

    // Override action based on which action button was tapped
    final action = response.actionId ?? AppConfig.notifActionQuiz;
    _navigationController.add(NotificationPayload(
      action: action,
      classId: payload.classId,
      subjectId: payload.subjectId,
      chapterId: payload.chapterId,
    ));
  }

  Future<void> scheduleQuizReminder({
    required String classId,
    required String subjectId,
    required String chapterId,
    required String chapterTitle,
    required String subjectLabel,
    required bool isFrench,
  }) async {
    final payload = NotificationPayload(
      action: AppConfig.notifActionQuiz,
      classId: classId,
      subjectId: subjectId,
      chapterId: chapterId,
    ).encode();

    final scheduledTime = tz.TZDateTime.now(tz.local)
        .add(const Duration(hours: AppConfig.quizReminderHours));

    final body = isFrench
        ? 'Tu n\'as pas encore terminé ton quizz sur "$chapterTitle". Continue !'
        : 'You haven\'t finished your quiz on "$chapterTitle". Keep going!';
    final title = isFrench ? 'Quizz en attente 📚' : 'Pending quiz 📚';
    final continueCourse = isFrench ? 'Finir le cours' : 'Finish course';
    final takeQuiz = isFrench ? 'Faire le quizz' : 'Take quiz';

    final androidDetails = AndroidNotificationDetails(
      AppConfig.notifChannelId,
      AppConfig.notifChannelName,
      importance: Importance.high,
      priority: Priority.high,
      actions: [
        AndroidNotificationAction(
          AppConfig.notifActionCourse,
          continueCourse,
          showsUserInterface: true,
        ),
        AndroidNotificationAction(
          AppConfig.notifActionQuiz,
          takeQuiz,
          showsUserInterface: true,
        ),
      ],
    );

    await _plugin.zonedSchedule(
      AppConfig.notifQuizReminderId,
      title,
      body,
      scheduledTime,
      NotificationDetails(android: androidDetails),
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelQuizReminder() =>
      _plugin.cancel(AppConfig.notifQuizReminderId);

  void dispose() => _navigationController.close();
}

// Top-level function required for background notification handling
@pragma('vm:entry-point')
void _onBackgroundResponse(NotificationResponse response) {}
