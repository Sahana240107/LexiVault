import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';
import '../../data/library_store.dart';
import '../../data/stats.dart';
import '../../data/word.dart';

Widget _card(String over, String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(top: 15),
      child: LvCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          eyebrow(over),
          Text(title, style: display(18)),
          const SizedBox(height: 12),
          ...children,
        ]),
      ),
    );

String _days(int n) => n == 1 ? '1 day' : '$n days';

class StreakCard extends StatelessWidget {
  const StreakCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = streaks([for (final w in library.words) w.added, for (final r in library.reviews) r.at], DateTime.now());
    return _card('Showing up', '${s.current}-day streak', [
      Text('Your longest is ${_days(s.longest)}. Save or review a word to count a day.', style: sans(11, color: LvColors.muted)),
    ]);
  }
}

class AccuracyCard extends StatelessWidget {
  const AccuracyCard({super.key});

  @override
  Widget build(BuildContext context) => _card('Your recall', 'Accuracy, last six weeks', [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final (i, week) in weeklyAccuracy(library.reviews, DateTime.now()).indexed)
            Expanded(
              child: Column(children: [
                Text(week.percent == null ? '–' : '${week.percent}%', style: sans(11, color: LvColors.muted)),
                const SizedBox(height: 4),
                Container(
                  width: 20,
                  height: week.percent == null ? 3 : 3 + 90 * week.percent! / 100,
                  decoration: BoxDecoration(color: i.isOdd ? LvColors.rose2 : LvColors.sage, borderRadius: const BorderRadius.vertical(top: Radius.circular(7))),
                ),
                const SizedBox(height: 6),
                Text('${week.start.day} ${months[week.start.month - 1].substring(0, 3)}', style: sans(11, color: LvColors.muted)),
              ]),
            ),
        ]),
      ]);
}

class BreakdownCard extends StatelessWidget {
  const BreakdownCard({super.key});

  List<Widget> _bars(Map<String, int> counts, int total) => [
        for (final e in counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(e.key, style: sans(11))),
                Text('${e.value}', style: sans(11, color: LvColors.muted)),
              ]),
              const SizedBox(height: 4),
              LinearProgressIndicator(value: e.value / total, minHeight: 5, borderRadius: BorderRadius.circular(9), color: LvColors.sage2, backgroundColor: const Color(0xFFE9E6DF)),
            ]),
          ),
      ];

  @override
  Widget build(BuildContext context) {
    const names = {'word': 'Words', 'idiom': 'Idioms', 'phrasal': 'Phrasal verbs', 'phrase': 'Phrases'};
    final types = <String, int>{};
    final collections = <String, int>{};
    for (final w in library.words) {
      final type = names[w.type] ?? 'Words';
      types[type] = (types[type] ?? 0) + 1;
      collections[w.category] = (collections[w.category] ?? 0) + 1;
    }
    final total = library.words.length;
    return _card('What you keep', 'Your breakdown', [
      if (total == 0)
        Text('Save a word to see your mix.', style: sans(11, color: LvColors.muted))
      else ...[
        eyebrow('By type'),
        const SizedBox(height: 8),
        ..._bars(types, total),
        const SizedBox(height: 6),
        eyebrow('By collection'),
        const SizedBox(height: 8),
        ..._bars(collections, total),
      ],
    ]);
  }
}
