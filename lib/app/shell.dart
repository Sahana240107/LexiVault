import 'package:flutter/material.dart';
import '../core/theme/theme.dart';
import '../core/widgets/botanical_background.dart';
import '../core/widgets/lv_icon.dart';
import '../data/daily_word_store.dart';
import '../data/device.dart';
import '../data/draft.dart';
import '../data/library_store.dart';
import '../features/capture/preview_screen.dart';
import '../data/profile_store.dart';
import '../features/dictionary/edit_entry_screen.dart';
import '../features/capture/capture_sheet.dart';
import '../features/collections/collections_screen.dart';
import '../features/growth/week_words_screen.dart';
import '../features/growth/weekly_recap_screen.dart';
import '../features/dictionary/dictionary_screen.dart';
import '../features/dictionary/word_detail_screen.dart';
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

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _tab = 0;
  String? _word;
  String? _editing;
  List<String>? _ids; // the set being swiped, when opened from a week
  int _weeksAgo = 0;
  DateTime? _weekStart;
  String? _page; // "collections", "weekly" or a collection name

  @override
  void initState() {
    super.initState();
    draft.addListener(_refresh);
    WidgetsBinding.instance.addObserver(this);
    onShared(_receiveShared);
    profileStore.addListener(_reminder);
    _reminder();
    WidgetsBinding.instance.addPostFrameCallback((_) => _receiveShared());
  }

  @override
  void dispose() {
    onShared(null);
    profileStore.removeListener(_reminder);
    draft.removeListener(_refresh);
    WidgetsBinding.instance.removeObserver(this);
    draft.value = null;
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _reminder() => setReminder(profileStore.data['reminder_time'] as String?);

  // Today's word and list are recalculated when you return to the app.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
      library.refresh();
    }
  }

  /// Long passages become the context, so you can type the word you want from them.
  Future<void> _receiveShared() async {
    final text = (await takeShared())?.trim();
    if (text == null || text.isEmpty || !mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
    final long = text.length > 300;
    final passage = text.length > 1000 ? text.substring(0, 1000) : text;
    showCaptureSheet(context, mode: 2, initial: Draft(text: long ? '' : text, context: long ? passage : ''));
  }

  void _goTab(int i) {
    draft.value = null;
    setState(() {
        _tab = i;
        _word = null;
        _ids = null;
        _editing = null;
        _page = null;
    });
  }

  void _openWord(String id) {
    draft.value = null;
    setState(() {
        _tab = 2;
        _word = id;
        _ids = null;
        _page = null;
    });
  }

  static const _tabs = [
    (LvGlyph.home, 'Home'),
    (LvGlyph.journal, 'Journal'),
    (LvGlyph.dictionary, 'Dictionary'),
    (LvGlyph.review, 'Review'),
    (LvGlyph.growth, 'Growth'),
  ];

  void _openFromWeek(String id, List<String> ids) => setState(() {
        _word = id;
        _ids = ids;
      });

  void _closeWord() {
    if (_ids == null) {
      _goTab(2);
    } else {
      setState(() {
        _word = null;
        _ids = null;
        _editing = null;
      });
    }
  }

  void _openPage(String? page) => setState(() => _page = page);

  void _back() {
    if (draft.value != null) {
      draft.value = null;
    } else if (_editing != null) {
      setState(() => _editing = null);
    } else if (_word != null) {
      _closeWord();
    } else if (_page == 'collections') {
      _goTab(2);
    } else if (_page == 'weekly') {
      _goTab(4);
    } else if (_page == 'week') {
      _openPage('weekly');
    } else if (_page != null) {
      _openPage('collections');
    } else {
      _goTab(0);
    }
  }

  Widget? _subPage() => switch (_page) {
        null => null,
        'collections' => CollectionsScreen(onOpen: _openPage),
        'weekly' => WeeklyRecapScreen(
            weeksAgo: _weeksAgo,
            onWeek: (n) => setState(() => _weeksAgo = n),
            onWords: (start) => setState(() {
              _weekStart = start;
              _page = 'week';
            }),
            onBack: () => _goTab(4),
          ),
        'week' => WeekWordsScreen(start: _weekStart!, onBack: () => _openPage('weekly'), onWord: _openFromWeek),
        final String name => CollectionScreen(name: name, onBack: () => _openPage('collections'), onWord: _openWord),
      };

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
      canPop: _tab == 0 && _word == null && _page == null && draft.value == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: BotanicalBackground(
          child: Stack(children: [
            SafeArea(
              bottom: false,
              child: Column(children: [
                _topBar(),
                Expanded(
                  child: ListenableBuilder(listenable: Listenable.merge([library, profileStore, dailyWord]), builder: (_, __) => Stack(children: [
                    Offstage(
                      offstage: draft.value != null || _word != null || _page != null,
                      child: IndexedStack(index: _tab, children: [
                          HomeScreen(onTab: _goTab, onWord: _openWord),
                          JournalScreen(onWord: _openWord),
                          DictionaryScreen(onWord: _openWord, onCollections: () => _openPage('collections')),
                          ReviewScreen(onWord: _openWord),
                          GrowthScreen(onRecap: () {
                            _weeksAgo = 0;
                            _openPage('weekly');
                          }),
                        ]),
                    ),
                    if (draft.value != null)
                      PreviewScreen(
                        key: ObjectKey(draft.value),
                        draft: draft.value!,
                        onOpen: _openWord,
                        onSaved: () => _goTab(2),
                        onBack: () {
                          final d = draft.value;
                          draft.value = null;
                          showCaptureSheet(context, initial: d);
                        },
                      ),
                    if (draft.value == null && _page != null && _word == null) _subPage()!,
                    if (draft.value == null && _editing != null)
                      EditEntryScreen(
                        id: _editing!,
                        onDone: () => setState(() => _editing = null),
                        onDeleted: _closeWord,
                      )
                    else if (draft.value == null && _word != null)
                      WordDetailScreen(
                        startId: _word!,
                        ids: _ids,
                        onBack: _closeWord,
                        onChanged: (id) => _word = id,
                        onEdit: (id) => setState(() => _editing = id),
                      ),
                  ])),
                ),
              ]),
            ),
            Positioned(left: 0, right: 0, bottom: 0, child: _bottomBar(inset)),
            if (_editing == null && draft.value == null) Positioned(left: 0, right: 0, bottom: 62 + inset, child: Center(child: _fab())),
          ]),
        ),
      ),
    );
  }

  Widget _topBar() => Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 14, 8),
        child: Row(children: [
          Text.rich(TextSpan(style: display(20), children: [
            const TextSpan(text: 'lexi'),
            TextSpan(text: 'vault', style: display(20, color: LvColors.accent)),
          ])),
          const SizedBox(width: 6),
          const LvIcon(LvGlyph.flower, size: 15, color: LvColors.sage),
          const Spacer(),
          IconButton(
            tooltip: 'Profile and settings',
            onPressed: _openProfile,
            icon: CircleAvatar(
              radius: 17,
              backgroundColor: const Color(0xFFF0E5E8),
              child: ListenableBuilder(
                listenable: profileStore,
                builder: (_, __) => Text(profileStore.initial, style: serif(13, color: const Color(0xFF8C7180))),
              ),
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
        onTap: () => _goTab(i),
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
