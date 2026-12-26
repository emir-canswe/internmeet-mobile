import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/session/session.dart';
import '../../../../../core/utils/validators.dart';
import '../../../../../core/widgets/app_date_field.dart';
import '../../../../../core/widgets/app_dropdown_field.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../auth/presentation/providers/current_user_provider.dart';
import '../../../../system_data/domain/entities/lookup_item.dart';
import '../../../../system_data/presentation/providers/lookup_providers.dart';
import '../../../../system_data/presentation/widgets/lookup_dropdown.dart';
import '../../../domain/entities/student_profile.dart';
import '../../../domain/services/cv_validators.dart';
import '../cv_texts.dart';
import 'cv_form_layout.dart';

/// Kişisel bilgiler formu (FR-CV-01).
class PersonalInfoForm extends ConsumerStatefulWidget {
  const PersonalInfoForm({super.key, this.profile});

  /// İlk kayıtta null.
  final StudentProfile? profile;

  @override
  ConsumerState<PersonalInfoForm> createState() => _PersonalInfoFormState();
}

class _PersonalInfoFormState extends ConsumerState<PersonalInfoForm> {
  late final _profile = widget.profile;
  // İlk kayıtta ad soyad, kayıt olurken yazılandan gelir.
  late final _fullName =
      TextEditingController(text: _profile?.fullName ?? ref.read(currentUserProvider).value?.fullName);
  late final _phone = TextEditingController(text: _profile?.phone);
  late final _department = TextEditingController(text: _profile?.department);
  late final _gpa = TextEditingController(text: _profile?.gpa == null ? null : gpaText(_profile!.gpa!));
  late final _about = TextEditingController(text: _profile?.about);
  late final _linkedin = TextEditingController(text: _profile?.linkedinUrl);
  late final _github = TextEditingController(text: _profile?.githubUrl);
  late DateTime? _birthDate = _profile?.birthDate;
  late String? _cityId = _profile?.cityId;
  late String? _universityId = _profile?.universityId;
  late int? _grade = _profile?.grade;

  @override
  void dispose() {
    for (final controller in [_fullName, _phone, _department, _gpa, _about, _linkedin, _github]) {
      controller.dispose();
    }
    super.dispose();
  }

  StudentProfile _edited() => StudentProfile(
        userId: ref.read(sessionProvider).userId!,
        fullName: _fullName.text.trim(),
        phone: CvValidators.normalizePhone(_phone.text),
        birthDate: _birthDate!,
        cityId: _cityId!,
        universityId: _universityId!,
        department: _department.text.trim(),
        grade: _grade!,
        gpa: CvValidators.parseGpa(_gpa.text),
        about: CvValidators.emptyToNull(_about.text),
        linkedinUrl: CvValidators.normalizeUrl(_linkedin.text),
        githubUrl: CvValidators.normalizeUrl(_github.text),
      );

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    return CvFormLayout(
      onSave: (controller) => controller.saveProfile(_edited()),
      fieldsBuilder: (enabled) => [
        AppTextField(
          label: 'Ad soyad',
          controller: _fullName,
          validator: Validators.fullName,
          prefixIcon: Icons.person_outline,
          enabled: enabled,
        ),
        AppTextField(
          label: 'Telefon',
          hint: '05XXXXXXXXX',
          controller: _phone,
          validator: CvValidators.phone,
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.phone_outlined,
          enabled: enabled,
        ),
        AppDateField(
          label: 'Doğum tarihi',
          value: _birthDate,
          firstDate: DateTime(today.year - CvValidators.maxAge - 1, today.month, today.day + 1),
          lastDate: DateTime(today.year - CvValidators.minAge, today.month, today.day),
          initialPickerDate: DateTime(today.year - 21, today.month, today.day),
          validator: CvValidators.birthDate,
          enabled: enabled,
          onChanged: (value) => setState(() => _birthDate = value),
        ),
        LookupDropdown<City>(
          label: 'Şehir',
          provider: citiesProvider,
          selectedId: _cityId,
          requiredMessage: 'Şehir seçin.',
          prefixIcon: Icons.location_city_outlined,
          enabled: enabled,
          onChanged: (city) => setState(() => _cityId = city.id),
        ),
        LookupDropdown<University>(
          label: 'Üniversite',
          provider: universitiesProvider,
          selectedId: _universityId,
          requiredMessage: 'Üniversite seçin.',
          prefixIcon: Icons.school_outlined,
          enabled: enabled,
          onChanged: (university) => setState(() => _universityId = university.id),
        ),
        AppTextField(
          label: 'Bölüm',
          controller: _department,
          validator: (value) => CvValidators.name(value, 'Bölüm'),
          prefixIcon: Icons.menu_book_outlined,
          enabled: enabled,
        ),
        AppDropdownField<int>(
          label: 'Sınıf',
          values: [for (var grade = 1; grade <= CvValidators.maxGrade; grade++) grade],
          labelOf: gradeText,
          value: _grade,
          requiredMessage: 'Sınıf seçin.',
          prefixIcon: Icons.stairs_outlined,
          enabled: enabled,
          onChanged: (value) => _grade = value,
        ),
        AppTextField(
          label: 'GNO (isteğe bağlı)',
          hint: '3.25',
          controller: _gpa,
          validator: CvValidators.gpa,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: Icons.grade_outlined,
          enabled: enabled,
        ),
        AppTextField(
          label: 'Hakkımda (isteğe bağlı)',
          controller: _about,
          validator: CvValidators.longText,
          maxLines: 5,
          maxLength: CvValidators.maxTextLength,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          enabled: enabled,
        ),
        AppTextField(
          label: 'LinkedIn (isteğe bağlı)',
          hint: 'linkedin.com/in/adiniz',
          controller: _linkedin,
          validator: CvValidators.linkedin,
          keyboardType: TextInputType.url,
          prefixIcon: Icons.link,
          enabled: enabled,
        ),
        AppTextField(
          label: 'GitHub (isteğe bağlı)',
          hint: 'github.com/adiniz',
          controller: _github,
          validator: CvValidators.github,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          prefixIcon: Icons.code,
          enabled: enabled,
        ),
      ],
    );
  }
}
