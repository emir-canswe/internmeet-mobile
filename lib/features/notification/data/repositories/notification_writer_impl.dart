import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_writer.dart';
import '../models/notification_model.dart';

class NotificationWriterImpl implements NotificationWriter {
  const NotificationWriterImpl();

  @override
  void addToBatch(WriteOperations batch, AppNotification notification) =>
      batch.set(FirestoreCollections.notifications, null, notificationToFirestore(notification));
}
