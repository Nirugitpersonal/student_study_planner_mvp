import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/assignment.dart';
import '../services/firestore_paths.dart';
import 'assignment_repository.dart';

class FirebaseAssignmentRepository implements AssignmentRepository {
  FirebaseAssignmentRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<Assignment>> watchAssignments(String userId) {
    return _firestore
        .collection(FirestorePaths.assignments(userId))
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Assignment.fromMap(doc.id, doc.data())).toList());
  }

  @override
  Future<List<Assignment>> fetchAssignments(String userId) async {
    final snapshot = await _firestore.collection(FirestorePaths.assignments(userId)).get();
    return snapshot.docs.map((doc) => Assignment.fromMap(doc.id, doc.data())).toList();
  }

  @override
  Future<void> saveAssignment(String userId, Assignment assignment) {
    return _firestore.doc(FirestorePaths.assignment(userId, assignment.id)).set(
      assignment.toMap(),
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> deleteAssignment(String userId, String assignmentId) {
    return _firestore.doc(FirestorePaths.assignment(userId, assignmentId)).delete();
  }
}
