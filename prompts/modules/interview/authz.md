# Prompt 12 – Mülakatlar: Yetkiler (authz)

> Bu dosya 12 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/interview.md](../../screens/interview.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3, §6 (`interviews` bloğu)
- `docs/modules/interview.md` INT-R1, R2, R3, R6, R9
- `docs/modules/interview.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Şirket yetkilisi | Kendi başvurularına mülakat planlar, günceller, iptal eder, sonucunu girer |
| Öğrenci | Kendi mülakatlarını görür. Başvurusunu geri çekerse mülakatı iptal olur |
| Kariyer merkezi, admin | Yalnızca okur |
| Misafir | Erişemez |

**Sayfa erişimi:** `/interviews/mine` yalnızca öğrenci (`interview.read`); `/company/interviews/*` yalnızca şirket (`interview.create`, `interview.update`).

## Prompt
```text
[Ortak Kurallar]

Mülakat modülünün yetkilerini yaz.

1. Şirket yalnızca kendi ilanına gelen ve durumu interview olan başvuruya mülakat planlayabilsin (INT-R1).
2. Tarih gelecekte, süre 15–180 dakika olsun. Online ise link, yüz yüze ise adres zorunlu (INT-R2, INT-R3).
   Bunu sunucuda da kontrol et.
3. Sonuç yalnızca mülakat saatinden sonra girilsin (INT-R6). Sonuçlanmış ya da iptal edilmiş mülakat
   değiştirilemesin (INT-R9).
4. Öğrenci yalnızca kendi mülakatını okusun; tek yazma izni, başvurusunu geri çekerken iptal etmek olsun.
5. Mülakat silinemesin; iptal = cancelled (INT-R8).
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Linksiz, geçmiş tarihli ya da süresi hatalı mülakat planlanamaz – EK-34
- [x] Başka şirketin başvurusuna planlanamaz – EK-16
- [x] İptal edilen değiştirilemez – EK-36
- [x] Sonuç saatinden önce girilemez – EK-37
- [x] Öğrenci geri çekince mülakat iptal olur – EK-06

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 12 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).
