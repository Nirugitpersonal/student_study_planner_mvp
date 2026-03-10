import '../models/assignment.dart';

abstract class AssignmentRepository {
  Stream<List<Assignment>> watchAssignments(String userId);
  Future<void> saveAssignment(String userId, Assignment assignment);
  Future<void> deleteAssignment(String userId, String assignmentId);
  Future<List<Assignment>> fetchAssignments(String userId);
}
