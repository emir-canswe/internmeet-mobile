import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../repositories/notification_repository.dart';

/// Bildirimi okundu yapar (FR-NOT-05).
class MarkNotificationAsReadUseCase implements UseCase<void, String> {
  const MarkNotificationAsReadUseCase(this._repository);
  final NotificationRepository _repository;

  @override
  Future<Result<void>> call(String notificationId) => _repository.markAsRead(notificationId);
}
