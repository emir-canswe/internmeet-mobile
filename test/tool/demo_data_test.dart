import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/internship_type.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/work_mode.dart';

/// tool/seed/demo_data.json: demo ilanlar uygulamadaki form kurallarına uyar ve gerçek sabit verilere bağlanır.
void main() {
  Map<String, dynamic> read(String name) =>
      jsonDecode(File('tool/seed/$name').readAsStringSync()) as Map<String, dynamic>;
  final lookups = read('seed_data.json');
  final demo = read('demo_data.json');

  test('şehir, sektör ve yetenek ID\'leri başlangıç verisinde var', () {
    for (final item in [demo['company'], ...(demo['postings'] as Map).values]) {
      expect(lookups['cities'], contains(item['cityId']));
      expect(lookups['sectors'], contains(item['sectorId']));
      for (final skill in item['requiredSkillIds'] as List? ?? const []) {
        expect(lookups['skills'], contains(skill));
      }
    }
  });

  test('ilan alanları 04 §3.12 sınırları içinde', () {
    for (final posting in (demo['postings'] as Map).values) {
      expect((posting['title'] as String).length, inInclusiveRange(5, 100));
      expect((posting['description'] as String).length, inInclusiveRange(50, 3000));
      expect(WorkMode.values.map((mode) => mode.code), contains(posting['workMode']));
      expect(InternshipType.values.map((type) => type.code), contains(posting['internshipType']));
      expect(posting['durationWeeks'], inInclusiveRange(2, 52));
      expect(posting['quota'], greaterThanOrEqualTo(1));
      expect(posting['deadlineInDays'], inInclusiveRange(1, 180));
    }
  });
}
