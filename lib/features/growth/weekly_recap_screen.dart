import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';
import '../../data/library_store.dart';
import '../../data/stats.dart';
import '../../data/word.dart';
import 'growth_screen.dart';

class WeeklyRecapScreen extends StatelessWidget {
  const WeeklyRecapScreen({super.key, required this.weeksAgo, required this.onWeek, required this.onWords, required this.onBack});
  final int weeksAgo;
  final ValueChanged<int> onWeek;
  final ValueChanged<DateTime> onWords;
  final VoidCallback onBack;

  Widget _title(String text) => Padding(padding: const EdgeInsets.only(top: 25, bottom: 12), child: Text(text, style: display(20)));

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final week = WeekStats(library.words, library.reviews, DateTime(now.year, now.month, now.day - 7 * weeksAgo));
    final end = DateTime(week.start.year, week.start.month, week.start.day + 6);
    final best = week.best;
    final insight = week.sessions == 0
        ? 'A short review this week will help your newer words stay.'
        : (week.needLook > 0
            ? 'You’re building a lovely habit. Try using the words you missed in your own sentences.'
            : 'Every word you reviewed this week came back to you. Lovely work.');
    return ListView(padding: pagePadding, children: [
      Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: onBack, child: Text('← Back to growth', style: sans(11, weight: 700, color: const Color(0xFF8B7180))))),
      PageHeader(
        eyebrow: '${months[week.start.month - 1]} ${week.start.day} — ${end.month == week.start.month ? '' : '${months[end.month - 1]} '}${end.day}',
        title: 'Your week in words',
        subtitle: 'A little note on everything you’ve learned.',
      ),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        TextButton(onPressed: () => onWeek(weeksAgo + 1), child: Text('‹ Earlier week', style: sans(11, weight: 700, color: const Color(0xFF8B7180)))),
        if (weeksAgo > 0) TextButton(onPressed: () => onWeek(weeksAgo - 1), child: Text('Later week ›', style: sans(11, weight: 700, color: const Color(0xFF8B7180)))),
      ]),
      const SizedBox(height: 6),
      BigNumberCard(over: 'Words discovered', number: week.added.length, children: [Text('You showed up for your curiosity this week.', style: sans(12, color: LvColors.muted))]),
      const SizedBox(height: 10),
      LvButton(weeksAgo == 0 ? 'See this week’s words' : 'See that week’s words', kind: LvButtonKind.soft, onPressed: () => onWords(week.start)),
      const SizedBox(height: 16),
      statGrid([
        ('${week.recalled}', 'Successfully recalled', null),
        ('${week.needLook}', 'Need another look', null),
        ('${week.sessions}', 'Review sessions', null),
        ('${week.activeDays} ${week.activeDays == 1 ? 'day' : 'days'}', 'Learning consistency', null),
      ]),
      if (best != null) ...[
        _title('A word to celebrate'),
        LvCard(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(best.name, style: serif(38)),
            Text(best.summary, style: sans(12, color: LvColors.muted)),
            const SizedBox(height: 10),
            const Pill('BEST REMEMBERED THIS WEEK'),
          ]),
        ),
      ],
      _title('A gentle insight'),
      LvCard(padding: const EdgeInsets.all(16), child: Text(insight, style: serif(16, weight: 500))),
    ]);
  }
}
