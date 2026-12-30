import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_config.dart';
import 'draft.dart';
import 'profile_store.dart';

class CardException implements Exception {
  const CardException(this.message);
  final String message;
}

Future<Map<String, dynamic>> makeCard(Draft d, List<String> collections) =>
    postAi('/cards', {'text': d.text, 'context': d.context, 'collections': collections});

Future<Map<String, dynamic>> postAi(String path, Map<String, dynamic> body) async {
  try {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    final response = await http
        .post(Uri.parse('$apiUrl$path'),
            headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
            body: jsonEncode({
              ...body,
              'level': profileStore.data['level'] ?? '',
              'interests': profileStore.data['interests'] ?? const [],
            }))
        .timeout(const Duration(seconds: 90));
    final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw CardException(json['detail'] is String ? json['detail'] : 'The card could not be made.');
    }
    return json;
  } on CardException {
    rethrow;
  } catch (_) {
    throw const CardException('Check your connection and try again.');
  }
}
