import '../../../../core/utils/batch_writer.dart';
import '../entities/app_notification.dart';

/// Bildirim üretme sözleşmesi. Şirket, ilan, başvuru ve mülakat modülleri yalnızca buna bağımlıdır;
/// bildirimleri okuyan `NotificationRepository`'yi bilmezler (Interface Segregation).
abstract interface class NotificationWriter {
  /// Bildirimi ana işlemin batch'ine ekler; commit'i çağıran taraf yapar.
  /// Bildirim yazılamazsa ana işlem de yazılmaz (notification.md §8).
  void addToBatch(WriteOperations batch, AppNotification notification);
}
