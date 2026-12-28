import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/provider_cache.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/usecases/delete_notification_use_case.dart';
import '../../domain/usecases/mark_all_notifications_as_read_use_case.dart';
import '../../domain/usecases/mark_notification_as_read_use_case.dart';
import '../../domain/usecases/watch_my_notifications_use_case.dart';
import '../../domain/usecases/watch_unread_count_use_case.dart';

/// get_it'teki use case'ler; testlerde sahteleriyle değiştirilir.
final watchMyNotificationsUseCaseProvider = Provider<WatchMyNotificationsUseCase>((ref) => sl());
final watchUnreadCountUseCaseProvider = Provider<WatchUnreadCountUseCase>((ref) => sl());
final markNotificationAsReadUseCaseProvider = Provider<MarkNotificationAsReadUseCase>((ref) => sl());
final markAllNotificationsAsReadUseCaseProvider = Provider<MarkAllNotificationsAsReadUseCase>((ref) => sl());
final deleteNotificationUseCaseProvider = Provider<DeleteNotificationUseCase>((ref) => sl());

/// Hata olursa kendiliğinden tekrar denenmez; kullanıcı "Tekrar dene"ye basar.
Duration? _noRetry(int retryCount, Object error) => null;

/// Listede o an okunan bildirim sayısı; "Daha fazla göster" ile 30'ar artar (NFR-05).
final notificationsLimitProvider =
    NotifierProvider.autoDispose<NotificationsLimit, int>(NotificationsLimit.new);

class NotificationsLimit extends Notifier<int> {
  static const pageSize = 30;

  @override
  int build() => pageSize;

  void showMore() => state += pageSize;
}

/// Giriş yapan kullanıcının bildirimleri, canlı.
final myNotificationsProvider = StreamProvider.autoDispose<List<AppNotification>>((ref) {
  final userId = ref.watch(sessionProvider.select((session) => session.userId));
  if (userId == null) return Stream.value(const []);
  return ref.cached(
      ref.watch(watchMyNotificationsUseCaseProvider)(userId, limit: ref.watch(notificationsLimitProvider)));
}, retry: _noRetry);

final _unreadCountStreamProvider = StreamProvider<int>((ref) {
  final userId = ref.watch(sessionProvider.select((session) => session.userId));
  return userId == null ? Stream.value(0) : ref.watch(watchUnreadCountUseCaseProvider)(userId);
}, retry: _noRetry);

/// `main.dart`'ta core'daki `unreadNotificationCountProvider`'ın yerine geçer.
/// Sayı okunamazsa rozet gizlenir; bu yüzden ekranlarda hata gösterilmez.
int unreadCountFromNotifications(Ref ref) => ref.watch(_unreadCountStreamProvider).value ?? 0;
