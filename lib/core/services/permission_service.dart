import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_role.dart';
import '../constants/permission.dart';
import '../session/session.dart';

/// İstemci tarafı yetki kontrolü – docs/06-authentication-authorization.md §5.
/// Yalnızca UI içindir (buton/menü gizleme); asıl güvenlik Firestore Security Rules'dadır.
abstract interface class PermissionService {
  bool can(Permission permission);
}

/// Her rolün kod içi varsayılan yetkileri – docs/06 §3 matrisi.
/// `roles` koleksiyonu okunamazsa da bu küme kullanılır (role-management.md ROLE-R3).
class DefaultPermissions {
  const DefaultPermissions._();

  static const Map<AppRole, Set<Permission>> byRole = {
    AppRole.admin: {
      Permission.cvRead,
      Permission.companyRead,
      Permission.companyUpdate,
      Permission.companyApprove,
      Permission.postingRead,
      Permission.applicationRead,
      Permission.interviewRead,
      Permission.notificationRead,
      Permission.notificationUpdate,
      Permission.notificationDelete,
      Permission.userRead,
      Permission.userUpdate,
      Permission.roleRead,
      Permission.roleUpdate,
      Permission.lookupCreate,
      Permission.lookupRead,
      Permission.lookupUpdate,
      Permission.reportRead,
      Permission.auditRead,
    },
    AppRole.careerCenter: {
      Permission.cvRead,
      Permission.companyRead,
      Permission.companyApprove,
      Permission.postingRead,
      Permission.postingUpdate, // yalnızca yayından kaldırma (FR-POST-07)
      Permission.applicationRead,
      Permission.interviewRead,
      Permission.notificationRead,
      Permission.notificationUpdate,
      Permission.notificationDelete,
      Permission.userRead,
      Permission.roleRead,
      Permission.lookupRead,
      Permission.reportRead,
    },
    AppRole.company: {
      Permission.cvRead, // yalnızca kendisine başvuran öğrenci (FR-CV-09)
      Permission.companyCreate,
      Permission.companyRead,
      Permission.companyUpdate,
      Permission.postingCreate,
      Permission.postingRead,
      Permission.postingUpdate,
      Permission.postingDelete,
      Permission.applicationRead,
      Permission.applicationUpdate,
      Permission.interviewCreate,
      Permission.interviewRead,
      Permission.interviewUpdate,
      Permission.notificationRead,
      Permission.notificationUpdate,
      Permission.notificationDelete,
      Permission.roleRead,
      Permission.lookupRead,
      Permission.reportRead,
    },
    AppRole.student: {
      Permission.cvCreate,
      Permission.cvRead,
      Permission.cvUpdate,
      Permission.cvDelete,
      Permission.companyRead,
      Permission.postingRead,
      Permission.applicationCreate,
      Permission.applicationRead,
      Permission.applicationUpdate, // yalnızca geri çekme (FR-APP-04)
      Permission.interviewRead,
      Permission.savedCreate,
      Permission.savedRead,
      Permission.savedDelete,
      Permission.notificationRead,
      Permission.notificationUpdate,
      Permission.notificationDelete,
      Permission.roleRead,
      Permission.lookupRead,
      Permission.reportRead,
    },
    AppRole.guest: {
      Permission.companyRead,
      Permission.postingRead,
      Permission.lookupRead,
    },
  };
}

/// Rolün varsayılan yetkileriyle çalışan implementasyon.
/// Prompt 17'de `roles` koleksiyonundan okuyan implementasyonla değiştirilecek.
class DefaultPermissionService implements PermissionService {
  const DefaultPermissionService(this.role);

  final AppRole role;

  @override
  bool can(Permission permission) =>
      DefaultPermissions.byRole[role]?.contains(permission) ?? false;
}

final permissionServiceProvider = Provider<PermissionService>((ref) {
  final role = ref.watch(sessionProvider).role;
  return DefaultPermissionService(role);
});
