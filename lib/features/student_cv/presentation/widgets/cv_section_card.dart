import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/cv_item.dart';
import '../../domain/entities/cv_section.dart';
import '../../domain/entities/student_cv.dart';
import 'cv_texts.dart';
import 'personal_info_view.dart';

/// CV'nin tek bölümü. İşlev verilmezse salt okunurdur; şirketin gördüğü CV'de de kullanılır.
class CvSectionCard extends StatelessWidget {
  const CvSectionCard({super.key, required this.cv, required this.section, this.onAdd, this.onEdit, this.onDelete});

  final StudentCv cv;
  final CvSection section;

  /// Yeni kayıt ekler; kişisel bilgilerde aynı form düzenleme için de açılır.
  final VoidCallback? onAdd;
  final ValueChanged<CvItem>? onEdit;
  final ValueChanged<CvItem>? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final items = cv.itemsOf(section);
    final isPersonal = section == CvSection.personal;
    final isEmpty = isPersonal ? cv.profile == null : items.isEmpty;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(section.icon, color: scheme.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(section.title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                ),
                if (onAdd != null && !isEmpty)
                  TextButton.icon(
                    onPressed: onAdd,
                    icon: Icon(isPersonal ? Icons.edit_outlined : Icons.add, size: 18),
                    label: Text(isPersonal ? 'Düzenle' : 'Ekle'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (isEmpty)
              EmptyView(
                message: section.emptyMessage,
                icon: section.icon,
                actionLabel: 'Ekle',
                onAction: onAdd,
                compact: true,
              )
            else if (isPersonal)
              PersonalInfoView(profile: cv.profile!)
            else
              for (final (index, item) in items.indexed) ...[
                if (index > 0) const Divider(height: AppSpacing.lg),
                _ItemRow(item: item, onEdit: onEdit, onDelete: onDelete),
              ],
          ],
        ),
      ),
    );
  }
}

enum _ItemAction { edit, delete }

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, this.onEdit, this.onDelete});

  final CvItem item;
  final ValueChanged<CvItem>? onEdit;
  final ValueChanged<CvItem>? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.titleText, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                for (final detail in item.detailTexts)
                  Text(detail, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
        if (onEdit != null && onDelete != null)
          PopupMenuButton<_ItemAction>(
            tooltip: '${item.titleText} işlemleri',
            onSelected: (action) => switch (action) {
              _ItemAction.edit => onEdit!(item),
              _ItemAction.delete => onDelete!(item),
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: _ItemAction.edit, child: Text('Düzenle')),
              PopupMenuItem(value: _ItemAction.delete, child: Text('Sil')),
            ],
          ),
      ],
    );
  }
}
