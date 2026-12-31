# Prompt 14 – Ana Sayfa: Yetkiler (authz)

> Bu dosya 14 numaralı modülün yetki bölümüdür. Önce [base.md](base.md), sonra bu, en son [screens/dashboard.md](../../screens/dashboard.md) verilir.
> Genel yetki prompt'u: [security/authorization.md](../../security/authorization.md)

## Amaç
Bu modülde kimin neyi yapabileceğini hem uygulamada hem sunucuda (Firestore Security Rules) belirlemek.

## Bağlam
- `docs/06-authentication-authorization.md` §3, §4
- `docs/modules/dashboard.md` §7
- `docs/modules/dashboard.md` §7
- `firestore.rules`, `test/rules/rules.test.js`

## Kim ne yapabilir
| Kim | Yetkisi |
|---|---|
| Öğrenci | Kendi CV doluluğu, başvuruları, mülakatı; yayındaki ilanlar |
| Şirket yetkilisi | Kendi ilan ve başvuru sayıları |
| Kariyer merkezi, admin | Sistem geneli sayılar |
| Misafir | Ana sayfayı görmez, ilan listesine yönlenir |

**Sayfa erişimi:** `/home` giriş yapmış bütün roller; içeriği role göre değişir.

## Prompt
```text
[Ortak Kurallar]

Ana sayfanın yetkilerini ayarla.

1. Bu modülün kendi koleksiyonu yok, yeni kural yazma. Her görünüm yalnızca o rolün zaten okuyabildiği
   veriyi sorgulasın.
2. Şirketin sayım sorgularında companyId koşulu olsun; kural, koşulsuz sorguyu reddediyor.
3. Bir işlemi açan kartlar RoleGate ile yetkiye bağlı olsun; admin yetkiyi kaldırınca kart da kaybolsun.
4. Şirketin başkasının, öğrencinin sistemin sayılarını okuyamadığını test et.
```

## Kabul Kriterleri
_AT ve EK: `test/rules/rules.test.js` içindeki güvenlik kuralı testleri. T-*: Flutter testleri._
- [x] Personel hepsini, şirket yalnızca kendininkini sayar – EK-41
- [x] Her rol kendi ana sayfasını görür – T-DASH-01

## Çalıştırma Kaydı
Bu istekler ilk geliştirmede ayrı bir prompt olarak verilmedi; Prompt 05, Prompt 14 ve `docs/06` içindeydi.
31 Aralık 2026'da kodda bulunan kurallara göre bu dosyada toplandı. Kod o gün değişmedi. Çalıştırma ayrıntısı: [base.md](base.md).
