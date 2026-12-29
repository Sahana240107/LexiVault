import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';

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
  const BigNumberCard({super.key, required this.over, required this.children});
  final String over;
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
          Text('18', style: display(42, color: const Color(0xFF718B70))),
          ...children,
        ]),
      );
}

class GrowthScreen extends StatelessWidget {
  const GrowthScreen({super.key, required this.onRecap});
  final VoidCallback onRecap;

  @override
  Widget build(BuildContext context) => ListView(padding: pagePadding, children: [
        const PageHeader(eyebrow: 'Look how far you’ve come', title: 'Your growth', subtitle: 'Small discoveries become a rich vocabulary.'),
        const SizedBox(height: 16),
        statGrid(const [
          ('128', 'Words collected', '↗ 18 this week'),
          ('86', 'Words retained', '↗ 8% this month'),
          ('24', 'Currently learning', 'On your learning path'),
          ('12', 'Need attention', 'Ready for another look'),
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
                for (final (i, h) in [.34, .58, .42, .76, .54, .90, .68].indexed)
                  Container(
                    width: 20,
                    height: 105 * h,
                    decoration: BoxDecoration(color: i.isOdd ? LvColors.rose2 : LvColors.sage, borderRadius: const BorderRadius.vertical(top: Radius.circular(7))),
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
        const SizedBox(height: 15),
        BigNumberCard(over: 'This week, in words', children: [
          Text('new words found their way to you.', style: display(18)),
          const SizedBox(height: 6),
          Text('You remembered 14 words on your first try. That’s lovely progress. Keep returning to the ones that need a little more care.', style: sans(12, color: LvColors.muted)),
          const SizedBox(height: 10),
          LvButton('Read your weekly recap →', kind: LvButtonKind.soft, onPressed: onRecap),
        ]),
      ]);
}
