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

Görev: Test kapsamını tamamla ve izlenebilirlik raporu çıkar.

1. Tüm modül dokümanlarındaki T-* test kimliklerini listele; test/ altında karşılığı olmayanları yaz.
2. Yüksek öncelikli (Y) her FR için en az bir test olduğunu doğrula; eksikse ekle.
3. integration_test/ altında emulator'e karşı 3 uçtan uca senaryo:
   a) Öğrenci kayıt → CV doldur → ilana başvur → başvurularımda "Beklemede" gör.
   b) Şirket kayıt → kariyer merkezi onayı → ilan yayınla → başvuruyu kabul et → kontenjan düşer.
   c) Admin bir kullanıcının rolünü değiştirir → kullanıcının menüsü değişir.
4. docs/07-test-report.md oluştur: FR → test kimliği → dosya → sonuç tablosu; geçmeyen testler ve nedenleri.
5. Dokümanla kod arasında tutarsızlık bulursan düzeltme ÖNERİSİ yaz, kodu veya dokümanı kendiliğinden değiştirme.
```

## Kabul Kriterleri
- [ ] `flutter test` ve `flutter test integration_test` geçti
- [ ] Rules testleri 20/20
- [ ] Tüm Y öncelikli FR'ler test raporunda karşılanmış
- [ ] `docs/07-test-report.md` oluşturuldu

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
