import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/posting.dart';
import '../repositories/posting_repository.dart';

/// İlan detayı (FR-POST-06).
class GetPostingByIdUseCase implements UseCase<Posting, String> {
  const GetPostingByIdUseCase(this._repository);
  final PostingRepository _repository;

  @override
  Future<Result<Posting>> call(String postingId) async {
    final result = await _repository.getById(postingId);
    return switch (result) {
      // Güvenlik kuralı kapalı ve silinmiş ilanda aynı hatayı verir; "yetkiniz yok" demek yanıltır.
      Error(failure: PermissionFailure() || NotFoundFailure()) =>
        const Error(NotFoundFailure('İlan bulunamadı veya yayından kaldırıldı.')),
      _ => result,
    };
  }
}
