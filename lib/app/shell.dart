import 'package:flutter/material.dart';
import '../core/theme/theme.dart';
import '../core/widgets/botanical_background.dart';
import '../core/widgets/lv_icon.dart';
import '../features/capture/capture_sheet.dart';
import '../features/dictionary/dictionary_screen.dart';
import '../features/growth/growth_screen.dart';
import '../features/home/home_screen.dart';
import '../features/journal/journal_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/review/review_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  static const _tabs = [
    (LvGlyph.home, 'Home'),
    (LvGlyph.journal, 'Journal'),
    (LvGlyph.dictionary, 'Dictionary'),
    (LvGlyph.review, 'Review'),
    (LvGlyph.growth, 'Growth'),
  ];

  void _openProfile() => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            body: BotanicalBackground(
              child: SafeArea(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const BackButton(),
                  const Expanded(child: ProfileScreen()),
                ]),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    // Android back returns to Home before leaving the app.
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = 0);
      },
      child: Scaffold(
        body: BotanicalBackground(
          child: Stack(children: [
            SafeArea(
              bottom: false,
              child: Column(children: [
                _topBar(),
                Expanded(
                  child: IndexedStack(index: _tab, children: const [
                    HomeScreen(),
                    JournalScreen(),
                    DictionaryScreen(),
                    ReviewScreen(),
                    GrowthScreen(),
                  ]),
                ),
              ]),
            ),
            Positioned(left: 0, right: 0, bottom: 0, child: _bottomBar(inset)),
            Positioned(left: 0, right: 0, bottom: 62 + inset, child: Center(child: _fab())),
          ]),
        ),
      ),
    );
  }

  Widget _topBar() => Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 14, 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text.rich(TextSpan(style: display(20), children: [
            const TextSpan(text: 'lexi'),
            TextSpan(text: 'vault', style: display(20, color: LvColors.accent)),
          ])),
          IconButton(
            tooltip: 'Profile and settings',
            onPressed: _openProfile,
            icon: CircleAvatar(
              radius: 17,
              backgroundColor: const Color(0xFFF0E5E8),
              child: Text('S', style: serif(13, color: const Color(0xFF8C7180))),
            ),
          ),
        ]),
      );

  Widget _fab() => Semantics(
        button: true,
        label: 'Capture a word',
        child: GestureDetector(
          onTap: () => showCaptureSheet(context),
          child: Container(
            width: 51,
            height: 51,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFD9C4CF),
              shape: BoxShape.circle,
              border: Border.all(color: LvColors.paper, width: 4),
              boxShadow: const [
                BoxShadow(color: Color(0x386D5261), blurRadius: 17, offset: Offset(0, 6)),
              ],
            ),
            child: const LvIcon(LvGlyph.plus, color: Colors.white),
          ),
        ),
      );

  Widget _bottomBar(double inset) => Container(
        height: 78 + inset,
        padding: EdgeInsets.fromLTRB(8, 6, 8, 11 + inset),
        decoration: const BoxDecoration(
          color: Color(0xF0FFFDF9),
          border: Border(top: BorderSide(color: Color(0xFFE9E1DC))),
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Row(children: [
            for (final (i, (glyph, label)) in _tabs.indexed)
              Expanded(child: _navItem(i, glyph, label)),
          ]),
        ),
      );

  Widget _navItem(int i, LvGlyph glyph, String label) {
    final active = i == _tab;
    final color = active ? const Color(0xFF718B70) : const Color(0xFFA69BA0);
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _tab = i),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: active ? const Color(0xFFE8EEE5) : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: LvIcon(glyph, size: 20, color: color),
          ),
          Text(label, style: sans(11, weight: active ? 700 : 400, color: color)),
        ]),
      ),
    );
  }
}
