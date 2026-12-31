# Prompt 18 – Test ve Doğrulama

## Amaç
Tüm modüllerin testlerini tamamlamak, eksikleri bulmak, uçtan uca kullanıcı senaryolarını doğrulamak ve
doküman–kod tutarlılığını kontrol etmek.

## Bağlam
- `docs/02-functional-requirements.md`
- `docs/06-authentication-authorization.md` §7
- Tüm `docs/modules/*.md` §10 test tabloları
- `test/` klasörünün mevcut durumu

## Prompt
```text
[Ortak Kurallar]

Son olarak testleri tamamlayıp her şeyi kontrol edelim.

1. Bütün modül dokümanlarındaki T-* test numaralarını listele, test/ altında karşılığı olmayanları yaz.
2. Yüksek öncelikli (Y) her FR'nin en az bir testi var mı bak, yoksa ekle.
3. integration_test/ altında emulator'e karşı 3 uçtan uca senaryo yaz:
   a) Öğrenci kayıt olur → CV'sini doldurur → ilana başvurur → başvurularımda "Beklemede" görür.
   b) Şirket kayıt olur → kariyer merkezi onaylar → ilan yayınlar → başvuruyu kabul eder → kontenjan düşer.
   c) Admin bir kullanıcının rolünü değiştirir → o kullanıcının menüsü değişir.
4. docs/07-test-report.md oluştur: FR → test numarası → dosya → sonuç tablosu; geçmeyen testleri ve
   nedenlerini de yaz.
5. Dokümanla kod arasında tutarsızlık bulursan düzeltme ÖNERİSİ yaz, kendi kafana göre kodu ya da
   dokümanı değiştirme.
```

## Kabul Kriterleri
- [ ] `flutter test` ve `flutter test integration_test` geçti (ilki geçti; ikincisi Chrome'da geçti, telefonda çalıştırılmadı)
- [x] Rules testleri 20/20 (ek testlerle 65/65)
- [x] Tüm Y öncelikli FR'ler test raporunda karşılanmış (FR-AUTH-05 kısmen, telefonda elle denenecek)
- [x] `docs/07-test-report.md` oluşturuldu

## Çalıştırma Kaydı
### Çalıştırma #1
- **Tarih:** 2026-12-28
- **Araç / model:** Claude Code (Claude Opus 5.6)
- **Sonuç:** 413 Flutter testi, 65 güvenlik kuralı testi ve 5 uçtan uca senaryo geçti. Ayrıntı: [07-test-report.md](../../docs/07-test-report.md)
- **Bulunan hata:** CV'si boş öğrencide yanlış "internet yok" mesajı; düzeltildi (CV-R8).
- **Eklenen paket:** `integration_test` (Flutter ile gelir, yalnızca testte)
- **Prompt'tan sapmalar ve nedenleri:** Telefon bağlı olmadığı için uçtan uca testler uygulamanın geçici web kopyasıyla
  Chrome'da çalıştırıldı. (b) senaryosu ikiye bölündü, anlık değişiklikler için bir senaryo daha eklendi.
- **Açık soru:** FR-CAR-03 için ekran yoktu; 29 Aralık'ta eklendi ([application/base.md](../modules/application/base.md), Çalıştırma #2).
