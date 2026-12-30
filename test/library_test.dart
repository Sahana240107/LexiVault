import 'package:flutter_test/flutter_test.dart';
import 'package:lexivault/data/word.dart';

void main() {
  test('a new word was added today and missing fields are empty', () {
    final word = Word({'created_at': DateTime.now().toIso8601String()});
    expect(word.daysAgo, 0);
    expect(word.synonyms, isEmpty);
    expect(word.summary, 'No meaning yet');
  });
}
