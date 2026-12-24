import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/constants/permission.dart';
import 'package:internmeet_mobile/core/services/permission_service.dart';

/// tool/seed/seed_data.json doğrulaması – docs/04 §3.2, §3.3, §3.18–3.21, §7 ve system-data.md SYS-R4/R5/R6.
/// Seed verisi koddaki yetki tablosundan farklılaşırsa bu test kırılır.
void main() {
  final data = jsonDecode(File('tool/seed/seed_data.json').readAsStringSync()) as Map<String, dynamic>;
  Map<String, dynamic> col(String name) => data[name] as Map<String, dynamic>;

  test('permissions, Permission enum\'u ile birebir aynı', () {
    final ids = col('permissions').keys.toSet();
    expect(ids, Permission.values.map((p) => p.id).toSet());
    col('permissions').forEach((id, v) {
      expect(v['module'], id.split('.').first, reason: id);
      expect(v['action'], id.split('.').last, reason: id);
      expect((v['description'] as String).isNotEmpty, isTrue, reason: id);
    });
  });

  test('rollerin permissionIds değeri DefaultPermissions ile aynı (06 §3)', () {
    final roles = col('roles');
    expect(roles.keys.toSet(), {'admin', 'career_center', 'company', 'student'});
    roles.forEach((code, v) {
      final expected = DefaultPermissions.byRole[AppRole.fromCode(code)]!.map((p) => p.id).toSet();
      expect((v['permissionIds'] as List).toSet(), expected, reason: code);
      expect(v['isSystem'], isTrue, reason: code);
    });
  });

  test('rol seviyeleri 04 §3.2 ile aynı', () {
    final roles = col('roles');
    expect(roles['admin']['level'], 100);
    expect(roles['career_center']['level'], 50);
    expect(roles['company']['level'], 20);
    expect(roles['student']['level'], 10);
  });

  test('81 il eksiksiz, ID iki haneli plaka kodu (SYS-R5)', () {
    final cities = col('cities');
    expect(cities.length, 81);
    for (var i = 1; i <= 81; i++) {
      final id = i.toString().padLeft(2, '0');
      expect(cities[id], isNotNull, reason: id);
      expect(cities[id]['plateCode'], i, reason: id);
    }
    expect(cities['06']['name'], 'Ankara');
    expect(cities['34']['name'], 'İstanbul');
    expect(cities['35']['name'], 'İzmir');
  });

  test('15 sektör, sabit ID ve sıra numarası', () {
    final sectors = col('sectors');
    expect(sectors.length, 15);
    expect(sectors['sec_software']['name'], 'Yazılım');
    final orders = sectors.values.map((s) => s['order']).toSet();
    expect(orders.length, 15, reason: 'sıra numaraları tekrar etmemeli');
  });

  test('en az 20 üniversite, hepsi var olan bir ile bağlı', () {
    final universities = col('universities');
    expect(universities.length, greaterThanOrEqualTo(20));
    universities.forEach((id, u) {
      expect(col('cities').containsKey(u['cityId']), isTrue, reason: '$id → ${u['cityId']}');
    });
  });

  test('en az 40 yetenek, kategoriler technical / soft / tool', () {
    final skills = col('skills');
    expect(skills.length, greaterThanOrEqualTo(40));
    for (final s in skills.values) {
      expect(['technical', 'soft', 'tool'], contains(s['category']));
    }
  });

  test('aynı koleksiyonda aynı isim iki kez yok (SYS-R4)', () {
    for (final name in ['sectors', 'cities', 'universities', 'skills']) {
      final names = col(name).values.map((v) => (v['name'] as String).toLowerCase()).toList();
      expect(names.toSet().length, names.length, reason: name);
    }
  });

  test('lookup kayıtları başlangıçta aktif (SYS-R2)', () {
    for (final name in ['sectors', 'universities', 'skills']) {
      for (final v in col(name).values) {
        expect(v['isActive'], isTrue, reason: '$name: ${v['name']}');
      }
    }
  });
}
