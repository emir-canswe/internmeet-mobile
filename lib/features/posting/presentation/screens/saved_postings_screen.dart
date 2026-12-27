import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../domain/entities/saved_posting.dart';
import '../providers/saved_postings_provider.dart';

/// S13 – Kayıtlı İlanlar (FR-SAVE-02). Yana kaydırınca ya da yer imine dokununca kayıt kalkar.
class SavedPostingsScreen extends ConsumerStatefulWidget {
  const SavedPostingsScreen({super.key});

  @override
  ConsumerState<SavedPostingsScreen> createState() => _SavedPostingsScreenState();
}

class _SavedPostingsScreenState extends ConsumerState<SavedPostingsScreen> {
  /// Kaldırılan kart, sunucunun yanıtı beklenmeden listeden çıkar; işlem başarısızsa geri gelir.
  final _hiddenIds = <String>{};

  Future<void> _remove(SavedPosting posting) async {
    setState(() => _hiddenIds.add(posting.postingId));
    final failure =
        await ref.read(savedPostingControllerProvider.notifier).toggle(posting, isSaved: true);
    if (!mounted) return;
    if (failure != null) {
      setState(() => _hiddenIds.remove(posting.postingId));
      showAppSnackBar(context, failure.message, isError: true);
      return;
    }
    showAppSnackBar(
      context,
      'İlan kayıtlılardan çıkarıldı.',
      actionLabel: 'Geri al',
      onAction: () => _undo(posting),
    );
  }

  Future<void> _undo(SavedPosting posting) async {
    if (!mounted) return;
    final failure =
        await ref.read(savedPostingControllerProvider.notifier).toggle(posting, isSaved: false);
    if (!mounted) return;
    setState(() => _hiddenIds.remove(posting.postingId));
    if (failure != null) showAppSnackBar(context, failure.message, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(savedPostingControllerProvider); // ekran açıkken controller kapanmasın
    final saved = ref.watch(savedPostingsProvider).whenData(
        (postings) => postings.where((posting) => !_hiddenIds.contains(posting.postingId)).toList());
    return AppScaffold(
      title: 'Kayıtlı İlanlar',
      showNavigation: false,
      body: AsyncValueView<List<SavedPosting>>(
        value: saved,
        onRetry: () => ref.invalidate(savedPostingsProvider),
        isEmpty: (postings) => postings.isEmpty,
        empty: EmptyView(
          message: 'Kaydettiğiniz ilan yok.',
          icon: Icons.bookmark_border,
          actionLabel: 'İlanlara göz at',
          onAction: () => context.go(AppRoutes.postings),
        ),
        data: (postings) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.screen),
          itemCount: postings.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, index) => _SavedPostingCard(posting: postings[index], onRemove: _remove),
        ),
      ),
    );
  }
}

class _SavedPostingCard extends StatelessWidget {
  const _SavedPostingCard({required this.posting, required this.onRemove});

  final SavedPosting posting;
  final ValueChanged<SavedPosting> onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Dismissible(
      key: ValueKey(posting.postingId),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(posting),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.xl),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: Icon(Icons.bookmark_remove_outlined, color: scheme.onErrorContainer),
      ),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
        onTap: () => context.push(AppRoutes.postingDetailOf(posting.postingId)),
        child: Row(
          children: [
            InitialsAvatar(posting.companyName),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(posting.title, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(
                    '${posting.companyName} · ${posting.cityName}\n'
                    '${posting.isExpired ? 'Süresi doldu' : 'Son başvuru: ${AppDateFormat.date(posting.deadline)}'}',
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Kayıtlılardan çıkar',
              color: scheme.primary,
              icon: const Icon(Icons.bookmark),
              onPressed: () => onRemove(posting),
            ),
          ],
        ),
      ),
    );
  }
}
