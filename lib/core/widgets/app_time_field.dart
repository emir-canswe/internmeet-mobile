import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../localization/turkish_date_picker_localizations.dart';

/// Dokununca saat seçici açan alan; saat her zaman 24 saat biçimindedir. Tarih için `AppDateField` kullanılır.
class AppTimeField extends StatelessWidget {
  const AppTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.validator,
    this.enabled = true,
  });

  final String label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay> onChanged;
  final String? Function(TimeOfDay?)? validator;
  final bool enabled;

  static String format(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return FormField<TimeOfDay>(
      key: ValueKey(value), // değer dışarıdan değişirse alan da yenilensin
      initialValue: value,
      enabled: enabled,
      validator: validator,
      builder: (field) {
        Future<void> pick() async {
          FocusScope.of(context).unfocus();
          final picked = await showTimePicker(
            context: context,
            helpText: label,
            initialTime: field.value ?? const TimeOfDay(hour: 10, minute: 0),
            builder: (context, child) => Localizations.override(
              context: context,
              delegates: const [TurkishDatePickerLocalizations.delegate],
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                child: child!,
              ),
            ),
          );
          if (picked == null || !field.mounted) return;
          field.didChange(picked);
          onChanged(picked);
        }

        return Semantics(
          button: true,
          child: InkWell(
            onTap: enabled ? pick : null,
            borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
            child: InputDecorator(
              isEmpty: field.value == null,
              decoration: InputDecoration(
                labelText: label,
                enabled: enabled,
                errorText: field.errorText,
                errorMaxLines: 2,
                prefixIcon: const Icon(Icons.schedule),
              ),
              child: field.value == null ? null : Text(format(field.value!)),
            ),
          ),
        );
      },
    );
  }
}
