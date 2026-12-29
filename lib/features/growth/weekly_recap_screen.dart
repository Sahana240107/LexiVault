import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';
import 'growth_screen.dart';

class WeeklyRecapScreen extends StatelessWidget {
  const WeeklyRecapScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  Widget _title(String text) => Padding(padding: const EdgeInsets.only(top: 25, bottom: 12), child: Text(text, style: display(20)));

  @override
  Widget build(BuildContext context) => ListView(padding: pagePadding, children: [
        Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: onBack, child: Text('← Back to growth', style: sans(11, weight: 700, color: const Color(0xFF8B7180))))),
        const PageHeader(eyebrow: 'December 16 — 22', title: 'Your week in words', subtitle: 'A little note on everything you’ve learned.'),
        const SizedBox(height: 15),
        BigNumberCard(over: 'Words discovered', children: [Text('You showed up for your curiosity this week.', style: sans(12, color: LvColors.muted))]),
        const SizedBox(height: 16),
        statGrid(const [
          ('14', 'Successfully recalled', null),
          ('4', 'Need another look', null),
          ('6', 'Review sessions', null),
          ('5 days', 'Learning consistency', null),
        ]),
        _title('A word to celebrate'),
        LvCard(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Serendipity', style: serif(38)),
            Text('A happy or valuable discovery made by chance.', style: sans(12, color: LvColors.muted)),
            const SizedBox(height: 10),
            const Pill('YOUR FAVOURITE THIS WEEK'),
          ]),
        ),
        _title('A gentle insight'),
        LvCard(
          padding: const EdgeInsets.all(16),
          child: Text('You’re building a lovely habit. Your strongest recall came from words you practised in your own sentences. Try giving your newer words the same treatment next week.', style: serif(16, weight: 500)),
        ),
      ]);
}
