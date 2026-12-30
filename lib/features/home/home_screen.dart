import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/word.dart';
import '../../data/library_store.dart';
import '../../data/profile_store.dart';
import '../capture/capture_sheet.dart';
import '../review/review_sheet.dart';
import 'daily_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onTab, required this.onWord});
  final ValueChanged<int> onTab;
  final ValueChanged<String> onWord;

  Widget _capture(BuildContext context, LvGlyph icon, String title, String note, int mode) => Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showCaptureSheet(context, mode: mode),
          child: LvCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
            child: Column(children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: const Color(0xFFF0E5E8), borderRadius: BorderRadius.circular(11)),
                child: LvIcon(icon, size: 18, color: const Color(0xFF987B89)),
              ),
              const SizedBox(height: 7),
              Text(title, style: sans(12, weight: 700)),
              Text(note, textAlign: TextAlign.center, style: sans(11, color: LvColors.muted)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final due = library.words.where((w) => w.isDue).length;
    final reviewed = library.words.where((w) => w.reviewedToday).length;
    final count = library.words.where((w) => w.daysAgo == 0).length;
    final goal = (profileStore.data['daily_goal'] as int?) ?? 6;
    final greeting = now.hour < 12 ? 'Good morning' : (now.hour < 17 ? 'Good afternoon' : 'Good evening');
    final date = '${months[now.month - 1]} ${now.day}';
    final today = library.words.where((w) => w.daysAgo == 0).take(3).toList();
    return ListView(padding: pagePadding, children: [
      PageHeader(
        eyebrow: '${weekdays[now.weekday - 1]}, $date',
        title: '$greeting,\nword collector.',
        subtitle: 'A little curiosity goes a long way.',
      ),
      const SectionHead('A word to keep', 'Today’s little discovery', trailing: Pill('WORD OF THE DAY')),
      DailyCard(onWord: onWord),
      const SectionHead('Make it a moment', 'Capture a word'),
      Row(children: [
        _capture(context, LvGlyph.keyboard, 'Type it', 'Type or chat', 0),
        const SizedBox(width: 9),
        _capture(context, LvGlyph.mic, 'Speak it', 'Voice capture', 1),
        const SizedBox(width: 9),
        _capture(context, LvGlyph.arrow, 'Share it', 'From anywhere', 2),
      ]),
      SectionHead('Your $date', 'Today’s collection',
          trailing: TextButton(onPressed: () => onTab(1), child: Text('See all →', style: sans(11, weight: 700, color: const Color(0xFF8B7180))))),
      LinearProgressIndicator(
        value: (count / goal).clamp(0.0, 1.0),
        minHeight: 5,
        borderRadius: BorderRadius.circular(9),
        color: LvColors.sage2,
        backgroundColor: const Color(0xFFE9E6DF),
      ),
      const SizedBox(height: 6),
      Text('$count of $goal words today', style: sans(11, color: LvColors.muted)),
      const SizedBox(height: 10),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          if (today.isEmpty) Text('Nothing saved yet today.', style: sans(12, color: LvColors.muted)),
          for (final w in today)
            Padding(
              padding: const EdgeInsets.only(right: 9),
              child: GestureDetector(
                onTap: () => onWord(w.id),
                child: LvCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(w.name, style: serif(18)),
                    SizedBox(width: 130, child: Text(w.summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: sans(11, color: LvColors.muted))),
                  ]),
                ),
              ),
            ),
        ]),
      ),
      const SectionHead('A gentle nudge', 'Time to revisit'),
      LvCard(
        child: Row(children: [
          Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(alignment: Alignment.center, children: [
            SizedBox(width: 44, height: 44, child: CircularProgressIndicator(value: (reviewed / goal).clamp(0.0, 1.0), strokeWidth: 5, color: LvColors.sage2, backgroundColor: Color(0xFFE9E6DF))),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text('$reviewed/$goal', style: sans(11, weight: 700, color: LvColors.sage2)),
            ]),
          ]),
            const SizedBox(height: 4),
            Text('reviewed', style: sans(11, color: LvColors.muted)),
          ]),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(due == 0 ? 'All caught up' : (due == 1 ? '1 word is waiting' : '$due words are waiting'), style: serif(17)),
              Text(due == 0 ? 'Come back when more words are ready.' : 'A few minutes today will help them stay.', style: sans(11, color: LvColors.muted)),
            ]),
          ),
          LvButton('Review', kind: LvButtonKind.soft, onPressed: () {
            onTab(3);
            showReviewSheet(context, 4);
          }),
        ]),
      ),
    ]);
  }
}
