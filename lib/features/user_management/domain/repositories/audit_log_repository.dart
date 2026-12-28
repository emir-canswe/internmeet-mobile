import '../../../../core/utils/batch_writer.dart';
import '../entities/audit_action.dart';
import '../entities/audit_log.dart';

/// Denetim kaydı sözleşmesi – docs/modules/user-management.md (USR-R1, USR-R2, FR-ADM-07).
abstract interface class AuditLogRepository {
  /// Kaydı ana işlemin batch'ine ekler (ör. rol değişikliği + log aynı anda yazılır).
  void addToBatch(WriteOperations batch, AuditLog log);

  /// En yeni [limit] kayıt; [action] verilirse yalnızca o işlem türü.
  Stream<List<AuditLog>> watch({AuditAction? action, required int limit});
}
