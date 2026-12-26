import 'package:flutter/material.dart';

/// Az sayıda sabit seçenek için açılır liste (ör. sınıf, dil seviyesi).
/// Uzun ve aramalı listelerde `LookupDropdown` kullanılır.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.values,
    required this.labelOf,
    required this.onChanged,
    this.value,
    this.requiredMessage,
    this.prefixIcon,
    this.enabled = true,
  });

  final String label;
  final List<T> values;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;
  final T? value;

  /// Verilirse alan zorunludur ve boş bırakılınca bu mesaj gösterilir.
  final String? requiredMessage;
  final IconData? prefixIcon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      validator: (value) => value == null ? requiredMessage : null,
      onChanged: enabled ? (value) => value == null ? null : onChanged(value) : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
      ),
      items: [
        for (final value in values)
          DropdownMenuItem(value: value, child: Text(labelOf(value), overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
