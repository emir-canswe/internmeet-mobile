import '../entities/saved_posting.dart';
import '../repositories/saved_posting_repository.dart';

/// Öğrencinin kaydettiği ilanlar (FR-SAVE-02).
class WatchSavedPostingsUseCase {
  const WatchSavedPostingsUseCase(this._repository);
  final SavedPostingRepository _repository;

  Stream<List<SavedPosting>> call(String userId) => _repository.watch(userId);
}
