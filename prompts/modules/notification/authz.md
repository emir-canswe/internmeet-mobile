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
Önce rules klasöründeki kurallara bak, onlara göre yap.

Bildirimlerde kim ne yapabilir onu ayarlayalım.

Herkes sadece kendi bildirimini görsün ve silsin, başkasınınkine bakamasın.

Bildirimin yazısını kimse değiştiremesin, sadece okundu yapılabilsin.

Şirket öğrenciye bildirim gönderebiliyor, o yüzden başkasına bildirim yazmak serbest olsun. Ama kimin
gönderdiği belli olsun, başkasının adıyla gönderemesin. Hesabı kapalı olan da gönderemesin.

Başkasının bildirimini okumayı dene, reddediyor mu test et.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Başkasının bildirimi okunamaz – AT-16
- [x] Liste yalnızca sahibine açık – EK-39
- [x] Yalnızca isRead değişir, sahibi silebilir – EK-40

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 13 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).
