import '../entities/posting.dart';
import '../repositories/posting_repository.dart';

/// Şirketin "İlanlarım" ekranı.
class WatchCompanyPostingsUseCase {
  const WatchCompanyPostingsUseCase(this._repository);
  final PostingRepository _repository;

  Stream<List<Posting>> call(String companyId) => _repository.watchOfCompany(companyId);
}
