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
[Ortak Kurallar]

1. Ana sekmelerin verisi oturum boyunca hazır dursun; sekmeye dönünce sunucudan yeniden beklenmesin.
   Oturum değişince önceki kullanıcının verisi hemen silinsin. Hata saklanmasın. Paket ekleme.
2. Tam sayfa formlarda kaydet butonu altta sabit olsun, klavye açıkken de görünsün. Hata varsa ilk
   hatalı alana kaydırılsın.
3. Telefona debug değil release sürümü kur.
4. Üçünün de testini yaz; başka kullanıcının verisinin görünmediğini özellikle test et.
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
