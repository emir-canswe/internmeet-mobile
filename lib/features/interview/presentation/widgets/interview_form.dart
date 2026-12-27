import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_date_field.dart';
import '../../../../core/widgets/app_dropdown_field.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_time_field.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/form_page_layout.dart';
import '../../../application/domain/entities/application.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/interview_info.dart';
import '../../domain/entities/interview_type.dart';
import '../../domain/services/interview_validators.dart';
import '../providers/interview_action_controller.dart';
import 'interview_result_sheet.dart';

/// Mülakat formu (FR-INT-01, FR-INT-02).
class InterviewForm extends ConsumerStatefulWidget {
  /// Yeni mülakat.
  const InterviewForm.schedule(Application this.application, {super.key}) : interview = null;

  /// Planlanmış mülakatı düzenleme.
  const InterviewForm.edit(Interview this.interview, {super.key}) : application = null;

  final Application? application;
  final Interview? interview;

  @override
  ConsumerState<InterviewForm> createState() => _InterviewFormState();
}

class _InterviewFormState extends ConsumerState<InterviewForm> {
  static const _durations = [15, 30, 45, 60, 90, 120, 180];

  late final _info = widget.interview?.info;
  late final _link = TextEditingController(text: _info?.meetingLink);
  late final _location = TextEditingController(text: _info?.location);
  late final _note = TextEditingController(text: _info?.note);
  late DateTime? _date = _info?.scheduledAt;
  late TimeOfDay? _time = _info == null ? null : TimeOfDay.fromDateTime(_info.scheduledAt);
  late int _duration = _info?.durationMinutes ?? 30;
  late InterviewType _type = _info?.type ?? InterviewType.online;

  @override
  void dispose() {
    for (final controller in [_link, _location, _note]) {
      controller.dispose();
    }
    super.dispose();
  }

  static DateTime _join(DateTime date, TimeOfDay time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  String? _validateTime(TimeOfDay? time) {
    if (time == null) return 'Mülakat saatini seçin.';
    return _date == null ? null : InterviewValidators.scheduledAt(_join(_date!, time));
  }

  Future<Failure?> _save() {
    final controller = ref.read(interviewActionControllerProvider.notifier);
    final info = InterviewInfo(
      scheduledAt: _join(_date!, _time!),
      durationMinutes: _duration,
      type: _type,
      meetingLink: _link.text,
      location: _location.text,
      note: _note.text,
    );
    final interview = widget.interview;
    return interview == null
        ? controller.schedule(widget.application!, info)
        : controller.edit(interview, info);
  }

  void _close() => context.canPop() ? context.pop() : context.go(AppRoutes.companyApplications);

  Future<void> _cancelInterview(Interview interview) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Mülakat iptal edilsin mi?',
      message: '${interview.studentName} iptal bildirimi alacak. Bu işlem geri alınamaz.',
      confirmLabel: 'İptal et',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    final failure = await ref.read(interviewActionControllerProvider.notifier).cancel(interview);
    if (!mounted) return;
    showAppSnackBar(context, failure?.message ?? 'Mülakat iptal edildi.', isError: failure != null);
    if (failure == null) _close();
  }

  void _enterResult(Interview interview) => InterviewResultSheet.show(context, interview, onSaved: () {
        if (!mounted) return;
        showAppSnackBar(context, 'Mülakat sonucu kaydedildi.');
        _close();
      });

  @override
  Widget build(BuildContext context) {
    final interview = widget.interview;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return FormPageLayout(
      isLoading: ref.watch(interviewActionControllerProvider).isLoading,
      submitLabel: interview == null ? 'Mülakatı planla' : 'Değişiklikleri kaydet',
      successMessage: interview == null ? 'Mülakat planlandı.' : 'Mülakat güncellendi.',
      onSave: _save,
      onSaved: _close,
      onLeave: _close,
      fieldsBuilder: (enabled) => [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(interview?.studentName ?? widget.application!.studentName,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            Text(interview?.postingTitle ?? widget.application!.postingTitle, style: text.bodyLarge),
          ],
        ),
        if (interview != null)
          _ManageButtons(
            onCancel: enabled ? () => _cancelInterview(interview) : null,
            onEnterResult: enabled && interview.hasStarted ? () => _enterResult(interview) : null,
          ),
        AppDateField(
          label: 'Tarih',
          value: _date,
          firstDate: today,
          lastDate: today.add(const Duration(days: 365)),
          initialPickerDate: today,
          validator: (date) => date == null ? 'Mülakat tarihini seçin.' : null,
          enabled: enabled,
          onChanged: (date) => setState(() => _date = date),
        ),
        AppTimeField(
          label: 'Saat',
          value: _time,
          validator: _validateTime,
          enabled: enabled,
          onChanged: (time) => setState(() => _time = time),
        ),
        AppDropdownField<int>(
          label: 'Süre',
          values: _durations,
          labelOf: (minutes) => '$minutes dakika',
          // Listede olmayan bir süre kayıtlıysa seçim boş gelir.
          value: _durations.contains(_duration) ? _duration : null,
          requiredMessage: 'Süreyi seçin.',
          prefixIcon: Icons.timelapse,
          enabled: enabled,
          onChanged: (minutes) => _duration = minutes,
        ),
        AppDropdownField<InterviewType>(
          label: 'Tür',
          values: InterviewType.values,
          labelOf: (type) => type.displayName,
          value: _type,
          prefixIcon: Icons.people_outline,
          enabled: enabled,
          onChanged: (type) => setState(() => _type = type),
        ),
        switch (_type) {
          InterviewType.online => AppTextField(
              key: const ValueKey('link'),
              label: 'Toplantı linki',
              hint: 'https://meet.google.com/...',
              controller: _link,
              validator: InterviewValidators.meetingLink,
              prefixIcon: Icons.link,
              keyboardType: TextInputType.url,
              enabled: enabled,
            ),
          InterviewType.onsite => AppTextField(
              key: const ValueKey('location'),
              label: 'Adres',
              controller: _location,
              validator: InterviewValidators.location,
              prefixIcon: Icons.place_outlined,
              enabled: enabled,
            ),
        },
        AppTextField(
          label: 'Not (isteğe bağlı)',
          hint: 'Öğrencinin bilmesi gerekenler',
          controller: _note,
          validator: InterviewValidators.note,
          maxLines: 3,
          maxLength: InterviewValidators.maxNoteLength,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          enabled: enabled,
        ),
      ],
    );
  }
}

/// Düzenleme ekranının ek işlemleri: iptal ve saati gelmişse sonuç girme.
class _ManageButtons extends StatelessWidget {
  const _ManageButtons({required this.onCancel, required this.onEnterResult});

  final VoidCallback? onCancel;
  final VoidCallback? onEnterResult;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (onEnterResult != null)
          FilledButton.tonalIcon(
            onPressed: onEnterResult,
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('Sonuç gir'),
          ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: color, side: BorderSide(color: color)),
          onPressed: onCancel,
          icon: const Icon(Icons.event_busy_outlined),
          label: const Text('İptal et'),
        ),
      ],
    );
  }
}
