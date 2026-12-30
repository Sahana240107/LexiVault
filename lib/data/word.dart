class Word {
  const Word(this.row);
  final Map<String, dynamic> row;

  String _text(String key) => (row[key] as String?) ?? '';
  String get id => _text('id');
  String get name => _text('name');
  String get type => _text('type');
  String get meaning => _text('meaning');
  String get usage => _text('usage');
  String get simple => _text('simple');
  List<String> get synonyms => List<String>.from(row['synonyms'] ?? const []);
  List<String> get antonyms => List<String>.from(row['antonyms'] ?? const []);
  String get example => _text('example');
  String get context => _text('context');
  String get category => _text('category');
  bool get favorite => row['favorite'] == true;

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
