# Prompt 13 – Bildirimler: Yetkiler (authz)

> Bu dosya 13 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/notification.md](../../screens/notification.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3, §6 (`notifications` bloğu)
- `docs/modules/notification.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Giriş yapmış herkes | Yalnızca kendi bildirimlerini okur, okundu yapar, siler |
| Misafir | Erişemez |

**Sayfa erişimi:** `/notifications` giriş yapmış bütün roller; yetki `notification.read`.

## Prompt
```text
[Ortak Kurallar]

Bildirimlerin yetkilerini yaz.

1. Herkes yalnızca userId'si kendisi olan bildirimleri okusun ve silsin.
2. Güncellemede yalnızca isRead alanı değişebilsin; başlık ve metin değiştirilemesin.
3. Bildirim başkasına yazıldığı için (ör. şirket → öğrenci) oluşturma izni aktif kullanıcılarda olsun; ama
   createdBy kendi uid'si olsun ve bildirim okunmamış başlasın.
4. Başkasının bildirimini okuma denemesinin reddedildiğini test et.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Başkasının bildirimi okunamaz – AT-16
- [x] Liste yalnızca sahibine açık – EK-39
- [x] Yalnızca isRead değişir, sahibi silebilir – EK-40

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 13 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).
