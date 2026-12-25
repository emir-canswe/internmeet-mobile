import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';

/// Kişisel veri onayı (authentication.md §8). Metin okunabilsin diye bağlantı alttan açılan sayfayı gösterir.
class KvkkConsentField extends FormField<bool> {
  KvkkConsentField({super.key, super.enabled})
      : super(
          initialValue: false,
          validator: (accepted) => accepted == true ? null : 'Devam etmek için onay vermelisiniz.',
          builder: (field) {
            final theme = Theme.of(field.context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  value: field.value,
                  onChanged: enabled ? field.didChange : null,
                  isError: field.hasError,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Kişisel verilerimin staj başvurusu amacıyla işlenmesini kabul ediyorum.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.lg),
                    child: Text(
                      field.errorText!,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
                TextButton(
                  onPressed: () => _showInfo(field.context),
                  child: const Text('Verilerim nasıl kullanılıyor?'),
                ),
              ],
            );
          },
        );

  static const _items = [
    ('Ne kaydediyoruz?', 'Ad soyad, e-posta ve senin gireceğin CV ya da şirket bilgileri.'),
    ('Kim görebilir?',
        'CV\'ni yalnızca başvurduğun şirketler, kariyer merkezi ve sistem yöneticisi görebilir.'),
    ('Nerede saklanıyor?',
        'Google Firebase üzerinde. Şifreni biz görmeyiz ve veritabanımızda tutmayız.'),
  ];

  static void _showInfo(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final text = Theme.of(context).textTheme;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kişisel verilerin', style: text.titleLarge),
                for (final (title, body) in _items) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(title, style: text.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(body, style: text.bodyMedium),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
