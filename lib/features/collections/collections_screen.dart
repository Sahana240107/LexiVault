import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/sample_words.dart';

const _collections = [
  ('Everyday English', 'EVERYDAY', LvGlyph.flower),
  ('Academic vocabulary', 'LEARNING', LvGlyph.book),
  ('Professional English', 'WORK & LIFE', LvGlyph.leaf),
  ('Emotions & expressions', 'FEELINGS', LvGlyph.heart),
  ('Descriptive words', 'DESCRIPTION', LvGlyph.flower),
  ('Idioms', 'EXPRESSIONS', LvGlyph.quote),
  ('Phrasal verbs', 'IN ACTION', LvGlyph.arrow),
  ('Useful phrases', 'CONVERSATION', LvGlyph.pencil),
  ('Favourites', 'YOUR SPACE', LvGlyph.sparkle),
];
const _tints = [Color(0xFFF4E9E9), Color(0xFFE9EEE5), Color(0xFFEEE8F1), Color(0xFFF2ECDF)];

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key, required this.onOpen});
  final ValueChanged<String> onOpen;

  Widget _tile(int i) {
    final (name, over, glyph) = _collections[i];
    final n = sampleWords.where((w) => w.category == name).length;
    return GestureDetector(
      onTap: () => onOpen(name),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: _tints[i % 4], borderRadius: BorderRadius.circular(19), border: Border.all(color: LvColors.line)),
        child: Stack(children: [
          Positioned(right: 0, bottom: 0, child: LvIcon(glyph, size: 44, color: LvColors.ink.withAlpha(48))),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            eyebrow(over),
            const SizedBox(height: 4),
            Text(name, maxLines: 2, style: display(18)),
            const Spacer(),
            Text('$n WORD${n == 1 ? '' : 'S'}', style: sans(11, color: LvColors.muted)),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(padding: pagePadding, children: [
        const PageHeader(eyebrow: 'A place for every kind of word', title: 'Collections', subtitle: 'Thoughtfully gathered, just like little keepsakes.'),
        const SizedBox(height: 16),
        GridView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 11,
            crossAxisSpacing: 11,
            mainAxisExtent: MediaQuery.textScalerOf(context).scale(146),
          ),
          children: [for (var i = 0; i < _collections.length; i++) _tile(i)],
        ),
        const SizedBox(height: 16),
        LvButton('+ Create a collection', kind: LvButtonKind.soft, onPressed: () => soon(context, 'Creating collections arrives in Phase 3')),
      ]);
}

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key, required this.name, required this.onBack, required this.onWord});
  final String name;
  final VoidCallback onBack;
  final ValueChanged<int> onWord;

  @override
  Widget build(BuildContext context) {
    final words = sampleWords.indexed.where((e) => e.$2.category == name).toList();
    return ListView(padding: pagePadding, children: [
      Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: onBack, child: Text('← All collections', style: sans(11, weight: 700, color: const Color(0xFF8B7180))))),
      PageHeader(eyebrow: 'A little corner of your dictionary', title: name, subtitle: 'Words gathered in one place.'),
      const SizedBox(height: 18),
      eyebrow('Words in this collection'),
      const SizedBox(height: 10),
      if (words.isEmpty) LvCard(child: Text('This collection is waiting for its first word.', style: serif(16))),
      for (final (i, w) in words) WordRow(w, onTap: () => onWord(i)),
    ]);
  }
}
