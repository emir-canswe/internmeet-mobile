import '../../../../core/utils/batch_writer.dart';
import '../../../../core/utils/result.dart';
import '../entities/app_notification.dart';

/// Bildirim veri erişimi sözleşmesi – docs/modules/notification.md.
/// Firestore implementasyonu prompt 13'te `data/repositories` altına yazılacak.
abstract interface class NotificationRepository {
  /// Bildirimi ana işlemin batch'ine ekler; commit'i çağıran taraf yapar.
  /// Bildirim yazılamazsa ana işlem de yazılmaz (notification.md §8).
  void addToBatch(BatchWriter batch, AppNotification notification);

  /// Kullanıcının bildirimlerini en yeniden eskiye canlı dinler.
  Stream<Result<List<AppNotification>>> watch(String userId);

  /// Yalnızca `isRead` alanını true yapar (06 §6: başka alan güncellenemez).
  Future<Result<void>> markAsRead(String notificationId);
}
