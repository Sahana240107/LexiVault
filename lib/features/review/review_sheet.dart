import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';
import '../../data/card_service.dart';
import '../../data/library_store.dart';
import '../../data/schedule.dart';
import '../../data/word.dart';
import '../auth/auth_screens.dart';

/// 0 recall, 1 choice, 2 context, 3 sentence, 4 mixed.
const reviewTitles = ['Meaning recall', 'Multiple choice', 'Contextual usage', 'Sentence construction', 'Mixed review'];
const _keys = ['recall', 'choice', 'context', 'sentence'];

Future<void> showReviewSheet(BuildContext context, int mode, {List<String>? ids}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFFFBF8F2),
      builder: (_) => _ReviewSheet(mode, ids),
    );

String? _blank(Word w) {
  final match = RegExp('\\b${RegExp.escape(w.name)}\\b', caseSensitive: false);
  return match.hasMatch(w.example) ? w.example.replaceAll(match, '______') : null;
}

bool _fits(int mode, Word w) => switch (mode) {
      2 => _blank(w) != null,
      3 => true,
      _ => w.meaning.isNotEmpty,
    };

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet(this.mode, this.ids);
  final int mode;
  final List<String>? ids;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  final _random = Random();
  final _sentence = TextEditingController();
  late final List<Word> _pool = library.words.where((w) => (widget.ids?.contains(w.id) ?? true) && _fits(widget.mode, w)).toList();
  List<Word> _words = [];
  final List<String> _revisit = [];
  List<String> _options = [];
  int _index = 0, _mode = 0, _right = 0;
  bool _practice = false, _revealed = false, _answered = false, _busy = false;
  String? _picked;
  String _feedback = '';

  @override
  void initState() {
    super.initState();
    // A chosen set is reviewed in full; otherwise only what is due.
    _words = widget.ids != null ? (_pool.toList()..shuffle()) : (_pool.where((w) => w.isDue).toList()..shuffle()).take(10).toList();
    if (_words.isNotEmpty) _prepare();
  }

  @override
  void dispose() {
    _sentence.dispose();
    super.dispose();
  }

  void _prepare() {
    final w = _words[_index];
    if (widget.ids != null) _practice = !w.isDue; // early words keep their schedule
    final modes = [for (var m = 0; m < 4; m++) if (_fits(m, w)) m];
    _mode = widget.mode == 4 ? modes[_random.nextInt(modes.length)] : widget.mode;
    _revealed = _answered = false;
    _picked = null;
    _feedback = '';
    _sentence.clear();
    if (_mode == 1 || _mode == 2) {
      final choice = _mode == 1;
      final right = choice ? w.meaning : w.name;
      final others = {for (final o in library.words) if (o.id != w.id) choice ? o.meaning : o.name}
        ..removeAll(['', right]);
      final list = others.toList()..shuffle();
      // A small library needs a few stand-in answers.
      list.addAll((choice ? ['A planned achievement', 'A feeling of deep sadness', 'A repeated daily habit'] : ['Serendipity', 'Luminous', 'Resilient']).where((f) => f != right && !list.contains(f)));
      _options = [right, ...list.take(3)]..shuffle();
    }
  }

  Future<bool> _record(Rating rating, {String? confused}) async {
    final w = _words[_index];
    setState(() => _busy = true);
    var saved = _practice; // practice does not move the schedule
    if (!_practice) {
      await guard(context, () async {
        await library.review(w, rating, _keys[_mode], confused);
        saved = true;
      });
    }
    if (!mounted) return false;
    setState(() {
      _busy = false;
      if (!saved) return;
      _answered = true;
      if (rating == Rating.forgot) {
        _revisit.add(w.name);
      } else {
        _right++;
      }
    });
    return saved;
  }

  void _next() => setState(() {
        _index++;
        if (_index < _words.length) _prepare();
      });

  Future<void> _pick(String option) async {
    if (_answered || _busy) return;
    final w = _words[_index];
    final correct = option == (_mode == 1 ? w.meaning : w.name);
    final other = library.words.where((o) => o.id != w.id && (_mode == 1 ? o.meaning : o.name) == option).firstOrNull;
    setState(() => _picked = option);
    final saved = await _record(correct ? Rating.good : Rating.forgot, confused: correct ? null : other?.name);
    if (!saved && mounted) setState(() => _picked = null);
  }

  Future<void> _check() async {
    final w = _words[_index];
    final sentence = _sentence.text.trim();
    if (sentence.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final result = await postAi('/check-sentence', {'word': w.name, 'meaning': w.meaning, 'sentence': sentence});
      if (!mounted) return;
      setState(() => _feedback = result['feedback']);
      await _record(result['correct'] == true ? Rating.good : Rating.forgot);
    } on CardException catch (e) {
      if (mounted) setState(() => _feedback = e.message);
    }
    if (mounted) setState(() => _busy = false);
  }

  Widget _muted(String text) => Text(text, textAlign: TextAlign.center, style: sans(12, color: LvColors.muted));

  Widget _question(Word w) => LvCard(
        padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 25),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: eyebrow(const ['Pause and remember', 'Choose the meaning', 'Complete the thought', 'Make it yours'][_mode])),
          const SizedBox(height: 15),
          if (_mode == 2) Text(_blank(w)!, textAlign: TextAlign.center, style: serif(22)) else Text(w.name, textAlign: TextAlign.center, style: serif(38)),
          const SizedBox(height: 12),
          if (_mode == 0) ...[
            if (!_revealed) ...[
              _muted('Can you remember what this means?'),
              const SizedBox(height: 10),
              LvButton('Reveal meaning', kind: LvButtonKind.soft, onPressed: () => setState(() => _revealed = true)),
            ] else ...[
              Text(w.meaning, textAlign: TextAlign.center, style: serif(16)),
              const SizedBox(height: 14),
              Wrap(alignment: WrapAlignment.center, spacing: 6, children: [
                for (final r in Rating.values)
                  LvButton(const ['Forgot', 'Hard', 'Good', 'Easy'][r.index], kind: LvButtonKind.soft, onPressed: _busy ? null : () async {
                    if (await _record(r)) _next();
                  }),
              ]),
            ],
          ],
          if (_mode == 1 || _mode == 2)
            for (final option in _options)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton(
                  onPressed: () => _pick(option),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: LvColors.line),
                    backgroundColor: _answered && option == (_mode == 1 ? w.meaning : w.name)
                        ? const Color(0xFFE5ECE1)
                        : (_picked == option ? const Color(0xFFF4E1E4) : LvColors.card),
                  ),
                  child: Text(option, textAlign: TextAlign.center, style: sans(12)),
                ),
              ),
          if (_mode == 3) ...[
            _muted('Write a sentence using this word naturally.'),
            const SizedBox(height: 10),
            TextField(controller: _sentence, maxLines: 3, maxLength: 500, enabled: !_answered, decoration: const InputDecoration(hintText: 'I used to think...', border: OutlineInputBorder())),
            if (!_answered) LvButton(_busy ? 'Checking…' : 'Check my sentence', onPressed: _busy ? null : _check),
            const SizedBox(height: 8),
            _muted(_feedback),
          ],
        ]),
      );

  List<Widget> _body() {
    if (_words.isEmpty) {
      return [
        LvCard(child: _muted(_pool.isEmpty ? 'No words fit this mode yet. Save a few words with meanings and examples.' : 'Nothing is due right now. Practising will not change your schedule.')),
        if (_pool.isNotEmpty)
          LvButton('Practise anyway', onPressed: () => setState(() {
                _practice = true;
                _words = (_pool.toList()..shuffle()).take(10).toList();
                _prepare();
              })),
      ];
    }
    if (_index >= _words.length) {
      return [
        LvCard(
          padding: const EdgeInsets.all(22),
          child: Column(children: [
            eyebrow('Session complete'),
            Text('$_right of ${_words.length}', style: display(34)),
            _muted('words remembered'),
            if (_revisit.isNotEmpty) ...[const SizedBox(height: 14), _muted('To revisit: ${_revisit.join(', ')}')],
          ]),
        ),
        LvButton('Done', onPressed: () => Navigator.pop(context)),
      ];
    }
    return [
      _muted('${_index + 1} of ${_words.length}${_practice ? ' · practice' : ''}'),
      _question(_words[_index]),
      if (_answered && _mode != 0) LvButton('Next', onPressed: _next),
      LvButton('Finish for now', kind: LvButtonKind.outline, onPressed: () => Navigator.pop(context)),
    ];
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(21, 18, 21, 24 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                eyebrow('A moment to remember'),
                Text(reviewTitles[widget.mode], style: display(22)),
              ]),
            ),
            IconButton(tooltip: 'Close review', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: LvColors.accent)),
          ]),
          for (final child in _body()) Padding(padding: const EdgeInsets.only(top: 12), child: child),
        ]),
      );
}
