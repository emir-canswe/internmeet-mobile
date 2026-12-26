# Prompt 13 – Bildirimler Modülü (ekran ve data katmanı)

## Amaç
03. adımda iskeleti kurulan bildirim domain'ini tamamlamak: data katmanı, bildirim ekranı, okunmamış rozeti.

## Bağlam
- `docs/modules/notification.md`
- `docs/04-database-design.md` §3.17
- `docs/05-ui-ux-guidelines.md` §7 S23
- Mevcut `features/notification/domain`

## Prompt
```text
[Ortak Kurallar]

Bildirim modülünü tamamlayalım, domain'i 03. adımda kurmuştuk.

1. data → NotificationRemoteDataSource, NotificationModel, NotificationRepositoryImpl. (addToBatch 09'da
   NotificationWriter olarak yazıldı.)
   Okunmamış sayısını count() aggregate ile al.
2. use case'ler: watch_my_notifications (30'ar sayfalama), watch_unread_count, mark_as_read,
   mark_all_as_read (batch), delete_notification.
3. S23: türe göre ikon, "2 saat önce" gibi göreli zaman (intl ile), okunmamışlar belli olsun, dokununca
   okundu olsun ve relatedType / relatedId'ye göre ilgili ekrana gitsin, kaydırarak silme,
   "Tümünü okundu işaretle" butonu.
4. AppScaffold'daki alt menüye UnreadBadge ekle.
5. T-NOT-01..03 testlerini yaz.
```

## Kabul Kriterleri
- [ ] Başvuru durumu değişince öğrencinin rozet sayısı anında artıyor
- [ ] Bildirime dokununca ilgili başvuru detayı açılıyor
- [ ] T-NOT testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
