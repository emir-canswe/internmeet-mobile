import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/report/domain/entities/student_stats.dart';

import '../application/fake_application_repository.dart';

void main() {
  test('başvuru özeti: geri çekilen yalnızca toplama girer (FR-REP-04)', () {
    final stats = StudentStats.of([
      for (final status in ApplicationStatus.values) sampleApplication(status),
      sampleApplication(ApplicationStatus.accepted),
    ]);
    // bekleyen: pending + reviewing + interview
    expect(stats, const StudentStats(total: 7, ongoing: 3, accepted: 2, rejected: 1));
    expect(StudentStats.of(const []), const StudentStats(total: 0, ongoing: 0, accepted: 0, rejected: 0));
  });
}
