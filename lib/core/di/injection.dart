import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../features/application/data/datasources/application_remote_data_source.dart';
import '../../features/application/data/repositories/application_repository_impl.dart';
import '../../features/application/domain/repositories/application_repository.dart';
import '../../features/application/domain/usecases/apply_to_posting_use_case.dart';
import '../../features/application/domain/usecases/change_application_status_use_case.dart';
import '../../features/application/domain/usecases/watch_all_applications_use_case.dart';
import '../../features/application/domain/usecases/watch_application_detail_use_case.dart';
import '../../features/application/domain/usecases/watch_company_applications_use_case.dart';
import '../../features/application/domain/usecases/watch_my_applications_use_case.dart';
import '../../features/application/domain/usecases/withdraw_application_use_case.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/change_password_use_case.dart';
import '../../features/auth/domain/usecases/delete_account_use_case.dart';
import '../../features/auth/domain/usecases/send_password_reset_use_case.dart';
import '../../features/auth/domain/usecases/sign_in_use_case.dart';
import '../../features/auth/domain/usecases/sign_out_use_case.dart';
import '../../features/auth/domain/usecases/sign_up_use_case.dart';
import '../../features/auth/domain/usecases/watch_current_user_use_case.dart';
import '../../features/company/data/datasources/company_remote_data_source.dart';
import '../../features/company/data/repositories/company_repository_impl.dart';
import '../../features/company/domain/repositories/company_repository.dart';
import '../../features/company/domain/usecases/approve_company_use_case.dart';
import '../../features/company/domain/usecases/create_company_use_case.dart';
import '../../features/company/domain/usecases/get_company_by_id_use_case.dart';
import '../../features/company/domain/usecases/reject_company_use_case.dart';
import '../../features/company/domain/usecases/update_company_use_case.dart';
import '../../features/company/domain/usecases/watch_companies_by_status_use_case.dart';
import '../../features/company/domain/usecases/watch_my_company_use_case.dart';
import '../../features/dashboard/domain/usecases/get_latest_open_postings_use_case.dart';
import '../../features/interview/data/datasources/interview_remote_data_source.dart';
import '../../features/interview/data/repositories/interview_repository_impl.dart';
import '../../features/interview/domain/repositories/interview_repository.dart';
import '../../features/interview/domain/usecases/cancel_interview_use_case.dart';
import '../../features/interview/domain/usecases/get_interview_use_case.dart';
import '../../features/interview/domain/usecases/record_interview_result_use_case.dart';
import '../../features/interview/domain/usecases/schedule_interview_use_case.dart';
import '../../features/interview/domain/usecases/update_interview_use_case.dart';
import '../../features/interview/domain/usecases/watch_application_interviews_use_case.dart';
import '../../features/interview/domain/usecases/watch_my_interviews_use_case.dart';
import '../../features/notification/data/datasources/notification_remote_data_source.dart';
import '../../features/notification/data/repositories/notification_repository_impl.dart';
import '../../features/notification/data/repositories/notification_writer_impl.dart';
import '../../features/notification/domain/repositories/notification_repository.dart';
import '../../features/notification/domain/repositories/notification_writer.dart';
import '../../features/notification/domain/usecases/delete_notification_use_case.dart';
import '../../features/notification/domain/usecases/mark_all_notifications_as_read_use_case.dart';
import '../../features/notification/domain/usecases/mark_notification_as_read_use_case.dart';
import '../../features/notification/domain/usecases/watch_my_notifications_use_case.dart';
import '../../features/notification/domain/usecases/watch_unread_count_use_case.dart';
import '../../features/posting/data/datasources/posting_remote_data_source.dart';
import '../../features/posting/data/datasources/saved_posting_remote_data_source.dart';
import '../../features/posting/data/repositories/posting_repository_impl.dart';
import '../../features/posting/data/repositories/saved_posting_repository_impl.dart';
import '../../features/posting/domain/repositories/posting_repository.dart';
import '../../features/posting/domain/repositories/saved_posting_repository.dart';
import '../../features/posting/domain/usecases/change_posting_status_use_case.dart';
import '../../features/posting/domain/usecases/create_posting_use_case.dart';
import '../../features/posting/domain/usecases/delete_posting_use_case.dart';
import '../../features/posting/domain/usecases/get_company_published_postings_use_case.dart';
import '../../features/posting/domain/usecases/get_posting_by_id_use_case.dart';
import '../../features/posting/domain/usecases/get_published_postings_use_case.dart';
import '../../features/posting/domain/usecases/remove_posting_by_career_center_use_case.dart';
import '../../features/posting/domain/usecases/toggle_saved_posting_use_case.dart';
import '../../features/posting/domain/usecases/update_posting_use_case.dart';
import '../../features/posting/domain/usecases/watch_company_postings_use_case.dart';
import '../../features/posting/domain/usecases/watch_saved_postings_use_case.dart';
import '../../features/report/data/datasources/report_remote_data_source.dart';
import '../../features/report/data/repositories/report_repository_impl.dart';
import '../../features/report/domain/repositories/report_repository.dart';
import '../../features/report/domain/usecases/get_acceptance_rate_use_case.dart';
import '../../features/report/domain/usecases/get_company_status_distribution_use_case.dart';
import '../../features/report/domain/usecases/get_most_applied_postings_use_case.dart';
import '../../features/report/domain/usecases/get_new_application_count_use_case.dart';
import '../../features/report/domain/usecases/get_sector_distribution_use_case.dart';
import '../../features/report/domain/usecases/get_system_count_use_case.dart';
import '../../features/role_management/data/datasources/role_remote_data_source.dart';
import '../../features/role_management/data/repositories/role_repository_impl.dart';
import '../../features/role_management/domain/repositories/role_repository.dart';
import '../../features/role_management/domain/usecases/update_role_permission_use_case.dart';
import '../../features/role_management/domain/usecases/watch_permissions_use_case.dart';
import '../../features/role_management/domain/usecases/watch_role_permissions_use_case.dart';
import '../../features/role_management/domain/usecases/watch_roles_use_case.dart';
import '../../features/student_cv/data/datasources/cv_remote_data_source.dart';
import '../../features/student_cv/data/repositories/cv_repository_impl.dart';
import '../../features/student_cv/domain/repositories/cv_repository.dart';
import '../../features/student_cv/domain/usecases/delete_cv_item_use_case.dart';
import '../../features/student_cv/domain/usecases/get_student_cv_use_case.dart';
import '../../features/student_cv/domain/usecases/save_cv_item_use_case.dart';
import '../../features/student_cv/domain/usecases/save_personal_info_use_case.dart';
import '../../features/student_cv/domain/usecases/watch_my_cv_use_case.dart';
import '../../features/system_data/data/datasources/lookup_remote_data_source.dart';
import '../../features/system_data/data/repositories/lookup_repository_impl.dart';
import '../../features/system_data/domain/repositories/lookup_repository.dart';
import '../../features/system_data/domain/usecases/get_cities_use_case.dart';
import '../../features/system_data/domain/usecases/get_sectors_use_case.dart';
import '../../features/system_data/domain/usecases/get_skills_use_case.dart';
import '../../features/system_data/domain/usecases/get_universities_use_case.dart';
import '../../features/system_data/domain/usecases/save_lookup_item_use_case.dart';
import '../../features/system_data/domain/usecases/set_lookup_item_active_use_case.dart';
import '../../features/user_management/data/datasources/audit_log_remote_data_source.dart';
import '../../features/user_management/data/datasources/user_admin_remote_data_source.dart';
import '../../features/user_management/data/repositories/audit_log_repository_impl.dart';
import '../../features/user_management/data/repositories/user_admin_repository_impl.dart';
import '../../features/user_management/domain/repositories/audit_log_repository.dart';
import '../../features/user_management/domain/repositories/user_admin_repository.dart';
import '../../features/user_management/domain/usecases/change_user_role_use_case.dart';
import '../../features/user_management/domain/usecases/get_user_by_id_use_case.dart';
import '../../features/user_management/domain/usecases/search_users_use_case.dart';
import '../../features/user_management/domain/usecases/set_user_active_use_case.dart';
import '../../features/user_management/domain/usecases/watch_audit_logs_use_case.dart';
import '../data/firestore_batch_writer.dart';
import '../data/firestore_transaction_runner.dart';
import '../utils/batch_writer.dart';

