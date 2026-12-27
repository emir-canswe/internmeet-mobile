import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/app_notification.dart';
import '../notification_route.dart';
import '../providers/notification_action_controller.dart';
import '../providers/notification_providers.dart';
import '../widgets/notification_tile.dart';

/// S23 – Bildirimler (FR-NOT-05).
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  /// Silinen satır, canlı liste güncellenene kadar burada gizlenir.
  final _deletedIds = <String>{};

  NotificationActionController get _actions => ref.read(notificationActionControllerProvider.notifier);

  void _open(AppNotification notification) {
    // Sayfa beklemeden açılır; okundu yapılamazsa bildirim okunmamış kalır.
    unawaited(_actions.markAsRead(notification));
    final route = notificationRouteOf(notification, ref.read(sessionProvider).role);
    if (route != null) context.push(route);
  }

  Future<void> _markAllAsRead() async {
    final failure = await _actions.markAllAsRead();
    if (failure != null && mounted) showAppSnackBar(context, failure.message, isError: true);
  }

  /// Silinemezse satır yerine döner.
  Future<bool> _delete(AppNotification notification) async {
    final failure = await _actions.delete(notification);
    if (failure != null && mounted) showAppSnackBar(context, failure.message, isError: true);
    return failure == null;
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(myNotificationsProvider);
    final limit = ref.watch(notificationsLimitProvider);
    final isBusy = ref.watch(notificationActionControllerProvider).isLoading;
    final hasUnread = value.value?.any((notification) => !notification.isRead) ?? false;
    return AppScaffold(
      title: 'Bildirimler',
      actions: [
        if (hasUnread)
          IconButton(
            tooltip: 'Tümünü okundu işaretle',
            onPressed: isBusy ? null : _markAllAsRead,
            icon: const Icon(Icons.done_all),
          ),
      ],
      body: AsyncValueView<List<AppNotification>>(
        value: value,
        keepPreviousData: true,
        onRetry: () => ref.invalidate(myNotificationsProvider),
        isEmpty: (notifications) => notifications.every((item) => _deletedIds.contains(item.id)),
        empty: const EmptyView(message: 'Bildiriminiz yok.', icon: Icons.notifications_none),
        data: (notifications) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.lg),
          children: [
            for (final notification in notifications)
              if (!_deletedIds.contains(notification.id))
                Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: _row(notification)),
            // Liste sınıra ulaştıysa arkasında başka bildirim olabilir.
            if (notifications.length >= limit)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: TextButton(
                  onPressed: ref.read(notificationsLimitProvider.notifier).showMore,
                  child: const Text('Daha fazla göster'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(AppNotification notification) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer, semanticLabel: 'Sil'),
      ),
      confirmDismiss: (_) => _delete(notification),
      onDismissed: (_) => setState(() => _deletedIds.add(notification.id!)),
      child: NotificationTile(notification: notification, onTap: () => _open(notification)),
    );
  }
}
