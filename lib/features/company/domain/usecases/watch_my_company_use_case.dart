import '../entities/company.dart';
import '../repositories/company_repository.dart';

/// Yetkilinin kendi şirketini canlı izler; onay gelince ekran kendiliğinden değişir.
class WatchMyCompanyUseCase {
  const WatchMyCompanyUseCase(this._repository);
  final CompanyRepository _repository;

  Stream<Company> call(String companyId) => _repository.watchById(companyId);
}
