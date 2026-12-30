import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/library_store.dart';
import '../auth/auth_screens.dart';
import '../../data/word.dart';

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
bool _inCollection(Word w, String name) =>
    w.category == name ||
    (name == 'Favourites' && w.favorite) ||
    (name == 'Idioms' && w.type == 'idiom') ||
    (name == 'Phrasal verbs' && w.type == 'phrasal') ||
    (name == 'Useful phrases' && w.type == 'phrase');

List<(String, String, LvGlyph)> get _all => [..._collections, for (final n in library.custom) (n, 'YOUR SPACE', LvGlyph.sparkle)];

const _tints = [Color(0xFFF4E9E9), Color(0xFFE9EEE5), Color(0xFFEEE8F1), Color(0xFFF2ECDF)];

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key, required this.onOpen});
  final ValueChanged<String> onOpen;

  Widget _tile(BuildContext context, int i) {
    final (name, over, glyph) = _all[i];
    final n = library.words.where((w) => _inCollection(w, name)).length;
    return GestureDetector(
      onTap: () => onOpen(name),
      onLongPress: library.custom.contains(name) ? () => _manage(context, name) : null,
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

  Future<String?> _ask(BuildContext context, String title, String action, [String start = '']) {
    var text = start;
    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextFormField(initialValue: start, autofocus: true, maxLength: 40, onChanged: (v) => text = v),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, text.trim()), child: Text(action)),
        ],
      ),
    );
  }

  bool _taken(BuildContext context, String name) {
    final taken = _all.any((c) => c.$1.toLowerCase() == name.toLowerCase());
    if (taken) soon(context, 'That collection already exists');
    return taken;
  }

  Future<void> _manage(BuildContext context, String name) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final a in ['Rename', 'Delete']) ListTile(title: Text(a, style: sans(13)), onTap: () => Navigator.pop(c, a)),
        ]),
      ),
    );
    if (choice == null || !context.mounted) return;
    if (choice == 'Rename') {
      final to = await _ask(context, 'Rename collection', 'Rename', name);
      if (to == null || to.isEmpty || to == name || !context.mounted || _taken(context, to)) return;
      await guard(context, () => library.renameCollection(name, to));
    } else {
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(title: Text('Delete “$name”?'), content: const Text('Its words move to Everyday English.'), actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ]),
      );
      if (yes == true && context.mounted) await guard(context, () => library.deleteCollection(name));
    }
  }

  Future<void> _create(BuildContext context) async {
    final name = await _ask(context, 'Name your collection', 'Create');
    if (name == null || name.isEmpty || !context.mounted) return;
    if (_taken(context, name)) return;
    await guard(context, () => library.addCollection(name));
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
          children: [for (var i = 0; i < _all.length; i++) _tile(context, i)],
        ),
        const SizedBox(height: 16),
        LvButton('+ Create a collection', kind: LvButtonKind.soft, onPressed: () => _create(context)),
      ]);
}

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key, required this.name, required this.onBack, required this.onWord});
  final String name;
  final VoidCallback onBack;
  final ValueChanged<String> onWord;

  @override
  Widget build(BuildContext context) {
    final words = library.words.where((w) => _inCollection(w, name)).toList();
    return ListView(padding: pagePadding, children: [
      Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: onBack, child: Text('← All collections', style: sans(11, weight: 700, color: const Color(0xFF8B7180))))),
      PageHeader(eyebrow: 'A little corner of your dictionary', title: name, subtitle: 'Words gathered in one place.'),
      const SizedBox(height: 18),
      eyebrow('Words in this collection'),
      const SizedBox(height: 10),
      if (words.isEmpty) LvCard(child: Text('This collection is waiting for its first word.', style: serif(16))),
      for (final w in words) WordRow(w, onTap: () => onWord(w.id)),
    ]);
  }
}
