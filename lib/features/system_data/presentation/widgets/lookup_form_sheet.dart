import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_sheet.dart';
import '../../domain/entities/lookup_item.dart';
import '../../domain/usecases/save_lookup_item_use_case.dart';
import '../providers/lookup_admin_controller.dart';
import '../providers/lookup_providers.dart';
import 'lookup_dropdown.dart';

/// S27 – Sektör, üniversite ya da yetenek ekleme/düzenleme formu (FR-ADM-05).
class LookupFormSheet extends ConsumerStatefulWidget {
  const LookupFormSheet({super.key, required this.item, required this.title});

  /// Yeni kayıtta ID'si boş bir taslaktır.
  final LookupItem item;
  final String title;

  static Future<void> show(BuildContext context, {required LookupItem item, required String title}) =>
      FormSheet.show(context, LookupFormSheet(item: item, title: title));

  @override
  ConsumerState<LookupFormSheet> createState() => _LookupFormSheetState();
}

class _LookupFormSheetState extends ConsumerState<LookupFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item.name);
  late String? _cityId = switch (widget.item) {
    University(:final cityId) when cityId.isNotEmpty => cityId,
    _ => null,
  };
  late SkillCategory _category = switch (widget.item) {
    Skill(:final category) => category,
    _ => SkillCategory.technical,
  };
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  LookupItem _edited() {
    final item = widget.item;
    final name = _name.text.trim();
    return switch (item) {
      Sector() => Sector(id: item.id, name: name, isActive: item.isActive, order: item.order),
      University() => University(id: item.id, name: name, isActive: item.isActive, cityId: _cityId!),
      Skill() => Skill(id: item.id, name: name, isActive: item.isActive, category: _category),
      City() => item, // SYS-R5: şehirler için form açılmaz
    };
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    final failure = await ref.read(lookupAdminControllerProvider.notifier).save(_edited());
    if (!mounted) return;
    if (failure != null) {
      setState(() => _error = failure.message);
      return;
    }
    showAppSnackBar(context, 'Kaydedildi.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(lookupAdminControllerProvider).isLoading;
    return Form(
      key: _formKey,
      child: FormSheet(
        title: widget.title,
        isBusy: isLoading,
        errorMessage: _error,
        children: [
          AppTextField(
            label: 'Ad',
            controller: _name,
            validator: SaveLookupItemUseCase.validateName,
            textInputAction: TextInputAction.done,
            enabled: !isLoading,
          ),
          if (widget.item is University) ...[
            const SizedBox(height: AppSpacing.lg),
            LookupDropdown<City>(
              label: 'Şehir',
              provider: citiesProvider,
              selectedId: _cityId,
              requiredMessage: 'Şehir seçin.',
              prefixIcon: Icons.location_city_outlined,
              enabled: !isLoading,
              onChanged: (city) => setState(() => _cityId = city.id),
            ),
          ],
          if (widget.item is Skill) ...[
            const SizedBox(height: AppSpacing.lg),
            SegmentedButton<SkillCategory>(
              showSelectedIcon: false,
              segments: [
                for (final category in SkillCategory.values)
                  ButtonSegment(value: category, label: Text(category.displayName)),
              ],
              selected: {_category},
              onSelectionChanged: isLoading ? null : (value) => setState(() => _category = value.first),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: 'Kaydet', isLoading: isLoading, onPressed: _submit),
        ],
      ),
    );
  }
}
