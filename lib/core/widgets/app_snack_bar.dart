import 'package:flutter/material.dart';

/// İşlem sonucunu ekranın altında gösterir – docs/05 §1 "Geri bildirim".
/// [actionLabel] verilirse yanında buton olur (ör. "Geri al").
void showAppSnackBar(BuildContext context, String message, {bool isError = false, String? actionLabel, VoidCallback? onAction}) {
  final scheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? scheme.error : null,
        persist: false, // butonu olsa da kendiliğinden kapansın
        action: actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: isError ? scheme.onError : scheme.onInverseSurface,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: TextStyle(color: isError ? scheme.onError : null))),
          ],
        ),
      ),
    );
}
