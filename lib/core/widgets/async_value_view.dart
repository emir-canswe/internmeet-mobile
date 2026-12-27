import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/failure.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// Riverpod [AsyncValue]'yu Loading / Error / Empty / Data görünümlerine çevirir.
/// Her veri ekranı bu widget'ı kullanır – docs/05 §3.1 (NFR-03).
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.isEmpty,
    this.empty,
    this.onRetry,
    this.keepPreviousData = false,
    this.compact = false,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;

  /// Veri boş sayılıyorsa true döner (ör. `(list) => list.isEmpty`).
  final bool Function(T data)? isEmpty;

  /// Boş durumda gösterilecek görünüm.
  final EmptyView? empty;

  final VoidCallback? onRetry;

  /// true ise liste uzatılırken eski kayıtlar ekranda kalır ("Daha fazla göster").
  final bool keepPreviousData;

  /// Kart içinde kullanılırken hata görünümü küçük çizilir.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnReload: keepPreviousData,
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(message: messageOf(error), onRetry: onRetry, compact: compact),
      data: (d) {
        if (isEmpty != null && isEmpty!(d)) {
          return empty ?? const EmptyView(message: 'Gösterilecek kayıt yok.');
        }
        return data(d);
      },
    );
  }

  static String messageOf(Object error) =>
      error is Failure ? error.message : 'Beklenmeyen bir hata oluştu.';
}
