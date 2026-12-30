import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';
import '../../data/card_service.dart';
import '../../data/draft.dart';
import '../../data/library_store.dart';
import '../auth/auth_screens.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key, required this.draft, required this.onOpen, required this.onBack, required this.onSaved});
  final Draft draft;
  final ValueChanged<String> onOpen;
  final VoidCallback onBack, onSaved;

  @override
  State<PreviewScreen> createState() => _PreviewState();
}

class _PreviewState extends State<PreviewScreen> {
  final _meaning = TextEditingController(), _example = TextEditingController(), _tags = TextEditingController();
  Map<String, dynamic>? _card;
  String? _error;
  bool _saving = false, _usedPrepared = false;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  @override
  void dispose() {
    _meaning.dispose();
    _example.dispose();
    _tags.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() {
      _card = null;
      _error = null;
    });
    try {
      final prepared = _usedPrepared ? null : widget.draft.card;
      _usedPrepared = true;
      final card = prepared ?? await makeCard(widget.draft, library.categories);
      if (!mounted) return;
      _meaning.text = card['meaning'];
      _example.text = widget.draft.example.isNotEmpty ? widget.draft.example : card['example'];
      _tags.text = List<String>.from(card['tags']).join(', ');
      setState(() => _card = card);
    } on CardException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  String get _category {
    final chosen = widget.draft.category ?? _card!['collection'];
    return library.categories.contains(chosen) ? chosen as String : 'Everyday English';
  }

  String get _type => widget.draft.type ?? _card!['type'] as String;

  Future<void> _save() async {
    final card = _card!;
    setState(() => _saving = true);
    await guard(context, () async {
      await library.add({
        'name': card['name'],
        'type': _type,
        'category': _category,
        'meaning': _meaning.text.trim(),
        'simple': card['simple'],
        'usage': widget.draft.usage.isNotEmpty ? widget.draft.usage : card['usage'],
        'example': _example.text.trim(),
        'context': widget.draft.context,
        'synonyms': card['synonyms'],
        'antonyms': card['antonyms'],
        'tags': _tags.text.trim(),
      });
      if (mounted) widget.onSaved();
    });
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _saveWithoutAi() async {
    final d = widget.draft;
    final name = d.text.replaceFirst(RegExp(r'^(please\s+)?save\s+', caseSensitive: false), '').trim();
    if (name.isEmpty || name.length > 200) {
      soon(context, 'Shorten the entry to 200 characters or fewer');
      return;
    }
    await guard(context, () async {
      await library.add({
        'name': name,
        'type': d.type ?? 'word',
        if (d.category != null) 'category': d.category,
        'context': d.context,
        'usage': d.usage,
        'example': d.example,
      });
      if (mounted) widget.onSaved();
    });
  }

  Widget _field(String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextField(
          controller: c,
          minLines: 1,
          maxLines: 5,
          style: sans(13),
          decoration: InputDecoration(labelText: label, filled: true, fillColor: LvColors.card, border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final card = _card;
    if (card == null) {
      return ListView(padding: const EdgeInsets.fromLTRB(20, 80, 20, 104), children: [
        LvCard(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(children: [
            Text(_error == null ? 'Preparing your word card' : 'Couldn’t create the card', style: serif(20)),
            const SizedBox(height: 14),
            if (_error == null)
              const LinearProgressIndicator(color: LvColors.rose2, backgroundColor: LvColors.rose)
            else ...[
              Text('Your text is safe. $_error', textAlign: TextAlign.center, style: sans(12, color: LvColors.muted)),
              const SizedBox(height: 12),
              LvButton('Try again', kind: LvButtonKind.soft, onPressed: _generate),
              const SizedBox(height: 8),
              LvButton('Save without AI', onPressed: _saveWithoutAi),
              const SizedBox(height: 8),
              LvButton('Back to capture', kind: LvButtonKind.outline, onPressed: widget.onBack),
            ],
          ]),
        ),
      ]);
    }
    final name = card['name'] as String;
    final same = library.words.where((w) => w.name.toLowerCase() == name.toLowerCase()).firstOrNull;
    return ListView(padding: pagePadding, children: [
      const PageHeader(eyebrow: 'Check before saving', title: 'Your word card', subtitle: 'AI can be wrong. Edit anything.'),
      const SizedBox(height: 12),
      if (same != null) ...[
        LvCard(
          child: Column(children: [
            Text('Already in your dictionary.', style: sans(12, weight: 700)),
            TextButton(onPressed: () => widget.onOpen(same.id), child: Text('Open the existing entry', style: sans(11, weight: 700))),
          ]),
        ),
        const SizedBox(height: 12),
      ],
      LvCard(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Pill('${_type.toUpperCase()} · $_category'),
          const SizedBox(height: 8),
          Text(name, style: serif(36)),
        ]),
      ),
      _field('Meaning', _meaning),
      _field('Example', _example),
      _field('Tags', _tags),
      const SizedBox(height: 12),
      LvButton(_saving ? 'Saving…' : 'Save entry', onPressed: _saving ? null : _save),
      const SizedBox(height: 10),
      LvButton('Regenerate', kind: LvButtonKind.soft, onPressed: _saving ? null : _generate),
      const SizedBox(height: 10),
      LvButton('Back to capture', kind: LvButtonKind.outline, onPressed: widget.onBack),
    ]);
  }
}
