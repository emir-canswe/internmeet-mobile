import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/saved_posting.dart';
import '../repositories/saved_posting_repository.dart';

class ToggleSavedPostingParams {
  const ToggleSavedPostingParams({required this.userId, required this.posting, required this.isSaved});

  final String userId;
  final SavedPosting posting;

  /// İlan şu an kayıtlı mı?
  final bool isSaved;
}

/// İlanı kaydeder; zaten kayıtlıysa kaydı kaldırır (FR-SAVE-01, POST-R12).
class ToggleSavedPostingUseCase implements UseCase<void, ToggleSavedPostingParams> {
  const ToggleSavedPostingUseCase(this._repository);
  final SavedPostingRepository _repository;

  @override
  Future<Result<void>> call(ToggleSavedPostingParams params) => params.isSaved
      ? _repository.remove(params.userId, params.posting.postingId)
      : _repository.save(params.userId, params.posting);
}
