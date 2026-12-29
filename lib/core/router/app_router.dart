import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/application/presentation/screens/all_applications_screen.dart';
import '../../features/application/presentation/screens/applicant_detail_screen.dart';
import '../../features/application/presentation/screens/application_detail_screen.dart';
import '../../features/application/presentation/screens/company_applications_screen.dart';
import '../../features/application/presentation/screens/my_applications_screen.dart';
import '../../features/application/presentation/widgets/apply_button.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/settings_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/company/presentation/screens/company_approvals_screen.dart';
import '../../features/company/presentation/screens/company_profile_screen.dart';
import '../../features/company/presentation/screens/company_public_screen.dart';
import '../../features/dashboard/presentation/screens/home_screen.dart';
import '../../features/interview/presentation/screens/interview_form_screen.dart';
import '../../features/interview/presentation/screens/my_interviews_screen.dart';
import '../../features/interview/presentation/widgets/application_interviews.dart';
import '../../features/notification/presentation/screens/notifications_screen.dart';
import '../../features/posting/presentation/screens/company_postings_screen.dart';
import '../../features/posting/presentation/screens/posting_detail_screen.dart';
import '../../features/posting/presentation/screens/posting_form_screen.dart';
import '../../features/posting/presentation/screens/posting_list_screen.dart';
import '../../features/posting/presentation/screens/saved_postings_screen.dart';
import '../../features/posting/presentation/widgets/company_postings_section.dart';
import '../../features/report/presentation/screens/reports_screen.dart';
import '../../features/role_management/presentation/screens/role_management_screen.dart';
import '../../features/student_cv/domain/entities/cv_section.dart';
import '../../features/student_cv/presentation/screens/cv_profile_screen.dart';
import '../../features/student_cv/presentation/screens/cv_section_form_screen.dart';
import '../../features/system_data/presentation/screens/system_data_screen.dart';
import '../../features/user_management/presentation/screens/audit_logs_screen.dart';
import '../../features/user_management/presentation/screens/user_management_screen.dart';
import '../constants/app_role.dart';
import '../services/permission_service.dart';
import '../session/session.dart';
import 'app_routes.dart';
import 'placeholder_screen.dart';
import 'route_guard.dart';

