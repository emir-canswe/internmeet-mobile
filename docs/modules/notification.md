# Modül 7 – Bildirimler (`features/notification`)

## 1. Amaç ve Kapsam
Sistem olaylarında (başvuru, durum değişikliği, şirket onayı, mülakat) alıcıya uygulama içi bildirim
oluşturulması; kullanıcının bildirimlerini listelemesi, okundu işaretlemesi ve silmesi.
Push bildirim (FCM) kapsam dışıdır.

## 2. İlgili Gereksinimler
FR-NOT-01..06

## 3. Veri
`notifications` – `04` §3.17.

## 4. Klasör Yapısı ve Sınıflar
```
features/notification/
├── data/   datasources/notification_remote_data_source · models/notification_model
│           repositories/  notification_repository_impl · notification_writer_impl
├── domain/
│   ├── entities/  app_notification · notification_type · notification_factory (olay → başlık/metin, tek yer)
│   ├── repositories/  notification_repository · notification_writer (addToBatch)
│   └── usecases/  watch_my_notifications · watch_unread_count · mark_notification_as_read ·
│                 mark_all_notifications_as_read · delete_notification
└── presentation/
    ├── notification_route.dart                      # dokununca açılacak sayfa
    ├── providers/  notification_providers · notification_action_controller
    ├── screens/  notifications_screen (S23)
    └── widgets/  notification_tile
```
Rozet `core/widgets/unread_badge.dart`'tadır; core bu modülü tanımasın diye sayı `main.dart`'ta bağlanır.

**Önemli tasarım kararı:** Bildirim oluşturma ayrı bir use case değildir. Diğer modüller kendi batch'lerine
bildirimi eklemek için `NotificationFactory` + `NotificationWriter.addToBatch(batch, notification)` kullanır. Bildirim üreten modüller,
bildirimleri okuyan `NotificationRepository`'yi bilmez (Interface Segregation).
Böylece olay ve bildirimi atomik olarak birlikte yazılır (yarım kalmaz).

## 5. Ekranlar
S23 Bildirimler – `05` §7. Okunmamış rozeti `AppScaffold` alt menüsünde.

## 6. İş Kuralları
| # | Olay | Alıcı | Başlık / metin (NotificationFactory) |
|---|---|---|---|
| NOT-R1 | Başvuru durumu değişti | Öğrenci | "Başvuru durumunuz güncellendi" / "{ilan} başvurunuz: {durum}" |
| NOT-R2 | Yeni başvuru | Şirket sahibi | "Yeni başvuru" / "{öğrenci}, {ilan} ilanınıza başvurdu" |
| NOT-R3 | Şirket onaylandı / reddedildi | Şirket sahibi | "Şirketiniz onaylandı" / "Şirket başvurunuz reddedildi: {gerekçe}" |
| NOT-R4 | Mülakat planlandı / güncellendi / iptal | Öğrenci | "Mülakata davet edildiniz" / "{şirket} – {tarih saat}" |
| NOT-R5 | Başvuru geri çekildi | Şirket sahibi | "Başvuru geri çekildi" / "{öğrenci}, {ilan} başvurusunu geri çekti" |
| NOT-R6 | İlan kariyer merkezince kaldırıldı | Şirket sahibi | "İlanınız yayından kaldırıldı" / "{ilan}" |

- Dokunma → `isRead = true` → `relatedType` / `relatedId`'ye göre yönlendirme.
- Liste 30'ar sayfalanır; okunmamış sayısı canlı sorgudur ve en fazla 10 kayıt okur (rozet "9+" yazar).
- `interview` bildirimi S14'ü açar; tek mülakatın ayrı sayfası yoktur.

## 7. Yetkilendirme
Herkes yalnızca kendi bildirimlerini okur, okundu işaretler, siler; yalnızca `isRead` güncellenebilir – `06` §6.

## 8. Hata Yönetimi
Bildirim yazılamazsa ana işlem de başarısız olur (aynı batch) → kullanıcıya genel hata mesajı.

## 9. İlişkiler
- **Kullanan:** `company`, `posting`, `application`, `interview` (bildirim üretir); `dashboard` (rozet).

## 10. Test Senaryoları
| ID | Senaryo | Tür |
|---|---|---|
| T-NOT-01 | Factory: `accepted` durumu → "Başvurunuz: Kabul Edildi" metni | unit |
| T-NOT-02 | Tümünü okundu işaretle → okunmamış sayısı 0 | unit (mock) |
| T-NOT-03 | Bildirim yokken EmptyView | widget |
| T-NOT-04 | Başkasının bildirimini okuma → reddedilir | rules (AT-16) |
