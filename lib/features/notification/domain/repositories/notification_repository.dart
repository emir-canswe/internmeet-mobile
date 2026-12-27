import '../../../../core/utils/result.dart';
import '../entities/app_notification.dart';

/// Kullanıcının kendi bildirimlerini okuması ve yönetmesi – docs/modules/notification.md.
abstract interface class NotificationRepository {
  /// En yeni [limit] bildirim, en yeniden eskiye, canlı.
  Stream<List<AppNotification>> watch(String userId, {required int limit});

  /// Okunmamış bildirim sayısı, canlı. En fazla [limit]'e kadar sayılır.
  Stream<int> watchUnreadCount(String userId, {required int limit});

  /// Yalnızca `isRead` alanını true yapar (06 §6: başka alan güncellenemez).
  Future<Result<void>> markAsRead(String notificationId);

  Future<Result<void>> markAllAsRead(String userId);

  Future<Result<void>> delete(String notificationId);
}
