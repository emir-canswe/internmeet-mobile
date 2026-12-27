import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/app_notification.dart';
import 'notification_providers.dart';

final notificationActionControllerProvider =
    AsyncNotifierProvider.autoDispose<NotificationActionController, void>(NotificationActionController.new);

/// Okundu yapma ve silme. Toplu işlem sürerken loading; metotlar başarılıysa null döner.
class NotificationActionController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> markAsRead(AppNotification notification) async => notification.isRead
      ? null
      : _failureOf(await ref.read(markNotificationAsReadUseCaseProvider)(notification.id!));

  Future<Failure?> markAllAsRead() async {
    state = const AsyncLoading();
    final result =
        await ref.read(markAllNotificationsAsReadUseCaseProvider)(ref.read(sessionProvider).userId!);
    if (ref.mounted) state = const AsyncData(null);
    return _failureOf(result);
  }

  Future<Failure?> delete(AppNotification notification) async =>
      _failureOf(await ref.read(deleteNotificationUseCaseProvider)(notification.id!));

  static Failure? _failureOf(Result<void> result) =>
      result.when(success: (_) => null, failure: (failure) => failure);
}
