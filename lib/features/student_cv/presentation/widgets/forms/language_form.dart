import 'package:flutter/material.dart';

import '../../../../../core/widgets/app_dropdown_field.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../domain/entities/cv_item.dart';
import '../../../domain/services/cv_validators.dart';
import 'cv_form_layout.dart';

/// Yabancı dil formu (FR-CV-06).
class LanguageForm extends StatefulWidget {
  const LanguageForm({super.key, this.item});

  final StudentLanguage? item;

  @override
  State<LanguageForm> createState() => _LanguageFormState();
}

class _LanguageFormState extends State<LanguageForm> {
  late final _item = widget.item;
  late final _language = TextEditingController(text: _item?.language);
  late LanguageLevel? _level = _item?.level;

  @override
  void dispose() {
    _language.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CvFormLayout(
      onSave: (controller) => controller.saveItem(
        StudentLanguage(id: _item?.id ?? '', language: _language.text.trim(), level: _level!),
      ),
      fieldsBuilder: (enabled) => [
        AppTextField(
          label: 'Dil',
          hint: 'İngilizce',
          controller: _language,
          validator: (value) => CvValidators.name(value, 'Dil'),
          textInputAction: TextInputAction.done,
          prefixIcon: Icons.translate,
          enabled: enabled,
        ),
        AppDropdownField<LanguageLevel>(
          label: 'Seviye',
          values: LanguageLevel.values,
          labelOf: (level) => level.displayName,
          value: _level,
          requiredMessage: 'Seviye seçin.',
          prefixIcon: Icons.signal_cellular_alt,
          enabled: enabled,
          onChanged: (value) => _level = value,
        ),
      ],
    );
  }
}
