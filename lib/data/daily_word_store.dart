import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'card_service.dart';

class DailyWordStore extends ChangeNotifier {
  Map<String, dynamic>? card;
  String? error;
  bool loading = false;
  String? _key; // user and date of what is loaded

  /// Reads today's word from Supabase, and asks the AI only if there is none.
  Future<void> load({bool retry = false}) async {
    if (loading) return;
    final today = DateTime.now().toIso8601String().split('T').first;
    final SupabaseClient db;
    final String key;
    try {
      db = Supabase.instance.client;
      key = '${db.auth.currentUser!.id} $today';
    } catch (_) {
      // Not signed in (or a test). Report it once, so it cannot loop.
      if (error == null) {
        error = 'Please sign in again.';
        notifyListeners();
      }
      return;
    }
    if (key == _key && !retry) return;
    try {
      _key = key;
      loading = true;
      card = null;
      error = null;
      notifyListeners();

      Future<Map<String, dynamic>?> stored() => db.from('daily_words').select('details').eq('day', today).maybeSingle();
      var row = await stored();
      if (row == null) {
        final past = await db.from('daily_words').select('word').order('day', ascending: false).limit(400);
        final made = await postAi('/daily-word', {'used': [for (final r in past) r['word']]});
        await db.from('daily_words').upsert(
            {'day': today, 'word': made['word'], 'details': made},
            onConflict: 'user_id,day', ignoreDuplicates: true);
        row = await stored();
      }
      card = Map<String, dynamic>.from(row!['details']);
    } on CardException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Check your connection and try again.';
    }
    loading = false;
    notifyListeners();
  }
}

final dailyWord = DailyWordStore();
