import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/exam.dart';
import '../services/firestore_paths.dart';
import 'exam_repository.dart';

class FirebaseExamRepository implements ExamRepository {
  FirebaseExamRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<Exam>> watchExams(String userId) {
    return _firestore
        .collection(FirestorePaths.exams(userId))
        .orderBy('examDate')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Exam.fromMap(doc.id, doc.data())).toList());
  }

  @override
  Future<List<Exam>> fetchExams(String userId) async {
    final snapshot = await _firestore.collection(FirestorePaths.exams(userId)).get();
    return snapshot.docs.map((doc) => Exam.fromMap(doc.id, doc.data())).toList();
  }

  @override
  Future<void> saveExam(String userId, Exam exam) {
    return _firestore.doc(FirestorePaths.exam(userId, exam.id)).set(
      exam.toMap(),
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> deleteExam(String userId, String examId) {
    return _firestore.doc(FirestorePaths.exam(userId, examId)).delete();
  }
}
