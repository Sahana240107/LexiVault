import 'package:flutter/material.dart';
import '../../core/widgets/components.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlaceholderPage(
        eyebrow: 'Today',
        title: 'Good evening,\nword collector.',
        subtitle: 'A little curiosity goes a long way.',
      );
}
