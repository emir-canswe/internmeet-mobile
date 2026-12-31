# Prompt 07 – Sabit Veriler: Yetkiler (authz)

> Bu dosya 07 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/system-data.md](../../screens/system-data.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3 (sectors / cities / universities / skills satırı)
- `docs/modules/system-data.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Herkes (misafir dahil) | Listeleri okur; ilan filtrelerinde gerekiyor |
| Admin | Sektör, üniversite ve yetenek ekler, düzenler, pasifleştirir. Şehirler uygulamada yalnızca görüntülenir (SYS-R5) |
| Diğer roller | Yalnızca okur |

**Sayfa erişimi:** `/admin/lookups` yalnızca admin; yetki `lookup.update`.

## Prompt
```text
[Ortak Kurallar]

Sabit verilerin yetkilerini ayarla.

1. firestore.rules: sectors, cities, universities ve skills koleksiyonlarını herkes okusun (misafir de
   ilan filtresinde kullanıyor), yalnızca admin yazsın.
2. /admin/lookups sayfasına yalnızca admin girsin, sayfa lookup.update yetkisini istesin.
3. Kayıt silinmesin, pasifleştirilsin (SYS-R3); ekrana silme butonu koyma.
4. Öğrencinin sektör ekleyemediğini kural testiyle göster.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Öğrenci sektör ekleyemez – EK-19
- [x] Admin sektör ekler – EK-09

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 07 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).
