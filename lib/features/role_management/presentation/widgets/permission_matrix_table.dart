import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/permission.dart';
import '../../domain/entities/role_definition.dart';

/// Bir rolün yetkileri: satırlar modül, sütunlar işlem (S26).
class PermissionMatrixTable extends StatelessWidget {
  const PermissionMatrixTable({super.key, required this.role, required this.descriptions, required this.onChanged});

  final RoleDefinition role;
  final Map<Permission, String> descriptions;

  /// null ise kayıt sürüyordur, kutular kilitlenir.
  final void Function(Permission permission, bool isGranted)? onChanged;

  /// Dar ekranda sütunlar sıkışmasın; tablo yana kayar.
  static const _minWidth = 340.0;

  @override
  Widget build(BuildContext context) {
    final modules = {for (final permission in Permission.values) permission.module: permission.moduleName};
    final actions = {for (final permission in Permission.values) permission.action: permission.actionName};
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final line = BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5));

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints.tightFor(
              width: constraints.maxWidth < _minWidth ? _minWidth : constraints.maxWidth),
          child: Table(
            columnWidths: const {0: FlexColumnWidth(2)},
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(horizontalInside: line),
            children: [
              TableRow(
                children: [
                  const SizedBox.shrink(),
                  for (final name in actions.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
              for (final MapEntry(key: module, value: name) in modules.entries)
                TableRow(
                  children: [
                    Text(name, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    for (final action in actions.keys) _cell(Permission.fromId('$module.$action')),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Modülde böyle bir işlem yoksa (ör. raporda silme) hücre boş kalır.
  Widget _cell(Permission? permission) {
    if (permission == null) return const SizedBox(height: 48);
    final isLocked = RoleDefinition.isLocked(role.role, permission);
    final description = descriptions[permission];
    final checkbox = Checkbox(
      value: role.permissions.contains(permission),
      semanticLabel: '${permission.moduleName}: ${permission.actionName}',
      onChanged: isLocked || onChanged == null ? null : (value) => onChanged!(permission, value!),
    );
    return Tooltip(
      message: isLocked ? 'Bu yetki admin rolünden kaldırılamaz.' : description ?? permission.actionName,
      child: checkbox,
    );
  }
}
