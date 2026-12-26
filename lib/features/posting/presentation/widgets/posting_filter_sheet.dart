import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/form_sheet.dart';
import '../../../system_data/domain/entities/lookup_item.dart';
import '../../../system_data/presentation/providers/lookup_providers.dart';
import '../../../system_data/presentation/widgets/lookup_dropdown.dart';
import '../../domain/entities/internship_type.dart';
import '../../domain/entities/posting_filter.dart';
import '../../domain/entities/work_mode.dart';

/// S06 filtre sayfası: şehir, sektör, çalışma şekli, staj türü (FR-SRCH-03).
class PostingFilterSheet extends StatefulWidget {
  const PostingFilterSheet({super.key, required this.filter, required this.onApply});

  final PostingFilter filter;
  final ValueChanged<PostingFilter> onApply;

  static Future<void> show(BuildContext context, PostingFilter filter, ValueChanged<PostingFilter> onApply) =>
      FormSheet.show(context, PostingFilterSheet(filter: filter, onApply: onApply));

  @override
  State<PostingFilterSheet> createState() => _PostingFilterSheetState();
}

class _PostingFilterSheetState extends State<PostingFilterSheet> {
  late City? _city = widget.filter.city;
  late Sector? _sector = widget.filter.sector;
  late WorkMode? _workMode = widget.filter.workMode;
  late InternshipType? _internshipType = widget.filter.internshipType;

  void _apply() {
    Navigator.of(context).pop();
    widget.onApply(PostingFilter(
      keyword: widget.filter.keyword,
      city: _city,
      sector: _sector,
      workMode: _workMode,
      internshipType: _internshipType,
    ));
  }

  void _clear() => setState(() {
        _city = null;
        _sector = null;
        _workMode = null;
        _internshipType = null;
      });

  @override
  Widget build(BuildContext context) {
    return FormSheet(
      title: 'Filtrele',
      isBusy: false,
      children: [
        LookupDropdown<City>(
          label: 'Şehir',
          provider: citiesProvider,
          selectedId: _city?.id,
          prefixIcon: Icons.location_city_outlined,
          onChanged: (city) => setState(() => _city = city),
        ),
        const SizedBox(height: AppSpacing.lg),
        LookupDropdown<Sector>(
          label: 'Sektör',
          provider: sectorsProvider,
          selectedId: _sector?.id,
          prefixIcon: Icons.category_outlined,
          onChanged: (sector) => setState(() => _sector = sector),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Choices<WorkMode>(
          title: 'Çalışma şekli',
          values: WorkMode.values,
          labelOf: (mode) => mode.displayName,
          selected: _workMode,
          onChanged: (mode) => setState(() => _workMode = mode),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Choices<InternshipType>(
          title: 'Staj türü',
          values: InternshipType.values,
          labelOf: (type) => type.displayName,
          selected: _internshipType,
          onChanged: (type) => setState(() => _internshipType = type),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(label: 'Uygula', onPressed: _apply),
        const SizedBox(height: AppSpacing.sm),
        TextButton(onPressed: _clear, child: const Text('Seçimleri temizle')),
      ],
    );
  }
}

/// Tek seçimli etiketler; seçiliye tekrar dokununca seçim kalkar.
class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.title,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onChanged,
  });

  final String title;
  final List<T> values;
  final String Function(T value) labelOf;
  final T? selected;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final value in values)
              ChoiceChip(
                label: Text(labelOf(value)),
                selected: value == selected,
                onSelected: (isSelected) => onChanged(isSelected ? value : null),
              ),
          ],
        ),
      ],
    );
  }
}
