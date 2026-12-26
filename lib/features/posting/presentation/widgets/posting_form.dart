import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_date_field.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/form_page_layout.dart';
import '../../../company/domain/entities/company.dart';
import '../../../system_data/domain/entities/lookup_item.dart';
import '../../../system_data/presentation/providers/lookup_providers.dart';
import '../../../system_data/presentation/widgets/lookup_dropdown.dart';
import '../../../system_data/presentation/widgets/skill_multi_select.dart';
import '../../domain/entities/internship_type.dart';
import '../../domain/entities/posting.dart';
import '../../domain/entities/posting_info.dart';
import '../../domain/entities/work_mode.dart';
import '../../domain/services/posting_validators.dart';
import '../providers/posting_form_controller.dart';

/// İlan formu (FR-POST-01, FR-POST-02). Yeni ilanda sektör ve şehir şirketinkiyle dolu gelir.
class PostingForm extends ConsumerStatefulWidget {
  const PostingForm({super.key, required this.company, this.posting});

  final Company company;

  /// Yeni ilanda null.
  final Posting? posting;

  @override
  ConsumerState<PostingForm> createState() => _PostingFormState();
}

class _PostingFormState extends ConsumerState<PostingForm> {
  late final _info = widget.posting?.info;
  late final _title = TextEditingController(text: _info?.title);
  late final _description = TextEditingController(text: _info?.description);
  late final _duration = TextEditingController(text: _info?.durationWeeks.toString());
  late final _quota = TextEditingController(text: _info?.quota.toString());
  late String? _sectorId = _info?.sectorId ?? widget.company.info.sectorId;
  late String _sectorName = _info?.sectorName ?? widget.company.info.sectorName;
  late String? _cityId = _info?.cityId ?? widget.company.info.cityId;
  late String _cityName = _info?.cityName ?? widget.company.info.cityName;
  late WorkMode? _workMode = _info?.workMode;
  late InternshipType? _internshipType = _info?.internshipType;
  late DateTime? _deadline = _info?.deadline;
  late List<String> _skillIds = _info?.skillIds ?? const [];
  late List<String> _skillNames = _info?.skillNames ?? const [];

  @override
  void dispose() {
    for (final controller in [_title, _description, _duration, _quota]) {
      controller.dispose();
    }
    super.dispose();
  }

  PostingInfo _edited() => PostingInfo(
        title: _title.text.trim(),
        description: _description.text.trim(),
        sectorId: _sectorId!,
        sectorName: _sectorName,
        cityId: _cityId!,
        cityName: _cityName,
        workMode: _workMode!,
        internshipType: _internshipType!,
        durationWeeks: int.parse(_duration.text.trim()),
        quota: int.parse(_quota.text.trim()),
        deadline: _deadline!,
        skillIds: _skillIds,
        skillNames: _skillNames,
      );

  Future<Failure?> _save({required bool publish}) => ref.read(postingFormControllerProvider.notifier).save(
        _edited(),
        company: widget.company,
        posting: widget.posting,
        publish: publish,
      );

  void _close() => context.canPop() ? context.pop() : context.go(AppRoutes.companyPostings);

