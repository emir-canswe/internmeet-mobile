# 03 - Teknik Mimari

## Teknolojiler
| Alan | Seçim |
|---|---|
| Framework | Flutter 3.47 / Dart 3.13 |
| Platform | Android (iOS klasörü var; Firebase ayarı yapılmadı, denenmedi) |
| Backend | Firebase (Authentication, Cloud Firestore) |
| State management | flutter_riverpod |
| Navigasyon | go_router |
| Dependency injection | get_it |
| Değer eşitliği | equatable |
| Grafikler | fl_chart |
| Test | flutter_test, mocktail |

## Mimari: Clean Architecture + Feature-first
Her özellik (feature) kendi içinde üç katmana ayrılır. Bağımlılık yönü her zaman içe doğrudur:
`presentation → domain ← data`

```
lib/
├── main.dart                  # Giriş noktası, Firebase + DI başlatma
├── app.dart                   # MaterialApp.router, tema
├── core/                      # Tüm feature'ların ortak kullandığı kod
│   ├── constants/             # Koleksiyon adları, sabitler
│   ├── di/                    # get_it kayıtları (injection.dart)
│   ├── errors/                # Failure sınıfları
│   ├── router/                # go_router + rol bazlı redirect
│   ├── services/              # Ortak servisler
│   ├── theme/                 # AppTheme
│   ├── utils/                 # Result<T>, UseCase, yardımcılar
│   └── widgets/               # Ortak widget'lar (loading, error, empty state)
└── features/
    └── <feature>/
        ├── data/
        │   ├── datasources/   # Firestore / FirebaseAuth çağrıları
        │   ├── models/        # fromJson / toJson (entity'yi genişletir)
        │   └── repositories/  # domain repository arayüzünün implementasyonu
        ├── domain/
        │   ├── entities/      # Saf Dart sınıfları (Firebase bağımlılığı yok)
        │   ├── repositories/  # Soyut repository arayüzleri
        │   └── usecases/      # Tek iş yapan sınıflar
        └── presentation/
            ├── providers/     # Riverpod provider / notifier
            ├── screens/       # Ekranlar
            └── widgets/       # Feature'a özel widget'lar
```

## SOLID Eşlemesi
| İlke | Projedeki karşılığı |
|---|---|
| **S** – Single Responsibility | Her use case tek bir iş yapar (`LoginUseCase`, `GetUserByIdUseCase`). Ekranlar iş mantığı içermez. |
| **O** – Open/Closed | Yeni özellik yeni bir `features/<x>` klasörü olarak eklenir; mevcut kod değişmez. `Failure` sealed hiyerarşisi yeni hata tipleriyle genişletilir. |
| **L** – Liskov Substitution | Repository implementasyonları (gerçek veya test mock'u) arayüzün yerine sorunsuz geçer. |
| **I** – Interface Segregation | Her feature kendi küçük repository arayüzünü tanımlar; tek dev "DatabaseService" yoktur. |
| **D** – Dependency Inversion | domain katmanı soyut arayüzlere bağlıdır; somut Firebase sınıfları `core/di/injection.dart` içinde enjekte edilir. |

## Kodlama Kuralları
- Repository ve use case'ler her zaman `Future<Result<T>>` döner; exception katman dışına sızmaz.
- Firebase tipleri (`DocumentSnapshot`, `FirebaseAuthException`) yalnızca `data/` katmanında kullanılır.
- Her ekran Loading, Error ve Empty durumlarını ele alır.
- Yetki kontrolleri hem istemcide (router redirect, UI) hem Firestore Security Rules'da uygulanır.
- Dosya adları `snake_case`, sınıflar `PascalCase`.
