/// 단어 훈련소 — 암기 범위 모드 (감정동사 등 rich 그룹 테마)
enum WordVocabMode {
  /// 기본 단어만
  basic,

  /// 기본 + 유의어
  synonym,

  /// 기본 + 반의어
  antonym,

  /// 기본 + 유의어 + 반의어
  all;

  String get wireName => name;

  String labelKo() => switch (this) {
        WordVocabMode.basic => '기본단어',
        WordVocabMode.synonym => '유의어 포함',
        WordVocabMode.antonym => '반의어 포함',
        WordVocabMode.all => '모두 포함',
      };

  String labelEn() => switch (this) {
        WordVocabMode.basic => 'Base words',
        WordVocabMode.synonym => 'With synonyms',
        WordVocabMode.antonym => 'With antonyms',
        WordVocabMode.all => 'All related',
      };

  String labelForLocale(String locale) =>
      locale == 'ko' ? labelKo() : labelEn();

  static WordVocabMode? tryParse(String? raw) => switch (raw) {
        'basic' => WordVocabMode.basic,
        'synonym' => WordVocabMode.synonym,
        'antonym' => WordVocabMode.antonym,
        'all' => WordVocabMode.all,
        _ => null,
      };
}

/// 단어 테스트 — 주관식 필기·말하기 / 객관식
enum WordTestFormat {
  subjective,
  speaking,
  multipleChoice;

  String get wireName => switch (this) {
        WordTestFormat.subjective => 'subjective',
        WordTestFormat.speaking => 'speaking',
        WordTestFormat.multipleChoice => 'mc',
      };

  String labelKo() => switch (this) {
        WordTestFormat.subjective => '주관식',
        WordTestFormat.speaking => '말하기 시험',
        WordTestFormat.multipleChoice => '객관식',
      };

  String labelEn() => switch (this) {
        WordTestFormat.subjective => 'Written',
        WordTestFormat.speaking => 'Speaking test',
        WordTestFormat.multipleChoice => 'Multiple choice',
      };

  String labelForLocale(String locale) =>
      locale == 'ko' ? labelKo() : labelEn();

  static WordTestFormat? tryParse(String? raw) => switch (raw) {
        'subjective' => WordTestFormat.subjective,
        'speaking' => WordTestFormat.speaking,
        'mc' => WordTestFormat.multipleChoice,
        _ => null,
      };
}