/// Yetkisiz erişim mesajını router dışından göstermek için.
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Uygulama router'ı. Oturum ya da yetkiler değişince redirect yeniden çalışır.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.listen(permissionServiceProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final result = guard(
        ref.read(sessionProvider),
        state.matchedLocation,
        can: ref.read(permissionServiceProvider).can,
      );
      if (result.denied) _showDeniedMessage();
      return result.redirectTo;
    },
    errorBuilder: (_, _) => _notFound,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()), // S01
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()), // S02
      GoRoute(
        path: AppRoutes.register, // S03
        builder: (_, state) => RegisterScreen(
          initialRole: state.uri.queryParameters['tur'] == 'sirket' ? AppRole.company : null,
        ),
      ),
      GoRoute(path: AppRoutes.forgotPassword, builder: (_, _) => const ForgotPasswordScreen()), // S04
      GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()), // S05
      GoRoute(path: AppRoutes.reports, builder: (_, _) => const ReportsScreen()), // S22
      GoRoute(path: AppRoutes.cvProfile, builder: (_, _) => const CvProfileScreen()), // S09
      GoRoute(path: AppRoutes.cvSection, builder: _buildCvSection), // S10
      GoRoute(
        path: AppRoutes.companyPublic, // S08
        builder: (_, state) {
          final id = state.pathParameters['id']!;
          return CompanyPublicScreen(companyId: id, postings: CompanyPostingsSection(companyId: id));
        },
      ),
      GoRoute(
        path: AppRoutes.companyProfile, // S15
        builder: (_, state) => CompanyProfileScreen(isEditing: state.uri.queryParameters.containsKey('duzenle')),
      ),
      GoRoute(path: AppRoutes.postings, builder: (_, _) => const PostingListScreen()), // S06
      GoRoute(
        path: AppRoutes.postingDetail, // S07
        builder: (_, state) => PostingDetailScreen(
          postingId: state.pathParameters['id']!,
          applyButtonBuilder: (posting) => ApplyButton(posting: posting),
        ),
      ),
      GoRoute(path: AppRoutes.savedPostings, builder: (_, _) => const SavedPostingsScreen()), // S13
      GoRoute(path: AppRoutes.companyPostings, builder: (_, _) => const CompanyPostingsScreen()), // S16
      GoRoute(path: AppRoutes.postingNew, builder: (_, _) => const PostingFormScreen()), // S17
      GoRoute(
        path: AppRoutes.postingEdit, // S17
        builder: (_, state) => PostingFormScreen(postingId: state.pathParameters['id']),
      ),
      GoRoute(path: AppRoutes.myApplications, builder: (_, _) => const MyApplicationsScreen()), // S11
      GoRoute(
        path: AppRoutes.applicationDetail, // S12
        builder: (_, state) => ApplicationDetailScreen(
          applicationId: state.pathParameters['id']!,
          interviewsBuilder: (application) => ApplicationInterviews(application: application, isCompany: false),
        ),
      ),
      GoRoute(
        path: AppRoutes.companyApplications, // S18
        builder: (_, state) {
          final postingId = state.uri.queryParameters['ilan'];
          return CompanyApplicationsScreen(key: ValueKey(postingId), postingId: postingId);
        },
      ),
      GoRoute(
        path: AppRoutes.applicantDetail, // S19
        builder: (_, state) => ApplicantDetailScreen(
          applicationId: state.pathParameters['applicationId']!,
          interviewsBuilder: (application) => ApplicationInterviews(application: application, isCompany: true),
        ),
      ),
      GoRoute(path: AppRoutes.myInterviews, builder: (_, _) => const MyInterviewsScreen()), // S14
      GoRoute(
        path: AppRoutes.interviewNew, // S20
        builder: (_, state) {
          final applicationId = state.uri.queryParameters['basvuru'];
          return applicationId == null ? _notFound : InterviewFormScreen.schedule(applicationId: applicationId);
        },
      ),
      GoRoute(
        path: AppRoutes.interviewEdit, // S20
        builder: (_, state) => InterviewFormScreen.edit(interviewId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.companyApprovals, builder: (_, _) => const CompanyApprovalsScreen()), // S21
      GoRoute(path: AppRoutes.allApplications, builder: (_, _) => const AllApplicationsScreen()), // S29
      GoRoute(
        path: AppRoutes.staffApplicationDetail, // S30
        builder: (_, state) => ApplicantDetailScreen.readOnly(applicationId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.notifications, builder: (_, _) => const NotificationsScreen()), // S23
      GoRoute(path: AppRoutes.settings, builder: (_, _) => const SettingsScreen()), // S24
      GoRoute(path: AppRoutes.adminLookups, builder: (_, _) => const SystemDataScreen()), // S27
      GoRoute(path: AppRoutes.adminUsers, builder: (_, _) => const UserManagementScreen()), // S25
      GoRoute(path: AppRoutes.adminAuditLogs, builder: (_, _) => const AuditLogsScreen()), // S28
      GoRoute(path: AppRoutes.adminRoles, builder: (_, _) => const RoleManagementScreen()), // S26
    ],
  );
});

const _notFound = PlaceholderScreen(title: 'Sayfa bulunamadı', showNavigation: false);

Widget _buildCvSection(BuildContext context, GoRouterState state) {
  final section = CvSection.fromPath(state.pathParameters['section']);
  if (section == null) return _notFound;
  return CvSectionFormScreen(section: section, itemId: state.uri.queryParameters['id']);
}

void _showDeniedMessage() {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    rootScaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Bu sayfaya erişim yetkiniz yok.')));
  });
}
