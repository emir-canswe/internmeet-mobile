// Başlangıç verilerini (seed_data.json) Firestore'a yükler – docs/04-database-design.md §7.
//
// ÇALIŞTIRMA (proje kök dizininde):
//
//   1) Emulator (deneme): önce `firebase emulators:start`, sonra ikinci bir terminalde
//        dart run tool/seed/seed_firestore.dart --emulator
//
//   2) Gerçek proje: önce ilk admin hesabı hazır olmalı (README → "İlk admin nasıl oluşturulur")
//        dart run tool/seed/seed_firestore.dart
//      E-posta ve şifre sorulur. Şifre ekranda görünmez, hiçbir yere kaydedilmez.
//
// `--demo` eklenirse bir demo şirket hesabı, onaylı şirket ve yayında ilanlar da oluşturulur (demo_company.dart).
// Demo hesabının şifresi çalışırken sorulur; repoya yazılmaz.
//
// Kayıtlar sabit ID'lerle ve "merge" ile yazılır: script tekrar çalıştırılınca kayıtlar çoğalmaz (SYS-R6).
// DİKKAT: Tekrar çalıştırmak, adminin bu kayıtlarda yaptığı değişiklikleri başlangıç değerine döndürür.
//
// Neden cloud_firestore paketi değil de REST? Paket yalnızca telefonda/emülatörde açılan bir Flutter
// uygulamasında çalışır; bu script ise bilgisayarda, komut satırında çalışır. İstekler admin hesabının
// oturumuyla gider, yani güvenlik kuralları burada da geçerlidir (Admin SDK kullanılmaz).
import 'dart:convert';
import 'dart:io';

import 'package:internmeet_mobile/core/utils/search_keyword_builder.dart';

part 'demo_company.dart';

const _seedPath = 'tool/seed/seed_data.json';
const _googleServicesPath = 'android/app/google-services.json';

/// Yazılacak koleksiyonlar. Değer: `updatedAt` alanı var mı (04 §3.2; DB-12 gereği sunucu saati yazılır).
const _collections = {
  'permissions': false,
  'roles': true,
  'cities': false,
  'sectors': false,
  'universities': false,
  'skills': false,
};

Future<void> main(List<String> args) async {
  final unknown = args.where((a) => a != '--emulator' && a != '--demo');
  if (unknown.isNotEmpty) {
    stderr.writeln('Bilinmeyen parametre: ${unknown.join(' ')}. Kullanılabilenler: --emulator, --demo.');
    exitCode = 64;
    return;
  }

  final target = args.contains('--emulator') ? SeedTarget.emulator() : SeedTarget.production();
  final client = SeedClient(target);
  try {
    stdout.writeln('Hedef: ${target.label}');
    if (target.isEmulator) {
      await client.prepareEmulatorAdmin();
      await client.signIn(_emulatorEmail, _emulatorPassword);
    } else {
      await client.signIn(_ask('Admin e-posta: '), _ask('Şifre: ', hidden: true));
    }
    await client.ensureAdmin();

    final seed = jsonDecode(File(_seedPath).readAsStringSync()) as Map<String, dynamic>;
    for (final MapEntry(key: collection, value: hasUpdatedAt) in _collections.entries) {
      final docs = (seed[collection] as Map<String, dynamic>).cast<String, Map<String, dynamic>>();
      await client.upsertAll(collection, docs, hasUpdatedAt: hasUpdatedAt);
      stdout.writeln('  ${collection.padRight(13)} ${docs.length} kayıt yazıldı');
    }
    if (args.contains('--demo')) await seedDemoCompany(target, admin: client, lookups: seed);
    stdout.writeln('Tamamlandı.');
  } on SeedException catch (e) {
    stderr.writeln('Hata: ${e.message}');
    exitCode = 1;
  } on SocketException {
    stderr.writeln(target.isEmulator
        ? 'Hata: Emulator çalışmıyor. Önce `firebase emulators:start` komutunu çalıştırın.'
        : 'Hata: İnternet bağlantısı kurulamadı.');
    exitCode = 1;
  } finally {
    client.close();
  }
}

