import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/turkish_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/lookup_item.dart';
import '../providers/lookup_admin_controller.dart';

/// S27'nin bir sekmesi: arama kutusu + liste. [onEdit] verilmezse sekme salt okunurdur (şehirler, SYS-R5).
class LookupListTab<T extends LookupItem> extends ConsumerStatefulWidget {
  const LookupListTab({super.key, required this.provider, this.subtitleOf, this.onEdit});

  final FutureProvider<List<T>> provider;
  final String? Function(T item)? subtitleOf;
  final ValueChanged<T>? onEdit;

  @override
  ConsumerState<LookupListTab<T>> createState() => _LookupListTabState<T>();
}

class _LookupListTabState<T extends LookupItem> extends ConsumerState<LookupListTab<T>> {
  String _query = '';

  Future<void> _setActive(T item, bool isActive) async {
    if (!isActive) {
      final confirmed = await ConfirmDialog.show(
        context,
        title: 'Pasifleştir',
        message: '"${item.name}" formlarda artık görünmeyecek. Bunu kullanan eski kayıtlar etkilenmez.',
        confirmLabel: 'Pasifleştir',
        isDestructive: true,
      );
      if (!confirmed || !mounted) return;
    }
    final failure = await ref.read(lookupAdminControllerProvider.notifier).setActive(item, isActive: isActive);
    if (!mounted) return;
    showAppSnackBar(
      context,
      failure?.message ?? (isActive ? 'Aktifleştirildi.' : 'Pasifleştirildi.'),
      isError: failure != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AsyncValueView<List<T>>(
      value: ref.watch(widget.provider),
      onRetry: () => ref.invalidate(widget.provider),
      isEmpty: (items) => items.isEmpty,
      empty: const EmptyView(message: 'Henüz kayıt yok.'),
      data: (items) {
        final visible = items.where((item) => TurkishText.contains(item.name, _query)).toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.sm),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: '${items.length} kayıtta ara...',
                  prefixIcon: const Icon(Icons.search),
                  fillColor: Theme.of(context).cardTheme.color,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  isDense: true,
                ),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? const SingleChildScrollView(child: EmptyView(message: 'Sonuç bulunamadı.', icon: Icons.search_off))
                  : ListView.separated(
                      // Alttaki boşluk son satırın "Ekle" butonunun altında kalmasını önler.
                      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, 88),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, index) => _buildItem(visible[index]),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildItem(T item) {
    final scheme = Theme.of(context).colorScheme;
    final subtitle = [?widget.subtitleOf?.call(item), if (!item.isActive) 'Pasif'].join(' · ');
    final onEdit = widget.onEdit;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onEdit == null ? null : () => onEdit(item),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.xs),
        title: Text(
          item.name,
          style: TextStyle(fontWeight: FontWeight.w600, color: item.isActive ? null : scheme.onSurfaceVariant),
        ),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        trailing: onEdit == null
            ? null
            : PopupMenuButton<void Function()>(
                tooltip: '${item.name} işlemleri',
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  PopupMenuItem(value: () => onEdit(item), child: const Text('Düzenle')),
                  PopupMenuItem(
                    value: () => _setActive(item, !item.isActive),
                    child: Text(item.isActive ? 'Pasifleştir' : 'Aktifleştir'),
                  ),
                ],
              ),
      ),
    );
  }
}
