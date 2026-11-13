/// 국어 문법학습소 영역. 대단원.
enum KoreanGrammarDomain { phoneme, word, sentence, discourse }

extension KoreanGrammarDomainX on KoreanGrammarDomain {
  String get titleKo => switch (this) {
    KoreanGrammarDomain.phoneme => '음운',
    KoreanGrammarDomain.word => '단어',
    KoreanGrammarDomain.sentence => '문장',
    KoreanGrammarDomain.discourse => '담화·규정',
  };

  String get subtitleKo => switch (this) {
    KoreanGrammarDomain.phoneme => '단위와 체계, 변동의 네 갈래',
    KoreanGrammarDomain.word => '형태소에서 품사까지',
    KoreanGrammarDomain.sentence => '성분, 짜임, 높임·피동·중의',
    KoreanGrammarDomain.discourse => '담화, 맞춤법, 국어사',
  };

  List<String> get zoneIds => switch (this) {
    KoreanGrammarDomain.phoneme => const ['phoneme'],
    KoreanGrammarDomain.word => const ['word'],
    KoreanGrammarDomain.sentence => const ['sentence'],
    KoreanGrammarDomain.discourse => const [
      'discourse',
      'orthography',
      'hangeul',
    ],
  };
}
