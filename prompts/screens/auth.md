# Prompt 06 – Giriş, Kayıt ve Ayarlar: Ekranlar

> Bu dosya 06 numaralı prompt'un ekran bölümüdür. Önce [authentication.md](../security/authentication.md) verilir.

## Ekranlar
Dosyalar: `lib/features/auth/presentation/screens/`

| ID | Ekran | Adres | Kim görür | Dosya |
|---|---|---|---|---|
| S01 | Açılış (Splash) | `/splash` | herkes | `splash_screen.dart` |
| S02 | Giriş | `/login` | giriş yapmamış | `login_screen.dart` |
| S03 | Kayıt | `/register` | giriş yapmamış | `register_screen.dart` |
| S04 | Şifremi Unuttum | `/forgot-password` | giriş yapmamış | `forgot_password_screen.dart` |
| S24 | Ayarlar | `/settings` | giriş yapmış herkes | `settings_screen.dart` |

## Bağlam
- `docs/05-ui-ux-guidelines.md` §2–3, §7 (S01–S04, S24)
- [design-system.md](design-system.md)

## Prompt 1 – Giriş, kayıt, şifre sıfırlama (Bölüm 1)
Kullanıcının isteği (25 Aralık 2026):
```text
Adım adım giriş, kayıt, şifre sıfırlama alanlarını görelim ve bunu prompt olarak da yaz.
Tasarımı iyi olsun, beyaz mavi renkler ağırlıkta olsun.
```
Aynı sonucu almak için kullanılacak ayrıntılı hali:
```text
[Ortak Kurallar]

Giriş, kayıt ve şifre sıfırlama ekranlarını beyaz–mavi tasarla.

1. Renkler: zemin beyaz, ana renk mavi (#1456D9), yardımcı yüzeyler çok açık mavi. Renkleri ekranlara
   yazma, core/theme'e koy. Uygulama açık temayla açılsın.
2. Üç ekran ortak bir AuthLayout kullansın: üstte koyu maviden maviye geçişli başlık alanı (logo,
   "InternMeet", ekran başlığı, kısa açıklama), altta üst köşeleri yuvarlak beyaz form alanı.
3. Giriş: e-posta, şifre (göster/gizle), "Şifremi unuttum", "Giriş Yap", "Kayıt ol",
   "Giriş yapmadan ilanlara göz at".
4. Kayıt: en üstte iki büyük kart (Öğrenciyim / Şirketim), önceden seçili gelmesin. Sonra ad soyad, e-posta,
   şifre, şifre tekrar, kişisel veri onayı ve "Verilerim nasıl kullanılıyor?" açıklaması.
5. Şifre sıfırlama: e-posta ve "Bağlantı Gönder". Gönderince aynı ekranda sonuç göster; hesabın var olup
   olmadığını söyleme.
6. Hatalar alanın altında, sunucu hataları SnackBar'da. İşlem sürerken buton dönen simge göstersin.
7. Telefonun geri tuşu kayıt ve sıfırlamadan girişe, girişten ilanlara dönsün.
8. 360 dp telefonda büyük yazıyla ve tablette taşma olmasın, testini yaz.
```

## Prompt 2 – Ayarlar (Bölüm 2)
```text
[Ortak Kurallar]

Ayarlar ekranını (S24) tamamla.

1. Şifre değiştir ve hesabı sil alttan açılan sayfada olsun; kuralları authentication.md'de.
2. Tema seçimi (FR-SET-01): Açık / Koyu / Sistem. Varsayılan açık.
3. En altta uygulama sürümü; pubspec.yaml ile aynı olduğunu test et.
```

## Kabul Kriterleri
_Hepsi ekran testleriyle doğrulandı: `test/features/auth/presentation/auth_screens_test.dart`._
- [x] Boş formda alan hataları görünür (T-AUTH-08)
- [x] Şifre sıfırlamada sonuç aynı ekranda görünür
- [x] Geri tuşu kayıttan girişe, girişten ilanlara döner
- [x] Tema seçilince uygulamanın teması değişir
- [x] Küçük ekranda ve büyük yazıda taşma yok (NFR-04)

## Çalıştırma Kaydı
Tarih, sonuç ve sapmalar [authentication.md](../security/authentication.md) içinde. Şirket girişi seçimi 28 Aralık'ta
eklendi: [design-system.md](design-system.md), Çalıştırma #2.
