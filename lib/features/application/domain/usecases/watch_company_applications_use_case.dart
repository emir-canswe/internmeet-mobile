import '../entities/application.dart';
import '../repositories/application_repository.dart';

/// Şirkete gelen başvurular (FR-APP-05).
class WatchCompanyApplicationsUseCase {
  const WatchCompanyApplicationsUseCase(this._repository);
  final ApplicationRepository _repository;

  Stream<List<Application>> call(String companyId, {String? postingId, required int limit}) =>
      _repository.watchOfCompany(companyId, postingId: postingId, limit: limit);
}
