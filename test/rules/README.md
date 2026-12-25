# Firestore Güvenlik Kuralı Testleri

`firestore.rules` dosyasını Firebase Emulator üzerinde test eder. Gerçek Firebase projesine bağlanmaz,
giriş yapmak gerekmez.

## Gerekenler
- Node.js 22+, Java 21+
- `npm install -g firebase-tools@15` (16. sürüm Java 25 ister)

## Çalıştırma
Proje kök dizininde:

```bash
npm install --prefix test/rules          # yalnızca ilk seferde
firebase emulators:exec --project demo-internmeet --only firestore "npm test --prefix test/rules"
```

PowerShell `firebase` komutunu engellerse `firebase.cmd` yazın. 8080 portu boş olmalıdır.

## İçerik
- `AT-01 … AT-20`: `docs/06-authentication-authorization.md` §7'deki senaryolar.
- `EK-01 … EK-10`: aynı akışların geçerli halleri (kurallar doğru işlemi engellemiyor mu?).
- `EK-11 … EK-20`, `EK-22`: kötüye kullanım denemeleri. `EK-21`: hesap kapatma (izin verilen akış).

Testler sırasında görülen `PERMISSION_DENIED` uyarıları normaldir: reddedilmesi beklenen işlemlerin kaydıdır.
