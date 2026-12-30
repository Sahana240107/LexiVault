/// (word, part of speech, pronunciation, meaning)
typedef DailyWord = (String, String, String, String);

const _words = <DailyWord>[
  ('Ephemeral', 'Adjective', '/ɪˈfem.ər.əl/', 'Lasting for only a short time.'),
  ('Serendipity', 'Noun', '/ˌser.ənˈdɪp.ə.ti/', 'A happy discovery made by chance.'),
  ('Luminous', 'Adjective', '/ˈluː.mɪ.nəs/', 'Giving off light; glowing.'),
  ('Resilient', 'Adjective', '/rɪˈzɪl.i.ənt/', 'Able to recover quickly after difficulty.'),
  ('Ubiquitous', 'Adjective', '/juːˈbɪk.wɪ.təs/', 'Found everywhere.'),
  ('Eloquent', 'Adjective', '/ˈel.ə.kwənt/', 'Fluent and persuasive in speech or writing.'),
  ('Candour', 'Noun', '/ˈkæn.dər/', 'Open and honest expression.'),
  ('Meticulous', 'Adjective', '/məˈtɪk.jə.ləs/', 'Very careful about details.'),
  ('Solace', 'Noun', '/ˈsɒl.ɪs/', 'Comfort in a time of sadness.'),
  ('Tenacious', 'Adjective', '/təˈneɪ.ʃəs/', 'Holding firmly to a purpose.'),
  ('Wistful', 'Adjective', '/ˈwɪst.fəl/', 'Quietly longing for something.'),
  ('Pragmatic', 'Adjective', '/præɡˈmæt.ɪk/', 'Dealing with things in a practical way.'),
  ('Lucid', 'Adjective', '/ˈluː.sɪd/', 'Clear and easy to understand.'),
  ('Nuance', 'Noun', '/ˈnjuː.ɑːns/', 'A small difference in meaning or feeling.'),
  ('Ineffable', 'Adjective', '/ɪnˈef.ə.bəl/', 'Too great to be put into words.'),
  ('Diligent', 'Adjective', '/ˈdɪl.ɪ.dʒənt/', 'Careful and hard-working.'),
  ('Quintessential', 'Adjective', '/ˌkwɪn.tɪˈsen.ʃəl/', 'The most typical example of something.'),
  ('Alacrity', 'Noun', '/əˈlæk.rə.ti/', 'Cheerful and quick readiness.'),
  ('Empathy', 'Noun', '/ˈem.pə.θi/', 'The ability to share another person’s feelings.'),
  ('Mellow', 'Adjective', '/ˈmel.əʊ/', 'Soft, calm and pleasant.'),
  ('Frugal', 'Adjective', '/ˈfruː.ɡəl/', 'Careful with money or resources.'),
  ('Zenith', 'Noun', '/ˈzen.ɪθ/', 'The highest point.'),
  ('Cogent', 'Adjective', '/ˈkəʊ.dʒənt/', 'Clear, logical and convincing.'),
  ('Halcyon', 'Adjective', '/ˈhæl.si.ən/', 'Peaceful and happy, usually of past times.'),
  ('Gregarious', 'Adjective', '/ɡrɪˈɡeə.ri.əs/', 'Fond of company.'),
  ('Ambivalent', 'Adjective', '/æmˈbɪv.ə.lənt/', 'Having mixed feelings.'),
  ('Cherish', 'Verb', '/ˈtʃer.ɪʃ/', 'To hold dear and care for.'),
  ('Ponder', 'Verb', '/ˈpɒn.dər/', 'To think about carefully.'),
  ('Effervescent', 'Adjective', '/ˌef.əˈves.ənt/', 'Lively and full of energy.'),
  ('Reverie', 'Noun', '/ˈrev.ər.i/', 'A pleasant daydream.'),
];

/// The same word all day, a new one tomorrow.
DailyWord wordOfTheDay([DateTime? now]) {
  final n = now ?? DateTime.now();
  final day = DateTime.utc(n.year, n.month, n.day).difference(DateTime.utc(2026)).inDays;
  return _words[day % _words.length];
}
