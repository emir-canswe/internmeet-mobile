# Prompt – Tasarım Dili (bütün ekranlar)

Tek bir modüle ait olmayan, bütün ekranları ilgilendiren tasarım prompt'ları.

## Bağlam
- `docs/05-ui-ux-guidelines.md` §1–4, §8
- `lib/core/theme/`, `lib/core/widgets/`

## Prompt 1 – Arayüzün yenilenmesi (27 Aralık)
Kullanıcının isteği (yazımı düzeltildi):
```text
Arayüzü hiç beğenmedim. Pro seviyede bir arayüz yapar mısın? Mavi beyaz olsun, hepsini pro şekilde ayarla.
```
Aynı sonucu almak için kullanılacak ayrıntılı hali (sonradan yazıldı):
```text
[Ortak Kurallar]

Bütün ekranları aynı mavi–beyaz tasarıma geçir. Yeni özellik ekleme, yalnızca görünüm değişsin.

1. Renk, yazı tipi, buton, form alanı ve pencere görünümü tek yerden gelsin: core/theme/app_theme.dart.
   Ekranlara renk yazma. Açık ve koyu temanın ikisi de çalışsın.
2. Yazı tipi Plus Jakarta Sans, assets/fonts altında; ücretsiz lisansını da koy.
3. Tekrar eden parçaları core/widgets'a al: kart, simge kutusu, baş harf dairesi, sekme çubuğu,
   boş ve hata görünümündeki simge.
4. Uygulama adı InternMeet, simgesi mavi zeminde beyaz kep olsun.
5. Küçük ekranda ve büyük yazıda taşma olmasın; mevcut testler geçmeye devam etsin.
```

## Prompt 2 – Şirket girişi ve düzenlemeler (28 Aralık)
Kullanıcının isteği (yazımı düzeltildi):
```text
Arayüzü de güzelleştir, sonrasında şirket girişini de ayarla, şirket ile giriş yapmayı da test et.
```
Aynı sonucu almak için kullanılacak ayrıntılı hali (sonradan yazıldı):
```text
[Ortak Kurallar]

1. Giriş ekranının üstüne Öğrenci / Şirket seçimi koy. Seçim yalnızca karşılama metnini ve kayıt
   bağlantısını değiştirsin; hangi panelin açılacağını yine hesabın veritabanındaki rolü belirlesin.
2. "Şirketini kaydet" kayıt ekranını şirket seçili açsın.
3. Giriş, açılış, ana sayfa, Ayarlar ve Sabit Veriler ekranlarının görünümünü düzenle.
4. Şirket kaydı ve girişini uçtan uca test et.
```

## Kabul Kriterleri
- [x] Renkler temadan geliyor; açık ve koyu tema var
- [x] Şirket hesabı giriş yapınca şirket ana sayfası açılıyor (`auth_screens_test.dart`, uçtan uca Senaryo B1)
- [x] "Şirketini kaydet" kayıt ekranını şirket seçili açıyor
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-27
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Başarılı. Yeni arayüzle 367 Flutter testi geçti; sürüm telefona kuruldu.
- **Oluşan dosyalar:** `lib/core/widgets/` içinde `app_card`, `icon_badge`, `initials_avatar`, `app_tab_bar`, `icon_halo`;
  `assets/fonts/`; uygulama simgesi
- **Ek:** Öğrencinin ana sayfasına ilan listesini açan "Staj ilanı ara" kısayolu kondu.

### Çalıştırma #2
- **Tarih:** 2026-12-28
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Başarılı. Uçtan uca testte şirket kaydı ve girişi geçti.
- **Oluşan dosyalar:** `lib/core/widgets/app_segmented_control.dart`, `header_backdrop.dart`