  @override
  Widget build(BuildContext context) {
    final posting = widget.posting;
    final now = DateTime.now();

    // Yayındaki ilanda tek buton: "Kaydet". Diğerlerinde "Yayınla" + yayınlamadan kaydetme.
    final isPublished = posting?.isPublished ?? false;
    final publishBlocker = !widget.company.isApproved
        ? 'Şirketiniz onaylanana kadar ilanı yalnızca taslak olarak kaydedebilirsiniz.'
        : posting != null && posting.isRemovedByCareerCenter
            ? 'Bu ilanı kariyer merkezi kaldırdı; yeniden yayınlanamaz.'
            : null;

    return FormPageLayout(
      isLoading: ref.watch(postingFormControllerProvider).isLoading,
      submitLabel: isPublished ? 'Kaydet' : 'Yayınla',
      successMessage: isPublished ? 'Kaydedildi.' : 'İlan yayında.',
      isSubmitEnabled: isPublished || publishBlocker == null,
      onSave: () => _save(publish: !isPublished),
      secondaryAction: isPublished
          ? null
          : (
              label: posting == null || posting.closedReason == null ? 'Taslak kaydet' : 'Yayınlamadan kaydet',
              onSave: () => _save(publish: false),
              successMessage: 'Kaydedildi.',
            ),
      onSaved: _close,
      onLeave: _close,
      fieldsBuilder: (enabled) => [
        AppTextField(
          label: 'Başlık',
          hint: 'Mobil Uygulama Stajyeri',
          controller: _title,
          validator: PostingValidators.title,
          prefixIcon: Icons.work_outline,
          enabled: enabled,
        ),
        AppTextField(
          label: 'Açıklama',
          controller: _description,
          validator: PostingValidators.description,
          maxLines: 6,
          maxLength: PostingValidators.maxDescriptionLength,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          enabled: enabled,
        ),
        LookupDropdown<Sector>(
          label: 'Sektör',
          provider: sectorsProvider,
          selectedId: _sectorId,
          requiredMessage: 'Sektör seçin.',
          prefixIcon: Icons.category_outlined,
          enabled: enabled,
          onChanged: (sector) => setState(() {
            _sectorId = sector.id;
            _sectorName = sector.name;
          }),
        ),
        LookupDropdown<City>(
          label: 'Şehir',
          provider: citiesProvider,
          selectedId: _cityId,
          requiredMessage: 'Şehir seçin.',
          prefixIcon: Icons.location_city_outlined,
          enabled: enabled,
          onChanged: (city) => setState(() {
            _cityId = city.id;
            _cityName = city.name;
          }),
        ),
        AppDropdownField<WorkMode>(
          label: 'Çalışma şekli',
          values: WorkMode.values,
          labelOf: (mode) => mode.displayName,
          value: _workMode,
          requiredMessage: 'Çalışma şeklini seçin.',
          prefixIcon: Icons.laptop_mac_outlined,
          enabled: enabled,
          onChanged: (mode) => _workMode = mode,
        ),
        AppDropdownField<InternshipType>(
          label: 'Staj türü',
          values: InternshipType.values,
          labelOf: (type) => type.displayName,
          value: _internshipType,
          requiredMessage: 'Staj türünü seçin.',
          prefixIcon: Icons.school_outlined,
          enabled: enabled,
          onChanged: (type) => _internshipType = type,
        ),
        AppTextField(
          label: 'Süre (hafta)',
          controller: _duration,
          validator: PostingValidators.durationWeeks,
          keyboardType: TextInputType.number,
          prefixIcon: Icons.schedule,
          enabled: enabled,
        ),
        AppTextField(
          label: 'Kontenjan',
          controller: _quota,
          validator: (value) => PostingValidators.quota(value, acceptedCount: posting?.acceptedCount ?? 0),
          keyboardType: TextInputType.number,
          prefixIcon: Icons.groups_outlined,
          enabled: enabled,
        ),
        AppDateField(
          label: 'Son başvuru tarihi',
          value: _deadline,
          firstDate: PostingValidators.firstDeadline(now),
          lastDate: PostingValidators.lastDeadline(now),
          initialPickerDate: now.add(const Duration(days: 30)),
          validator: (value) => PostingValidators.deadline(
            value == null ? null : PostingValidators.endOfDay(value),
            current: isPublished ? _info?.deadline : null,
          ),
          enabled: enabled,
          onChanged: (day) => setState(() => _deadline = PostingValidators.endOfDay(day)),
        ),
        SkillMultiSelect(
          label: 'Aranan yetenekler (isteğe bağlı)',
          selectedIds: _skillIds.toSet(),
          enabled: enabled,
          onChanged: (skills) => setState(() {
            _skillIds = [for (final skill in skills) skill.id];
            _skillNames = [for (final skill in skills) skill.name];
          }),
        ),
        if (publishBlocker != null && !isPublished)
          Text(publishBlocker, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }
}
