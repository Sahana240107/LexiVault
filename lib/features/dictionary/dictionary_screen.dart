import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/sample_words.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key, required this.onWord, required this.onCollections});
  final VoidCallback onCollections;
  final ValueChanged<int> onWord;

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  String _query = '';
  int _type = 0, _filter = 0;
  static const _types = ['Everything', 'Words', 'Idioms', 'Phrasal verbs', 'Phrases'];
  static const _filters = ['All entries', '♡ Favourites', 'Recently added', 'Due to review'];

  Widget _chips(List<String> labels, int active, ValueChanged<int> onPick) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final (i, label) in labels.indexed)
            Padding(
              padding: const EdgeInsets.only(right: 7),
              child: ChoiceChip(
                label: Text(label, style: sans(11, color: i == active ? const Color(0xFF657D60) : const Color(0xFF887B80))),
                selected: i == active,
                showCheckmark: false,
                backgroundColor: LvColors.card,
                selectedColor: const Color(0xFFE5ECE1),
                shape: const StadiumBorder(side: BorderSide(color: LvColors.line)),
                onSelected: (_) => setState(() => onPick(i)),
              ),
            ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    // All sample entries are words, so only "Everything" and "Words" match.
    final shown = sampleWords.indexed
        .where((e) => _type < 2 && '${e.$2.name} ${e.$2.meaning}'.toLowerCase().contains(q))
        .toList();
    return ListView(padding: pagePadding, children: [
      const PageHeader(eyebrow: 'Every word you’ve kept', title: 'My dictionary', subtitle: 'A little library that’s entirely yours.'),
      const SizedBox(height: 16),
      TextField(
        onChanged: (v) => setState(() => _query = v),
        style: sans(12),
        decoration: InputDecoration(
          hintText: 'Find a word, meaning or feeling...',
          prefixIcon: const Padding(padding: EdgeInsets.all(14), child: LvIcon(LvGlyph.search, size: 16, color: LvColors.muted)),
          filled: true,
          fillColor: LvColors.card,
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: LvColors.line)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: LvColors.rose2)),
        ),
      ),
      const SizedBox(height: 6),
      _chips(_types, _type, (i) => _type = i),
      _chips(_filters, _filter, (i) => _filter = i),
      const SizedBox(height: 8),
      eyebrow('Your word library · ${sampleWords.length} words'),
      const SizedBox(height: 8),
      LvButton('Browse my collections', kind: LvButtonKind.soft, onPressed: widget.onCollections),
      const SizedBox(height: 10),
      for (final (i, w) in shown) WordRow(w, onTap: () => widget.onWord(i)),
    ]);
  }
}
