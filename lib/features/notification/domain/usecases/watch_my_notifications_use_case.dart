import '../entities/app_notification.dart';
import '../repositories/notification_repository.dart';

/// Kullanıcının bildirimleri (FR-NOT-05).
class WatchMyNotificationsUseCase {
  const WatchMyNotificationsUseCase(this._repository);
  final NotificationRepository _repository;

  Stream<List<AppNotification>> call(String userId, {required int limit}) =>
      _repository.watch(userId, limit: limit);
}
