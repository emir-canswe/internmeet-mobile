# Prompt 15 – Raporlar: Yetkiler (authz)

> Bu dosya 15 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/reporting.md](../../screens/reporting.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3, §4
- `docs/modules/reporting.md` REP-R4
- `docs/modules/reporting.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Kariyer merkezi, admin | Sistem geneli rapor |
| Şirket yetkilisi | Yalnızca kendi ilan ve başvurularının raporu |
| Öğrenci | Yalnızca kendi başvurularının raporu |
| Misafir | Erişemez |

**Sayfa erişimi:** `/reports` giriş yapmış bütün roller; yetki `report.read`.

## Prompt
```text
[Ortak Kurallar]

Raporların yetkilerini ayarla: herkes sadece kendi verisini görsün (REP-R4).

1. Şirket raporu sorgularında her zaman companyId, öğrenci raporunda studentId koşulu olsun.
2. Sistem geneli sorguları yalnızca kariyer merkezi ve admin çalıştırabilsin; koşulsuz sayım sorgusunu
   şirket gönderirse kural reddetsin.
3. /reports sayfası report.read yetkisini istesin.
4. count() sorgularının izinli ve reddedilen hallerini kural testine ekle.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Sistem geneli yalnızca personele, şirket dağılımı yalnızca o şirkete açık – EK-42
- [x] Öğrenci yalnızca kendi istatistiğini görür – T-REP-02

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 15 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).
