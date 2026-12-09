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

Şimdi lib/core altını tamamlayalım, bütün modüller bunu kullanacak. Feature kodu yazma.

1. core/constants:
   - firestore_collections.dart → 04 §2'deki 23 koleksiyon adı sabit olarak.
   - app_role.dart → enum AppRole { admin, careerCenter, company, student, guest }, fromCode/toCode
     ('career_center' ↔ careerCenter) ve Türkçe görünen adı.
   - permission.dart → enum Permission, ID'ler 04 §3.3'teki "{modül}.{işlem}" formatında; fromId/toId.
   - app_spacing.dart ve breakpoints.dart (05 §2.3 ve §4).
2. core/errors/firebase_error_mapper.dart → firebase hata kodlarını 06 §1.6'daki tabloya göre
   Failure'a çevirsin, bilinmeyen kod gelirse ServerFailure.
3. core/widgets (05 §3): AppScaffold (rol bazlı alt menü 05 §5.1, 840dp üstünde NavigationRail),
   LoadingView, ErrorView (tekrar dene butonlu), EmptyView, AsyncValueView<T> (isEmpty callback'li),
   AppTextField, AppButton (isLoading), StatusChip (05 §2.2'deki bütün durumlar), ConfirmDialog,
   RoleGate, SearchFilterBar.
4. core/services/permission_service.dart → abstract interface PermissionService { bool can(Permission p); }
   ve DefaultPermissions: her rolün 06 §3 matrisine göre kod içinde varsayılan yetkileri.
5. core/router: 06 §4'teki bütün route'lar app_routes.dart'ta sabit olsun. Ekranlar henüz yoksa
   PlaceholderScreen(title) koy. redirect, giriş yapan kullanıcıya ve 06 §4'e göre yönlendirsin;
   yetkisi olmayan bir yere giderse /home'a atsın ve SnackBar'da mesaj göstersin.
6. Batch yardımcılarının sadece iskeleti (ekran yok):
   - features/notification/domain → AppNotification, NotificationType, NotificationFactory
     (notification.md §6'daki bütün olaylar), NotificationRepository arayüzü (addToBatch, watch, markAsRead).
   - features/user_management/domain → AuditLog, AuditAction, AuditLogRepository arayüzü (addToBatch).
   - core/utils/batch_writer.dart → domain firestore'a bağlı olmasın diye soyut BatchWriter;
     data tarafında FirestoreBatchWriter implementasyonu.
7. AppTheme'e durum renkleri için StatusColors ThemeExtension'ı ekle (05 §2.2).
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
