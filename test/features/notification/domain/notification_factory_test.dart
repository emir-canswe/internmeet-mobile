import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/features/notification/domain/entities/notification_factory.dart';
import 'package:internmeet_mobile/features/notification/domain/entities/notification_type.dart';

/// docs/modules/notification.md §6 (NOT-R1 … NOT-R6) ve T-NOT-01.
void main() {
  test('kabul edilen başvuru → öğrenciye "başvurunuz: Kabul Edildi" (T-NOT-01, NOT-R1)', () {
    final n = NotificationFactory.applicationStatusChanged(
      studentId: 's1',
      applicationId: 'p1_s1',
      postingTitle: 'Flutter Stajyeri',
      newStatus: 'accepted',
      actorId: 'c1',
    );
    expect(n.userId, 's1');
    expect(n.type, NotificationType.applicationStatus);
    expect(n.title, 'Başvuru durumunuz güncellendi');
    expect(n.body, 'Flutter Stajyeri başvurunuz: Kabul Edildi');
    expect(n.relatedType, NotificationRelatedType.application);
    expect(n.relatedId, 'p1_s1');
    expect(n.createdBy, 'c1');
  });

  test('yeni bildirim okunmamış, ID ve zaman sunucuya bırakılmış', () {
    final n = NotificationFactory.postingRemoved(
      companyOwnerId: 'c1',
      postingId: 'p1',
      postingTitle: 'Backend Stajyeri',
      actorId: 'cc1',
    );
    expect(n.isRead, isFalse);
    expect(n.id, isNull);
    expect(n.createdAt, isNull);
  });

  test('yeni başvuru → şirket sahibine (NOT-R2)', () {
    final n = NotificationFactory.newApplication(
      companyOwnerId: 'c1',
      applicationId: 'p1_s1',
      studentName: 'Ayşe Yılmaz',
      postingTitle: 'Flutter Stajyeri',
      actorId: 's1',
    );
    expect(n.userId, 'c1');
    expect(n.type, NotificationType.newApplication);
    expect(n.body, 'Ayşe Yılmaz, Flutter Stajyeri ilanınıza başvurdu');
  });

  test('şirket reddi gerekçeyi içerir (NOT-R3)', () {
    final n = NotificationFactory.companyRejected(
      companyOwnerId: 'c1',
      companyId: 'co1',
      reason: 'Vergi numarası doğrulanamadı',
      actorId: 'cc1',
    );
    expect(n.type, NotificationType.companyReview);
    expect(n.body, contains('Vergi numarası doğrulanamadı'));
    expect(n.relatedType, NotificationRelatedType.company);
  });

  test('mülakat daveti şirket adı ve tarih-saat içerir (NOT-R4)', () {
    final n = NotificationFactory.interviewScheduled(
      studentId: 's1',
      interviewId: 'i1',
      companyName: 'Acme',
      scheduledAt: DateTime(2026, 12, 20, 14, 30),
      actorId: 'c1',
    );
    expect(n.title, 'Mülakata davet edildiniz');
    expect(n.body, 'Acme – 20.12.2026 14:30');
    expect(n.relatedType, NotificationRelatedType.interview);
  });

  test('geri çekilen başvuru → şirket sahibine (NOT-R5)', () {
    final n = NotificationFactory.applicationWithdrawn(
      companyOwnerId: 'c1',
      applicationId: 'p1_s1',
      studentName: 'Ayşe Yılmaz',
      postingTitle: 'Flutter Stajyeri',
      actorId: 's1',
    );
    expect(n.userId, 'c1');
    expect(n.title, 'Başvuru geri çekildi');
  });

  test('bilinmeyen tür kodu "system" olarak okunur', () {
    expect(NotificationType.fromCode('eski_tur'), NotificationType.system);
    expect(NotificationType.fromCode('interview'), NotificationType.interview);
  });
}
