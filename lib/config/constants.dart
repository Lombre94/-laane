class AppConfig {
  static const String geminiApiKey = 'AIzaSyCbx1JjfAtO_7pcSJIHBhjlowJTbTIGA88';
  static const String geminiModel = 'gemini-2.0-flash';

  static const int maxQuizQuestions = 15;

  // Quizz gateway
  static const int quizInvite1 = 1;
  static const int quizInvite2 = 2;
  static const int quizBlockAfter = 3;

  // SharedPreferences keys
  static const String prefAnonymousId = 'anonymous_id';
  static const String prefQuizCount = 'quiz_count';
  static const String prefClassId = 'class_id';
  static const String prefIsBlocked = 'is_blocked';
  static const String prefIsRegistered = 'is_registered';
  static const String prefActiveSession = 'active_session';

  // Firestore collections
  static const String colUsers = 'users';
  static const String colQuizSessions = 'quiz_sessions';

  // Notifications
  static const int notifQuizReminderId = 1001;
  static const String notifChannelId = 'quiz_reminder';
  static const String notifChannelName = 'Rappels de quizz';
  static const String notifActionCourse = 'action_course';
  static const String notifActionQuiz = 'action_quiz';

  // Quiz reminder delay in hours
  static const int quizReminderHours = 2;
}
