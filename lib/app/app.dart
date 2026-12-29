import 'package:flutter/material.dart';
import '../core/theme/theme.dart';
import 'shell.dart';

class LexiVaultApp extends StatelessWidget {
  const LexiVaultApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'LexiVault',
        debugShowCheckedModeBanner: false,
        theme: lexiTheme(),
        home: const AppShell(),
      );
}
