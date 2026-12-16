import '../../../../core/utils/batch_writer.dart';
import '../entities/audit_log.dart';

/// Denetim kaydı yazma sözleşmesi – docs/modules/user-management.md (USR-R1, USR-R2).
/// Firestore implementasyonu prompt 16'da `data/repositories` altına yazılacak.
abstract interface class AuditLogRepository {
  /// Kaydı ana işlemin batch'ine ekler (ör. rol değişikliği + log aynı anda yazılır).
  void addToBatch(BatchWriter batch, AuditLog log);
}
