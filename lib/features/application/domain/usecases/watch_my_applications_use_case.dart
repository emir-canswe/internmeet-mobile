import '../entities/application.dart';
import '../repositories/application_repository.dart';

/// Öğrencinin başvuruları (FR-APP-03).
class WatchMyApplicationsUseCase {
  const WatchMyApplicationsUseCase(this._repository);
  final ApplicationRepository _repository;

  Stream<List<Application>> call(String studentId) => _repository.watchOfStudent(studentId);
}
