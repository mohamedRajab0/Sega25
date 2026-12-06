import 'package:flutter_test/flutter_test.dart';
import 'package:sega25_game/services/retention_tracker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dayKey formats a local date', () {
    expect(RetentionTracker.dayKey(DateTime(2026, 1, 5)), '2026-01-05');
    expect(RetentionTracker.dayKey(DateTime(2026, 12, 31)), '2026-12-31');
  });

  test('daysBetween counts calendar days', () {
    expect(RetentionTracker.daysBetween('2026-03-01', '2026-03-01'), 0);
    expect(RetentionTracker.daysBetween('2026-03-01', '2026-03-02'), 1);
    expect(RetentionTracker.daysBetween('2026-03-01', '2026-03-08'), 7);
    expect(RetentionTracker.daysBetween('2026-02-28', '2026-03-01'), 1);
  });

  test('install id persists between launches', () async {
    SharedPreferences.setMockInitialValues({});

    await RetentionTracker.start();
    final id = RetentionTracker.installId;
    expect(id, isNotNull);
    expect(id!.length, 32);
    expect(
      RetentionTracker.firstDay,
      RetentionTracker.dayKey(DateTime.now()),
    );

    await RetentionTracker.start();
    expect(RetentionTracker.installId, id);
  });

  test('an existing install keeps its first day', () async {
    SharedPreferences.setMockInitialValues({
      'growth_install_id_v1': 'abc123',
      'growth_first_day_v1': '2026-01-01',
    });

    await RetentionTracker.start();
    expect(RetentionTracker.installId, 'abc123');
    expect(RetentionTracker.firstDay, '2026-01-01');
  });
}
