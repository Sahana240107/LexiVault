import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/word.dart';
import '../../data/daily_words.dart';
import '../../data/device.dart';
import '../../data/draft.dart';
import '../../data/library_store.dart';
import '../capture/capture_sheet.dart';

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
    final (daily, part, sound, meaning) = wordOfTheDay();
    final saved = library.words.where((w) => w.name.toLowerCase() == daily.toLowerCase()).firstOrNull;
    final date = '${months[now.month - 1]} ${now.day}';
    final today = library.words.where((w) => w.daysAgo == 0).take(3).toList();
    return ListView(padding: pagePadding, children: [
      PageHeader(
        eyebrow: '${weekdays[now.weekday - 1]}, $date',
        title: 'Good evening,\nword collector.',
        subtitle: 'A little curiosity goes a long way.',
      ),
      const SectionHead('A word to keep', 'Today’s little discovery', trailing: Pill('WORD OF THE DAY')),
      LvCard(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        child: Stack(children: [
          Positioned(right: 0, top: 0, child: LvIcon(LvGlyph.flower, size: 60, color: LvColors.sage.withAlpha(80))),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            eyebrow('$part · $sound'),
            const SizedBox(height: 8),
            Row(children: [
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(daily, style: serif(38)))),
              IconButton(
                tooltip: 'Play pronunciation',
                onPressed: () => speak(daily),
                icon: const LvIcon(LvGlyph.speaker, size: 18, color: LvColors.accent),
              ),
            ]),
            Text(meaning, style: serif(16, weight: 500)),
            const SizedBox(height: 10),
            LvButton('Explore this word', kind: LvButtonKind.soft, onPressed: () {
              if (saved != null) {
                onWord(saved.id);
              } else {
                draft.value = Draft(text: daily);
              }
            }),
          ]),
        ]),
      ),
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
          Stack(alignment: Alignment.center, children: [
            const SizedBox(width: 44, height: 44, child: CircularProgressIndicator(value: .72, strokeWidth: 5, color: LvColors.sage2, backgroundColor: Color(0xFFE9E6DF))),
            Text('72%', style: sans(11, weight: 700, color: LvColors.sage2)),
          ]),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('4 words are waiting', style: serif(17)),
              Text('A few minutes today will help them stay.', style: sans(11, color: LvColors.muted)),
            ]),
          ),
          LvButton('Review', kind: LvButtonKind.soft, onPressed: () => onTab(3)),
        ]),
      ),
    ]);
  }
}
