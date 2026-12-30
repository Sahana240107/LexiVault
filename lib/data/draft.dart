import 'package:flutter/foundation.dart';

/// What the person captured, waiting for an AI card.
class Draft {
  const Draft({required this.text, this.category, this.type, this.context = '', this.usage = '', this.example = ''});
  final String text, context, usage, example;
  final String? category, type; // null lets the AI decide
}

final draft = ValueNotifier<Draft?>(null);
