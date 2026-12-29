import 'package:flutter/material.dart';
import '../theme/theme.dart';

class LvCard extends StatelessWidget {
  const LvCard({super.key, required this.child, this.padding = const EdgeInsets.all(15)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: LvColors.card.withAlpha(235),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xE6E2D8D1)),
          boxShadow: const [
            BoxShadow(color: Color(0x0B594648), blurRadius: 24, offset: Offset(0, 7)),
          ],
        ),
        child: child,
      );
}

enum LvButtonKind { primary, soft, outline }

class LvButton extends StatelessWidget {
  const LvButton(this.label, {super.key, required this.onPressed, this.kind = LvButtonKind.primary});
  final String label;
  final VoidCallback? onPressed;
  final LvButtonKind kind;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (kind) {
      LvButtonKind.primary => (LvColors.ink, Colors.white),
      LvButtonKind.soft => (const Color(0xFFE8D9DF), const Color(0xFF705E68)),
      LvButtonKind.outline => (Colors.transparent, LvColors.ink),
    };
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        textStyle: sans(11, weight: 700),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        shape: StadiumBorder(
          side: kind == LvButtonKind.outline
              ? const BorderSide(color: LvColors.line)
              : BorderSide.none,
        ),
      ),
      child: Text(label),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.eyebrow, required this.title, required this.subtitle});
  final String eyebrow, title, subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(eyebrow.toUpperCase(),
              style: sans(11, weight: 700, color: LvColors.eyebrow).copyWith(letterSpacing: 1.8)),
          const SizedBox(height: 6),
          Text(title, style: display(32).copyWith(height: 1.06, letterSpacing: -.6)),
          const SizedBox(height: 5),
          Text(subtitle, style: sans(12, color: LvColors.muted).copyWith(height: 1.55)),
        ],
      );
}

/// Temporary screen body, replaced in Phase 1.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.eyebrow, required this.title, required this.subtitle});
  final String eyebrow, title, subtitle;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
        children: [
          PageHeader(eyebrow: eyebrow, title: title, subtitle: subtitle),
          const SizedBox(height: 18),
          LvCard(child: Text('This screen is built in Phase 1.', style: serif(16))),
        ],
      );
}
