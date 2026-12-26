import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../student_cv/presentation/providers/cv_providers.dart';
import '../../domain/entities/posting.dart';

/// S07'nin alt butonu: misafir ve öğrencinin durumuna göre değişir (docs/05 §7).
class ApplyButton extends ConsumerWidget {
  const ApplyButton({super.key, required this.posting});

  final Posting posting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!posting.isOpenForApplication) {
      return const AppButton(label: 'Başvurular kapandı', onPressed: null);
    }
    if (ref.watch(sessionProvider).role == AppRole.guest) {
      return AppButton(label: 'Başvurmak için giriş yap', onPressed: () => context.go(AppRoutes.login));
    }
    final cv = ref.watch(myCvProvider);
    if (cv.value case final cv? when !(cv.profile?.isCvComplete ?? false)) {
      return AppButton(label: 'Başvurmak için CV\'ni tamamla', onPressed: () => context.push(AppRoutes.cvProfile));
    }
    return AppButton(
      label: 'Başvur',
      isLoading: cv.isLoading && !cv.hasValue,
      // Başvuru işlemi Prompt 11'de (application modülü) buraya bağlanacak.
      onPressed: () => showAppSnackBar(context, 'Başvuru özelliği henüz hazır değil.'),
    );
  }
}