// Yalnızca bilgisayardaki emulator'de geçerli deneme hesabı.
const _emulatorEmail = 'admin@internmeet.test';
const _emulatorPassword = 'emulator-admin-1';

String _ask(String label, {bool hidden = false}) {
  stdout.write(label);
  final hide = hidden && stdin.hasTerminal;
  if (hide) stdin.echoMode = false;
  try {
    return (stdin.readLineSync() ?? '').trim();
  } finally {
    if (hide) {
      stdin.echoMode = true;
      stdout.writeln();
    }
  }
}

class SeedException implements Exception {
  const SeedException(this.message);
  final String message;
}

/// Verinin nereye yazılacağı: bilgisayardaki emulator ya da gerçek Firebase projesi.
class SeedTarget {
  const SeedTarget._({
    required this.isEmulator,
    required this.projectId,
    required this.apiKey,
    required this.authBase,
    required this.firestoreBase,
  });

  factory SeedTarget.emulator() => SeedTarget._(
        isEmulator: true,
        projectId: _projectId(),
        apiKey: 'emulator',
        authBase: 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1',
        firestoreBase: 'http://127.0.0.1:8080/v1',
      );

  factory SeedTarget.production() => SeedTarget._(
        isEmulator: false,
        projectId: _projectId(),
        apiKey: _googleServices()['client'][0]['api_key'][0]['current_key'] as String,
        authBase: 'https://identitytoolkit.googleapis.com/v1',
        firestoreBase: 'https://firestore.googleapis.com/v1',
      );

  final bool isEmulator;
  final String projectId;
  final String apiKey;
  final String authBase;
  final String firestoreBase;

  String get label => isEmulator ? 'emulator ($projectId)' : 'GERÇEK PROJE ($projectId)';
  String get documentsPath => 'projects/$projectId/databases/(default)/documents';

  static String _projectId() =>
      (jsonDecode(File('.firebaserc').readAsStringSync()) as Map)['projects']['default'] as String;

  static Map<String, dynamic> _googleServices() {
    final file = File(_googleServicesPath);
    if (!file.existsSync()) {
      stderr.writeln('$_googleServicesPath bulunamadı. Önce `flutterfire configure` çalıştırın.');
      exit(1);
    }
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}

/// Firebase Auth ve Firestore REST servisleriyle konuşan küçük istemci.
class SeedClient {
  SeedClient(this._target);

  final SeedTarget _target;
  final HttpClient _http = HttpClient();
  late String _idToken;
  late String _uid;

  void close() => _http.close(force: true);

  Future<void> signIn(String email, String password) async {
    final res = await _send('POST', '${_target.authBase}/accounts:signInWithPassword?key=${_target.apiKey}',
        body: {'email': email, 'password': password, 'returnSecureToken': true});
    if (res.status != 200) throw const SeedException('Giriş yapılamadı. E-posta veya şifre hatalı olabilir.');
    _idToken = res.body['idToken'] as String;
    _uid = res.body['localId'] as String;
  }

  /// Rol, güvenlik kuralının baktığı yerden okunur: `/users/{uid}.role`.
  Future<void> ensureAdmin() async {
    final res = await _send('GET', '${_target.firestoreBase}/${_target.documentsPath}/users/$_uid', token: _idToken);
    final role = res.body['fields']?['role']?['stringValue']; // kayıt yoksa null
    if (role != 'admin') {
      throw SeedException('Bu hesap admin değil (rol: ${role ?? 'yok'}). '
          'README → "İlk admin nasıl oluşturulur" adımlarını uygulayın.');
    }
  }

  /// Koleksiyonun tüm kayıtlarını tek istekte (atomik) yazar; yalnızca verilen alanlar değişir (merge).
  Future<void> upsertAll(String collection, Map<String, Map<String, dynamic>> docs, {required bool hasUpdatedAt}) async {
    final writes = [
      for (final MapEntry(key: id, value: data) in docs.entries)
        {
          'update': {
            'name': '${_target.documentsPath}/$collection/$id',
            'fields': data.map((k, v) => MapEntry(k, toFirestoreValue(v))),
          },
          'updateMask': {'fieldPaths': data.keys.toList()},
          if (hasUpdatedAt)
            'updateTransforms': [
              {'fieldPath': 'updatedAt', 'setToServerValue': 'REQUEST_TIME'},
            ],
        },
    ];
    await _commit(writes, token: _idToken, what: collection);
  }

