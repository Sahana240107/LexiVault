import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';

/// mode: 0 type, 1 speak, 2 share.
Future<void> showCaptureSheet(BuildContext context, {int mode = 0}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFFFBF8F2),
      barrierColor: const Color(0x453E3339),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (_) => _CaptureForm(mode),
    );

class _CaptureForm extends StatefulWidget {
  const _CaptureForm(this.mode);
  final int mode;

  @override
  State<_CaptureForm> createState() => _CaptureFormState();
}

class _CaptureFormState extends State<_CaptureForm> {
  late int _mode = widget.mode;
  String _type = 'Word', _category = 'Everyday English', _message = '';

  static const _options = [(LvGlyph.keyboard, 'Type a word'), (LvGlyph.mic, 'Speak a word'), (LvGlyph.arrow, 'Share text')];

  InputDecoration _box(String hint) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: LvColors.line));
    return InputDecoration(hintText: hint, hintStyle: sans(13, color: LvColors.muted), filled: true, fillColor: LvColors.card, enabledBorder: border, focusedBorder: border);
  }

  Widget _field(String hint, {int lines = 1}) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: TextField(minLines: lines, maxLines: lines == 1 ? 1 : 4, style: sans(13), decoration: _box(hint)),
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
                  onPressed: () => setState(() => _mode = i),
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
          _select(_type, const ['Word', 'Idiom', 'Phrasal verb', 'Useful phrase'], (v) => _type = v),
          _field(const ['Type a word, or “save bite the bullet”', 'Listening… or type the transcription here', 'Paste shared text or a word here'][_mode]),
          _select(_category, const ['Everyday English', 'Academic vocabulary', 'Professional English', 'Emotions & expressions', 'Descriptive words', 'Favourites'], (v) => _category = v),
          _field('Where did you find it? (optional context)', lines: 2),
          _field('When would you use it? (optional)', lines: 2),
          _field('A sentence using this expression (optional)', lines: 2),
          const SizedBox(height: 12),
          LvButton('Create my word card', onPressed: () => setState(() => _message = 'Saving arrives in Phase 3; AI cards in Phase 4.')),
          const SizedBox(height: 8),
          Text(_message.isEmpty ? 'Choose the kind of entry first. AI-generated definitions and examples will be connected later.' : _message,
              textAlign: TextAlign.center, style: sans(11, color: LvColors.muted)),
        ]),
      );
}
