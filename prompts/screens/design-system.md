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
Önce rules klasöründeki kurallara bak, onlara göre yap.

Bütün ekranları aynı mavi beyaz tarza getirelim. Yeni özellik ekleme, sadece görünüm değişsin.

Renk, yazı tipi, buton falan hepsi tek yerden gelsin, ekranlara tek tek renk yazma. Koyu tema da bozulmasın.

Yazı tipi Plus Jakarta Sans olsun, ücretsiz olanından, lisansını da koy.

Kart, simge, sekme gibi her yerde tekrar edenleri ortak yap.

Uygulamanın adı InternMeet olsun, simgesi de mavi üstüne beyaz kep olsun.

Küçük ekranda taşma olmasın, testler de geçmeye devam etsin.
```

## Prompt 2 – Şirket girişi ve düzenlemeler (28 Aralık)
Kullanıcının isteği (yazımı düzeltildi):
```text
Arayüzü de güzelleştir, sonrasında şirket girişini de ayarla, şirket ile giriş yapmayı da test et.
```
Aynı sonucu almak için kullanılacak ayrıntılı hali (sonradan yazıldı):
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Giriş ekranının üstüne Öğrenci / Şirket diye seçim koy. Bu sadece yazıyı ve kayıt linkini değiştirsin.
Kim olduğuna yine hesabındaki role göre baksın, buradan seçti diye şirket olmasın.

"Şirketini kaydet"e basınca kayıt ekranı şirket seçili açılsın.

Giriş, açılış, ana sayfa, ayarlar ve sabit veriler ekranlarını da biraz daha güzelleştir.

Sonra şirket olarak kayıt olup giriş yapmayı baştan sona test et.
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
