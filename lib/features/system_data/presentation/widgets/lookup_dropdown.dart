import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../domain/entities/lookup_item.dart';
import 'lookup_picker_sheet.dart';

/// Aramalı tek seçim alanı: sektör, şehir, üniversite. Listeyi [provider]'dan kendisi okur.
///
/// ```dart
/// LookupDropdown(label: 'Sektör', provider: sectorsProvider, selectedId: _sectorId, onChanged: ...)
/// ```
class LookupDropdown<T extends LookupItem> extends ConsumerWidget {
  const LookupDropdown({
    super.key,
    required this.label,
    required this.provider,
    required this.onChanged,
    this.selectedId,
    this.requiredMessage,
    this.prefixIcon,
    this.subtitleOf,
    this.enabled = true,
  });

  final String label;
  final FutureProvider<List<T>> provider;
  final ValueChanged<T> onChanged;
  final String? selectedId;

  /// Verilirse alan zorunludur ve boş bırakılınca bu mesaj gösterilir.
  final String? requiredMessage;
  final IconData? prefixIcon;
  final String Function(T item)? subtitleOf;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(provider);
    final items = list.value ?? <T>[];
    return FormField<String>(
      key: ValueKey(selectedId), // seçim dışarıdan değişirse alan da yenilensin
      initialValue: selectedId,
      enabled: enabled,
      validator: (id) => id == null ? requiredMessage : null,
      builder: (field) {
        // Eski kayıtta seçilmiş ama sonradan pasifleşmiş kaydın adı da görünsün.
        final selectedName = items.where((item) => item.id == field.value).firstOrNull?.name;
        final failed = list.hasError && !list.isLoading;
        final canTap = enabled && (failed || list.hasValue);

        Future<void> onTap() async {
          if (failed) return ref.invalidate(provider);
          FocusScope.of(context).unfocus();
          final result = await LookupPickerSheet.show<T>(
            context,
            title: label,
            items: items,
            selectedIds: {?field.value},
            subtitleOf: subtitleOf,
          );
          if (result == null || !field.mounted) return;
          field.didChange(result.first);
          onChanged(items.firstWhere((item) => item.id == result.first));
        }

        return Semantics(
          button: true,
          child: InkWell(
            onTap: canTap ? onTap : null,
            borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
            child: InputDecorator(
              isEmpty: selectedName == null,
              decoration: InputDecoration(
                labelText: label,
                enabled: enabled,
                prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
                errorText: failed
                    ? '${AsyncValueView.messageOf(list.error!)} Tekrar denemek için dokunun.'
                    : field.errorText,
                suffixIcon: list.isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : Icon(failed ? Icons.refresh : Icons.arrow_drop_down),
              ),
              child: selectedName == null ? null : Text(selectedName, overflow: TextOverflow.ellipsis),
            ),
          ),
        );
      },
    );
  }
}
