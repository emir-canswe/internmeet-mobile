import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../localization/turkish_date_picker_localizations.dart';
import '../utils/app_date_format.dart';

/// Dokununca takvim açan tarih alanı; hata mesajı alanın altında görünür (NFR-06).
class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.initialPickerDate,
    this.validator,
    this.enabled = true,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Tarih seçilmemişken takvimin açılacağı gün; verilmezse [lastDate].
  final DateTime? initialPickerDate;
  final String? Function(DateTime?)? validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      key: ValueKey(value), // değer dışarıdan değişirse alan da yenilensin
      initialValue: value,
      enabled: enabled,
      validator: validator,
      builder: (field) {
        Future<void> pick() async {
          FocusScope.of(context).unfocus();
          final picked = await showDatePicker(
            context: context,
            helpText: label,
            firstDate: firstDate,
            lastDate: lastDate,
            initialDate: _clamp(field.value ?? initialPickerDate ?? lastDate),
            builder: (context, child) => Localizations.override(
              context: context,
              delegates: const [TurkishDatePickerLocalizations.delegate],
              child: child,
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
                prefixIcon: const Icon(Icons.calendar_today_outlined),
              ),
              child: field.value == null ? null : Text(AppDateFormat.date(field.value!)),
            ),
          ),
        );
      },
    );
  }

  /// Takvim, izin verilen aralığın dışında bir günle açılamaz.
  DateTime _clamp(DateTime date) =>
      date.isBefore(firstDate) ? firstDate : (date.isAfter(lastDate) ? lastDate : date);
}
