import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/unread_notifications.dart';

/// İkonun köşesinde okunmamış bildirim sayısını gösterir; sayı 0 ise görünmez (FR-NOT-06).
class UnreadBadge extends ConsumerWidget {
  const UnreadBadge({super.key, required this.child});

  final Widget child;

  static const _maxShown = 9;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadNotificationCountProvider);
    final label = count > _maxShown ? '$_maxShown+' : '$count';
    return Badge(
      isLabelVisible: count > 0,
      label: Text(label, semanticsLabel: '$label okunmamış'),
      child: child,
    );
  }
}
