import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';
import '../models/notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._remote, this._createBatch);

  final NotificationRemoteDataSource _remote;
  final BatchWriter Function() _createBatch;

  /// Firestore tek seferde en fazla 500 yazmaya izin verir.
  static const batchSize = 400;

  static const _collection = FirestoreCollections.notifications;

  @override
  Stream<List<AppNotification>> watch(String userId, {required int limit}) => _remote
      .watch(userId, limit: limit)
      .map((docs) => [for (final doc in docs) notificationFromFirestore(doc.id, doc.data)])
      .handleError(_throwFailure);

  @override
  Stream<int> watchUnreadCount(String userId, {required int limit}) =>
      _remote.watchUnreadCount(userId, limit: limit).handleError(_throwFailure);

  @override
  Future<Result<void>> markAsRead(String notificationId) => _guard(() => _markAsRead([notificationId]));

  @override
  Future<Result<void>> markAllAsRead(String userId) => _guard(() async {
        List<String> ids;
        do {
          ids = await _remote.fetchUnreadIds(userId, limit: batchSize);
          if (ids.isNotEmpty) await _markAsRead(ids);
        } while (ids.length == batchSize);
      });

  @override
  Future<Result<void>> delete(String notificationId) =>
      _guard(() => (_createBatch()..delete(_collection, notificationId)).commit());

  Future<void> _markAsRead(List<String> ids) {
    final batch = _createBatch();
    for (final id in ids) {
      batch.update(_collection, id, {'isRead': true});
    }
    return batch.commit();
  }

  static void _throwFailure(Object error) => throw FirebaseErrorMapper.map(error);

  Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}
