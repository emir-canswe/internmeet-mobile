import '../../../../core/utils/result.dart';
import '../entities/app_notification.dart';

/// Kullanıcının kendi bildirimlerini okuması – docs/modules/notification.md.
/// Firestore implementasyonu prompt 13'te `data/repositories` altına yazılacak.
abstract interface class NotificationRepository {
  /// Kullanıcının bildirimlerini en yeniden eskiye canlı dinler.
  Stream<Result<List<AppNotification>>> watch(String userId);

  /// Yalnızca `isRead` alanını true yapar (06 §6: başka alan güncellenemez).
  Future<Result<void>> markAsRead(String notificationId);
}
