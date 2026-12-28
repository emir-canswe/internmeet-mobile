import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/permission.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../posting/domain/entities/posting.dart';
import '../../../student_cv/presentation/providers/cv_providers.dart';
import '../providers/application_providers.dart';
import 'cover_letter_sheet.dart';

/// S07'nin alt butonu: misafir ve öğrencinin durumuna göre değişir (docs/05 §7).
class ApplyButton extends ConsumerWidget {
  const ApplyButton({super.key, required this.posting});

  final Posting posting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const closed = AppButton(label: 'Başvurular kapandı', onPressed: null);
    if (ref.watch(sessionProvider).role == AppRole.guest) {
      return posting.isOpenForApplication
          ? AppButton(label: 'Başvurmak için giriş yap', onPressed: () => context.go(AppRoutes.login))
          : closed;
    }

    // Admin bu yetkiyi öğrenci rolünden kaldırabilir (ROLE-R2).
    if (!ref.watch(permissionServiceProvider).can(Permission.applicationCreate)) {
      return const AppButton(label: 'Başvuru yetkiniz yok', onPressed: null);
    }

    final applications = ref.watch(myApplicationsProvider);
    final existing =
        applications.value?.where((application) => application.postingId == posting.id).firstOrNull;
    if (existing != null) {
      return AppButton(label: 'Başvuruldu – ${existing.status.displayName}', onPressed: null);
    }
    if (!posting.isOpenForApplication) return closed;

    final cv = ref.watch(myCvProvider);
    final isLoading = (applications.isLoading && !applications.hasValue) || (cv.isLoading && !cv.hasValue);
    if (isLoading) return const AppButton(label: 'Başvur', isLoading: true, onPressed: null);
    if (cv.hasError || applications.hasError) {
      return AppButton(
        label: 'Bilgiler yüklenemedi, tekrar dene',
        icon: Icons.refresh,
        onPressed: () => ref
          ..invalidate(myCvProvider)
          ..invalidate(myApplicationsProvider),
      );
    }
    final profile = cv.value?.profile;
    if (profile == null || !profile.isCvComplete) {
      return AppButton(label: 'Başvurmak için CV\'ni tamamla', onPressed: () => context.push(AppRoutes.cvProfile));
    }
    return AppButton(label: 'Başvur', onPressed: () => CoverLetterSheet.show(context, posting, profile));
  }
}
