import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/turkish_text.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/lookup_item.dart';

/// Aramalı seçim listesi. [LookupDropdown] tek, [SkillMultiSelect] çoklu seçimle kullanır.
class LookupPickerSheet<T extends LookupItem> extends StatefulWidget {
  const LookupPickerSheet({
    super.key,
    required this.title,
    required this.items,
    required this.selectedIds,
    this.multiple = false,
    this.subtitleOf,
  });

  final String title;
  final List<T> items;
  final Set<String> selectedIds;
  final bool multiple;
  final String Function(T item)? subtitleOf;

  /// Seçilen kayıtların ID'lerini döner; vazgeçilirse null. Pasif kayıtlar listelenmez (SYS-R2).
  static Future<Set<String>?> show<T extends LookupItem>(
    BuildContext context, {
    required String title,
    required List<T> items,
    required Set<String> selectedIds,
    bool multiple = false,
    String Function(T item)? subtitleOf,
  }) =>
      showModalBottomSheet<Set<String>>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 480),
        builder: (_) => LookupPickerSheet<T>(
          title: title,
          items: items.active,
          selectedIds: selectedIds,
          multiple: multiple,
          subtitleOf: subtitleOf,
        ),
      );

  @override
  State<LookupPickerSheet<T>> createState() => _LookupPickerSheetState<T>();
}

class _LookupPickerSheetState<T extends LookupItem> extends State<LookupPickerSheet<T>> {
  late final _selected = {...widget.selectedIds};
  String _query = '';

  void _onTap(T item) {
    if (!widget.multiple) {
      Navigator.of(context).pop({item.id});
      return;
    }
    setState(() => _selected.contains(item.id) ? _selected.remove(item.id) : _selected.add(item.id));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final visible = widget.items.where((item) => TurkishText.contains(item.name, _query)).toList();
    return Padding(
      // Klavye açılınca liste onun üstünde kalsın.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.85,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Text(widget.title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.sm),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(hintText: 'Ara...', prefixIcon: Icon(Icons.search), isDense: true),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? const SingleChildScrollView(child: EmptyView(message: 'Sonuç bulunamadı.', icon: Icons.search_off))
                  : ListView.builder(
                      itemCount: visible.length,
                      itemBuilder: (context, index) => _buildItem(context, visible[index]),
                    ),
            ),
            if (widget.multiple)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
                ),
                child: AppButton(
                  label: 'Tamam (${_selected.length})',
                  onPressed: () => Navigator.of(context).pop(_selected),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, T item) {
    final selected = _selected.contains(item.id);
    final subtitle = widget.subtitleOf == null ? null : Text(widget.subtitleOf!(item));
    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.xl);
    if (widget.multiple) {
      return CheckboxListTile(
        value: selected,
        onChanged: (_) => _onTap(item),
        title: Text(item.name),
        subtitle: subtitle,
        contentPadding: padding,
      );
    }
    return ListTile(
      selected: selected,
      title: Text(item.name),
      subtitle: subtitle,
      contentPadding: padding,
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: () => _onTap(item),
    );
  }
}
