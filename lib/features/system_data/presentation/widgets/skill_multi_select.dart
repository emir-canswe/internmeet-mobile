import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../domain/entities/lookup_item.dart';
import '../providers/lookup_providers.dart';
import 'lookup_picker_sheet.dart';

/// Birden çok yetenek seçme alanı: seçilenler etiket olarak görünür, "Yetenek ekle" listeyi açar.
class SkillMultiSelect extends ConsumerWidget {
  const SkillMultiSelect({
    super.key,
    required this.selectedIds,
    required this.onChanged,
    this.label = 'Yetenekler',
    this.enabled = true,
  });

  final Set<String> selectedIds;
  final ValueChanged<List<Skill>> onChanged;
  final String label;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(skillsProvider);
    final skills = list.value ?? const <Skill>[];
    void select(Set<String> ids) => onChanged([for (final skill in skills) if (ids.contains(skill.id)) skill]);

    Future<void> openPicker() async {
      final result = await LookupPickerSheet.show<Skill>(
        context,
        title: label,
        items: skills,
        selectedIds: selectedIds,
        multiple: true,
        subtitleOf: (skill) => skill.category.displayName,
      );
      if (result != null) select(result);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        if (list.hasError && !list.isLoading)
          TextButton.icon(
            onPressed: () => ref.invalidate(skillsProvider),
            icon: const Icon(Icons.refresh),
            label: Text('${AsyncValueView.messageOf(list.error!)} Tekrar dene'),
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final skill in skills)
                if (selectedIds.contains(skill.id))
                  InputChip(
                    label: Text(skill.name),
                    deleteButtonTooltipMessage: 'Kaldır',
                    onDeleted: enabled ? () => select({...selectedIds}..remove(skill.id)) : null,
                  ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 18),
                label: const Text('Yetenek ekle'),
                onPressed: enabled && list.hasValue ? openPicker : null,
              ),
            ],
          ),
      ],
    );
  }
}
