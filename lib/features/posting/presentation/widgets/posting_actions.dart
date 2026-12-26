import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../company/domain/entities/company.dart';
import '../../domain/entities/posting.dart';
import '../providers/posting_action_controller.dart';

/// Onay penceresi + işlem + sonuç mesajı. İlan kartı menüsü ve detay sayfası ortak kullanır.
class PostingActions {
  const PostingActions._();

  static Future<void> publish(BuildContext context, WidgetRef ref, Posting posting, Company company) => _run(
        context,
        () => ref.read(postingActionControllerProvider.notifier).publish(posting, company),
        success: 'İlan yayında.',
      );

  static Future<void> close(BuildContext context, WidgetRef ref, Posting posting, Company company) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'İlan kapatılsın mı?',
      message: '"${posting.info.title}" listeden kalkar ve yeni başvuru alamaz.',
      confirmLabel: 'Kapat',
    );
    if (!confirmed || !context.mounted) return;
    await _run(
      context,
      () => ref.read(postingActionControllerProvider.notifier).close(posting, company),
      success: 'İlan kapatıldı.',
    );
  }

  static Future<void> delete(BuildContext context, WidgetRef ref, Posting posting) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'İlan silinsin mi?',
      message: '"${posting.info.title}" kalıcı olarak silinir.',
      confirmLabel: 'Sil',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await _run(
      context,
      () => ref.read(postingActionControllerProvider.notifier).delete(posting),
      success: 'İlan silindi.',
    );
  }

  static Future<void> remove(BuildContext context, WidgetRef ref, Posting posting) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'İlan yayından kaldırılsın mı?',
      message: 'Şirkete bildirim gider ve şirket bu ilanı yeniden yayınlayamaz.',
      confirmLabel: 'Kaldır',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await _run(
      context,
      () => ref.read(postingActionControllerProvider.notifier).removeByCareerCenter(posting),
      success: 'İlan yayından kaldırıldı.',
    );
  }

  static Future<void> _run(
    BuildContext context,
    Future<Failure?> Function() action, {
    required String success,
  }) async {
    // Durumu değişen kart başka sekmeye geçip kapanır; mesaj kartın değil sayfanın üzerinden gösterilir.
    final page = Scaffold.of(context).context;
    final failure = await action();
    if (page.mounted) showAppSnackBar(page, failure?.message ?? success, isError: failure != null);
  }
}
