import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileStore extends ChangeNotifier {
  Map<String, dynamic> data = {};

  String get name => (data['display_name'] as String?) ?? '';
  String get initial => name.trim().isEmpty ? 'S' : name.trim()[0].toUpperCase();
  bool get onboarded => data['onboarded'] == true;

  Future<void> load() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser!;
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic>? row;
    try {
      row = await client.from('profiles').select().eq('id', user.id).maybeSingle();
    } catch (_) {
      final cached = prefs.getString('profile_${user.id}');
      if (cached == null) rethrow;
      data = Map<String, dynamic>.from(jsonDecode(cached));
      notifyListeners();
      return;
    }
    if (row != null) await prefs.setString('profile_${user.id}', jsonEncode(row));
    data = row ?? {'display_name': user.userMetadata?['display_name'] ?? user.userMetadata?['full_name'] ?? ''};
    notifyListeners();
  }

  Future<void> save(Map<String, dynamic> changes) async {
    final client = Supabase.instance.client;
    final next = {...data, ...changes, 'id': client.auth.currentUser!.id};
    await client.from('profiles').upsert(next);
    data = next;
    (await SharedPreferences.getInstance()).setString('profile_${next['id']}', jsonEncode(next));
    notifyListeners();
  }

  void clear() => data = {};
}

final profileStore = ProfileStore();
