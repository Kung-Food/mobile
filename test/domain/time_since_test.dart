import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/time_since.dart';

void main() {
  // The phone's own day, late in the evening.
  final today = DateTime(2027, 1, 1, 23, 30);

  for (final (date, expected) in [
    ('2027-01-02', const SinceToday()),
    ('2027-01-01', const SinceToday()),
    ('2026-12-31', const SinceYesterday()),
    ('2026-12-30', const SinceDays(2)),
    ('2026-12-19', const SinceDays(13)),
    ('2026-12-18', const SinceWeeks(2)),
    ('2026-11-03', const SinceWeeks(8)),
    ('2026-11-02', SinceDate(DateTime.utc(2026, 11, 2))),
  ]) {
    test('$date is ${expected.runtimeType} then', () {
      expect(
        measureTimeSince(DateTime.parse('${date}T00:00:00Z'), today),
        expected,
      );
    });
  }
}