/// Uygulamadaki nesnelerin kayıt yeri. Gerçek sınıflar burada kaydedilir; onları kullanan kod yalnızca
/// soyut sınıfı bilir (Dependency Inversion).
final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // Dış servisler (Firebase)
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  // Factory: her toplu yazma kendi BatchWriter'ını kullanır.
  sl.registerFactory<BatchWriter>(() => FirestoreBatchWriter(sl()));
  sl.registerLazySingleton<TransactionRunner>(() => FirestoreTransactionRunner(sl()));

  // Diğer modüllerin toplu yazmalarına bildirim ve işlem kaydı ekleyen sınıflar
  sl.registerLazySingleton<NotificationWriter>(() => const NotificationWriterImpl());
  sl.registerLazySingleton<AuditLogRepository>(() => AuditLogRepositoryImpl(sl()));

  // Her modül kendi data source, repository ve use case'lerini aşağıda kaydeder.
  _registerAuth();
  _registerSystemData();
  _registerStudentCv();
  _registerCompany();
  _registerPosting();
  _registerApplication();
  _registerInterview();
  _registerNotification();
  _registerReport();
  _registerDashboard();
  _registerUserManagement();
  _registerRoleManagement();
}

void _registerAuth() {
  sl
    ..registerLazySingleton(() => AuthRemoteDataSource(sl(), sl()))
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerLazySingleton(() => SignInUseCase(sl()))
    ..registerLazySingleton(() => SignUpUseCase(sl()))
    ..registerLazySingleton(() => SignOutUseCase(sl()))
    ..registerLazySingleton(() => SendPasswordResetUseCase(sl()))
    ..registerLazySingleton(() => ChangePasswordUseCase(sl()))
    ..registerLazySingleton(() => DeleteAccountUseCase(sl()))
    ..registerLazySingleton(() => WatchCurrentUserUseCase(sl()));
}

