import '../../../../core/errors/failure.dart';
import '../entities/application_detail.dart';
import '../repositories/application_repository.dart';

/// Başvuru ve durum geçmişi, canlı (FR-APP-09).
class WatchApplicationDetailUseCase {
  const WatchApplicationDetailUseCase(this._repository);
  final ApplicationRepository _repository;

  /// Güvenlik kuralı olmayan başvuruda da "yetkiniz yok" der; kullanıcıya "bulunamadı" göstermek daha doğru.
  Stream<ApplicationDetail> call(String applicationId) =>
      _repository.watchDetail(applicationId).handleError((Object error) =>
          throw error is PermissionFailure ? const NotFoundFailure('Başvuru bulunamadı.') : error);
}
