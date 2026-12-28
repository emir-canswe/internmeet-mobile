import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/audit_action.dart';
import '../../domain/entities/audit_log.dart';
import '../providers/audit_logs_provider.dart';
import '../widgets/audit_log_tile.dart';

/// S28 – İşlem Kayıtları (FR-ADM-07). Salt okunur: kayıtlar değiştirilemez ve silinemez (DB-11).
class AuditLogsScreen extends ConsumerStatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  ConsumerState<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends ConsumerState<AuditLogsScreen> {
  AuditAction? _action;

  @override
  Widget build(BuildContext context) {
    final action = _action;
    final limit = ref.watch(auditLogLimitProvider(action));
    return AppScaffold(
      title: 'İşlem Kayıtları',
      body: Column(
        children: [
          ChoiceChipBar(
            values: AuditAction.values,
            labelOf: (action) => action.displayName,
            selected: action,
            onSelected: (action) => setState(() => _action = action),
          ),
          Expanded(
            child: AsyncValueView<List<AuditLog>>(
              value: ref.watch(auditLogsProvider(action)),
              keepPreviousData: true,
              onRetry: () => ref.invalidate(auditLogsProvider(action)),
              isEmpty: (logs) => logs.isEmpty,
              empty: const EmptyView(message: 'Kayıt bulunmuyor.', icon: Icons.history),
              data: (logs) => ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.screen),
                // Liste sınıra ulaştıysa arkasında başka kayıt olabilir.
                itemCount: logs.length + (logs.length >= limit ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, index) => index == logs.length
                    ? TextButton(
                        onPressed: () => ref.read(auditLogLimitProvider(action).notifier).showMore(),
                        child: const Text('Daha fazla göster'),
                      )
                    : AuditLogTile(log: logs[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
