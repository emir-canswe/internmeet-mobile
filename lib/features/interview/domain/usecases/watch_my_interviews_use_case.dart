import '../entities/interview.dart';
import '../repositories/interview_repository.dart';

/// Öğrencinin mülakatları (FR-INT-03).
class WatchMyInterviewsUseCase {
  const WatchMyInterviewsUseCase(this._repository);
  final InterviewRepository _repository;

  Stream<List<Interview>> call(String studentId) => _repository.watchOfStudent(studentId);
}
