import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'schedule.dart';
import 'stats.dart';
import 'word.dart';

const builtInCollections = ['Everyday English', 'Academic vocabulary', 'Professional English', 'Emotions & expressions', 'Descriptive words'];

/// A random (version 4) UUID, so entries can be created without the server.
String newId() {
  final r = Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = b[6] & 0x0f | 0x40;
  b[8] = b[8] & 0x3f | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

/// Changes apply on the phone first, then wait in a queue until Supabase has them.
class LibraryStore extends ChangeNotifier {
  List<Word> words = [];
  List<String> custom = [];
  List<Review> reviews = [];
  List<Map<String, dynamic>> _reviewRows = [];
  List<Map<String, dynamic>> _queue = [];
  String? _user;
  bool _sending = false;
  int _writes = 0;
  Timer? _timer;

  /// True while the cached copy could not be refreshed or sent.
  bool offline = false;
  int get pending => _queue.length;

  /// 0 newest, 1 oldest, 2 A–Z.
  int sort = 0;

  SupabaseClient get _db => Supabase.instance.client;
  List<String> get categories => [...builtInCollections, ...custom];
  Word? byId(String id) => words.where((w) => w.id == id).firstOrNull;

  List<Word> get sorted => switch (sort) {
        1 => words.reversed.toList(),
        2 => [...words]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
        _ => words,
      };

  void setSort(int value) {
    sort = value;
    notifyListeners();
  }

  List<Map<String, dynamic>> _maps(dynamic list) => [for (final r in list ?? const []) Map<String, dynamic>.from(r)];

  Future<void> load(String user) async {
    _user = user;
    final prefs = await SharedPreferences.getInstance();
    if (_user != user) return;
    final cached = prefs.getString('library_$user');
    if (cached != null) {
      final json = jsonDecode(cached) as Map<String, dynamic>;
      words = [for (final r in _maps(json['words'])) Word(r)];
      custom = List<String>.from(json['custom']);
      _setReviews(_maps(json['reviews']));
    }
    _queue = _maps(jsonDecode(prefs.getString('queue_$user') ?? '[]'));
    notifyListeners();
    await refresh();
  }

  /// Sends waiting changes, then fetches. The server never overwrites unsent work.
  Future<void> refresh() async {
    final user = _user;
    if (user == null) return;
    await sync();
    if (_queue.isNotEmpty) return;
    final writes = _writes;
    try {
      final rows = await _db.from('entries').select().order('created_at', ascending: false);
      final names = await _db.from('collections').select('name').order('name');
      final history = <Map<String, dynamic>>[];
      while (true) {
        final page = await _db.from('reviews').select('entry_id,rating,created_at').order('id', ascending: false).range(history.length, history.length + 999);
        history.addAll(page);
        if (page.length < 1000) break;
      }
      if (_user != user || _writes != writes) return;
      words = [for (final r in rows) Word(r)];
      custom = [for (final r in names) r['name'] as String];
      _setReviews(history);
      offline = false;
      await _save();
    } catch (e) {
      debugPrint('Library not refreshed: $e');
      offline = true;
      notifyListeners();
    }
  }

  Future<void> sync() async {
    final user = _user;
    if (user == null || _sending) return;
    _sending = true;
    _timer?.cancel();
    try {
      while (_queue.isNotEmpty && _user == user) {
        final op = _queue.first;
        try {
          await _send(op);
          offline = false;
        } on PostgrestException catch (e) {
          // Only invalid data (classes 22 and 23) is dropped. Anything else,
          // such as a server outage, stays queued and is retried.
          final code = e.code ?? '';
          if (!code.startsWith('22') && !code.startsWith('23')) rethrow;
          debugPrint('Change rejected: ${e.message}');
        }
        if (_user != user) break;
        _queue.removeAt(0);
        await _save();
      }
    } catch (e) {
      debugPrint('Waiting to sync: $e');
      offline = true;
      _timer = Timer(const Duration(seconds: 30), sync);
      notifyListeners();
    } finally {
      _sending = false;
    }
  }

  Future<void> _send(Map<String, dynamic> op) async {
    final table = _db.from(op['t']);
    final values = Map<String, dynamic>.from(op['v'] ?? const {});
    switch (op['k']) {
      case 'insert':
        await table.upsert(values, onConflict: op['on'], ignoreDuplicates: true);
      case 'update':
        await table.update(values).eq(op['c'], op['e']);
      case 'delete':
        await table.delete().eq(op['c'], op['e']);
    }
  }

  Future<void> _save() async {
    notifyListeners();
    final user = _user;
    if (user == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('queue_$user', jsonEncode(_queue));
    await prefs.setString('library_$user', jsonEncode({'words': [for (final w in words) w.row], 'custom': custom, 'reviews': _reviewRows}));
  }

  Future<void> _commit(List<Map<String, dynamic>> ops) async {
    _writes++;
    _queue.addAll(ops);
    await _save();
    unawaited(sync());
  }

  Future<void> add(Map<String, dynamic> values) async {
    final row = <String, dynamic>{
      'type': 'word', 'meaning': '', 'simple': '', 'usage': '', 'example': '', 'context': '', 'tags': '',
      'synonyms': <String>[], 'antonyms': <String>[], 'category': builtInCollections.first, 'favorite': false,
      ...values,
      'id': newId(),
      'created_at': DateTime.now().toUtc().toIso8601String(),
    };
    words = [Word(row), ...words];
    await _commit([{'t': 'entries', 'k': 'insert', 'v': row, 'on': 'id'}]);
  }

  Future<void> update(String id, Map<String, dynamic> values) async {
    words = [for (final w in words) w.id == id ? Word({...w.row, ...values}) : w];
    await _commit([{'t': 'entries', 'k': 'update', 'v': values, 'c': 'id', 'e': id}]);
  }

  Future<void> remove(String id) async {
    words = words.where((w) => w.id != id).toList();
    await _commit([{'t': 'entries', 'k': 'delete', 'c': 'id', 'e': id}]);
  }

  Future<void> addCollection(String name) async {
    custom = [...custom, name];
    await _commit([{'t': 'collections', 'k': 'insert', 'v': {'name': name}, 'on': 'user_id,name'}]);
  }

  Future<void> renameCollection(String from, String to) async {
    custom = [for (final c in custom) c == from ? to : c];
    _move(from, to);
    await _commit([
      {'t': 'entries', 'k': 'update', 'v': {'category': to}, 'c': 'category', 'e': from},
      {'t': 'collections', 'k': 'update', 'v': {'name': to}, 'c': 'name', 'e': from},
    ]);
  }

  /// The words stay and move to Everyday English.
  Future<void> deleteCollection(String name) async {
    custom = custom.where((c) => c != name).toList();
    _move(name, builtInCollections.first);
    await _commit([
      {'t': 'entries', 'k': 'update', 'v': {'category': builtInCollections.first}, 'c': 'category', 'e': name},
      {'t': 'collections', 'k': 'delete', 'c': 'name', 'e': name},
    ]);
  }

  void _move(String from, String to) {
    words = [for (final w in words) w.category == from ? Word({...w.row, 'category': to}) : w];
  }

  Future<void> review(Word w, Rating rating, String mode, String? confused) async {
    final now = DateTime.now();
    final at = now.toUtc().toIso8601String();
    await update(w.id, {
      'step': nextStep(w.step, rating),
      'due': isoDay(DateTime(now.year, now.month, now.day + gapDays(w.step, rating))),
      'last_reviewed': isoDay(now),
      'misses': w.misses + (rating == Rating.forgot ? 1 : 0),
      if (confused != null) 'confused_with': confused,
    });
    _setReviews([{'entry_id': w.id, 'rating': rating.name, 'created_at': at}, ..._reviewRows]);
    await _commit([
      {'t': 'reviews', 'k': 'insert', 'on': 'client_id', 'v': {'client_id': newId(), 'entry_id': w.id, 'mode': mode, 'rating': rating.name, 'created_at': at}},
    ]);
  }

  void _setReviews(List<Map<String, dynamic>> rows) {
    _reviewRows = rows;
    reviews = [
      for (final r in rows)
        (entryId: r['entry_id'] as String, remembered: r['rating'] != 'forgot', at: DateTime.parse(r['created_at']).toLocal()),
    ];
  }

  /// Removes the readable cache. Unsent changes stay for the next sign-in.
  Future<void> forget() async {
    final user = _user;
    _user = null;
    _timer?.cancel();
    words = [];
    custom = [];
    _queue = [];
    offline = false;
    _setReviews([]);
    notifyListeners();
    if (user != null) (await SharedPreferences.getInstance()).remove('library_$user');
  }
}

final library = LibraryStore();
