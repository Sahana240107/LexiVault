import 'package:flutter/material.dart';
import '../../core/widgets/components.dart';

class DictionaryScreen extends StatelessWidget {
  const DictionaryScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlaceholderPage(
        eyebrow: 'Every word you\'ve kept',
        title: 'My dictionary',
        subtitle: 'A little library that\'s entirely yours.',
      );
}
