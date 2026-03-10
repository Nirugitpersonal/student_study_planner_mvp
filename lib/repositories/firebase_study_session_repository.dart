import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/study_session.dart';
import '../services/firestore_paths.dart';
import 'study_session_repository.dart';

class FirebaseStudySessionRepository implements StudySessionRepository {
  FirebaseStudySessionRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<StudySession>> watchSessions(String userId) {
    return _firestore
        .collection(FirestorePaths.studySessions(userId))
        .orderBy('scheduledAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => StudySession.fromMap(doc.id, doc.data())).toList());
  }

  @override
  Future<List<StudySession>> fetchSessions(String userId) async {
    final snapshot = await _firestore.collection(FirestorePaths.studySessions(userId)).get();
    return snapshot.docs.map((doc) => StudySession.fromMap(doc.id, doc.data())).toList();
  }

  @override
  Future<void> replaceSessions(String userId, List<StudySession> sessions) async {
    final batch = _firestore.batch();
    final collection = _firestore.collection(FirestorePaths.studySessions(userId));
    final existing = await collection.get();

    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }

    for (final session in sessions) {
      batch.set(collection.doc(session.id), session.toMap());
    }

    await batch.commit();
  }
}