void _registerSystemData() {
  sl
    ..registerLazySingleton(() => LookupRemoteDataSource(sl()))
    ..registerLazySingleton<LookupRepository>(() => LookupRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetCitiesUseCase(sl()))
    ..registerLazySingleton(() => GetSectorsUseCase(sl()))
    ..registerLazySingleton(() => GetSkillsUseCase(sl()))
    ..registerLazySingleton(() => GetUniversitiesUseCase(sl()))
    ..registerLazySingleton(() => SaveLookupItemUseCase(sl()))
    ..registerLazySingleton(() => SetLookupItemActiveUseCase(sl()));
}

void _registerStudentCv() {
  sl
    ..registerLazySingleton(() => CvRemoteDataSource(sl()))
    ..registerLazySingleton<CvRepository>(() => CvRepositoryImpl(sl()))
    ..registerLazySingleton(() => WatchMyCvUseCase(sl()))
    ..registerLazySingleton(() => GetStudentCvUseCase(sl()))
    ..registerLazySingleton(() => SavePersonalInfoUseCase(sl()))
    ..registerLazySingleton(() => SaveCvItemUseCase(sl()))
    ..registerLazySingleton(() => DeleteCvItemUseCase(sl()));
}

void _registerCompany() {
  sl
    ..registerLazySingleton(() => CompanyRemoteDataSource(sl()))
    ..registerLazySingleton<CompanyRepository>(
        () => CompanyRepositoryImpl(sl(), sl(), sl(), () => sl<BatchWriter>()))
    ..registerLazySingleton(() => CreateCompanyUseCase(sl()))
    ..registerLazySingleton(() => UpdateCompanyUseCase(sl()))
    ..registerLazySingleton(() => WatchMyCompanyUseCase(sl()))
    ..registerLazySingleton(() => GetCompanyByIdUseCase(sl()))
    ..registerLazySingleton(() => WatchCompaniesByStatusUseCase(sl()))
    ..registerLazySingleton(() => ApproveCompanyUseCase(sl()))
    ..registerLazySingleton(() => RejectCompanyUseCase(sl()));
}

void _registerPosting() {
  sl
    ..registerLazySingleton(() => PostingRemoteDataSource(sl()))
    ..registerLazySingleton(() => SavedPostingRemoteDataSource(sl()))
    ..registerLazySingleton<PostingRepository>(
        () => PostingRepositoryImpl(sl(), sl(), sl(), () => sl<BatchWriter>()))
    ..registerLazySingleton<SavedPostingRepository>(
        () => SavedPostingRepositoryImpl(sl(), () => sl<BatchWriter>()))
    ..registerLazySingleton(() => ChangePostingStatusUseCase(sl()))
    ..registerLazySingleton(() => CreatePostingUseCase(sl()))
    ..registerLazySingleton(() => DeletePostingUseCase(sl()))
    ..registerLazySingleton(() => GetCompanyPublishedPostingsUseCase(sl()))
    ..registerLazySingleton(() => GetPostingByIdUseCase(sl()))
    ..registerLazySingleton(() => GetPublishedPostingsUseCase(sl()))
    ..registerLazySingleton(() => RemovePostingByCareerCenterUseCase(sl()))
    ..registerLazySingleton(() => ToggleSavedPostingUseCase(sl()))
    ..registerLazySingleton(() => UpdatePostingUseCase(sl()))
    ..registerLazySingleton(() => WatchCompanyPostingsUseCase(sl()))
    ..registerLazySingleton(() => WatchSavedPostingsUseCase(sl()));
}

