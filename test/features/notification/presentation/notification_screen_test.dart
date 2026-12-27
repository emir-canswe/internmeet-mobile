import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/router/app_router.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/core/session/unread_notifications.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/watch_application_detail_use_case.dart';
import 'package:internmeet_mobile/features/application/presentation/providers/application_providers.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/watch_application_interviews_use_case.dart';
import 'package:internmeet_mobile/features/interview/presentation/providers/interview_providers.dart';
import 'package:internmeet_mobile/features/notification/domain/entities/notification_type.dart';
import 'package:internmeet_mobile/features/notification/domain/usecases/delete_notification_use_case.dart';
import 'package:internmeet_mobile/features/notification/domain/usecases/mark_all_notifications_as_read_use_case.dart';
import 'package:internmeet_mobile/features/notification/domain/usecases/mark_notification_as_read_use_case.dart';
import 'package:internmeet_mobile/features/notification/domain/usecases/watch_my_notifications_use_case.dart';
import 'package:internmeet_mobile/features/notification/domain/usecases/watch_unread_count_use_case.dart';
import 'package:internmeet_mobile/features/notification/presentation/notification_route.dart';
import 'package:internmeet_mobile/features/notification/presentation/providers/notification_providers.dart';

import '../../application/fake_application_repository.dart';
import '../../interview/fake_interview_repository.dart';
import '../fake_notification_repository.dart';

void main() {
  late FakeNotificationRepository repository;
  setUp(() => repository = FakeNotificationRepository());

  Future<void> open(WidgetTester tester, {Size size = const Size(400, 860)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWithValue(const Session(role: AppRole.student, userId: 'u1')),
      currentUserProvider.overrideWith((ref) => Stream.value(const AppUser(
          uid: 'u1', email: 'test@test.com', fullName: 'Ali Veli', role: AppRole.student, isActive: true))),
      unreadNotificationCountProvider.overrideWith(unreadCountFromNotifications), // main.dart'taki gibi
      watchMyNotificationsUseCaseProvider.overrideWithValue(WatchMyNotificationsUseCase(repository)),
      watchUnreadCountUseCaseProvider.overrideWithValue(WatchUnreadCountUseCase(repository)),
      markNotificationAsReadUseCaseProvider.overrideWithValue(MarkNotificationAsReadUseCase(repository)),
      markAllNotificationsAsReadUseCaseProvider
          .overrideWithValue(MarkAllNotificationsAsReadUseCase(repository)),
      deleteNotificationUseCaseProvider.overrideWithValue(DeleteNotificationUseCase(repository)),
      watchApplicationDetailUseCaseProvider.overrideWithValue(WatchApplicationDetailUseCase(
          FakeApplicationRepository([sampleApplication(ApplicationStatus.reviewing)]))),
      watchApplicationInterviewsUseCaseProvider
          .overrideWithValue(WatchApplicationInterviewsUseCase(FakeInterviewRepository())),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const App()));
    await tester.pumpAndSettle();
    container.read(appRouterProvider).go(AppRoutes.notifications);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder badge(String label) => find.descendant(of: find.byType(Badge), matching: find.text(label));

  testWidgets('bildirim yokken açıklama görünür, rozet gizlidir (T-NOT-03)', (tester) async {
    await open(tester);
    expect(find.text('Bildiriminiz yok.'), findsOneWidget);
    expect(find.byTooltip('Tümünü okundu işaretle'), findsNothing);
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
  });

  testWidgets('yeni bildirim gelince rozet anında artar; dokuzdan sonrası "9+" (FR-NOT-06)', (tester) async {
    repository.add(sampleNotification('1'));
    await open(tester);
    expect(badge('1'), findsOneWidget);
    repository.add(sampleNotification('2'));
    await tester.pumpAndSettle();
    expect(badge('2'), findsOneWidget);
    for (var i = 3; i <= 12; i++) {
      repository.add(sampleNotification('$i'));
    }
    await tester.pumpAndSettle();
    expect(badge('9+'), findsOneWidget);
  });

  testWidgets('dokununca okundu olur ve başvuru detayı açılır (FR-NOT-05)', (tester) async {
    repository.add(sampleNotification('1'));
    await open(tester);
    expect(find.text('2 saat önce'), findsOneWidget);
    await tap(tester, find.text('Bildirim 1'));
    expect(find.text('Başvuru Detayı'), findsOneWidget);
    expect(repository.unreadCount, 0);
  });

  testWidgets('tümünü okundu işaretle (T-NOT-02)', (tester) async {
    repository
      ..add(sampleNotification('1'))
      ..add(sampleNotification('2'));
    await open(tester);
    await tap(tester, find.byTooltip('Tümünü okundu işaretle'));
    expect(repository.unreadCount, 0);
    expect(find.byTooltip('Tümünü okundu işaretle'), findsNothing);
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
  });

  testWidgets('kaydırınca silinir; silinemezse satır yerinde kalır', (tester) async {
    repository
      ..add(sampleNotification('1'))
      ..add(sampleNotification('2'));
    await open(tester);
    repository.nextFailure = const NetworkFailure();
    await tester.drag(find.text('Bildirim 1'), const Offset(-380, 0));
    await tester.pumpAndSettle();
    expect(find.text('Bildirim 1'), findsOneWidget);
    expect(find.text('İnternet bağlantısı yok.'), findsOneWidget);

    repository.nextFailure = null;
    await tester.drag(find.text('Bildirim 1'), const Offset(-380, 0));
    await tester.pumpAndSettle();
    expect(find.text('Bildirim 1'), findsNothing);
    expect(repository.notifications.single.id, '2');
  });

  testWidgets('30\'ar gösterilir, "Daha fazla göster" kaydırma yerini korur', (tester) async {
    for (var i = 1; i <= 35; i++) {
      repository.add(sampleNotification('$i')); // en yeni 35
    }
    await open(tester);
    await tester.scrollUntilVisible(find.text('Daha fazla göster'), 400, scrollable: find.byType(Scrollable).first);
    expect(find.text('Bildirim 6'), findsOneWidget);
    await tap(tester, find.text('Daha fazla göster'));
    expect(find.text('Bildirim 6'), findsOneWidget); // başa dönmedi
    await tester.scrollUntilVisible(find.text('Bildirim 1'), 400, scrollable: find.byType(Scrollable).first);
    expect(find.text('Daha fazla göster'), findsNothing);
  });

  test('ilgili sayfa role ve kayda göre seçilir', () {
    String? route(NotificationRelatedType? type, AppRole role, {String? id = 'x'}) =>
        notificationRouteOf(sampleNotification('1', relatedType: type, relatedId: id), role);
    expect(route(NotificationRelatedType.application, AppRole.student), '/applications/x');
    expect(route(NotificationRelatedType.application, AppRole.company), '/company/applicants/x');
    expect(route(NotificationRelatedType.posting, AppRole.company), '/postings/x');
    expect(route(NotificationRelatedType.company, AppRole.company), AppRoutes.companyProfile);
    expect(route(NotificationRelatedType.interview, AppRole.student), AppRoutes.myInterviews);
    expect(route(null, AppRole.student), isNull);
    expect(route(NotificationRelatedType.posting, AppRole.company, id: null), isNull);
  });

  testWidgets('küçük ekran ve büyük yazıda taşma olmaz (NFR-04)', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    repository.add(sampleNotification('1'));
    await open(tester, size: const Size(320, 568));
    expect(tester.takeException(), isNull);
  });
}
