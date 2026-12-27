import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../repositories/notification_repository.dart';

/// Bildirimi siler (FR-NOT-05).
class DeleteNotificationUseCase implements UseCase<void, String> {
  const DeleteNotificationUseCase(this._repository);
  final NotificationRepository _repository;

  @override
  Future<Result<void>> call(String notificationId) => _repository.delete(notificationId);
}
