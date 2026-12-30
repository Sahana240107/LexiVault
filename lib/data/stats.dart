import 'word.dart';

typedef Review = ({String entryId, bool remembered, DateTime at});

DateTime weekStart(DateTime now) => DateTime(now.year, now.month, now.day - (now.weekday - 1));

/// Everything the Growth and recap screens show for the week containing [now].
class WeekStats {
  WeekStats(List<Word> words, List<Review> reviews, DateTime now) : start = weekStart(now) {
    final end = DateTime(start.year, start.month, start.day + 7);
    added = words.where((w) => !w.added.isBefore(start) && w.added.isBefore(end)).toList();
    for (final w in added) {
      perDay[w.added.weekday - 1]++;
    }
    final week = reviews.where((r) => !r.at.isBefore(start) && r.at.isBefore(end)).toList()..sort((a, b) => a.at.compareTo(b.at));
    final first = <String, bool>{};
    final hits = <String, int>{};
    final missed = <String>{};
    DateTime? last;
    for (final r in week) {
      first.putIfAbsent(r.entryId, () => r.remembered);
      if (r.remembered) {
        hits[r.entryId] = (hits[r.entryId] ?? 0) + 1;
      } else {
        missed.add(r.entryId);
      }
      // A break of half an hour starts a new session.
      if (last == null || r.at.difference(last).inMinutes > 30) sessions++;
      last = r.at;
    }
    firstTry = first.values.where((ok) => ok).length;
    recalled = hits.length;
    needLook = missed.length;
    activeDays = {...week.map((r) => r.at.weekday), ...added.map((w) => w.added.weekday)}.length;
    var top = 0;
    for (final w in words) {
      if ((hits[w.id] ?? 0) > top) {
        top = hits[w.id]!;
        best = w;
      }
    }
  }

  final DateTime start;
  late final List<Word> added;
  final perDay = List<int>.filled(7, 0);
  int sessions = 0, firstTry = 0, recalled = 0, needLook = 0, activeDays = 0;
  Word? best;
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime _shift(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

/// Days in a row with a saved word or a review. A streak that reached
/// yesterday is still alive today.
({int current, int longest}) streaks(Iterable<DateTime> activity, DateTime now) {
  final days = activity.map(_day).toSet();
  var longest = 0;
  for (final d in days) {
    if (days.contains(_shift(d, -1))) continue; // not the start of a run
    var length = 1;
    while (days.contains(_shift(d, length))) {
      length++;
    }
    if (length > longest) longest = length;
  }
  var day = _day(now);
  if (!days.contains(day)) day = _shift(day, -1);
  var current = 0;
  while (days.contains(day)) {
    current++;
    day = _shift(day, -1);
  }
  return (current: current, longest: longest);
}

/// Percentage remembered in each of the last six weeks, oldest first.
/// Null means there were no reviews that week.
List<({DateTime start, int? percent})> weeklyAccuracy(List<Review> reviews, DateTime now) => [
      for (var back = 5; back >= 0; back--)
        () {
          final start = _shift(weekStart(now), -7 * back);
          final end = _shift(start, 7);
          final week = reviews.where((r) => !r.at.isBefore(start) && r.at.isBefore(end)).toList();
          final ok = week.where((r) => r.remembered).length;
          return (start: start, percent: week.isEmpty ? null : (ok * 100 / week.length).round());
        }(),
    ];
