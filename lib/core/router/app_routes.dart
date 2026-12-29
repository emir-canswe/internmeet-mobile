import '../constants/app_role.dart';
import '../constants/permission.dart';

/// Tüm route'lar – docs/05 §6 ve docs/06 §4.
class AppRoutes {
  const AppRoutes._();

  // Herkese açık / misafir
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';

  /// Kayıt ekranı, hesap türü "Şirketim" seçili açılır.
  static const registerCompany = '$register?tur=sirket';
  static const forgotPassword = '/forgot-password';
  static const postings = '/postings';
  static const postingDetail = '/postings/:id';
  static String postingDetailOf(String id) => '/postings/$id';
  static const companyPublic = '/companies/:id';
  static String companyPublicOf(String id) => '/companies/$id';

  // Giriş yapmış tüm roller
  static const home = '/home';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const reports = '/reports';

  // Öğrenci
  static const cvProfile = '/profile/cv';
  static const cvSection = '/profile/cv/:section';

  /// CV bölüm formunun adresi; [id] verilirse o kayıt düzenlenir.
  static String cvSectionOf(String section, {String? id}) =>
      Uri(path: '$cvProfile/$section', queryParameters: id == null ? null : {'id': id}).toString();

  static const myApplications = '/applications/mine';
  static const applicationDetail = '/applications/:id';
  static String applicationDetailOf(String id) => '/applications/$id';
  static const savedPostings = '/saved';
  static const myInterviews = '/interviews/mine';

  // Şirket
  static const companyProfile = '/company/profile';

  /// Aynı sayfanın düzenleme formu.
  static const companyProfileEdit = '$companyProfile?duzenle=1';
  static const companyPostings = '/company/postings';
  static const postingNew = '/company/postings/new';
  static const postingEdit = '/company/postings/:id/edit';
  static String postingEditOf(String id) => '/company/postings/$id/edit';
  static const companyApplications = '/company/applications';

  /// Yalnızca verilen ilanın başvuruları.
  static String companyApplicationsOf(String postingId) => '$companyApplications?ilan=$postingId';
  static const applicantDetail = '/company/applicants/:applicationId';
  static String applicantDetailOf(String applicationId) => '/company/applicants/$applicationId';
  static const interviewNew = '/company/interviews/new';

  /// Verilen başvuru için mülakat planlama.
  static String interviewNewOf(String applicationId) => '$interviewNew?basvuru=$applicationId';
  static const interviewEdit = '/company/interviews/:id';
  static String interviewEditOf(String id) => '/company/interviews/$id';

  // Kariyer merkezi + admin
  static const companyApprovals = '/career/company-approvals';
  static const allApplications = '/career/applications';
  static const staffApplicationDetail = '/career/applications/:id';
  static String staffApplicationDetailOf(String id) => '/career/applications/$id';

  // Admin
  static const adminUsers = '/admin/users';
  static const adminRoles = '/admin/roles';
  static const adminLookups = '/admin/lookups';
  static const adminAuditLogs = '/admin/audit-logs';
}

/// Bir route'a kimlerin erişebileceği.
sealed class RouteAccess {
  const RouteAccess();
}

/// Misafir dahil herkes.
class PublicAccess extends RouteAccess {
  const PublicAccess();
}

/// Yalnızca giriş yapmamış kullanıcı (giriş yapmışsa /home'a yönlenir).
class GuestOnlyAccess extends RouteAccess {
  const GuestOnlyAccess();
}

/// Yalnızca belirtilen roller.
class RoleAccess extends RouteAccess {
  const RoleAccess(this.roles);
  final Set<AppRole> roles;
}

const _loggedInRoles = {AppRole.admin, AppRole.careerCenter, AppRole.company, AppRole.student};

/// Route'un ilk path parçasına göre erişim kuralı – docs/06 §4 matrisi.
/// Bilinmeyen route için null döner (go_router "sayfa bulunamadı" gösterir).
RouteAccess? accessFor(String location) {
  final segments = Uri.parse(location).pathSegments;
  final first = segments.isEmpty ? '' : segments.first;
  switch (first) {
    case 'postings':
    case 'companies':
      return const PublicAccess();
    case 'splash':
    case 'login':
    case 'register':
    case 'forgot-password':
      return const GuestOnlyAccess();
    case 'home':
    case 'notifications':
    case 'settings':
    case 'reports':
      return const RoleAccess(_loggedInRoles);
    case 'profile':
    case 'applications':
    case 'saved':
    case 'interviews':
      return const RoleAccess({AppRole.student});
    case 'company':
      return const RoleAccess({AppRole.company});
    case 'career':
      return const RoleAccess({AppRole.careerCenter, AppRole.admin});
    case 'admin':
      return const RoleAccess({AppRole.admin});
    default:
      return null;
  }
}

/// Sayfanın gerektirdiği yetki; admin yetkiyi rolden kaldırınca sayfa kapanır (ROLE-R2).
/// null ise yalnızca [accessFor] denetlenir (ör. ana sayfa, ayarlar, herkese açık ilanlar).
Permission? permissionFor(String location) {
  final path = Uri.parse(location).path;
  bool under(String route) => path == route || path.startsWith('$route/');
  return switch (path) {
    AppRoutes.postingNew => Permission.postingCreate,
    AppRoutes.interviewNew => Permission.interviewCreate,
    AppRoutes.companyPostings => Permission.postingRead,
    AppRoutes.companyApprovals => Permission.companyApprove,
    AppRoutes.adminUsers => Permission.userRead,
    AppRoutes.adminRoles => Permission.roleUpdate,
    AppRoutes.adminLookups => Permission.lookupUpdate,
    AppRoutes.adminAuditLogs => Permission.auditRead,
    AppRoutes.notifications => Permission.notificationRead,
    AppRoutes.reports => Permission.reportRead,
    AppRoutes.savedPostings => Permission.savedRead,
    _ when under(AppRoutes.companyPostings) => Permission.postingUpdate, // ilan düzenleme
    _ when under(AppRoutes.companyApplications) || under('/company/applicants') => Permission.applicationRead,
    _ when under('/company/interviews') => Permission.interviewUpdate,
    _ when under(AppRoutes.companyProfile) => Permission.companyRead,
    _ when under('/applications') || under(AppRoutes.allApplications) => Permission.applicationRead,
    _ when under('/interviews') => Permission.interviewRead,
    AppRoutes.cvProfile => Permission.cvRead,
    _ when under(AppRoutes.cvProfile) => Permission.cvUpdate, // CV bölüm formu
    _ => null,
  };
}
