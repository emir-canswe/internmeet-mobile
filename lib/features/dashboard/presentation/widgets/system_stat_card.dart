import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../report/domain/entities/system_count.dart';
import '../../../report/presentation/providers/report_providers.dart';
import 'stat_card.dart';

/// Sistem geneli bir sayıyı kendi okuyan kart (FR-REP-01).
class SystemStatCard extends ConsumerWidget {
  const SystemStatCard(this.count, {super.key, this.onTap});

  final SystemCount count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (label, icon) = switch (count) {
      SystemCount.users => ('Kullanıcı', Icons.group_outlined),
      SystemCount.students => ('Öğrenci', Icons.school_outlined),
      SystemCount.companies => ('Şirket', Icons.business_outlined),
      SystemCount.pendingCompanies => ('Onay bekleyen şirket', Icons.hourglass_top),
      SystemCount.publishedPostings => ('Yayındaki ilan', Icons.work_outline),
      SystemCount.applications => ('Başvuru', Icons.assignment_outlined),
    };
    return StatCard(
      label: label,
      icon: icon,
      value: ref.watch(systemCountProvider(count)),
      onRetry: () => ref.invalidate(systemCountProvider(count)),
      onTap: onTap,
    );
  }
}
