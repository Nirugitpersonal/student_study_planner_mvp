class FirestorePaths {
  static String assignments(String userId) => 'users/$userId/assignments';
  static String assignment(String userId, String id) => 'users/$userId/assignments/$id';
  static String exams(String userId) => 'users/$userId/exams';
  static String exam(String userId, String id) => 'users/$userId/exams/$id';
  static String studySessions(String userId) => 'users/$userId/study_sessions';
  static String pomodoroSessions(String userId) => 'users/$userId/pomodoro_sessions';
  static String settings(String userId) => 'users/$userId/settings';
  static String setting(String userId, String id) => 'users/$userId/settings/$id';
}
