# Prompt 00 – Proje Kurulumu

## Amaç
Flutter projesini oluşturmak, temel paketleri eklemek ve SOLID'e uygun klasör iskeletini kurmak.

## Bağlam
- Hocanın proje duyurusu (teknoloji gereksinimleri)

## Prompt
```text
Hocanın istediği teknolojilerle (Flutter, Dart, Firebase, Authentication, Authorization, PDD)
bir Flutter uygulaması kuracağız. Dosya yapısı SOLID ilkelerine uygun olsun.
Gerekli olanları yükle; proje konusunu sonra anlatacağım.
```

## Beklenen Çıktı
- `flutter create --project-name internmeet_mobile --org com.internmeet --platforms android,ios .`
- Paketler: firebase_core, firebase_auth, cloud_firestore, flutter_riverpod, go_router, get_it, equatable, intl; dev: mocktail
- `lib/core/` (errors, utils, di, router, theme, constants, services, widgets), `lib/features/`, `docs/`, `docs/modules/`, `docs/prompts/` (31 Aralık'ta `prompts/` oldu)
- `core/errors/failure.dart`, `core/utils/result.dart`, `core/utils/use_case.dart`, `core/di/injection.dart`, `core/theme/app_theme.dart`, `core/router/app_router.dart`, `app.dart`, `main.dart`
- `docs/03-technical-architecture.md`
- Gereksiz dosyaları dışlayan `.gitignore`

## Kabul Kriterleri
- [x] `flutter analyze` → No issues found
- [x] `flutter test` → All tests passed
- [x] `git add --dry-run` yalnızca kaynak kod, platform yapılandırması ve dokümanları içeriyor

## Çalıştırma Kaydı

### Çalıştırma #1
- **Tarih:** 2026-12-06
- **Araç / model:** Claude Code (Claude Opus 5.5)
- **Verilen bağlam:** Hocanın proje duyurusu
- **Sonuç:** Başarılı
- **Oluşan dosyalar:** Yukarıdaki "Beklenen Çıktı" listesi
- **Elle yapılan düzeltmeler:** Yok
- **Dokümanda yapılan güncellemeler:** `03-technical-architecture.md` oluşturuldu
- **Notlar:** PATH'teki Flutter yolu silinmiş bir klasörü gösteriyordu; `C:\Users\Msi\Desktop\another\flutter\bin` (Flutter 3.47.5) ile düzeltildi. Android lisansları henüz kabul edilmedi (`flutter doctor --android-licenses`).