  /// Emulator boş açıldığı için deneme admin hesabını hazırlar.
  /// `owner` anahtarı yalnızca emulator'de vardır; gerçek projede hiçbir işe yaramaz.
  Future<void> prepareEmulatorAdmin() async {
    final credentials = {'email': _emulatorEmail, 'password': _emulatorPassword, 'returnSecureToken': true};
    // Hesap önceki çalıştırmadan kaldıysa EMAIL_EXISTS döner; sorun değil, giriş yapılır.
    await _send('POST', '${_target.authBase}/accounts:signUp?key=${_target.apiKey}', body: credentials);
    await signIn(_emulatorEmail, _emulatorPassword);
    final fields = {
      'uid': _uid,
      'email': _emulatorEmail,
      'fullName': 'Emulator Admin',
      'role': 'admin',
      'isActive': true,
    };
    await _commit([
      {
        'update': {
          'name': '${_target.documentsPath}/users/$_uid',
          'fields': fields.map((k, v) => MapEntry(k, toFirestoreValue(v))),
        },
        'updateTransforms': [
          {'fieldPath': 'createdAt', 'setToServerValue': 'REQUEST_TIME'},
          {'fieldPath': 'updatedAt', 'setToServerValue': 'REQUEST_TIME'},
        ],
      },
    ], token: 'owner', what: 'users');
  }

  /// Kayıt yoksa ya da okuma izni yoksa null.
  Future<Map<String, dynamic>?> _fieldsOf(String path) async {
    final res = await _send('GET', '${_target.firestoreBase}/${_target.documentsPath}/$path', token: _idToken);
    return res.status == 200 ? res.body['fields'] as Map<String, dynamic>? : null;
  }

  Future<void> _commit(List<Map<String, dynamic>> writes, {required String token, required String what}) async {
    final res = await _send(
      'POST',
      '${_target.firestoreBase}/projects/${_target.projectId}/databases/(default)/documents:commit',
      token: token,
      body: {'writes': writes},
    );
    if (res.status != 200) {
      throw SeedException('$what yazılamadı (${res.status}): ${res.body['error']?['message'] ?? 'bilinmeyen hata'}');
    }
  }

  Future<({int status, Map<String, dynamic> body})> _send(String method, String url,
      {String? token, Map<String, dynamic>? body}) async {
    final request = await _http.openUrl(method, Uri.parse(url));
    if (token != null) request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    if (body != null) {
      request.headers.contentType = ContentType('application', 'json', charset: 'utf-8');
      request.add(utf8.encode(jsonEncode(body)));
    }
    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();
    final decoded = text.isEmpty ? null : jsonDecode(text);
    return (status: response.statusCode, body: decoded is Map<String, dynamic> ? decoded : <String, dynamic>{});
  }
}

/// Dart değerini Firestore REST biçimine çevirir: `"Ankara"` → `{"stringValue": "Ankara"}`.
Map<String, dynamic> toFirestoreValue(Object? value) => switch (value) {
      null => {'nullValue': null},
      final bool v => {'booleanValue': v},
      final int v => {'integerValue': '$v'},
      final double v => {'doubleValue': v},
      final String v => {'stringValue': v},
      final DateTime v => {'timestampValue': v.toUtc().toIso8601String()},
      final Map<String, Object?> v => {
          'mapValue': {'fields': v.map((key, value) => MapEntry(key, toFirestoreValue(value)))},
        },
      final List<dynamic> v => {
          'arrayValue': {'values': v.map(toFirestoreValue).toList()},
        },
      _ => throw ArgumentError('Desteklenmeyen seed değeri: $value (${value.runtimeType})'),
    };
