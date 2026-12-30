import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'schedule.dart';
import 'stats.dart';
import 'word.dart';

const builtInCollections = ['Everyday English', 'Academic vocabulary', 'Professional English', 'Emotions & expressions', 'Descriptive words'];

class LibraryStore extends ChangeNotifier {
  List<Word> words = [];
  List<String> custom = [];
  List<Review> reviews = [];
  final List<Map<String, dynamic>> _reviewRows = [];
  String? _user;

  SupabaseClient get _db => Supabase.instance.client;
  List<String> get categories => [...builtInCollections, ...custom];
  String _key(String user) => 'library_$user';

  /// 0 newest, 1 oldest, 2 A–Z.
  int sort = 0;

  /// True when the last refresh failed and the cached copy is showing.
  bool offline = false;

  List<Word> get sorted => switch (sort) {
        1 => words.reversed.toList(),
        2 => [...words]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
        _ => words,
      };

  void setSort(int value) {
    sort = value;
    notifyListeners();
  }

  Future<void> renameCollection(String from, String to) async {
    await _db.from('entries').update({'category': to}).eq('category', from);
    await _db.from('collections').update({'name': to}).eq('name', from);
    custom = [for (final c in custom) c == from ? to : c];
    _move(from, to);
    await _changed();
  }

  /// The words stay and move to Everyday English.
  Future<void> deleteCollection(String name) async {
    await _db.from('entries').update({'category': builtInCollections.first}).eq('category', name);
    await _db.from('collections').delete().eq('name', name);
    custom = custom.where((c) => c != name).toList();
    _move(name, builtInCollections.first);
    await _changed();
  }

  void _move(String from, String to) {
    words = [for (final w in words) w.category == from ? Word({...w.row, 'category': to}) : w];
  }

  Word? byId(String id) => words.where((w) => w.id == id).firstOrNull;

  /// Shows the cached copy first, then replaces it with the server's.
  Future<void> load(String user) async {
    _user = user;
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_key(user));
    if (cached != null && _user == user) {
      final json = jsonDecode(cached) as Map<String, dynamic>;
      words = [for (final r in json['words']) Word(Map<String, dynamic>.from(r))];
      custom = List<String>.from(json['custom']);
      _setReviews(json['reviews'] ?? const []);
      notifyListeners();
    }
    try {
      final rows = await _db.from('entries').select().order('created_at', ascending: false);
      final names = await _db.from('collections').select('name').order('name');
      final history = <Map<String, dynamic>>[];
      while (true) {
        final page = await _db.from('reviews').select('entry_id,rating,created_at').order('id', ascending: false).range(history.length, history.length + 999);
        history.addAll(page);
        if (page.length < 1000) break;
      }
      if (_user != user) return;
      _setReviews(history);
      offline = false;
      words = [for (final r in rows) Word(r)];
      custom = [for (final r in names) r['name'] as String];
      await _changed();
    } catch (e) {
      debugPrint('Library not refreshed: $e');
      offline = true;
      notifyListeners();
    }
  }

  Future<void> review(Word w, Rating rating, String mode, String? confused) async {
    final now = DateTime.now();
    await update(w.id, {
      'step': nextStep(w.step, rating),
      'due': isoDay(DateTime(now.year, now.month, now.day + gapDays(w.step, rating))),
      'last_reviewed': isoDay(now),
      'misses': w.misses + (rating == Rating.forgot ? 1 : 0),
      if (confused != null) 'confused_with': confused,
    });
    final row = await _db.from('reviews').insert({'entry_id': w.id, 'mode': mode, 'rating': rating.name}).select('entry_id,rating,created_at').single();
    _setReviews([row, ..._reviewRows]);
    await _changed();
  }

  void _setReviews(List<dynamic> rows) {
    final copy = [for (final r in rows) Map<String, dynamic>.from(r)];
    _reviewRows
      ..clear()
      ..addAll(copy);
    reviews = [
      for (final r in copy)
        (entryId: r['entry_id'] as String, remembered: r['rating'] != 'forgot', at: DateTime.parse(r['created_at']).toLocal()),
    ];
  }

  Future<void> retry() async {
    if (_user != null) await load(_user!);
  }

  Future<void> _changed() async {
    notifyListeners();
    final user = _user;
    if (user == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(user), jsonEncode({'words': [for (final w in words) w.row], 'custom': custom, 'reviews': _reviewRows}));
  }

  Future<void> add(Map<String, dynamic> values) async {
    final row = await _db.from('entries').insert(values).select().single();
    words = [Word(row), ...words];
    await _changed();
  }

  Future<void> update(String id, Map<String, dynamic> values) async {
    final row = await _db.from('entries').update(values).eq('id', id).select().single();
    words = [for (final w in words) w.id == id ? Word(row) : w];
    await _changed();
  }

  Future<void> remove(String id) async {
    await _db.from('entries').delete().eq('id', id);
    words = words.where((w) => w.id != id).toList();
    await _changed();
  }

  Future<void> addCollection(String name) async {
    await _db.from('collections').insert({'name': name});
    custom = [...custom, name];
    await _changed();
  }

  Future<void> forget() async {
    final user = _user;
    _user = null;
    words = [];
    custom = [];
    _setReviews(const []);
    notifyListeners();
    if (user != null) (await SharedPreferences.getInstance()).remove(_key(user));
  }
}

final library = LibraryStore();
