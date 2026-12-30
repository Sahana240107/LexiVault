import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/library_store.dart';
import '../../data/profile_store.dart';
import 'review_sheet.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.onWord});
  final ValueChanged<String> onWord;

  static const _modes = [
    (LvGlyph.review, 'Meaning recall', 'Look at a word. Bring its meaning to mind.'),
    (LvGlyph.sparkle, 'Multiple choice', 'Choose the meaning that feels right.'),
    (LvGlyph.quote, 'Contextual usage', 'Find the word that completes the thought.'),
    (LvGlyph.pencil, 'Sentence construction', 'Make the word part of your own language.'),
  ];

  @override
  Widget build(BuildContext context) {
    final done = library.words.where((w) => w.reviewedToday).length;
    final goal = (profileStore.data['daily_goal'] as int?) ?? 6;
    final hard = library.words.where((w) => w.needsAttention).toList();
    return ListView(padding: pagePadding, children: [
        const PageHeader(eyebrow: 'Gentle, consistent progress', title: 'Review room', subtitle: 'A little revision goes a long way.'),
        const SizedBox(height: 18),
        LvCard(
          child: Row(children: [
            Stack(alignment: Alignment.center, children: [
              SizedBox(width: 44, height: 44, child: CircularProgressIndicator(value: (done / goal).clamp(0.0, 1.0), strokeWidth: 5, color: LvColors.sage2, backgroundColor: Color(0xFFE9E6DF))),
              Text('$done/$goal', style: sans(11, weight: 700, color: LvColors.sage2)),
            ]),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Today’s little goal', style: serif(18)),
                Text('$done of $goal words revisited', style: sans(11, color: LvColors.muted)),
              ]),
            ),
          ]),
        ),
        const SectionHead('Choose your way', 'How shall we revise?'),
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: LvCard(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Mixed review', style: serif(17)),
                  Text('${library.words.where((w) => w.isDue).length} words due', style: sans(11, color: LvColors.muted)),
                ]),
              ),
              LvButton('Start', kind: LvButtonKind.soft, onPressed: () => showReviewSheet(context, 4)),
            ]),
          ),
        ),
        for (final (i, (icon, title, note)) in _modes.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: GestureDetector(
              onTap: () => showReviewSheet(context, i),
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
        if (hard.isNotEmpty) ...[
          const SectionHead('A little extra care', 'Needs attention'),
          for (final w in hard)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onWord(w.id),
                child: LvCard(
                child: SizedBox(
                  width: double.infinity,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(w.name, style: serif(17)),
                    Text('Missed ${w.misses} times${w.confusedWith.isEmpty ? '' : ' · often confused with ${w.confusedWith}'}', style: sans(11, color: LvColors.muted)),
                  ]),
                ),
              )),
            ),
        ],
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
}
