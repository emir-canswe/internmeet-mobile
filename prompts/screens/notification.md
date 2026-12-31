# Prompt 13 – Bildirimler: Ekranlar

> Bu dosya 13 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/notification/base.md) ve [authz.md](../modules/notification/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/notification/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S23 | Bildirimler | `/notifications` | giriş yapmış herkes | `notifications_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S23)
- [design-system.md](design-system.md)

## Prompt
```text
[Ortak Kurallar]

Bildirim ekranını yapalım (05 §7 S23).

1. Türe göre ikon, "2 saat önce" gibi göreli zaman (intl ile), okunmamışlar belli olsun.
2. Dokununca okundu olsun ve relatedType / relatedId'ye göre ilgili ekrana gitsin.
3. Kaydırarak silme, "Tümünü okundu işaretle" butonu.
4. AppScaffold'daki alt menüye UnreadBadge ekle.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/notification/presentation/notification_screen_test.dart`._
- [x] Bildirim yokken açıklama görünür, rozet gizlidir (T-NOT-03)
- [x] Yeni bildirimde rozet anında artar, dokuzdan sonrası "9+"
- [x] Dokununca okundu olur ve ilgili sayfa açılır
- [x] Silinemezse satır yerinde kalır
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/notification/base.md) içinde.
