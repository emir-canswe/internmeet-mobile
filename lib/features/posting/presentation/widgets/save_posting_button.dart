import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/permission.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/role_gate.dart';
import '../../domain/entities/posting.dart';
import '../../domain/entities/saved_posting.dart';
import '../providers/saved_postings_provider.dart';

/// Yer imi butonu; yalnızca öğrenci görür (FR-SAVE-01).
class SavePostingButton extends StatelessWidget {
  const SavePostingButton({super.key, required this.posting});

  final Posting posting;

  @override
  Widget build(BuildContext context) =>
      RoleGate(permission: Permission.savedCreate, child: _Button(posting: posting));
}

class _Button extends ConsumerWidget {
  const _Button({required this.posting});

  final Posting posting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved = ref.watch(isPostingSavedProvider(posting.id));
    final isBusy = ref.watch(savedPostingControllerProvider).contains(posting.id);

    Future<void> toggle() async {
      final failure = await ref
          .read(savedPostingControllerProvider.notifier)
          .toggle(SavedPosting.of(posting), isSaved: isSaved!);
      if (!context.mounted) return;
      showAppSnackBar(
        context,
        failure?.message ?? (isSaved ? 'İlan kayıtlılardan çıkarıldı.' : 'İlan kaydedildi.'),
        isError: failure != null,
      );
    }

    return IconButton(
      tooltip: isSaved == true ? 'Kayıtlılardan çıkar' : 'Kaydet',
      color: Theme.of(context).colorScheme.primary,
      onPressed: isSaved == null || isBusy ? null : toggle,
      icon: Icon(isSaved == true ? Icons.bookmark : Icons.bookmark_border),
    );
  }
}
