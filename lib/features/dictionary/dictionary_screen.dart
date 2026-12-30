import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/library_store.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key, required this.onWord, required this.onCollections});
  final VoidCallback onCollections;
  final ValueChanged<String> onWord;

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
    const kinds = ['', 'word', 'idiom', 'phrasal', 'phrase'];
    final shown = library.sorted.where((w) {
      if (_type > 0 && w.type != kinds[_type]) return false;
      if (_filter == 1 && !w.favorite) return false;
      if (_filter == 2 && w.daysAgo > 7) return false;
      if (_filter == 3) return false; // review dates arrive in Phase 7
      return '${w.name} ${w.meaning} ${w.context}'.toLowerCase().contains(q);
    }).toList();
    return ListView(padding: pagePadding, children: [
      const PageHeader(eyebrow: 'Every word you’ve kept', title: 'My dictionary', subtitle: 'A little library that’s entirely yours.'),
      const SizedBox(height: 16),
      if (library.offline) ...[
        LvCard(
          child: Column(children: [
            Text('You’re offline', style: serif(18)),
            Text(library.pending > 0 ? 'Your changes will sync when you reconnect.' : 'Saved words are still readable.', style: sans(11, color: LvColors.muted)),
            TextButton(onPressed: library.refresh, child: Text('Try again', style: sans(11, weight: 700))),
          ]),
        ),
        const SizedBox(height: 10),
      ],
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
      Row(children: [
        Expanded(child: eyebrow('Your word library · ${library.words.length} words')),
        PopupMenuButton<int>(
          initialValue: library.sort,
          tooltip: 'Sort entries',
          onSelected: library.setSort,
          itemBuilder: (_) => [for (final (i, s) in ['Newest', 'Oldest', 'A–Z'].indexed) PopupMenuItem(value: i, child: Text(s, style: sans(12)))],
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text('${const ['Newest', 'Oldest', 'A–Z'][library.sort]} ▾', style: sans(11, weight: 700, color: const Color(0xFF8B7180))),
          ),
        ),
      ]),
      const SizedBox(height: 8),
      LvButton('Browse my collections', kind: LvButtonKind.soft, onPressed: widget.onCollections),
      const SizedBox(height: 10),
      if (shown.isEmpty) LvCard(child: Text(library.words.isEmpty ? 'Your dictionary is waiting for its first word.' : 'No entries match.', style: serif(16))),
      for (final w in shown) WordRow(w, onTap: () => widget.onWord(w.id)),
    ]);
  }
}
