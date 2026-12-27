import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../repositories/notification_repository.dart';

/// Kullanıcının bütün bildirimlerini okundu yapar (FR-NOT-05).
class MarkAllNotificationsAsReadUseCase implements UseCase<void, String> {
  const MarkAllNotificationsAsReadUseCase(this._repository);
  final NotificationRepository _repository;

  @override
  Future<Result<void>> call(String userId) => _repository.markAllAsRead(userId);
}
