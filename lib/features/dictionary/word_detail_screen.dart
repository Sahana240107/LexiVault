import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/device.dart';
import '../../data/library_store.dart';
import '../../data/word.dart';

/// Swipe left for the next word, right for the previous one.
class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({super.key, required this.startId, required this.onBack, required this.onEdit, required this.onChanged, this.ids});
  final List<String>? ids; // swipe through only these
  final String startId;
  final ValueChanged<String> onEdit, onChanged;
  final VoidCallback onBack;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> with SingleTickerProviderStateMixin {
  late String _id = widget.startId;
  List<Word> get _list => widget.ids == null ? library.sorted : [for (final id in widget.ids!) if (library.byId(id) != null) library.byId(id)!];

  int get _index {
    final i = _list.indexWhere((w) => w.id == _id);
    return i < 0 ? 0 : i;
  }

  late final _x = AnimationController.unbounded(vsync: this);
  final _scroll = ScrollController();
  bool _busy = false;

  @override
  void dispose() {
    _x.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _slide(double to) => _x.animateTo(to, duration: const Duration(milliseconds: 300), curve: Curves.easeOut).orCancel;

  Future<void> _end(DragEndDetails details) async {
    if (_busy) return;
    // A quick flick counts as well as a long drag.
    final speed = details.primaryVelocity ?? 0;
    final flick = speed.abs() > 300;
    final dir = flick ? speed.sign : _x.value.sign;
    final width = MediaQuery.sizeOf(context).width;
    final next = _index - dir.toInt();
    if ((!flick && _x.value.abs() < 60) || dir == 0 || next < 0 || next >= _list.length) {
      await _slide(0);
      return;
    }
    _busy = true;
    await _slide(dir * width);
    if (!mounted) return;
    setState(() => _id = _list[next].id);
    widget.onChanged(_id);
    _scroll.jumpTo(0);
    _x.value = -dir * width;
    await _slide(0);
    _busy = false;
  }

  Widget _section(String title, Widget body) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [eyebrow(title), const SizedBox(height: 7), body]),
      );

  @override
  Widget build(BuildContext context) {
    if (_list.isEmpty) return const SizedBox();
    final w = _list[_index];
    final body = serif(15, weight: 500).copyWith(height: 1.55);
    final card = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LvCard(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 19),
        child: Stack(children: [
          Positioned(right: 0, top: 0, child: LvIcon(LvGlyph.leaf, size: 66, color: LvColors.sage.withAlpha(110))),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            eyebrow('Your personal dictionary'),
            const SizedBox(height: 13),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(w.name, style: serif(43))),
            const SizedBox(height: 10),
            Center(child: Text('${_index + 1} of ${_list.length} · swipe to browse', style: sans(11, color: LvColors.muted))),
            Row(children: [
              Flexible(child: Text('${w.type.toUpperCase()} · ${w.category}', style: sans(11, color: LvColors.muted))),
              IconButton(
                tooltip: 'Play pronunciation',
                onPressed: () async {
                  if (!await speak(w.name) && context.mounted) soon(context, 'The voice is not ready yet');
                },
                icon: const LvIcon(LvGlyph.speaker, size: 16, color: LvColors.accent),
              ),
            ]),
            Wrap(spacing: 6, runSpacing: 6, children: [
              Pill(w.daysAgo == 0 ? 'ADDED TODAY' : 'ADDED ${w.daysAgo} DAYS AGO'),
              Pill(w.learningState.toUpperCase()),
            ]),
          ]),
        ]),
      ),
      const SizedBox(height: 12),
      LvCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _section('Meaning', Text(w.summary, style: body)),
          if (w.simple.isNotEmpty) ...[const Divider(height: 1, color: LvColors.line), _section('In simple words', Text(w.simple, style: body))],
          for (final (title, list) in [('Synonyms', w.synonyms), ('Antonyms', w.antonyms)])
            if (list.isNotEmpty) ...[const Divider(height: 1, color: LvColors.line), _section(title, Text(list.join(', '), style: body))],
          if (w.usage.isNotEmpty) ...[const Divider(height: 1, color: LvColors.line), _section('When to use it', Text(w.usage, style: body))],
          if (w.example.isNotEmpty) ...[const Divider(height: 1, color: LvColors.line), _section('Examples in real life', Text('“${w.example}”', style: sans(12)))],
          if (w.tags.isNotEmpty) ...[const Divider(height: 1, color: LvColors.line), _section('Tags', Text(w.tags, style: body))],
          if (w.context.isNotEmpty) ...[
            const Divider(height: 1, color: LvColors.line),
            _section(
              'Your original context',
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                decoration: const BoxDecoration(color: Color(0xFFF7F1EE), border: Border(left: BorderSide(color: LvColors.rose2, width: 2))),
                child: Text(w.context, style: serif(14, weight: 500).copyWith(fontStyle: FontStyle.italic)),
              ),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 12),
      LvButton('Edit entry', kind: LvButtonKind.soft, onPressed: () => widget.onEdit(w.id)),
    ]);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (d) {
        if (!_busy) _x.value += d.delta.dx;
      },
      onHorizontalDragEnd: _end,
      child: ListView(controller: _scroll, padding: pagePadding, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(onPressed: widget.onBack, child: Text(widget.ids == null ? '← Back to dictionary' : '← Back to the week', style: sans(11, weight: 700, color: const Color(0xFF8B7180)))),
        ),
        AnimatedBuilder(
          animation: _x,
          child: card,
          builder: (context, child) => Transform.translate(
            offset: Offset(_x.value, 0),
            child: Transform.rotate(
              angle: _x.value / 2300,
              child: Opacity(opacity: 1 - (_x.value.abs() / 600).clamp(0.0, 0.5), child: child),
            ),
          ),
        ),
      ]),
    );
  }
}
