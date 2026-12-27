import '../../../core/constants/app_role.dart';
import '../../../core/router/app_routes.dart';
import '../domain/entities/app_notification.dart';
import '../domain/entities/notification_type.dart';

/// Bildirime dokununca açılacak sayfa; ilgili kayıt yoksa null (docs/modules/notification.md §6).
String? notificationRouteOf(AppNotification notification, AppRole role) {
  final id = notification.relatedId;
  if (id == null) return null;
  return switch (notification.relatedType) {
    // Aynı başvuruyu öğrenci S12'de, şirket S19'da görür.
    NotificationRelatedType.application =>
      role == AppRole.company ? AppRoutes.applicantDetailOf(id) : AppRoutes.applicationDetailOf(id),
    NotificationRelatedType.posting => AppRoutes.postingDetailOf(id),
    // Bu bildirim yalnızca şirketin sahibine gider.
    NotificationRelatedType.company => AppRoutes.companyProfile,
    // Tek mülakatın ayrı sayfası yoktur.
    NotificationRelatedType.interview => AppRoutes.myInterviews,
    null => null,
  };
}
