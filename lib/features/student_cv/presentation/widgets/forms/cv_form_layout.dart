import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/errors/failure.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/widgets/form_page_layout.dart';
import '../../providers/cv_form_controller.dart';

/// CV formlarının ortak düzeni; kayıttan sonra CV profiline döner.
class CvFormLayout extends ConsumerWidget {
  const CvFormLayout({super.key, required this.fieldsBuilder, required this.onSave});

  final List<Widget> Function(bool enabled) fieldsBuilder;
  final Future<Failure?> Function(CvFormController controller) onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void close() => context.canPop() ? context.pop() : context.go(AppRoutes.cvProfile);
    return FormPageLayout(
      fieldsBuilder: fieldsBuilder,
      isLoading: ref.watch(cvFormControllerProvider).isLoading,
      onSave: () => onSave(ref.read(cvFormControllerProvider.notifier)),
      onSaved: close,
      onLeave: close,
    );
  }
}
