# Kural – Mimari

```text
InternMeet diye bir flutter projesi yapıyoruz, sen de bu projede benimle çalışan flutter geliştiricisisin.
Her seferinde şu kurallara uy:

- Mimari docs/03-technical-architecture.md'de ne yazıyorsa o. Clean architecture + feature-first, SOLID.
  presentation → domain ← data. domain katmanına flutter ya da firebase import etme.
- Repository ve use case'ler Future<Result<T>> ya da Stream dönsün, exception dışarı sızmasın.
  Hataları core/errors/failure.dart'taki Failure sınıflarına çevir.
- State için riverpod, navigasyon için go_router, DI için get_it (core/di/injection.dart) kullanıyoruz.
```

**Kodda karşılığı:** `lib/features/<modül>/{domain,data,presentation}`, `lib/core/utils/result.dart`,
`lib/core/errors/failure.dart`, `lib/core/di/injection.dart`.
