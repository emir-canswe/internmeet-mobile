import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../company/domain/entities/company.dart';
import '../../../company/presentation/providers/company_providers.dart';
import '../../domain/entities/posting.dart';
import '../providers/posting_providers.dart';
import '../widgets/posting_form.dart';

/// S17 – İlan Oluştur / Düzenle.
class PostingFormScreen extends ConsumerWidget {
  const PostingFormScreen({super.key, this.postingId});

  /// Yeni ilanda null.
  final String? postingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postingId = this.postingId;
    return AppScaffold(
      title: postingId == null ? 'Yeni İlan' : 'İlanı Düzenle',
      showNavigation: false,
      body: AsyncValueView<Company?>(
        value: ref.watch(myCompanyProvider),
        onRetry: () => ref.invalidate(myCompanyProvider),
        isEmpty: (company) => company == null,
        empty: EmptyView(
          message: 'İlan oluşturmak için önce şirket bilgilerinizi girin.',
          icon: Icons.business_outlined,
          actionLabel: 'Şirket profiline git',
          onAction: () => context.go(AppRoutes.companyProfile),
        ),
        data: (company) => postingId == null
            ? PostingForm(company: company!)
            : AsyncValueView<Posting>(
                value: ref.watch(postingByIdProvider(postingId)),
                onRetry: () => ref.invalidate(postingByIdProvider(postingId)),
                data: (posting) => PostingForm(company: company!, posting: posting),
              ),
      ),
    );
  }
}
