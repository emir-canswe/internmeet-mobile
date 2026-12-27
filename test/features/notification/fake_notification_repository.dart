import 'dart:async';
import 'dart:math';

import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/notification/domain/entities/app_notification.dart';
import 'package:internmeet_mobile/features/notification/domain/entities/notification_type.dart';
import 'package:internmeet_mobile/features/notification/domain/repositories/notification_repository.dart';

/// Bellekte çalışan sahte repository; değişiklikler canlı listeye ve sayıya yansır.
class FakeNotificationRepository implements NotificationRepository {
  final notifications = <AppNotification>[];
  Failure? nextFailure;
  final _changes = StreamController<void>.broadcast();

  int get unreadCount => notifications.where((item) => !item.isRead).length;

  void add(AppNotification notification) {
    notifications.insert(0, notification);
    _changes.add(null);
  }

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  Future<Result<void>> _write(void Function() action) async {
    if (nextFailure != null) return Error(nextFailure!);
    action();
    _changes.add(null);
    return const Success(null);
  }

  @override
  Stream<List<AppNotification>> watch(String userId, {required int limit}) =>
      _watch(() => notifications.take(limit).toList());

  @override
  Stream<int> watchUnreadCount(String userId, {required int limit}) => _watch(() => min(unreadCount, limit));

  @override
  Future<Result<void>> markAsRead(String notificationId) => _write(() {
        final index = notifications.indexWhere((item) => item.id == notificationId);
        notifications[index] = notifications[index].copyWith(isRead: true);
      });

  @override
  Future<Result<void>> markAllAsRead(String userId) => _write(() {
        for (final (index, item) in notifications.indexed.toList()) {
          notifications[index] = item.copyWith(isRead: true);
        }
      });

  @override
  Future<Result<void>> delete(String notificationId) =>
      _write(() => notifications.removeWhere((item) => item.id == notificationId));
}

AppNotification sampleNotification(
  String id, {
  String? title,
  NotificationType type = NotificationType.applicationStatus,
  NotificationRelatedType? relatedType = NotificationRelatedType.application,
  String? relatedId = 'p1_u1',
  bool isRead = false,
  Duration ago = const Duration(hours: 2),
}) =>
    AppNotification(
      id: id,
      userId: 'u1',
      type: type,
      title: title ?? 'Bildirim $id',
      body: 'Mobil Uygulama Stajyeri başvurunuz: İnceleniyor',
      relatedType: relatedType,
      relatedId: relatedId,
      isRead: isRead,
      createdBy: 'owner1',
      createdAt: DateTime.now().subtract(ago),
    );
