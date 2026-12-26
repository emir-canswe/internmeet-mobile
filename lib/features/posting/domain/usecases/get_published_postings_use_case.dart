import '../../../../core/utils/result.dart';
import '../entities/posting_filter.dart';
import '../entities/posting_page.dart';
import '../repositories/posting_repository.dart';

/// Yayındaki ilanların bir sayfası: arama, filtre ve sayfalama (FR-SRCH-01..04).
class GetPublishedPostingsUseCase {
  const GetPublishedPostingsUseCase(this._repository);
  final PostingRepository _repository;

  /// [cursor]: önceki sayfadan gelen `nextCursor`; ilk sayfada null.
  Future<Result<PostingPage>> call(PostingFilter filter, {Object? cursor}) =>
      _repository.getPublished(filter, cursor: cursor);
}
