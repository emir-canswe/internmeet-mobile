import '../entities/application.dart';
import '../repositories/application_repository.dart';

/// Sistemdeki bütün başvurular; kariyer merkezi ve admin yalnızca görüntüler (FR-CAR-03).
class WatchAllApplicationsUseCase {
  const WatchAllApplicationsUseCase(this._repository);
  final ApplicationRepository _repository;

  Stream<List<Application>> call({required int limit}) => _repository.watchAll(limit: limit);
}
