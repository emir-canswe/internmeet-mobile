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

Görev: features/notification modülünü tamamla.

1. data: NotificationRemoteDataSource, NotificationModel, NotificationRepositoryImpl
   (addToBatch dahil). Okunmamış sayısı count() aggregate ile.
2. use case'ler: watch_my_notifications (30'ar sayfalama), watch_unread_count, mark_as_read,
   mark_all_as_read (batch), delete_notification.
3. S23: türe göre ikon, göreli zaman (intl ile "2 saat önce"), okunmamış vurgusu, dokununca okundu +
   relatedType/relatedId'ye göre yönlendirme, kaydırarak silme, "Tümünü okundu işaretle".
4. AppScaffold alt menüsünde UnreadBadge.
5. Testler: T-NOT-01..03.
```

## Kabul Kriterleri
- [ ] Başvuru durumu değişince öğrencinin rozet sayısı anında artıyor
- [ ] Bildirime dokununca ilgili başvuru detayı açılıyor
- [ ] T-NOT testleri geçti

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