void _registerApplication() {
  sl
    ..registerLazySingleton(() => ApplicationRemoteDataSource(sl()))
    ..registerLazySingleton<ApplicationRepository>(() => ApplicationRepositoryImpl(sl(), sl(), sl()))
    ..registerLazySingleton(() => ApplyToPostingUseCase(sl()))
    ..registerLazySingleton(() => ChangeApplicationStatusUseCase(sl()))
    ..registerLazySingleton(() => WatchApplicationDetailUseCase(sl()))
    ..registerLazySingleton(() => WatchAllApplicationsUseCase(sl()))
    ..registerLazySingleton(() => WatchCompanyApplicationsUseCase(sl()))
    ..registerLazySingleton(() => WatchMyApplicationsUseCase(sl()))
    ..registerLazySingleton(() => WithdrawApplicationUseCase(sl()));
}

void _registerInterview() {
  sl
    ..registerLazySingleton(() => InterviewRemoteDataSource(sl()))
    ..registerLazySingleton<InterviewRepository>(() => InterviewRepositoryImpl(sl(), sl(), sl()))
    ..registerLazySingleton(() => CancelInterviewUseCase(sl()))
    ..registerLazySingleton(() => GetInterviewUseCase(sl()))
    ..registerLazySingleton(() => RecordInterviewResultUseCase(sl()))
    ..registerLazySingleton(() => ScheduleInterviewUseCase(sl()))
    ..registerLazySingleton(() => UpdateInterviewUseCase(sl()))
    ..registerLazySingleton(() => WatchApplicationInterviewsUseCase(sl()))
    ..registerLazySingleton(() => WatchMyInterviewsUseCase(sl()));
}

void _registerNotification() {
  sl
    ..registerLazySingleton(() => NotificationRemoteDataSource(sl()))
    ..registerLazySingleton<NotificationRepository>(
        () => NotificationRepositoryImpl(sl(), () => sl<BatchWriter>()))
    ..registerLazySingleton(() => DeleteNotificationUseCase(sl()))
    ..registerLazySingleton(() => MarkAllNotificationsAsReadUseCase(sl()))
    ..registerLazySingleton(() => MarkNotificationAsReadUseCase(sl()))
    ..registerLazySingleton(() => WatchMyNotificationsUseCase(sl()))
    ..registerLazySingleton(() => WatchUnreadCountUseCase(sl()));
}

void _registerReport() {
  sl
    ..registerLazySingleton(() => ReportRemoteDataSource(sl()))
    ..registerLazySingleton<ReportRepository>(() => ReportRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetSystemCountUseCase(sl()))
    ..registerLazySingleton(() => GetNewApplicationCountUseCase(sl()))
    ..registerLazySingleton(() => GetAcceptanceRateUseCase(sl()))
    ..registerLazySingleton(() => GetSectorDistributionUseCase(sl(), sl()))
    ..registerLazySingleton(() => GetMostAppliedPostingsUseCase(sl()))
    ..registerLazySingleton(() => GetCompanyStatusDistributionUseCase(sl()));
}

/// Ana sayfanın kendi verisi yoktur; diğer modüllerin repository'lerini kullanır.
void _registerDashboard() => sl.registerLazySingleton(() => GetLatestOpenPostingsUseCase(sl()));

void _registerUserManagement() {
  sl
    ..registerLazySingleton(() => AuditLogRemoteDataSource(sl()))
    ..registerLazySingleton(() => UserAdminRemoteDataSource(sl()))
    ..registerLazySingleton<UserAdminRepository>(
        () => UserAdminRepositoryImpl(sl(), sl(), () => sl<BatchWriter>()))
    ..registerLazySingleton(() => ChangeUserRoleUseCase(sl()))
    ..registerLazySingleton(() => GetUserByIdUseCase(sl()))
    ..registerLazySingleton(() => SearchUsersUseCase(sl()))
    ..registerLazySingleton(() => SetUserActiveUseCase(sl()))
    ..registerLazySingleton(() => WatchAuditLogsUseCase(sl()));
}

void _registerRoleManagement() {
  sl
    ..registerLazySingleton(() => RoleRemoteDataSource(sl()))
    ..registerLazySingleton<RoleRepository>(() => RoleRepositoryImpl(sl(), sl(), () => sl<BatchWriter>()))
    ..registerLazySingleton(() => UpdateRolePermissionUseCase(sl()))
    ..registerLazySingleton(() => WatchPermissionsUseCase(sl()))
    ..registerLazySingleton(() => WatchRolePermissionsUseCase(sl()))
    ..registerLazySingleton(() => WatchRolesUseCase(sl()));
}
