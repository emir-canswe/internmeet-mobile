# Prompt 11 – Başvurular: Ekranlar

> Bu dosya 11 numaralı modülün ekran bölümüdür. Önce [base.md](../modules/application/base.md) ve [authz.md](../modules/application/authz.md) verilir.

## Ekranlar
Dosyalar: `lib/features/application/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S11 | Başvurularım | `/applications/mine` | student | `my_applications_screen.dart` |
| S12 | Başvuru Detayı | `/applications/:id` | student | `application_detail_screen.dart` |
| S18 | Gelen Başvurular | `/company/applications` | company | `company_applications_screen.dart` |
| S19 | Aday Detayı | `/company/applicants/:applicationId` | company | `applicant_detail_screen.dart` |
| S29 | Tüm Başvurular | `/career/applications` | career_center, admin | `all_applications_screen.dart` |
| S30 | Başvuru Detayı (salt okunur) | `/career/applications/:id` | career_center, admin | `applicant_detail_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3 (görsel dil, ortak bileşenler), §7 (S11, S12, S18, S19, S29, S30)
- [design-system.md](design-system.md)

## Prompt
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Başvuru ekranlarını yapalım.

Öğrenci başvurularını tümü, devam eden, sonuçlanan diye ayrı ayrı görsün. Birine girince başvurusunun
hangi gün ne olduğunu sırayla görsün.

Şirket gelen başvuruları ilana ve duruma göre filtrelesin. Adaya girince CV'sini görsün, altta da sadece
o an yapabileceği butonlar çıksın. Kontenjan doluysa "Kabul et" basılmasın.

İlandaki "Başvur" butonu şimdilik boştu, onu da gerçek başvuruya bağla, ön yazı da yazabilsin.
```

### S29 ve S30 (29 Aralık'ta eklendi)
S29 ve S30 ilk planda yoktu. Test raporu FR-CAR-03'ün karşılanmadığını gösterince eklendi
([base.md](../modules/application/base.md), Çalıştırma #2). Aynı sonucu almak için:
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Kariyer merkezi ile admin de bütün başvuruları görsün ama hiçbirini değiştiremesin.

En yeni üstte olsun, duruma göre filtreleyebilsinler. Filtreyi baştan yazma, şirkettekini kullan.

Başvurunun içine girince kabul, red, mülakat butonları olmasın, sadece baksınlar. Oradan ilana da
gidebilsinler. Ana sayfalarına da "Tüm başvurular" diye bir kart koy.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/application/presentation/application_screens_test.dart`._
- [x] Boşken "İlanlara göz at" görünür (T-APP-07)
- [x] Beklemedeki başvuruda yalnızca "İncelemeye al" ve "Reddet" vardır (T-APP-08)
- [x] Kontenjan doluysa "Kabul et" pasiftir
- [x] Sonuçlanan başvuruda buton kalmaz
- [x] Kariyer merkezi ve admin görür, süzer, değiştiremez (FR-CAR-03)
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Ekranlar modülle birlikte çalıştırıldı; tarih, sonuç ve sapmalar [base.md](../modules/application/base.md) içinde.
