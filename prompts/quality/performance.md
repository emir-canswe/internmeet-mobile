# Prompt – Performans ve Form Kullanımı

## Amaç
Telefonda fark edilen kasmayı gidermek ve uzun formlarda kaydet butonunu her zaman görünür yapmak (NFR-05, NFR-06).

## Bağlam
- `docs/05-ui-ux-guidelines.md` §3.2
- `lib/core/widgets/form_page_layout.dart`, modüllerin `presentation/providers/` klasörleri

## Prompt
Kullanıcının isteği (28 Aralık, yazımı düzeltildi):
```text
Uygulamada performans sorunu ve kasmalar var. Ayrıca kişisel bilgiler kısmında veri girdiğimde kaydet
butonu aşağıda kalıyor, onu düzelt.
```
Aynı sonucu almak için kullanılacak ayrıntılı hali (sonradan yazıldı):
```text
Önce rules klasöründeki kurallara bak, onlara göre yap.

Sekmeler arası geçerken her seferinde baştan yüklenmesin, bir kere gelen veri dursun. Ama çıkış yapıp
başkası girince önceki kişinin bilgileri kesinlikle görünmesin. Hata olduysa da öyle takılı kalmasın,
tekrar denesin. Yeni paket ekleme.

Uzun formlarda kaydet butonu hep altta sabit dursun, klavye açılınca da görünsün. Yanlış doldurduğum yer
varsa oraya kaydırsın.

Telefona da hızlı olan sürümü kur, deneme sürümü kasıyor.

Bunların testini yaz, en çok da başkasının bilgisi görünüyor mu ona bak.
```

## Kabul Kriterleri
- [x] Sekmeye geri dönünce veri hazır, yeniden istenmiyor (`test/core/utils/provider_cache_test.dart`)
- [x] Oturum değişince eski kullanıcının verisi görünmüyor (aynı dosya)
- [x] Uzun formda ve klavye açıkken kaydet butonu görünüyor (`test/core/widgets/form_page_layout_test.dart`)

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-28
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** Başarılı. 421 Flutter testi geçti. Kurulum dosyası 170 MB'tan (debug) 21 MB'a (release) indi.
- **Oluşan dosyalar:** `lib/core/utils/provider_cache.dart`; `form_page_layout.dart` yeniden düzenlendi
- **Karşılaşılan sorun:** Kaydet butonu altta sabitlenince önceki sayfanın mesajı butonu kapatıyordu; mesaj artık butonun
  üstünde açılıyor.
- **Bilinen sınır:** İlan listesi önbellekte tutulmuyor, her açılışta yeniden okunuyor.
