import 'package:flutter/material.dart';

import '../../../../../core/utils/validators.dart';
import '../../../../../core/widgets/app_date_field.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../domain/entities/cv_item.dart';
import '../../../domain/services/cv_validators.dart';
import 'cv_form_layout.dart';

/// Sertifika formu (FR-CV-05).
class CertificateForm extends StatefulWidget {
  const CertificateForm({super.key, this.item});

  final Certificate? item;

  @override
  State<CertificateForm> createState() => _CertificateFormState();
}

class _CertificateFormState extends State<CertificateForm> {
  late final _item = widget.item;
  late final _name = TextEditingController(text: _item?.name);
  late final _issuer = TextEditingController(text: _item?.issuer);
  late final _url = TextEditingController(text: _item?.credentialUrl);
  late DateTime? _issueDate = _item?.issueDate;

  @override
  void dispose() {
    _name.dispose();
    _issuer.dispose();
    _url.dispose();
    super.dispose();
  }

  Certificate _edited() => Certificate(
        id: _item?.id ?? '',
        name: _name.text.trim(),
        issuer: _issuer.text.trim(),
        issueDate: _issueDate!,
        credentialUrl: Validators.normalizeUrl(_url.text),
      );

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    return CvFormLayout(
      onSave: (controller) => controller.saveItem(_edited()),
      fieldsBuilder: (enabled) => [
        AppTextField(
          label: 'Sertifika adı',
          controller: _name,
          validator: (value) => CvValidators.name(value, 'Sertifika adı'),
          prefixIcon: Icons.workspace_premium_outlined,
          enabled: enabled,
        ),
        AppTextField(
          label: 'Veren kurum',
          controller: _issuer,
          validator: (value) => CvValidators.name(value, 'Veren kurum'),
          prefixIcon: Icons.business_outlined,
          enabled: enabled,
        ),
        AppDateField(
          label: 'Veriliş tarihi',
          value: _issueDate,
          firstDate: DateTime(today.year - 25),
          lastDate: today,
          validator: CvValidators.pastDate,
          enabled: enabled,
          onChanged: (value) => setState(() => _issueDate = value),
        ),
        AppTextField(
          label: 'Doğrulama linki (isteğe bağlı)',
          controller: _url,
          validator: Validators.url,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          prefixIcon: Icons.link,
          enabled: enabled,
        ),
      ],
    );
  }
}
