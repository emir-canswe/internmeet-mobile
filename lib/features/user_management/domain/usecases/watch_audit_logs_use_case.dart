import '../entities/audit_action.dart';
import '../entities/audit_log.dart';
import '../repositories/audit_log_repository.dart';

/// İşlem kayıtları, en yeni üstte (FR-ADM-07).
class WatchAuditLogsUseCase {
  const WatchAuditLogsUseCase(this._repository);
  final AuditLogRepository _repository;

  /// [action] verilirse yalnızca o işlem türü.
  Stream<List<AuditLog>> call({AuditAction? action, required int limit}) =>
      _repository.watch(action: action, limit: limit);
}
