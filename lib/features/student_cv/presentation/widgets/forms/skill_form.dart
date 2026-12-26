import 'package:flutter/material.dart';

import '../../../../../core/widgets/app_dropdown_field.dart';
import '../../../../system_data/domain/entities/lookup_item.dart';
import '../../../../system_data/presentation/providers/lookup_providers.dart';
import '../../../../system_data/presentation/widgets/lookup_dropdown.dart';
import '../../../domain/entities/cv_item.dart';
import 'cv_form_layout.dart';

/// Yetenek ve seviye formu (FR-CV-04). Düzenlerken yalnızca seviye değişir (CV-R5).
class SkillForm extends StatefulWidget {
  const SkillForm({super.key, this.item});

  final StudentSkill? item;

  @override
  State<SkillForm> createState() => _SkillFormState();
}

class _SkillFormState extends State<SkillForm> {
  late final _item = widget.item;
  late String? _skillId = _item?.skillId;
  late String? _skillName = _item?.skillName;
  late SkillLevel? _level = _item?.level;

  @override
  Widget build(BuildContext context) {
    return CvFormLayout(
      onSave: (controller) => controller.saveItem(
        StudentSkill(id: _item?.id ?? '', skillId: _skillId!, skillName: _skillName!, level: _level!),
      ),
      fieldsBuilder: (enabled) => [
        LookupDropdown<Skill>(
          label: 'Yetenek',
          provider: skillsProvider,
          selectedId: _skillId,
          requiredMessage: 'Yetenek seçin.',
          prefixIcon: Icons.lightbulb_outline,
          subtitleOf: (skill) => skill.category.displayName,
          enabled: enabled && _item == null,
          onChanged: (skill) => setState(() {
            _skillId = skill.id;
            _skillName = skill.name;
          }),
        ),
        AppDropdownField<SkillLevel>(
          label: 'Seviye',
          values: SkillLevel.values,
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
