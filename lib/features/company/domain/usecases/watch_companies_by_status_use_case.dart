import '../entities/company.dart';
import '../entities/company_status.dart';
import '../repositories/company_repository.dart';

/// Kariyer merkezinin onay ekranındaki listeler (FR-CAR-01).
class WatchCompaniesByStatusUseCase {
  const WatchCompaniesByStatusUseCase(this._repository);
  final CompanyRepository _repository;

  Stream<List<Company>> call(CompanyStatus status, {required int limit}) =>
      _repository.watchByStatus(status, limit: limit);
}
