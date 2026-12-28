import 'package:flutter/material.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/app_spacing.dart';

/// Kayıtta hesap türü seçimi: iki büyük kart (AUTH-R1). Rol sonradan kullanıcı tarafından
/// değiştirilemediği için önceden seçili gelmez; yalnızca şirket girişinden gelene "Şirketim" seçilidir.
class RoleSelector extends FormField<AppRole> {
  RoleSelector({super.key, super.initialValue, super.enabled, super.onSaved})
      : super(
          validator: (role) => role == null ? 'Hesap türünü seçin.' : null,
          builder: (field) {
            final theme = Theme.of(field.context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, option) in _options.indexed) ...[
                        if (index > 0) const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _RoleCard(
                            option: option,
                            selected: field.value == option.role,
                            hasError: field.hasError,
                            onTap: enabled ? () => field.didChange(option.role) : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.lg),
                    child: Text(
                      field.errorText!,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            );
          },
        );

  static const _options = [
    _RoleOption(AppRole.student, 'Öğrenciyim', 'Staj arıyorum', Icons.school_outlined),
    _RoleOption(AppRole.company, 'Şirketim', 'Stajyer arıyorum', Icons.business_outlined),
  ];
}

class _RoleOption {
  const _RoleOption(this.role, this.title, this.description, this.icon);
  final AppRole role;
  final String title;
  final String description;
  final IconData icon;
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.option, required this.selected, required this.hasError, this.onTap});

  final _RoleOption option;
  final bool selected;
  final bool hasError;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppSpacing.controlRadius);
    final borderColor = selected
        ? scheme.primary
        : hasError
            ? scheme.error
            : scheme.outlineVariant;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: borderColor, width: selected ? 2 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.lg),
            child: Column(
              children: [
                Icon(
                  selected ? Icons.check_circle : option.icon,
                  size: 32,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  option.title,
                  textAlign: TextAlign.center,
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  option.description,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
