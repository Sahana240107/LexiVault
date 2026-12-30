class Word {
  const Word(this.row);
  final Map<String, dynamic> row;

  String _text(String key) => (row[key] as String?) ?? '';
  String get id => _text('id');
  String get name => _text('name');
  String get type => _text('type');
  String get meaning => _text('meaning');
  String get usage => _text('usage');
  String get tags => _text('tags');
  String get simple => _text('simple');
  List<String> get synonyms => List<String>.from(row['synonyms'] ?? const []);
  List<String> get antonyms => List<String>.from(row['antonyms'] ?? const []);
  String get example => _text('example');
  String get context => _text('context');
  String get category => _text('category');
  bool get favorite => row['favorite'] == true;

  int get step => (row['step'] as int?) ?? 0;
  int get misses => (row['misses'] as int?) ?? 0;
  String get confusedWith => _text('confused_with');
  bool get isDue => _text('due').isEmpty || !DateTime.parse(_text('due')).isAfter(DateTime.now());
  bool get reviewedToday => _text('last_reviewed') == DateTime.now().toIso8601String().split('T').first;
  bool get needsAttention => misses >= 2 && step < 4;
  String get learningState => _text('last_reviewed').isEmpty ? 'New' : (step >= 6 ? 'Mastered' : (step >= 4 ? 'Familiar' : 'Learning'));

  DateTime get added {
    final t = DateTime.parse(_text('created_at')).toLocal();
    return DateTime(t.year, t.month, t.day);
  }

  int get daysAgo {
    final n = DateTime.now();
    return DateTime.utc(n.year, n.month, n.day).difference(DateTime.utc(added.year, added.month, added.day)).inDays;
  }

  String get summary => meaning.isEmpty ? 'No meaning yet' : meaning;
}

const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
