import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_status.dart';

/// Durum filtresi ve altında başvuru listesi. Şirket (S18) ve kariyer merkezi (S29) kullanır.
class ApplicationFilterList extends StatefulWidget {
  const ApplicationFilterList({
    super.key,
    required this.value,
    required this.limit,
    required this.cardBuilder,
    required this.onShowMore,
    required this.onRetry,
  });

  final AsyncValue<List<Application>> value;

  /// O an en fazla okunan kayıt sayısı.
  final int limit;
  final Widget Function(Application application) cardBuilder;
  final VoidCallback onShowMore;
  final VoidCallback onRetry;

  @override
  State<ApplicationFilterList> createState() => _ApplicationFilterListState();
}

class _ApplicationFilterListState extends State<ApplicationFilterList> {
  ApplicationStatus? _status;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ChoiceChipBar(
          values: ApplicationStatus.values,
          labelOf: (status) => status.displayName,
          selected: _status,
          onSelected: (status) => setState(() => _status = status),
        ),
        Expanded(
          child: AsyncValueView<List<Application>>(
            value: widget.value,
            keepPreviousData: true,
            onRetry: widget.onRetry,
            data: _buildList,
          ),
        ),
      ],
    );
  }

  Widget _buildList(List<Application> applications) {
    final visible = [
      for (final item in applications)
        if (_status == null || item.status == _status) item,
    ];
    // Liste sınıra ulaştıysa arkasında başka başvuru olabilir.
    final hasMore = applications.length >= widget.limit;
    return ListView(
      padding: AppScaffold.pagePaddingOf(context),
      children: [
        if (visible.isEmpty) const EmptyView(message: 'Bu filtreye uygun başvuru yok.', icon: Icons.people_outline),
        for (final application in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: widget.cardBuilder(application),
          ),
        if (hasMore) TextButton(onPressed: widget.onShowMore, child: const Text('Daha fazla göster')),
      ],
    );
  }
}
