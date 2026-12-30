import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';
import '../../data/library_store.dart';
import '../../data/stats.dart';
import 'growth_cards.dart';

Widget statGrid(List<(String, String, String?)> stats) => Column(children: [
      for (var i = 0; i < stats.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var j = i; j < i + 2; j++) ...[
                if (j > i) const SizedBox(width: 10),
                Expanded(
                  child: LvCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(stats[j].$1, style: display(27)),
                      Text(stats[j].$2, style: sans(11, color: LvColors.muted)),
                      if (stats[j].$3 != null)
                        Padding(padding: const EdgeInsets.only(top: 6), child: Text(stats[j].$3!, style: sans(11, color: const Color(0xFF78966F)))),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ),
    ]);

class BigNumberCard extends StatelessWidget {
  const BigNumberCard({super.key, required this.over, required this.number, required this.children});
  final String over;
  final int number;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [LvColors.card, Color(0xFFEDF1E9)]),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: LvColors.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          eyebrow(over),
          Text('$number', style: display(42, color: const Color(0xFF718B70))),
          ...children,
        ]),
      );
}

class GrowthScreen extends StatelessWidget {
  const GrowthScreen({super.key, required this.onRecap});
  final VoidCallback onRecap;

  @override
  Widget build(BuildContext context) {
    final words = library.words;
    final week = WeekStats(words, library.reviews, DateTime.now());
    final most = week.perDay.fold(1, (a, b) => b > a ? b : a);
    return ListView(padding: pagePadding, children: [
      const PageHeader(eyebrow: 'Look how far you’ve come', title: 'Your growth', subtitle: 'Small discoveries become a rich vocabulary.'),
      const SizedBox(height: 16),
      statGrid([
        ('${words.length}', 'Words collected', '↗ ${week.added.length} this week'),
        ('${words.where((w) => w.step >= 4).length}', 'Words retained', 'Familiar or mastered'),
        ('${words.where((w) => w.learningState == 'Learning').length}', 'Currently learning', 'On your learning path'),
        ('${words.where((w) => w.needsAttention).length}', 'Need attention', 'Ready for another look'),
      ]),
      const SizedBox(height: 2),
      LvCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          eyebrow('Your collection'),
          Text('Words, week by week', style: display(18)),
          const SizedBox(height: 15),
          SizedBox(
            height: 105,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              for (final (i, n) in week.perDay.indexed)
                Semantics(
                  label: '${n == 1 ? '1 word' : '$n words'} on day ${i + 1}',
                  child: Container(
                    width: 20,
                    height: n == 0 ? 3 : 105 * n / most,
                    decoration: BoxDecoration(color: i.isOdd ? LvColors.rose2 : LvColors.sage, borderRadius: const BorderRadius.vertical(top: Radius.circular(7))),
                  ),
                ),
            ]),
          ),
          const Divider(height: 1, color: LvColors.line),
          const SizedBox(height: 7),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            for (final d in ['M', 'T', 'W', 'T', 'F', 'S', 'S']) SizedBox(width: 20, child: Text(d, textAlign: TextAlign.center, style: sans(11, color: LvColors.muted))),
          ]),
        ]),
      ),
      // not const, so they refresh when the library changes
      StreakCard(), // ignore: prefer_const_constructors
      AccuracyCard(), // ignore: prefer_const_constructors
      BreakdownCard(), // ignore: prefer_const_constructors
      const SizedBox(height: 15),
      BigNumberCard(over: 'This week, in words', number: week.added.length, children: [
        Text('new words found their way to you.', style: display(18)),
        const SizedBox(height: 6),
        Text(
          library.reviews.every((r) => r.at.isBefore(week.start))
              ? 'No reviews yet this week. A few minutes will help your words stay.'
              : 'You remembered ${week.firstTry} on your first try. Keep returning to the ones that need a little more care.',
          style: sans(12, color: LvColors.muted),
        ),
        const SizedBox(height: 10),
        LvButton('Read your weekly recap →', kind: LvButtonKind.soft, onPressed: onRecap),
      ]),
    ]);
  }
}
