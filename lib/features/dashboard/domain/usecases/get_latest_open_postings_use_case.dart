import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../posting/domain/entities/posting.dart';
import '../../../posting/domain/entities/posting_filter.dart';
import '../../../posting/domain/repositories/posting_repository.dart';

/// Öğrencinin ana sayfasındaki öneriler: hâlâ başvurulabilen en yeni ilanlar.
class GetLatestOpenPostingsUseCase implements UseCase<List<Posting>, NoParams> {
  const GetLatestOpenPostingsUseCase(this._repository);
  final PostingRepository _repository;

  @override
  Future<Result<List<Posting>>> call(NoParams params) async {
    final result = await _repository.getPublished(const PostingFilter());
    return result.when<Result<List<Posting>>>(
      success: (page) =>
          Success(page.postings.where((posting) => posting.isOpenForApplication).toList()),
      failure: (Failure failure) => Error(failure),
    );
  }
}
