class Word {
  const Word(this.name, this.meaning, this.context, this.category, this.daysAgo);
  final String name, meaning, context, category;
  final int daysAgo;
  String get type => 'word';
  DateTime get added {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day - daysAgo);
  }
}

const sampleWords = [
  Word('Ephemeral', 'Lasting for only a short time; fleeting or temporary.', 'The beauty of a sunset is ephemeral.', 'Descriptive words', 0),
  Word('Serendipity', 'The occurrence of a happy or valuable discovery by chance.', 'Finding that paper while researching was pure serendipity.', 'Everyday English', 0),
  Word('Luminous', 'Full of or shedding light; bright or shining.', 'The moon looked luminous against the dark sky.', 'Descriptive words', 0),
  Word('Mellifluous', 'A sound that is sweet, smooth and pleasant to hear.', 'Her voice sounded mellifluous.', 'Everyday English', 0),
  Word('Resilient', 'Able to recover quickly after difficulty.', 'A resilient system recovers after failure.', 'Academic vocabulary', 2),
  Word('Sonder', 'The realisation that every passerby has a life as vivid as your own.', 'A lovely word for remembering other lives.', 'Emotions & expressions', 5),
  Word('Ubiquitous', 'Present, appearing or found everywhere.', 'Smartphones are ubiquitous.', 'Academic vocabulary', 9),
  Word('Eloquent', 'Fluent or persuasive in speaking or writing.', 'She gave an eloquent explanation.', 'Professional English', 14),
];

const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
