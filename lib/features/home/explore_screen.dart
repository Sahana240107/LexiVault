import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/botanical_background.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';
import '../../data/library_store.dart';
import '../auth/auth_screens.dart';

/// The whole word of the day. Returns true from the route once saved.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.card});
  final Map<String, dynamic> card;

  @override
  State<ExploreScreen> createState() => _ExploreState();
}

class _ExploreState extends State<ExploreScreen> {
  bool _saving = false;

  List<String> _list(String key) => List<String>.from(widget.card[key] ?? const []);

  Future<void> _save() async {
    final c = widget.card;
    setState(() => _saving = true);
    await guard(context, () async {
      await library.add({
        'name': c['word'],
        'meaning': c['meaning'],
        'simple': c['explanation'],
        'example': _list('example_sentences').join('\n'),
        'synonyms': _list('synonyms'),
        'antonyms': _list('antonyms'),
      });
      if (mounted) Navigator.pop(context, true);
    });
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.card;
    final body = serif(16, weight: 500).copyWith(height: 1.5);
    final sections = [
      ('Meaning', c['meaning'] as String),
      ('In simple words', c['explanation'] as String),
      ('Examples in real life', _list('example_sentences').map((e) => '“$e”').join('\n\n')),
      ('Synonyms', _list('synonyms').join(', ')),
      ('Antonyms', _list('antonyms').join(', ')),
    ];
    return Scaffold(
      body: BotanicalBackground(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 30), children: [
            const Align(alignment: Alignment.centerLeft, child: BackButton()),
            LvCard(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                eyebrow('Word of the day'),
                const SizedBox(height: 10),
                Text(c['word'], style: serif(43)),
                Text('${c['part_of_speech']} · ${c['pronunciation']}', style: sans(12, color: LvColors.muted)),
              ]),
            ),
            const SizedBox(height: 12),
            LvCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final (title, value) in sections)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [eyebrow(title), const SizedBox(height: 7), Text(value, style: body)]),
                  ),
              ]),
            ),
            const SizedBox(height: 14),
            LvButton(_saving ? 'Saving…' : 'Save to dictionary', onPressed: _saving ? null : _save),
          ]),
        ),
      ),
    );
  }
}
