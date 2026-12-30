import 'package:flutter_test/flutter_test.dart';
import 'package:lexivault/data/stats.dart';
import 'package:lexivault/data/word.dart';

void main() {
  test('weekly figures come from words and reviews', () {
    final now = DateTime(2026, 12, 30, 20); // a Wednesday
    final words = [Word({'id': 'a', 'created_at': DateTime(2026, 12, 28, 9).toIso8601String()})];
    final stats = WeekStats(words, [
      (entryId: 'a', remembered: false, at: DateTime(2026, 12, 29, 9)),
      (entryId: 'a', remembered: true, at: DateTime(2026, 12, 30, 9)),
      (entryId: 'a', remembered: true, at: DateTime(2026, 12, 20, 9)),
    ], now);
    expect(stats.added.length, 1);
    expect(stats.perDay[0], 1);
    expect(stats.sessions, 2);
    expect(stats.firstTry, 0);
    expect(stats.recalled, 1);
    expect(stats.needLook, 1);
    expect(stats.activeDays, 3);
  });

  test('streaks and weekly accuracy', () {
    final now = DateTime(2027, 1, 2, 12);
    final s = streaks([DateTime(2026, 12, 31), DateTime(2027, 1, 1), DateTime(2026, 12, 20)], now);
    expect(s.current, 2);
    expect(s.longest, 2);
    final weeks = weeklyAccuracy([
      (entryId: 'a', remembered: true, at: DateTime(2026, 12, 29)),
      (entryId: 'a', remembered: false, at: DateTime(2026, 12, 30)),
    ], now);
    expect(weeks.last.percent, 50);
    expect(weeks.first.percent, isNull);
  });
}
