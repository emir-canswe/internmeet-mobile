import 'dart:async';

import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../domain/entities/audit_action.dart';
import '../../domain/entities/audit_log.dart';
import '../../domain/repositories/audit_log_repository.dart';
import '../datasources/audit_log_remote_data_source.dart';
import '../models/audit_log_model.dart';

class AuditLogRepositoryImpl implements AuditLogRepository {
  const AuditLogRepositoryImpl(this._remote);

  final AuditLogRemoteDataSource _remote;

  @override
  void addToBatch(WriteOperations batch, AuditLog log) =>
      batch.set(FirestoreCollections.auditLogs, null, auditLogToFirestore(log));

  @override
  Stream<List<AuditLog>> watch({AuditAction? action, required int limit}) => _remote
      .watch(action: action?.code, limit: limit)
      .map((docs) => [for (final doc in docs) ?auditLogFromFirestore(doc.id, doc.data)])
      .transform(StreamTransformer.fromHandlers(
        handleError: (error, _, sink) => sink.addError(FirebaseErrorMapper.map(error)),
      ));
}
