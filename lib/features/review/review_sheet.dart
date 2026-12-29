import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';

Future<void> showReviewSheet(BuildContext context, int mode, String title) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: const Color(0xFFFBF8F2),
      builder: (_) => _ReviewSheet(mode, title),
    );

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet(this.mode, this.title);
  final int mode;
  final String title;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  bool _revealed = false;
  int? _picked;
  String _sentence = '', _feedback = '';

  List<Widget> _answers(List<String> options, int right) => [
        for (final (i, text) in options.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  if (_picked == null) setState(() => _picked = i);
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: _picked != i ? LvColors.card : (i == right ? const Color(0xFFE5ECE1) : const Color(0xFFF4E1E4)),
                  side: const BorderSide(color: LvColors.line),
                ),
                child: Text(text, textAlign: TextAlign.center, style: sans(12)),
              ),
            ),
          ),
        if (_picked != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(_picked == right ? 'Correct — lovely recall!' : 'Not quite. Try again in your next review.', style: sans(12, color: LvColors.muted)),
          ),
      ];

  @override
  Widget build(BuildContext context) {
    final (over, word) = const [
      ('Pause and remember', 'Ephemeral'),
      ('Choose the meaning', 'Serendipity'),
      ('Complete the thought', 'Luminous'),
      ('Make it yours', 'Resilient'),
    ][widget.mode];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(21, 18, 21, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              eyebrow('A moment to remember'),
              Text(widget.title, style: display(22)),
            ]),
          ),
          IconButton(tooltip: 'Close review', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: LvColors.accent)),
        ]),
        const SizedBox(height: 17),
        LvCard(
          padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 25),
          child: Column(children: [
            eyebrow(over),
            const SizedBox(height: 17),
            Text(word, style: serif(widget.mode == 2 ? 29 : 42)),
            if (widget.mode == 0) ...[
              Text('Can you remember what this means?', style: sans(12, color: LvColors.muted)),
              const SizedBox(height: 12),
              if (_revealed)
                Text('Lasting for only a short time; fleeting.', textAlign: TextAlign.center, style: serif(16))
              else
                LvButton('Reveal meaning', kind: LvButtonKind.soft, onPressed: () => setState(() => _revealed = true)),
            ],
            if (widget.mode == 1) ..._answers(['A planned achievement', 'A happy discovery made by chance', 'A feeling of deep sadness', 'A repeated daily habit'], 1),
            if (widget.mode == 2) ...[
              Text('The moon looked ______ against the dark sky.', style: sans(12, color: LvColors.muted)),
              ..._answers(['bright and glowing', 'temporary and brief', 'quiet and silent'], 0),
            ],
            if (widget.mode == 3) ...[
              Text('Write a sentence using this word naturally.', style: sans(12, color: LvColors.muted)),
              const SizedBox(height: 10),
              TextField(maxLines: 3, onChanged: (v) => _sentence = v, decoration: const InputDecoration(hintText: 'I used to think...', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              LvButton('Check my sentence', onPressed: () => setState(() => _feedback = _sentence.toLowerCase().contains('resilient') ? 'Nice — you used the target word.' : 'Try including “resilient” in your sentence.')),
              Text(_feedback, style: sans(12, color: LvColors.muted)),
            ],
          ]),
        ),
        const SizedBox(height: 13),
        LvButton('Finish for now', kind: LvButtonKind.outline, onPressed: () => Navigator.pop(context)),
      ]),
    );
  }
}
