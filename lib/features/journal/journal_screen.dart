import 'package:flutter/material.dart';
import '../../core/widgets/components.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlaceholderPage(
        eyebrow: 'Your words, over time',
        title: 'My word journal',
        subtitle: 'Every word has a little story.',
      );
}
