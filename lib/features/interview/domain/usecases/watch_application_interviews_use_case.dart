import '../entities/interview.dart';
import '../repositories/interview_repository.dart';

/// Bir başvurunun mülakatları (S12, S19).
class WatchApplicationInterviewsUseCase {
  const WatchApplicationInterviewsUseCase(this._repository);
  final InterviewRepository _repository;

  Stream<List<Interview>> call(InterviewFilter filter) => _repository.watchOfApplication(filter);
}
