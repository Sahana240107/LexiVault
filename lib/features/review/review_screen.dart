import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import 'review_sheet.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  static const _modes = [
    (LvGlyph.review, 'Meaning recall', 'Look at a word. Bring its meaning to mind.'),
    (LvGlyph.sparkle, 'Multiple choice', 'Choose the meaning that feels right.'),
    (LvGlyph.quote, 'Contextual usage', 'Find the word that completes the thought.'),
    (LvGlyph.pencil, 'Sentence construction', 'Make the word part of your own language.'),
  ];

  @override
  Widget build(BuildContext context) => ListView(padding: pagePadding, children: [
        const PageHeader(eyebrow: 'Gentle, consistent progress', title: 'Review room', subtitle: 'A little revision goes a long way.'),
        const SizedBox(height: 18),
        LvCard(
          child: Row(children: [
            Stack(alignment: Alignment.center, children: [
              const SizedBox(width: 44, height: 44, child: CircularProgressIndicator(value: 4 / 6, strokeWidth: 5, color: LvColors.sage2, backgroundColor: Color(0xFFE9E6DF))),
              Text('4/6', style: sans(11, weight: 700, color: LvColors.sage2)),
            ]),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Today’s little goal', style: serif(18)),
                Text('4 of 6 words revisited', style: sans(11, color: LvColors.muted)),
              ]),
            ),
          ]),
        ),
        const SectionHead('Choose your way', 'How shall we revise?'),
        for (final (i, (icon, title, note)) in _modes.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: GestureDetector(
              onTap: () => showReviewSheet(context, i, title),
              child: LvCard(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: const Color(0xFFF0E5E8), borderRadius: BorderRadius.circular(14)),
                    child: LvIcon(icon, size: 19, color: LvColors.ink),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: serif(17)),
                      Text(note, style: sans(11, color: LvColors.muted)),
                    ]),
                  ),
                  Text('→', style: sans(14, color: LvColors.accent)),
                ]),
              ),
            ),
          ),
        const SectionHead('Your learning path', 'Spaced repetition'),
        LvCard(
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (final d in [0, 1, 3, 7, 14, 21, 30])
              Column(children: [
                Text('$d', style: serif(17)),
                Text(d == 0 ? 'Today' : 'Day $d', style: sans(11, color: LvColors.muted)),
              ]),
          ]),
        ),
        const SizedBox(height: 9),
        Text('Your intervals can adapt to how confidently you remember each word.', style: sans(12, color: LvColors.muted)),
      ]);
}
