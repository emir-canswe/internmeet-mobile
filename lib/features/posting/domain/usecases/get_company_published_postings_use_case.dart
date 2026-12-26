import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/posting.dart';
import '../repositories/posting_repository.dart';

/// Şirketin herkese açık sayfasındaki ilanlar (FR-COMP-05).
class GetCompanyPublishedPostingsUseCase implements UseCase<List<Posting>, String> {
  const GetCompanyPublishedPostingsUseCase(this._repository);
  final PostingRepository _repository;

  @override
  Future<Result<List<Posting>>> call(String companyId) => _repository.getPublishedOfCompany(companyId);
}
