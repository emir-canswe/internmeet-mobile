import 'package:flutter/material.dart';

import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/widgets/app_date_field.dart';
import '../../../domain/services/cv_validators.dart';

/// Eğitim ve deneyimdeki tarih aralığı. Bitişi null olan aralık "devam ediyor" demektir.
class PeriodController extends ChangeNotifier {
  PeriodController({DateTime? start, DateTime? end})
      : _start = start,
        _end = end,
        _isOngoing = start != null && end == null;

  DateTime? _start;
  DateTime? _end;
  bool _isOngoing;

  DateTime? get start => _start;
  DateTime? get end => _isOngoing ? null : _end;
  bool get isOngoing => _isOngoing;

  void setStart(DateTime value) => _change(() => _start = value);
  void setEnd(DateTime value) => _change(() => _end = value);
  void setOngoing(bool value) => _change(() => _isOngoing = value);

  void _change(void Function() change) {
    change();
    notifyListeners();
  }
}

class PeriodFields extends StatelessWidget {
  const PeriodFields({super.key, required this.controller, required this.enabled});

  final PeriodController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final firstDate = DateTime(today.year - 25);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          AppDateField(
            label: 'Başlangıç tarihi',
            value: controller.start,
            firstDate: firstDate,
            lastDate: today,
            validator: CvValidators.pastDate,
            enabled: enabled,
            onChanged: controller.setStart,
          ),
          // FormField: değişince formun "kaydedilmedi" uyarısı da çalışsın.
          FormField<bool>(
            initialValue: controller.isOngoing,
            builder: (field) => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Devam ediyor'),
              value: controller.isOngoing,
              onChanged: enabled
                  ? (value) {
                      field.didChange(value);
                      controller.setOngoing(value);
                    }
                  : null,
            ),
          ),
          if (!controller.isOngoing)
            AppDateField(
              label: 'Bitiş tarihi',
              value: controller.end,
              firstDate: firstDate,
              // Mezuniyet tarihi ileride olabilir.
              lastDate: DateTime(today.year + 10, 12, 31),
              initialPickerDate: today,
              validator: (value) => value == null
                  ? 'Bitiş tarihini seçin ya da "Devam ediyor"u açın.'
                  : CvValidators.endDate(value, start: controller.start),
              enabled: enabled,
              onChanged: controller.setEnd,
            ),
        ],
      ),
    );
  }
}
