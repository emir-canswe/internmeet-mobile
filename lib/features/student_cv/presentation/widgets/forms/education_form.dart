import 'package:flutter/material.dart';

import '../../../../../core/widgets/app_dropdown_field.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../domain/entities/cv_item.dart';
import '../../../domain/services/cv_validators.dart';
import '../cv_texts.dart';
import 'cv_form_layout.dart';
import 'period_fields.dart';

/// Eğitim formu (FR-CV-02).
class EducationForm extends StatefulWidget {
  const EducationForm({super.key, this.item});

  final Education? item;

  @override
  State<EducationForm> createState() => _EducationFormState();
}

class _EducationFormState extends State<EducationForm> {
  late final _item = widget.item;
  late final _school = TextEditingController(text: _item?.schoolName);
  late final _department = TextEditingController(text: _item?.department);
  late final _gpa = TextEditingController(text: _item?.gpa == null ? null : gpaText(_item!.gpa!));
  late final _period = PeriodController(start: _item?.startDate, end: _item?.endDate);
  late EducationDegree? _degree = _item?.degree;

  @override
  void dispose() {
    _school.dispose();
    _department.dispose();
    _gpa.dispose();
    _period.dispose();
    super.dispose();
  }

  Education _edited() => Education(
        id: _item?.id ?? '',
        schoolName: _school.text.trim(),
        department: _department.text.trim(),
        degree: _degree!,
        startDate: _period.start!,
        endDate: _period.end,
        gpa: CvValidators.parseGpa(_gpa.text),
      );

  @override
  Widget build(BuildContext context) {
    return CvFormLayout(
      onSave: (controller) => controller.saveItem(_edited()),
      fieldsBuilder: (enabled) => [
        AppTextField(
          label: 'Okul adı',
          controller: _school,
          validator: (value) => CvValidators.name(value, 'Okul adı'),
          prefixIcon: Icons.school_outlined,
          enabled: enabled,
        ),
        AppTextField(
          label: 'Bölüm',
          controller: _department,
          validator: (value) => CvValidators.name(value, 'Bölüm'),
          prefixIcon: Icons.menu_book_outlined,
          enabled: enabled,
        ),
        AppDropdownField<EducationDegree>(
          label: 'Derece',
          values: EducationDegree.values,
          labelOf: (degree) => degree.displayName,
          value: _degree,
          requiredMessage: 'Derece seçin.',
          prefixIcon: Icons.workspace_premium_outlined,
          enabled: enabled,
          onChanged: (value) => _degree = value,
        ),
        PeriodFields(controller: _period, enabled: enabled),
        AppTextField(
          label: 'Ortalama (isteğe bağlı)',
          hint: '3.25',
          controller: _gpa,
          validator: CvValidators.gpa,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          prefixIcon: Icons.grade_outlined,
          enabled: enabled,
        ),
      ],
    );
  }
}
