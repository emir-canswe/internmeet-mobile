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
Önce rules klasöründeki kurallara bak, onlara göre yap.

Şimdi her modülün ortak kullanacağı şeyleri yapalım, daha hiçbir modülü yazma.

Koleksiyon isimleri, roller ve yetkiler tek bir yerde dursun, her dosyada elle yazmayalım.

Firebase'den gelen hataları Türkçe mesaja çevir.

Her ekranda lazım olacak şeyleri ortak yap: buton, yazı alanı, yükleniyor, hata ve boş görünümleri,
onay penceresi, durum etiketi, alt menü. Alt menü role göre değişsin.

Bütün sayfaların adreslerini ayarla. Ekranı olmayanlara şimdilik boş sayfa koy. Yetkisi olmayan biri bir
yere girmeye çalışırsa ana sayfaya atsın ve sebebini yazsın.

Bildirim ile işlem kaydının da temelini at, ekranı sonra yaparız, çünkü öbür modüller bunları kullanacak.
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
