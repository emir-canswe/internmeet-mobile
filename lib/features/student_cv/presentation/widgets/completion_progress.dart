import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/cv_section.dart';
import '../../domain/entities/student_cv.dart';
import '../../domain/services/cv_completion_calculator.dart';

/// Doluluk yüzdesi ve başvuru için eksik zorunlu bölümler (FR-CV-07, FR-CV-08).
class CompletionProgress extends StatelessWidget {
  const CompletionProgress({super.key, required this.cv});

  final StudentCv cv;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final completion = CvCompletionCalculator.calculate(cv);
    return AppCard(
      child: Row(
        spacing: AppSpacing.lg,
        children: [
          _ProgressRing(rate: completion.rate),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text('CV doluluk oranı', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  completion.isComplete ? 'CV tamam. İlanlara başvurabilirsiniz.' : _missingText(),
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _missingText() {
    final missing = [
      for (final section in CvCompletionCalculator.missingSections(cv))
        section == CvSection.personal ? 'kişisel bilgiler' : 'en az 1 eğitim',
    ];
    return 'Başvuru yapabilmek için eksik: ${missing.join(' ve ')}.';
  }
}

/// Ortasında yüzde yazan halka.
class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.rate});

  final int rate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 76,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: rate / 100,
            strokeWidth: 8,
            strokeAlign: CircularProgressIndicator.strokeAlignInside,
            strokeCap: StrokeCap.round,
            backgroundColor: scheme.primary.withValues(alpha: 0.12),
            semanticsLabel: 'CV doluluk oranı',
          ),
          Center(
            child: Text(
              '%$rate',
              textScaler: TextScaler.noScaling, // halka sabit boyutlu; büyük yazıda taşmasın
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
