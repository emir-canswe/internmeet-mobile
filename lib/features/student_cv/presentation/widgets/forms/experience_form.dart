import 'package:flutter/material.dart';

import '../../../../../core/utils/validators.dart';
import '../../../../../core/widgets/app_dropdown_field.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../domain/entities/cv_item.dart';
import '../../../domain/services/cv_validators.dart';
import 'cv_form_layout.dart';
import 'period_fields.dart';

/// İş, staj, proje ve gönüllülük formu (FR-CV-03).
class ExperienceForm extends StatefulWidget {
  const ExperienceForm({super.key, this.item});

  final Experience? item;

  @override
  State<ExperienceForm> createState() => _ExperienceFormState();
}

class _ExperienceFormState extends State<ExperienceForm> {
  late final _item = widget.item;
  late final _title = TextEditingController(text: _item?.title);
  late final _organization = TextEditingController(text: _item?.organization);
  late final _description = TextEditingController(text: _item?.description);
  late final _period = PeriodController(start: _item?.startDate, end: _item?.endDate);
  late ExperienceType? _type = _item?.type;

  @override
  void dispose() {
    _title.dispose();
    _organization.dispose();
    _description.dispose();
    _period.dispose();
    super.dispose();
  }

  Experience _edited() => Experience(
        id: _item?.id ?? '',
        type: _type!,
        title: _title.text.trim(),
        organization: _organization.text.trim(),
        description: Validators.emptyToNull(_description.text),
        startDate: _period.start!,
        endDate: _period.end,
      );

  @override
  Widget build(BuildContext context) {
    return CvFormLayout(
      onSave: (controller) => controller.saveItem(_edited()),
      fieldsBuilder: (enabled) => [
        AppDropdownField<ExperienceType>(
          label: 'Tür',
          values: ExperienceType.values,
          labelOf: (type) => type.displayName,
          value: _type,
          requiredMessage: 'Tür seçin.',
          prefixIcon: Icons.category_outlined,
          enabled: enabled,
          onChanged: (value) => _type = value,
        ),
        AppTextField(
          label: 'Pozisyon / proje adı',
          controller: _title,
          validator: (value) => CvValidators.name(value, 'Pozisyon / proje adı'),
          prefixIcon: Icons.work_outline,
          enabled: enabled,
        ),
        AppTextField(
          label: 'Kurum adı',
          controller: _organization,
          validator: (value) => CvValidators.name(value, 'Kurum adı'),
          prefixIcon: Icons.business_outlined,
          enabled: enabled,
        ),
        PeriodFields(controller: _period, enabled: enabled),
        AppTextField(
          label: 'Açıklama (isteğe bağlı)',
          controller: _description,
          validator: CvValidators.longText,
          maxLines: 5,
          maxLength: CvValidators.maxTextLength,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          enabled: enabled,
        ),
      ],
    );
  }
}
