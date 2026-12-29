import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileStore extends ChangeNotifier {
  Map<String, dynamic> data = {};

  String get name => (data['display_name'] as String?) ?? '';
  String get initial => name.trim().isEmpty ? 'S' : name.trim()[0].toUpperCase();
  bool get onboarded => data['onboarded'] == true;

  Future<void> load() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser!;
    final row = await client.from('profiles').select().eq('id', user.id).maybeSingle();
    data = row ?? {'display_name': user.userMetadata?['display_name'] ?? user.userMetadata?['full_name'] ?? ''};
    notifyListeners();
  }

  Future<void> save(Map<String, dynamic> changes) async {
    final client = Supabase.instance.client;
    final next = {...data, ...changes, 'id': client.auth.currentUser!.id};
    await client.from('profiles').upsert(next);
    data = next;
    notifyListeners();
  }

  void clear() => data = {};
}

final profileStore = ProfileStore();
