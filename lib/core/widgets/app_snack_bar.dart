import 'package:flutter/material.dart';

/// İşlem sonucunu ekranın altında gösterir – docs/05 §1 "Geri bildirim".
/// [actionLabel] verilirse yanında buton olur (ör. "Geri al"). [bottomInset], altta sabit duran butonun yüksekliğidir;
/// mesaj onun üstünde görünür.
void showAppSnackBar(BuildContext context, String message, {bool isError = false,
    String? actionLabel, VoidCallback? onAction, double bottomInset = 0}) {
  final scheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? scheme.error : null,
        margin: bottomInset == 0 ? null : EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 8),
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
