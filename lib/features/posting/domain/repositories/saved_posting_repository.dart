import '../../../../core/utils/result.dart';
import '../entities/saved_posting.dart';

abstract interface class SavedPostingRepository {
  /// En son kaydedilen üstte.
  Stream<List<SavedPosting>> watch(String userId);

  Future<Result<void>> save(String userId, SavedPosting posting);
  Future<Result<void>> remove(String userId, String postingId);
}
