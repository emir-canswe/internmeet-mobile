import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/constants/permission.dart';
import 'package:internmeet_mobile/core/services/permission_service.dart';

/// docs/06 §3 yetki matrisi + role-management.md T-ROLE-01, T-ROLE-04 (kod içi varsayılan yetkiler).
void main() {
  bool can(AppRole role, Permission p) => RolePermissionService(DefaultPermissions.of(role)).can(p);

  test('Her rolün varsayılan yetki kümesi tanımlı (T-ROLE-04)', () {
    for (final role in AppRole.values) {
      expect(DefaultPermissions.byRole[role], isNotNull, reason: '${role.code} için yetki yok');
    }
  });

  group('Misafir', () {
    test('ilan, şirket ve lookup okuyabilir', () {
      expect(can(AppRole.guest, Permission.postingRead), isTrue);
      expect(can(AppRole.guest, Permission.companyRead), isTrue);
      expect(can(AppRole.guest, Permission.lookupRead), isTrue);
    });

    test('başvuru yapamaz, CV göremez, ilan kaydedemez', () {
      expect(can(AppRole.guest, Permission.applicationCreate), isFalse);
      expect(can(AppRole.guest, Permission.cvRead), isFalse);
      expect(can(AppRole.guest, Permission.savedCreate), isFalse);
    });
  });

  group('Öğrenci', () {
    test('CV yönetir, başvurur, ilan kaydeder', () {
      expect(can(AppRole.student, Permission.cvCreate), isTrue);
      expect(can(AppRole.student, Permission.cvUpdate), isTrue);
      expect(can(AppRole.student, Permission.applicationCreate), isTrue);
      expect(can(AppRole.student, Permission.savedCreate), isTrue);
    });

    test('ilan açamaz, mülakat planlayamaz, şirket onaylayamaz (T-ROLE-01)', () {
      expect(can(AppRole.student, Permission.postingCreate), isFalse);
      expect(can(AppRole.student, Permission.interviewCreate), isFalse);
      expect(can(AppRole.student, Permission.companyApprove), isFalse);
    });
  });

  group('Şirket', () {
    test('ilan açar, başvuru değerlendirir, mülakat planlar', () {
      expect(can(AppRole.company, Permission.postingCreate), isTrue);
      expect(can(AppRole.company, Permission.applicationUpdate), isTrue);
      expect(can(AppRole.company, Permission.interviewCreate), isTrue);
    });

    test('başvuru yapamaz, kendini onaylayamaz', () {
      expect(can(AppRole.company, Permission.applicationCreate), isFalse);
      expect(can(AppRole.company, Permission.companyApprove), isFalse);
    });
  });

  group('Kariyer merkezi', () {
    test('şirket onaylar, rapor görür', () {
      expect(can(AppRole.careerCenter, Permission.companyApprove), isTrue);
      expect(can(AppRole.careerCenter, Permission.reportRead), isTrue);
    });

    test('rol ve kullanıcı değiştiremez, audit log göremez', () {
      expect(can(AppRole.careerCenter, Permission.roleUpdate), isFalse);
      expect(can(AppRole.careerCenter, Permission.userUpdate), isFalse);
      expect(can(AppRole.careerCenter, Permission.auditRead), isFalse);
    });
  });

  group('Admin', () {
    test('kullanıcı, rol, lookup yönetir ve audit log okur', () {
      expect(can(AppRole.admin, Permission.userUpdate), isTrue);
      expect(can(AppRole.admin, Permission.roleUpdate), isTrue);
      expect(can(AppRole.admin, Permission.lookupCreate), isTrue);
      expect(can(AppRole.admin, Permission.auditRead), isTrue);
    });

    test('öğrenci/şirket adına başvuru veya ilan oluşturamaz', () {
      expect(can(AppRole.admin, Permission.applicationCreate), isFalse);
      expect(can(AppRole.admin, Permission.postingCreate), isFalse);
    });
  });
}
