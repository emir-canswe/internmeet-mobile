# Prompt 03 – Ortak Altyapı (core)

## Amaç
Tüm feature'ların kullanacağı ortak sabitleri, hata eşleyiciyi, ortak widget'ları, router iskeletini ve
batch'e eklenebilir bildirim/audit log yardımcılarını oluşturmak.

## Bağlam
- `docs/03-technical-architecture.md`
- `docs/05-ui-ux-guidelines.md` §2, §3, §4
- `docs/06-authentication-authorization.md` §1.6, §2, §4, §5
- `docs/modules/notification.md` §4, §6
- `docs/modules/user-management.md` §4, §6
- Mevcut `lib/core/` dosyaları

## Prompt
```text
[Ortak Kurallar]

Görev: lib/core altyapısını tamamla. Feature kodu yazma.

1. core/constants/
   - firestore_collections.dart: 04 §2'deki 23 koleksiyon/alt koleksiyon adı sabit olarak.
   - app_role.dart: enum AppRole { admin, careerCenter, company, student, guest } + fromCode/toCode
     ('career_center' ↔ careerCenter) + Türkçe görünen ad.
   - permission.dart: enum Permission – 04 §3.3'teki "{modül}.{işlem}" ID'leri ile; fromId/toId.
   - app_spacing.dart, breakpoints.dart (05 §2.3, §4).
2. core/errors/firebase_error_mapper.dart: FirebaseAuthException ve FirebaseException kodlarını
   06 §1.6 tablosuna göre Failure'a çevir. Bilinmeyen kod → ServerFailure.
3. core/widgets/ (05 §3): AppScaffold (rol bazlı alt menü, 05 §5.1; ≥840dp'de NavigationRail),
   LoadingView, ErrorView (onRetry), EmptyView, AsyncValueView<T> (isEmpty callback'i ile),
   AppTextField, AppButton (isLoading), StatusChip (05 §2.2 tüm durumlar), ConfirmDialog,
   RoleGate (PermissionService'e bağımlı; servis henüz yoksa arayüzünü core/services altında tanımla),
   SearchFilterBar.
4. core/services/permission_service.dart: abstract interface PermissionService { bool can(Permission p); }
   + DefaultPermissions: her rol için 06 §3 matrisine uygun kod içi varsayılan Set<Permission>.
5. core/router/app_router.dart: 06 §4'teki tüm route'lar sabit olarak (core/router/app_routes.dart);
   ekranlar henüz yoksa PlaceholderScreen(title). redirect fonksiyonu: currentUser (Riverpod provider
   arayüzü üzerinden) ve 06 §4 matrisine göre yönlendirme. Yetkisiz erişimde /home + SnackBar mesajı.
6. Batch yardımcıları (sadece iskelet, ekran yok):
   - features/notification/domain: AppNotification entity, NotificationType enum, NotificationFactory
     (notification.md §6 tablosundaki tüm olaylar), NotificationRepository arayüzü
     (addToBatch(WriteBatch yerine domain'e özgü soyut BatchWriter), watch..., markAsRead...).
   - features/user_management/domain: AuditLog entity, AuditAction enum, AuditLogRepository arayüzü (addToBatch).
   - core/utils/batch_writer.dart: domain katmanının Firestore'a bağımlı olmaması için soyut
     BatchWriter arayüzü; data katmanında FirestoreBatchWriter implementasyonu.
7. Tema: AppTheme'e StatusColors ThemeExtension'ı ekle (05 §2.2).
```

## Kabul Kriterleri
- [ ] domain klasörlerinde `package:cloud_firestore` veya `package:flutter` importu yok
- [ ] `StatusChip` 05 §2.2'deki her durum için doğru etiket ve rengi gösteriyor (widget test)
- [ ] `firebase_error_mapper` 06 §1.6'daki her kod için doğru mesajı veriyor (unit test)
- [ ] `DefaultPermissions` 06 §3 matrisiyle birebir (unit test: her rol için en az 3 kontrol)
- [ ] Router: giriş yapmamış kullanıcı korumalı route'ta `/login`'e gidiyor (widget test)
- [ ] `flutter analyze` temiz, `flutter test` geçiyor

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
