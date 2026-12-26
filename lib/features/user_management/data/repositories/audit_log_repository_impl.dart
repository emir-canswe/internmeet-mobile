import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../domain/entities/audit_log.dart';
import '../../domain/repositories/audit_log_repository.dart';
import '../models/audit_log_model.dart';

class AuditLogRepositoryImpl implements AuditLogRepository {
  const AuditLogRepositoryImpl();

  @override
  void addToBatch(WriteOperations batch, AuditLog log) =>
      batch.set(FirestoreCollections.auditLogs, null, auditLogToFirestore(log));
}
