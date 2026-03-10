import '../models/exam.dart';

abstract class ExamRepository {
  Stream<List<Exam>> watchExams(String userId);
  Future<void> saveExam(String userId, Exam exam);
  Future<void> deleteExam(String userId, String examId);
  Future<List<Exam>> fetchExams(String userId);
}
