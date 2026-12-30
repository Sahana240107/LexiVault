import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/components.dart';
import '../../core/widgets/section.dart';
import '../../data/library_store.dart';
import '../../data/word.dart';
import '../review/review_sheet.dart';

/// The words saved in the seven days from [start].
List<Word> wordsOfWeek(DateTime start) {
  final end = DateTime(start.year, start.month, start.day + 7);
  return library.words.where((w) => !w.added.isBefore(start) && w.added.isBefore(end)).toList();
}

class WeekWordsScreen extends StatelessWidget {
  const WeekWordsScreen({super.key, required this.start, required this.onBack, required this.onWord});
  final DateTime start;
  final VoidCallback onBack;
  final void Function(String id, List<String> ids) onWord;

  @override
  Widget build(BuildContext context) {
    final words = wordsOfWeek(start);
    final ids = [for (final w in words) w.id];
    return ListView(padding: pagePadding, children: [
      Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: onBack, child: Text('← Back to recap', style: sans(11, weight: 700, color: const Color(0xFF8B7180))))),
      PageHeader(eyebrow: 'Week of ${start.day} ${months[start.month - 1]}', title: 'Words from the week', subtitle: words.length == 1 ? '1 word saved.' : '${words.length} words saved.'),
      const SizedBox(height: 14),
      if (words.isEmpty)
        LvCard(child: Text('No words were saved in this week.', style: serif(16)))
      else
        LvButton('Review these words', kind: LvButtonKind.soft, onPressed: () => showReviewSheet(context, 4, ids: ids)),
      const SizedBox(height: 12),
      for (final w in words) WordRow(w, onTap: () => onWord(w.id, ids)),
    ]);
  }
}
