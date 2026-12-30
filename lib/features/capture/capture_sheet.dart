import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/library_store.dart';
import '../../data/device.dart';
import '../../data/draft.dart';

/// mode: 0 type, 1 speak, 2 share.
Future<void> showCaptureSheet(BuildContext context, {int mode = 0, Draft? initial}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFFFBF8F2),
      barrierColor: const Color(0x453E3339),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (_) => _CaptureForm(mode, initial),
    );

class _CaptureForm extends StatefulWidget {
  const _CaptureForm(this.mode, this.initial);
  final int mode;
  final Draft? initial;

  @override
  State<_CaptureForm> createState() => _CaptureFormState();
}

class _CaptureFormState extends State<_CaptureForm> {
  late int _mode = widget.mode;
  String _type = 'Word';
  bool _typeChosen = false;
  String _category = 'Everyday English';
  final _name = TextEditingController(), _context = TextEditingController(), _usage = TextEditingController(), _example = TextEditingController();
  bool _chosen = false;

  @override
  void dispose() {
    for (final c in [_name, _context, _usage, _example]) {
      c.dispose();
    }
    super.dispose();
  }

  static const _types = {'Word': 'word', 'Idiom': 'idiom', 'Phrasal verb': 'phrasal', 'Useful phrase': 'phrase'};

  @override
  void initState() {
    super.initState();
    if (widget.mode == 1) _listen();
    final d = widget.initial;
    if (d != null) {
      _name.text = d.text;
      _context.text = d.context;
      _usage.text = d.usage;
      _example.text = d.example;
      if (d.type != null) {
        _type = _types.entries.firstWhere((e) => e.value == d.type).key;
        _typeChosen = true;
      }
      if (d.category != null) {
        _category = d.category!;
        _chosen = true;
      }
    }
  }

  Future<void> _listen() async {
    try {
      final heard = await listen();
      if (heard != null && mounted) _name.text = heard;
    } on PlatformException catch (e) {
      if (mounted) soon(context, e.message ?? 'Voice input failed');
    }
  }

  void _create() {
    final text = _name.text.trim();
    if (text.isEmpty) {
      soon(context, 'Add an entry first');
      return;
    }
    Navigator.pop(context);
    draft.value = Draft(
      text: text,
      category: _chosen ? _category : null,
      type: _typeChosen ? _types[_type] : null,
      context: _context.text.trim(),
      usage: _usage.text.trim(),
      example: _example.text.trim(),
    );
  }

  static const _options = [(LvGlyph.keyboard, 'Type a word'), (LvGlyph.mic, 'Speak a word'), (LvGlyph.arrow, 'Share text')];

  InputDecoration _box(String hint) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: LvColors.line));
    return InputDecoration(hintText: hint, hintStyle: sans(13, color: LvColors.muted), filled: true, fillColor: LvColors.card, enabledBorder: border, focusedBorder: border);
  }

  Widget _field(String hint, TextEditingController controller, {int lines = 1}) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: TextField(controller: controller, minLines: lines, maxLines: lines == 1 ? 1 : 4, style: sans(13), decoration: _box(hint)),
      );

  Widget _select(String value, List<String> items, ValueChanged<String> onPick) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: InputDecorator(
          decoration: _box('').copyWith(contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              style: sans(13),
              items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i))],
              onChanged: (v) => setState(() => onPick(v!)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(21, 10, 21, 28 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(tooltip: 'Close without saving', onPressed: () => Navigator.pop(context), icon: const LvIcon(LvGlyph.close, color: LvColors.accent)),
          ),
          eyebrow('Save a little discovery'),
          Text('Capture a word', style: display(24)),
          const SizedBox(height: 6),
          Text('We’ll turn it into a lovely vocabulary entry.', style: sans(12, color: LvColors.muted)),
          const SizedBox(height: 14),
          Row(children: [
            for (final (i, (icon, label)) in _options.indexed) ...[
              if (i > 0) const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() => _mode = i);
                    if (i == 1) _listen();
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    side: BorderSide(color: i == _mode ? const Color(0xFFB99AAA) : LvColors.line),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Column(children: [
                    LvIcon(icon, color: LvColors.ink),
                    const SizedBox(height: 7),
                    Text(label, style: sans(11)),
                  ]),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 12),
          _select(_type, _types.keys.toList(), (v) {
            _type = v;
            _typeChosen = true;
          }),
          _field(const ['Type a word, or “save bite the bullet”', 'Listening… or type the transcription here', 'Paste shared text or a word here'][_mode], _name),
          if (_mode == 2)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('In another app, select text, tap Share and choose LexiVault.', style: sans(11, color: LvColors.muted)),
            ),
          _select(_category, library.categories, (v) {
            _category = v;
            _chosen = true;
          }),
          _field('Where did you find it? (optional context)', _context, lines: 2),
          _field('When would you use it? (optional)', _usage, lines: 2),
          _field('A sentence using this expression (optional)', _example, lines: 2),
          const SizedBox(height: 12),
          LvButton('Create my word card', onPressed: _create),
          const SizedBox(height: 8),
          Text('Choose the kind of entry first. AI writes the meaning and examples. Check them before saving.',
              textAlign: TextAlign.center, style: sans(11, color: LvColors.muted)),
        ]),
      );
}
