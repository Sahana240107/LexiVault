import 'package:flutter/material.dart';
import '../../data/word.dart';
import '../theme/theme.dart';
import 'components.dart';
import 'lv_icon.dart';

const pagePadding = EdgeInsets.fromLTRB(20, 8, 20, 104);

void soon(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

Widget eyebrow(String text) => Text(text.toUpperCase(),
    style: sans(11, weight: 700, color: LvColors.eyebrow).copyWith(letterSpacing: 1.6));

class SectionHead extends StatelessWidget {
  const SectionHead(this.over, this.title, {super.key, this.trailing});
  final String over, title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 25, bottom: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              eyebrow(over),
              const SizedBox(height: 4),
              Text(title, style: display(20)),
            ]),
          ),
          if (trailing != null) trailing!,
        ]),
      );
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(color: const Color(0xFFF1E8E9), borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: sans(11, weight: 700, color: const Color(0xFF927887))),
      );
}

class WordRow extends StatelessWidget {
  const WordRow(this.word, {super.key, required this.onTap});
  final Word word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          button: true,
          child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: LvCard(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Row(children: [
              Container(
                width: 36,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: const Color(0xFFF1E5E8), borderRadius: BorderRadius.circular(11)),
                child: Text(word.name[0], style: serif(20, color: const Color(0xFF9B7D8B))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(word.name, style: serif(18)),
                  Text(word.summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: sans(11, color: LvColors.muted)),
                  const SizedBox(height: 3),
                  Text(word.type.toUpperCase(), style: sans(11, color: const Color(0xFF9A8290))),
                ]),
              ),
              const LvIcon(LvGlyph.arrow, size: 16, color: LvColors.accent),
            ]),
          ),
        )),
      );
}
