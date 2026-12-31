# Kural – Mimari

```text
InternMeet diye bir Flutter projesi yapıyoruz, sen de bana yardım ediyorsun. Her seferinde şunlara dikkat et:

- Mimari dokümanında ne yazıyorsa ona göre yap, kafana göre başka düzen kurma. SOLID'e uysun.
- Her modül kendi klasöründe olsun. Ekran ayrı, iş kuralları ayrı, veritabanı ayrı dursun, birbirine
  karışmasın. İş kurallarının içinde Firebase olmasın.
- Hata olunca uygulama çökmesin, kullanıcıya düzgün mesaj gitsin.
- Riverpod, go_router ve get_it kullanıyoruz, başkasını getirme.
```

**Kodda karşılığı:** `lib/features/<modül>/{domain,data,presentation}`, `lib/core/utils/result.dart`,
`lib/core/errors/failure.dart`, `lib/core/di/injection.dart`.
