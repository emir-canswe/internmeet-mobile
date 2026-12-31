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
Önce rules klasöründeki kurallara bak, onlara göre yap.

Giriş, kayıt ve şifre sıfırlama ekranlarını güzel yapalım. Arka plan beyaz, ana renk mavi olsun, uygulama
açık renkle açılsın. Renkleri tek yerden ayarla, her ekrana ayrı ayrı yazma.

Üçü de aynı tarzda olsun: üstte mavi bir alan, içinde logo ile InternMeet yazsın, altta köşeleri yuvarlak
beyaz form olsun.

Girişte e-posta, şifre, şifreyi göster, "Şifremi unuttum", "Kayıt ol" ve "Giriş yapmadan ilanlara göz at"
olsun.

Kayıtta en üstte öğrenci misin şirket misin diye iki büyük kart olsun, hiçbiri seçili gelmesin. Altında ad
soyad, e-posta, şifre ve şifre tekrar olsun. Kişisel veri onayını da koy, veriler nasıl kullanılıyor yazsın.

Şifre sıfırlamada e-postayı yazıp göndersin, sonucu aynı ekranda görsün. Ama öyle bir hesap var mı yok mu
onu söyleme.

Hata olursa alanın altında yazsın. Beklerken butonda dönen bir şey olsun. Telefonun geri tuşu da düzgün
çalışsın, uygulamadan atmasın.

Küçük telefonda ve tablette taşma olmasın, onu da test et.
```

## Prompt 2 – Ayarlar (Bölüm 2)
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Ayarlar ekranını da bitirelim.

Şifre değiştirme ve hesap silme alttan açılsın. Tema seçilebilsin: açık, koyu, telefona göre. İlk başta
açık olsun.

En altta uygulamanın sürümü yazsın, gerçek sürümle aynı mı test et.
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
