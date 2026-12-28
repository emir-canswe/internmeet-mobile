import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/audit_action.dart';
import '../../domain/entities/audit_log.dart';
import 'user_management_providers.dart';

/// Seçili işlem türüne göre o an gösterilen kayıt sayısı; "Daha fazla göster" ile artar (NFR-05).
final auditLogLimitProvider =
    NotifierProvider.autoDispose.family<AuditLogLimit, int, AuditAction?>((_) => AuditLogLimit());

class AuditLogLimit extends Notifier<int> {
  static const pageSize = 20;

  @override
  int build() => pageSize;

  void showMore() => state += pageSize;
}

/// İşlem kayıtları, canlı; null ise bütün türler (FR-ADM-07).
final auditLogsProvider = StreamProvider.autoDispose.family<List<AuditLog>, AuditAction?>((ref, action) {
  final limit = ref.watch(auditLogLimitProvider(action));
  return ref.watch(watchAuditLogsUseCaseProvider)(action: action, limit: limit);
}, retry: noRetry);

/// Kayıtta yalnızca ID'si bulunan yetkilinin adı.
final actorNameProvider = FutureProvider.autoDispose.family<String, String>((ref, userId) async {
  final result = await ref.watch(getUserByIdUseCaseProvider)(userId);
  return result.when(success: (user) => user.fullName, failure: (failure) => throw failure);
}, retry: noRetry);
