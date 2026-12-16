import 'package:intl/intl.dart';

import '../../../../core/constants/status_labels.dart';
import 'app_notification.dart';
import 'notification_type.dart';

/// Bildirim metinlerinin tek kaynağı – docs/modules/notification.md §6 (NOT-R1 … NOT-R6).
///
/// Diğer modüller (company, posting, application, interview) bildirimi kendileri yazmaz;
/// buradan üretip `NotificationRepository.addToBatch` ile ana işlemle aynı batch'e ekler.
/// Böylece metin değişirse tek dosya değişir (Single Responsibility).
abstract final class NotificationFactory {
  static final DateFormat _dateTime = DateFormat('dd.MM.yyyy HH:mm');

  /// NOT-R1 – Başvuru durumu değişti → öğrenci.
  static AppNotification applicationStatusChanged({
    required String studentId,
    required String applicationId,
    required String postingTitle,
    required String newStatus,
    required String actorId,
  }) =>
      AppNotification(
        userId: studentId,
        type: NotificationType.applicationStatus,
        title: 'Başvuru durumunuz güncellendi',
        body: '$postingTitle başvurunuz: ${StatusLabels.of(newStatus)}',
        relatedType: NotificationRelatedType.application,
        relatedId: applicationId,
        createdBy: actorId,
      );

  /// NOT-R2 – Yeni başvuru → şirket sahibi.
  static AppNotification newApplication({
    required String companyOwnerId,
    required String applicationId,
    required String studentName,
    required String postingTitle,
    required String actorId,
  }) =>
      AppNotification(
        userId: companyOwnerId,
        type: NotificationType.newApplication,
        title: 'Yeni başvuru',
        body: '$studentName, $postingTitle ilanınıza başvurdu',
        relatedType: NotificationRelatedType.application,
        relatedId: applicationId,
        createdBy: actorId,
      );

  /// NOT-R3 – Şirket onaylandı → şirket sahibi.
  static AppNotification companyApproved({
    required String companyOwnerId,
    required String companyId,
    required String actorId,
  }) =>
      AppNotification(
        userId: companyOwnerId,
        type: NotificationType.companyReview,
        title: 'Şirketiniz onaylandı',
        body: 'Artık staj ilanı yayınlayabilirsiniz.',
        relatedType: NotificationRelatedType.company,
        relatedId: companyId,
        createdBy: actorId,
      );

  /// NOT-R3 – Şirket reddedildi → şirket sahibi.
  static AppNotification companyRejected({
    required String companyOwnerId,
    required String companyId,
    required String reason,
    required String actorId,
  }) =>
      AppNotification(
        userId: companyOwnerId,
        type: NotificationType.companyReview,
        title: 'Şirket başvurunuz reddedildi',
        body: 'Şirket başvurunuz reddedildi: $reason',
        relatedType: NotificationRelatedType.company,
        relatedId: companyId,
        createdBy: actorId,
      );

  /// NOT-R4 – Mülakat planlandı → öğrenci.
  static AppNotification interviewScheduled({
    required String studentId,
    required String interviewId,
    required String companyName,
    required DateTime scheduledAt,
    required String actorId,
  }) =>
      _interview('Mülakata davet edildiniz', studentId, interviewId, companyName, scheduledAt, actorId);

  /// NOT-R4 – Mülakat güncellendi → öğrenci.
  static AppNotification interviewUpdated({
    required String studentId,
    required String interviewId,
    required String companyName,
    required DateTime scheduledAt,
    required String actorId,
  }) =>
      _interview('Mülakat bilgileri güncellendi', studentId, interviewId, companyName, scheduledAt, actorId);

  /// NOT-R4 – Mülakat iptal edildi → öğrenci.
  static AppNotification interviewCancelled({
    required String studentId,
    required String interviewId,
    required String companyName,
    required DateTime scheduledAt,
    required String actorId,
  }) =>
      _interview('Mülakat iptal edildi', studentId, interviewId, companyName, scheduledAt, actorId);

  /// NOT-R5 – Başvuru geri çekildi → şirket sahibi.
  static AppNotification applicationWithdrawn({
    required String companyOwnerId,
    required String applicationId,
    required String studentName,
    required String postingTitle,
    required String actorId,
  }) =>
      AppNotification(
        userId: companyOwnerId,
        type: NotificationType.applicationStatus,
        title: 'Başvuru geri çekildi',
        body: '$studentName, $postingTitle başvurusunu geri çekti',
        relatedType: NotificationRelatedType.application,
        relatedId: applicationId,
        createdBy: actorId,
      );

  /// NOT-R6 – İlan kariyer merkezince kaldırıldı → şirket sahibi.
  static AppNotification postingRemoved({
    required String companyOwnerId,
    required String postingId,
    required String postingTitle,
    required String actorId,
  }) =>
      AppNotification(
        userId: companyOwnerId,
        type: NotificationType.system,
        title: 'İlanınız yayından kaldırıldı',
        body: postingTitle,
        relatedType: NotificationRelatedType.posting,
        relatedId: postingId,
        createdBy: actorId,
      );

  static AppNotification _interview(
    String title,
    String studentId,
    String interviewId,
    String companyName,
    DateTime scheduledAt,
    String actorId,
  ) =>
      AppNotification(
        userId: studentId,
        type: NotificationType.interview,
        title: title,
        body: '$companyName – ${_dateTime.format(scheduledAt)}',
        relatedType: NotificationRelatedType.interview,
        relatedId: interviewId,
        createdBy: actorId,
      );
}
