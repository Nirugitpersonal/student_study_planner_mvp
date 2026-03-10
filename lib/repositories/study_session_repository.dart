import '../models/study_session.dart';

abstract class StudySessionRepository {
  Stream<List<StudySession>> watchSessions(String userId);
  Future<void> replaceSessions(String userId, List<StudySession> sessions);
  Future<List<StudySession>> fetchSessions(String userId);
}
