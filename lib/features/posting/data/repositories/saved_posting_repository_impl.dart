import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/saved_posting.dart';
import '../../domain/repositories/saved_posting_repository.dart';
import '../datasources/saved_posting_remote_data_source.dart';
import '../models/saved_posting_model.dart';

class SavedPostingRepositoryImpl implements SavedPostingRepository {
  const SavedPostingRepositoryImpl(this._remote, this._newBatch);

  final SavedPostingRemoteDataSource _remote;
  final BatchWriter Function() _newBatch;

  @override
  Stream<List<SavedPosting>> watch(String userId) => _remote
      .watch(userId)
      .map((docs) => [for (final doc in docs) savedPostingFromFirestore(doc.id, doc.data)])
      .handleError((Object error) => throw FirebaseErrorMapper.map(error));

  /// Doküman ID'si ilanın ID'si olduğu için aynı ilan iki kez kaydedilemez (POST-R12).
  @override
  Future<Result<void>> save(String userId, SavedPosting posting) => _write((batch) => batch.set(
        SavedPostingRemoteDataSource.collectionOf(userId),
        posting.postingId,
        savedPostingToFirestore(posting),
      ));

  @override
  Future<Result<void>> remove(String userId, String postingId) =>
      _write((batch) => batch.delete(SavedPostingRemoteDataSource.collectionOf(userId), postingId));

  Future<Result<void>> _write(void Function(BatchWriter batch) action) async {
    try {
      final batch = _newBatch();
      action(batch);
      await batch.commit();
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}
