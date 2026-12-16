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
- [x] domain klasörlerinde `package:cloud_firestore` veya `package:flutter` importu yok
- [x] `StatusChip` 05 §2.2'deki her durum için doğru etiket ve rengi gösteriyor (widget test)
- [x] `firebase_error_mapper` 06 §1.6'daki her kod için doğru mesajı veriyor (unit test)
- [x] `DefaultPermissions` 06 §3 matrisiyle birebir (unit test: her rol için en az 3 kontrol)
- [ ] Router: giriş yapmamış kullanıcı korumalı route'ta `/login`'e gidiyor (widget test) –
  **kısmen:** karar mantığı `route_guard_test.dart` ile unit olarak test edildi (T-AUTH-06/07);
  ekran üzerinden widget testi gerçek login ekranı gelince prompt 06'da yazılacak.
- [x] `flutter analyze` temiz, `flutter test` geçiyor

## Çalıştırma Kaydı

### Çalıştırma #1
- **Tarih:** 2026-12-09 – 2026-12-16
- **Araç / model:** Claude Code (Claude Opus 5.5)
- **Sonuç:** Başarılı. `flutter analyze` → "No issues found!", `flutter test` → 50 test geçti.
- **Nasıl çalıştırıldı:** Tek seferde değil, parça parça. Her parçadan sonra ne yapıldığı ve neden yapıldığı
  anlatılıp onay alındı, sonra sıradakine geçildi:
  1. core sabitleri, hata eşleyici, ortak widget'lar, yetki servisi, router, BatchWriter, StatusColors
     (commit `aa8bbd5`)
  2. `04` §3.3 yetki modül listesi güncellemesi
  3. notification + audit log domain iskeleti
  4. testler
- **Oluşan dosyalar (özet):**
  - `lib/core/constants/` → `firestore_collections`, `app_role`, `permission`, `app_spacing`,
    `breakpoints`, `status_labels`
  - `lib/core/errors/firebase_error_mapper.dart`, `lib/core/session/session.dart`,
    `lib/core/services/permission_service.dart`
  - `lib/core/utils/batch_writer.dart` + `lib/core/data/firestore_batch_writer.dart`
  - `lib/core/theme/status_colors.dart`, `lib/core/widgets/` (11 widget), `lib/core/router/` (5 dosya, 30 route)
  - `lib/features/notification/domain/` → `AppNotification`, `NotificationType`, `NotificationFactory`,
    `NotificationRepository`
  - `lib/features/user_management/domain/` → `AuditLog`, `AuditAction`, `AuditLogRepository`
  - `test/` → `permission_service_test`, `route_guard_test`, `firebase_error_mapper_test`,
    `status_chip_test`, `role_gate_test`, `notification_factory_test`, `audit_log_test`
- **Prompt'tan sapmalar ve nedenleri:**
  - `core/session/session.dart` eklendi: router ve `RoleGate` kullanıcının rolünü bilmeli, ama core katmanı
    auth feature'ına bağımlı olmamalı. Küçük bir `Session` modeli ve provider'ı eklendi; prompt 06'da auth'a bağlanacak.
  - Route guard ayrı bir saf fonksiyon (`route_guard.dart`) olarak yazıldı: Flutter açmadan test edilebilsin diye.
  - `AppRole`'de ayrı `toCode()` yerine `code` alanı kullanıldı (aynı işi görüyor, enum'da daha sade).
  - Durum etiketleri `StatusChip`'ten `core/constants/status_labels.dart`'a taşındı: `NotificationFactory`
    (domain) aynı metinleri kullanıyor ve domain'in widget dosyasını import etmemesi gerekiyor.
  - `NotificationFactory`, `domain/entities/` altına kondu (03'teki klasör yapısında ayrı "factory" klasörü yok).
- **Karşılaşılan sorunlar:**
  - `flutter analyze` iki kez `unnecessary_import` verdi (`firebase_error_mapper.dart` ve testinde `firebase_core`):
    `FirebaseException` zaten `firebase_auth` üzerinden geliyor, import silindi.
  - `flutter create` ile gelen varsayılan `widget_test.dart` eski sayaç uygulamasını test ediyordu; misafirin
    ilan listesine yönlendiğini test edecek şekilde yeniden yazıldı.
- **Elle yapılan düzeltmeler:** Yok.
- **Dokümanda yapılan güncellemeler:**
  - `04` §3.3 `permissions.module` listesine `saved` ve `audit` eklendi (`permission.dart`'taki
    `saved.*` ve `audit.read` yetkileriyle tutarlılık; `06` §3 matrisinde bu koleksiyonlar zaten vardı).
