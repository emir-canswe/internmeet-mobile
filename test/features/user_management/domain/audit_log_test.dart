import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/audit_action.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/audit_log.dart';

/// docs/04 §3.22: her işlem doğru hedef türüne bağlı, kodlar Firestore değerleriyle aynı.
void main() {
  test('işlem kodları 04 §3.22 ile aynı', () {
    expect(AuditAction.userRoleChanged.code, 'user.role_changed');
    expect(AuditAction.companyApproved.code, 'company.approved');
    expect(AuditAction.postingRemoved.code, 'posting.removed');
  });

  test('hedef türü işlemden türetilir', () {
    const log = AuditLog(
      actorId: 'a1',
      actorRole: AppRole.admin,
      action: AuditAction.userRoleChanged,
      targetId: 'u1',
      details: {'oldRole': 'student', 'newRole': 'career_center'},
    );
    expect(log.targetType, AuditTargetType.user);
    expect(AuditAction.companyRejected.targetType, AuditTargetType.company);
    expect(AuditAction.postingRemoved.targetType, AuditTargetType.posting);
  });

  test('koddan geri okuma', () {
    expect(AuditAction.fromCode('user.deactivated'), AuditAction.userDeactivated);
    expect(AuditAction.fromCode('olmayan'), isNull);
  });
}
