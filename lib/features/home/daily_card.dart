import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/daily_word_store.dart';
import '../../data/device.dart';
import '../../data/draft.dart';
import '../../data/library_store.dart';

class DailyCard extends StatelessWidget {
  const DailyCard({super.key, required this.onWord});
  final ValueChanged<String> onWord;

  @override
  Widget build(BuildContext context) {
    // Does nothing if today's word is already loaded.
    WidgetsBinding.instance.addPostFrameCallback((_) => dailyWord.load());
    final card = dailyWord.card;
    return LvCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: card == null ? _waiting() : _word(context, card),
    );
  }

  Widget _waiting() => SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (dailyWord.error == null) ...[
            Text('Finding today’s word…', style: serif(18)),
            const SizedBox(height: 12),
            const LinearProgressIndicator(value: null, color: LvColors.rose2, backgroundColor: LvColors.rose),
          ] else ...[
            Text('Couldn’t get today’s word', style: serif(18)),
            Text(dailyWord.error!, style: sans(12, color: LvColors.muted)),
            const SizedBox(height: 10),
            LvButton('Try again', kind: LvButtonKind.soft, onPressed: () => dailyWord.load(retry: true)),
          ],
        ]),
      );

  Widget _word(BuildContext context, Map<String, dynamic> card) {
    final word = card['word'] as String;
    return Stack(children: [
      Positioned(right: 0, top: 0, child: LvIcon(LvGlyph.flower, size: 60, color: LvColors.sage.withAlpha(80))),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        eyebrow('${card['part_of_speech']} · ${card['pronunciation']}'),
        const SizedBox(height: 8),
        Row(children: [
          Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(word, style: serif(38)))),
          IconButton(
            tooltip: 'Play pronunciation',
            onPressed: () => speak(word),
            icon: const LvIcon(LvGlyph.speaker, size: 18, color: LvColors.accent),
          ),
        ]),
        Text(card['meaning'] as String, style: serif(16, weight: 500)),
        const SizedBox(height: 10),
        LvButton('Explore this word', kind: LvButtonKind.soft, onPressed: () {
          final saved = library.words.where((w) => w.name.toLowerCase() == word.toLowerCase()).firstOrNull;
          if (saved != null) {
            onWord(saved.id);
            return;
          }
          // Opens the preview with the stored details, so no new AI request.
          draft.value = Draft(text: word, card: {
            'name': word,
            'type': 'word',
            'meaning': card['meaning'],
            'simple': card['explanation'],
            'usage': '',
            'example': List<String>.from(card['example_sentences']).join('\n'),
            'synonyms': card['synonyms'],
            'antonyms': card['antonyms'],
            'tags': <String>[],
            'collection': 'Everyday English',
          });
        }),
      ]),
    ]);
  }
}
