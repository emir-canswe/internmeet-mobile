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
- [ ] `flutter test` ve `flutter test integration_test` geçti
- [ ] Rules testleri 20/20
- [ ] Tüm Y öncelikli FR'ler test raporunda karşılanmış
- [ ] `docs/07-test-report.md` oluşturuldu

## Çalıştırma Kaydı
_Henüz çalıştırılmadı._
