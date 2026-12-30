import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/lv_icon.dart';
import '../../core/widgets/section.dart';
import '../../data/word.dart';
import '../../data/library_store.dart';

const _heat = [Color(0xFFF1EEE9), Color(0xFFDCE7D8), Color(0xFFC0D2BA), Color(0xFF9FB995), Color(0xFF78966F)];

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, required this.onWord});
  final ValueChanged<String> onWord;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  DateTime _selected = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_selected.year, _selected.month);

  int _count(DateTime d) => library.words.where((w) => DateUtils.isSameDay(w.added, d)).length;

  Widget _arrow(int step, String glyph, String label) => IconButton.outlined(
        tooltip: label,
        onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + step)),
        icon: Text(glyph, style: sans(18, color: const Color(0xFF8C7180))),
      );

  Widget _day(int day) {
    final date = DateTime(_month.year, _month.month, day);
    final level = _count(date).clamp(0, 4);
    final selected = DateUtils.isSameDay(date, _selected);
    return Semantics(
      button: true,
      selected: selected,
      label: '${months[_month.month - 1]} $day, ${_count(date)} words',
      excludeSemantics: true,
      onTap: () => setState(() => _selected = date),
      child: GestureDetector(
      onTap: () => setState(() => _selected = date),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(width: 2, color: selected ? const Color(0xFF66805F) : Colors.transparent)),
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: _heat[level]),
          child: Center(child: Text('$day', style: sans(12, color: level == 4 ? Colors.white : const Color(0xFF756D70)))),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final blanks = _month.weekday - 1;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final count = _count(_selected);
    return ListView(padding: pagePadding, children: [
      const PageHeader(eyebrow: 'Your words, over time', title: 'My word journal', subtitle: 'Every word has a little story.'),
      const SizedBox(height: 16),
      LvCard(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                eyebrow('Words collected'),
                Text('${library.words.length}', style: display(34)),
                Text('little discoveries so far', style: sans(11, color: LvColors.muted)),
              ]),
            ),
            const CircleAvatar(radius: 26, backgroundColor: Color(0xFFEDF0E9), child: LvIcon(LvGlyph.flower, size: 28, color: LvColors.sage)),
          ]),
          const Divider(height: 32, color: LvColors.line),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _arrow(-1, '‹', 'Previous month'),
            Text('${months[_month.month - 1]} ${_month.year}', style: serif(21)),
            _arrow(1, '›', 'Next month'),
          ]),
          const SizedBox(height: 12),
          Row(children: [for (final d in weekdays) Expanded(child: Center(child: Text(d[0], style: sans(11, weight: 700, color: LvColors.muted))))]),
          const SizedBox(height: 4),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            children: [
              for (var i = 0; i < blanks; i++) const SizedBox(),
              for (var d = 1; d <= days; d++) _day(d),
            ],
          ),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Less ', style: sans(11, color: LvColors.muted)),
            for (final c in _heat) Padding(padding: const EdgeInsets.all(2), child: CircleAvatar(radius: 5, backgroundColor: c)),
            Text(' More', style: sans(11, color: LvColors.muted)),
          ]),
        ]),
      ),
      SectionHead('Words from this day', '${weekdays[_selected.weekday - 1]}, ${_selected.day} ${months[_selected.month - 1]}',
          trailing: Pill('$count WORD${count == 1 ? '' : 'S'}')),
      for (final w in library.words)
        if (DateUtils.isSameDay(w.added, _selected)) WordRow(w, onTap: () => widget.onWord(w.id)),
    ]);
  }
}
