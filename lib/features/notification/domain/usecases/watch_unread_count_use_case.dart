import '../repositories/notification_repository.dart';

/// Menüdeki rozetin sayısı (FR-NOT-06).
class WatchUnreadCountUseCase {
  const WatchUnreadCountUseCase(this._repository);
  final NotificationRepository _repository;

  /// Rozet en fazla "9+" yazdığı için onuncudan sonrası okunmaz; okuma kotası boşa harcanmaz.
  static const maxCount = 10;

  Stream<int> call(String userId) => _repository.watchUnreadCount(userId, limit: maxCount);
}
