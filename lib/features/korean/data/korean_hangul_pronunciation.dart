import 'dart:math';

import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_elementary.dart';

/// 나이별 발음 연습.
///
/// 자모 이름은 한글 맞춤법 제4항을 따른다.
/// 문장 부호, 띄어쓰기, 은/는·이/가 고르기는 넣지 않는다.
/// 한 판은 자음, 모음, 낱말에서 나누어 [roundSize]문제를 뽑는다.
class KoreanHangulPronunciation {
  KoreanHangulPronunciation._();

  static const roundSize = 12;

  static const consonantNames = {
    'ㄱ': '기역',
    'ㄴ': '니은',
    'ㄷ': '디귿',
    'ㄹ': '리을',
    'ㅁ': '미음',
    'ㅂ': '비읍',
    'ㅅ': '시옷',
    'ㅇ': '이응',
    'ㅈ': '지읒',
    'ㅊ': '치읓',
    'ㅋ': '키읔',
    'ㅌ': '티읕',
    'ㅍ': '피읖',
    'ㅎ': '히읗',
  };

  static const tenseNames = {
    'ㄲ': '쌍기역',
    'ㄸ': '쌍디귿',
    'ㅃ': '쌍비읍',
    'ㅆ': '쌍시옷',
    'ㅉ': '쌍지읒',
  };

  /// 자모 글자를 읽어 줄 때 쓴다. ㄱ은 그이 아니라 기역이다.
  static String spokenLabel(String choice) {
    return consonantNames[choice] ??
        tenseNames[choice] ??
        vowelNames[choice] ??
        compoundVowelNames[choice] ??
        choice;
  }

  /// 자음 소릿값. 발음 연습 문항에서는 읽지 않고, 이름은 [spokenLabel]을 쓴다.
  static const consonantSounds = {
    'ㄱ': '그',
    'ㄴ': '느',
    'ㄷ': '드',
    'ㄹ': '르',
    'ㅁ': '므',
    'ㅂ': '브',
    'ㅅ': '스',
    'ㅇ': '응',
    'ㅈ': '즈',
    'ㅊ': '츠',
    'ㅋ': '크',
    'ㅌ': '트',
    'ㅍ': '프',
    'ㅎ': '흐',
  };

  static const vowelNames = {
    'ㅏ': '아',
    'ㅑ': '야',
    'ㅓ': '어',
    'ㅕ': '여',
    'ㅗ': '오',
    'ㅛ': '요',
    'ㅜ': '우',
    'ㅠ': '유',
    'ㅡ': '으',
    'ㅣ': '이',
  };

  static const compoundVowelNames = {
    'ㅐ': '애',
    'ㅒ': '얘',
    'ㅔ': '에',
    'ㅖ': '예',
    'ㅘ': '와',
    'ㅙ': '왜',
    'ㅚ': '외',
    'ㅝ': '워',
    'ㅞ': '웨',
    'ㅟ': '위',
    'ㅢ': '의',
  };

  static const consonants = [
    'ㄱ',
    'ㄴ',
    'ㄷ',
    'ㄹ',
    'ㅁ',
    'ㅂ',
    'ㅅ',
    'ㅇ',
    'ㅈ',
    'ㅊ',
    'ㅋ',
    'ㅌ',
    'ㅍ',
    'ㅎ',
  ];

  static const tenseConsonants = ['ㄲ', 'ㄸ', 'ㅃ', 'ㅆ', 'ㅉ'];

  static const vowels = ['ㅏ', 'ㅑ', 'ㅓ', 'ㅕ', 'ㅗ', 'ㅛ', 'ㅜ', 'ㅠ', 'ㅡ', 'ㅣ'];

  static const compoundVowels = [
    'ㅐ',
    'ㅒ',
    'ㅔ',
    'ㅖ',
    'ㅘ',
    'ㅙ',
    'ㅚ',
    'ㅝ',
    'ㅞ',
    'ㅟ',
    'ㅢ',
  ];

  static List<KoreanHangulPracticeQuestion> questionsFor(
    KoreanHangulLearningLevel level,
  ) {
    return [for (final group in _groups(level)) ...group];
  }

  /// 들어 온 은행을 종류별로 섞어 한 판을 만든다.
  static List<KoreanHangulPracticeQuestion> drawRound(
    KoreanHangulLearningLevel level,
    Random random,
  ) {
    final groups = [
      for (final group in _groups(level)) [...group]..shuffle(random),
    ];
    final quotas = _quotas(level);
    final picked = <KoreanHangulPracticeQuestion>[];
    final used = <String>{};
    for (var i = 0; i < groups.length; i++) {
      var added = 0;
      for (final question in groups[i]) {
        if (added == quotas[i]) break;
        picked.add(question);
        used.add(question.id);
        added++;
      }
    }
    if (picked.length < roundSize) {
      final rest = [
        for (final group in groups)
          for (final question in group)
            if (!used.contains(question.id)) question,
      ]..shuffle(random);
      for (final question in rest) {
        if (picked.length >= roundSize) break;
        picked.add(question);
        used.add(question.id);
      }
    }
    picked.shuffle(random);
    return picked;
  }

  /// 한글학습소 발음 연습의 단계 수.
  static const stageCount = 6;

  static const stageTitles = [
    '자음 소리와 이름',
    '모음 소리와 이름',
    '겹모음',
    '받침 있는 글자',
    '된소리',
    '소리와 다른 표기',
  ];

  static const stageSubtitles = [
    'ㄱ부터 ㅎ까지 자음을 들어 봐요.',
    'ㅏ부터 ㅣ까지 모음을 들어 봐요.',
    'ㅐ, ㅘ, ㅢ 같은 모음을 구별해요.',
    '간·강·감처럼 받침 소리를 구별해요.',
    'ㄲ, ㄸ, ㅃ, ㅆ, ㅉ을 구별해요.',
    '[바비]로 들려도 밥이로 적어요.',
  ];

  /// [stage]단계(1~[stageCount])의 문제 전체. 같은 문항은 한 번만 넣는다.
  static List<KoreanHangulPracticeQuestion> stageQuestions(int stage) {
    final groups = switch (stage) {
      1 => [_grade1Consonants, _stage1Extra],
      2 => [_grade1Vowels, _stage2Extra],
      3 => [_grade1Compounds, _stage3Extra],
      4 => [_grade2Syllables, _stage4Extra],
      5 => [_grade2Tense, _stage5Extra],
      _ => [_grade2Spelling, _stage6Extra],
    };
    final seen = <String>{};
    return [
      for (final group in groups)
        for (final question in group)
          if (seen.add(question.id)) question,
    ];
  }

  /// 단계 문제에서 [roundSize]문제(모자라면 전부)를 섞어 뽑는다.
  static List<KoreanHangulPracticeQuestion> drawStage(
    int stage,
    Random random,
  ) {
    final all = stageQuestions(stage)..shuffle(random);
    return all.take(roundSize).toList();
  }

  static List<List<KoreanHangulPracticeQuestion>> _groups(
    KoreanHangulLearningLevel level,
  ) {
    return switch (level) {
      KoreanHangulLearningLevel.preschool => [
        _preschoolConsonants,
        _preschoolVowels,
        _preschoolSyllables,
      ],
      KoreanHangulLearningLevel.grade1 => [
        _grade1Consonants,
        _grade1Vowels,
        _grade1Compounds,
        _grade1Syllables,
      ],
      KoreanHangulLearningLevel.grade2 => [
        _grade2Syllables,
        _grade2Tense,
        _grade2Spelling,
      ],
    };
  }

  static List<int> _quotas(KoreanHangulLearningLevel level) {
    return switch (level) {
      KoreanHangulLearningLevel.preschool => const [5, 4, 3],
      KoreanHangulLearningLevel.grade1 => const [3, 3, 3, 3],
      KoreanHangulLearningLevel.grade2 => const [4, 4, 4],
    };
  }

  static final _preschoolConsonants = <KoreanHangulPracticeQuestion>[
    for (final letter in consonants) _sound(letter),
  ];

  static final _preschoolVowels = <KoreanHangulPracticeQuestion>[
    for (final letter in vowels) _sound(letter),
  ];

  static final _preschoolSyllables = <KoreanHangulPracticeQuestion>[
    _listen('LISTEN-001'),
    _listen('LISTEN-002'),
    _listen('LISTEN-003'),
    _listen('LISTEN-004'),
    _listen('LISTEN-005'),
  ];

  static final _grade1Consonants = <KoreanHangulPracticeQuestion>[
    for (final letter in consonants)
      _named(
        id: 'PRON-NAME-$letter',
        prompt: '발음을 듣고 글자를 골라 봐.',
        audio: consonantNames[letter]!,
        answer: letter,
        pool: consonants,
        explanation: '이름은 ${_say(consonantNames[letter]!)}.',
      ),
  ];

  static final _grade1Vowels = <KoreanHangulPracticeQuestion>[
    for (final letter in vowels)
      _named(
        id: 'PRON-VOWEL-$letter',
        prompt: '발음을 듣고 모음을 골라 봐.',
        audio: vowelNames[letter]!,
        answer: letter,
        pool: vowels,
        explanation: '이름은 ${_say(vowelNames[letter]!)}. 소리도 같아.',
      ),
  ];

  static final _grade1Compounds = <KoreanHangulPracticeQuestion>[
    for (final letter in compoundVowels)
      _named(
        id: 'PRON-DIPH-$letter',
        prompt: '발음을 듣고 모음을 골라 봐.',
        audio: compoundVowelNames[letter]!,
        answer: letter,
        pool: compoundVowels,
        explanation: '이름은 ${_say(compoundVowelNames[letter]!)}. 소리도 같아.',
      ),
  ];

  static final _grade1Syllables = <KoreanHangulPracticeQuestion>[
    _listen('LISTEN-001'),
    _listen('LISTEN-002'),
    _listen('LISTEN-003'),
    _listen('LISTEN-004'),
    _listen('LISTEN-005'),
    _listen('LISTEN-006'),
    _listen('LISTEN-007'),
    _syllable('간', const ['간', '강', '감', '갓']),
    _listen('LISTEN-009'),
    _listen('LISTEN-010'),
    _listen('LISTEN-011'),
    _listen('LISTEN-012'),
  ];

  static final _grade2Syllables = <KoreanHangulPracticeQuestion>[
    _listen('LISTEN-006'),
    _listen('LISTEN-007'),
    _listen('LISTEN-008'),
    _syllable('간', const ['간', '강', '감', '갓']),
    _syllable('문', const ['문', '물', '묵', '묻']),
    _syllable('산', const ['산', '살', '삼', '상']),
    _syllable('손', const ['손', '솔', '솜', '송']),
    _syllable('발', const ['발', '밥', '밤', '방']),
    _syllable('눈', const ['눈', '논', '난', '닌']),
    _syllable('별', const ['별', '벌', '벼', '병']),
    _syllable('곰', const ['곰', '공', '골', '곳']),
    _syllable('달', const ['달', '닭', '담', '당']),
    _syllable('밤', const ['밤', '밥', '방', '발']),
    _syllable('물', const ['물', '문', '묵', '뭇']),
    _syllable('불', const ['불', '북', '분', '풀']),
    _syllable('각', const ['각', '강', '감', '갓']),
  ];

  static final _grade2Tense = <KoreanHangulPracticeQuestion>[
    for (final letter in tenseConsonants)
      _named(
        id: 'PRON-TENSE-$letter',
        prompt: '발음을 듣고 글자를 골라 봐.',
        audio: tenseNames[letter]!,
        answer: letter,
        pool: tenseConsonants,
        explanation: '이름은 ${_say(tenseNames[letter]!)}.',
      ),
    _syllable('꼬', const ['꼬', '고', '코', '꺼']),
    _syllable('따', const ['따', '다', '타', '떠']),
    _syllable('뿌', const ['뿌', '부', '푸', '쁘']),
    _syllable('쏘', const ['쏘', '소', '초', '써']),
    _syllable('짜', const ['짜', '자', '차', '쩌']),
  ];

  static final _grade2Spelling = <KoreanHangulPracticeQuestion>[
    _spell(
      id: 'PRON-SPELL-밥이',
      audio: '바비',
      answer: '밥이',
      choices: const ['밥이', '바비', '바삐', '밥의'],
      explanation: '소리는 [바비]지만 쓸 때는 ‘밥이’라고 써.',
    ),
    _spell(
      id: 'PRON-SPELL-같이',
      audio: '가치',
      answer: '같이',
      choices: const ['같이', '가치', '가티', '갓이'],
      explanation: '소리는 [가치]지만 쓸 때는 ‘같이’라고 써.',
    ),
    _spell(
      id: 'PRON-SPELL-국수',
      audio: '국쑤',
      answer: '국수',
      choices: const ['국수', '국쑤', '국슈', '국쓰'],
      explanation: '소리는 [국쑤]지만 쓸 때는 ‘국수’라고 써.',
    ),
    _spell(
      id: 'PRON-SPELL-꽃이',
      audio: '꼬치',
      answer: '꽃이',
      choices: const ['꽃이', '꼬치', '꽃치', '꼬지'],
      explanation: '소리는 [꼬치]지만 쓸 때는 ‘꽃이’라고 써.',
    ),
    _spell(
      id: 'PRON-SPELL-좋다',
      audio: '조타',
      answer: '좋다',
      choices: const ['좋다', '조타', '조다', '졸다'],
      explanation: '소리는 [조타]지만 쓸 때는 ‘좋다’라고 써.',
    ),
    _spell(
      id: 'PRON-SPELL-있어',
      audio: '이써',
      answer: '있어',
      choices: const ['있어', '이써', '이서', '잇어'],
      explanation: '소리는 [이써]지만 쓸 때는 ‘있어’라고 써.',
    ),
    _spell(
      id: 'PRON-SPELL-먹고',
      audio: '먹꼬',
      answer: '먹고',
      choices: const ['먹고', '먹꼬', '먹코', '머꼬'],
      explanation: '소리는 [먹꼬]지만 쓸 때는 ‘먹고’라고 써.',
    ),
    _spell(
      id: 'PRON-SPELL-닫아',
      audio: '다다',
      answer: '닫아',
      choices: const ['닫아', '다다', '닿아', '달아'],
      explanation: '소리는 [다다]지만 쓸 때는 ‘닫아’라고 써.',
    ),
    _spell(
      id: 'PRON-SPELL-닭',
      audio: '닥',
      answer: '닭',
      choices: const ['닭', '닥', '달', '당'],
      explanation: '소리는 [닥]이지만 쓸 때는 ‘닭’이라고 써.',
    ),
    _spell(
      id: 'PRON-SPELL-앉다',
      audio: '안따',
      answer: '앉다',
      choices: const ['앉다', '안따', '않다', '앉따'],
      explanation: '소리는 [안따]이지만 쓸 때는 ‘앉다’라고 써.',
    ),
    _spell(
      id: 'PRON-SPELL-읽다',
      audio: '익따',
      answer: '읽다',
      choices: const ['읽다', '익따', '읽따', '잃다'],
      explanation: '소리는 [익따]이지만 쓸 때는 ‘읽다’라고 써.',
    ),
  ];

  // ---- 단계 연습용 추가 문제. 학년별 한 판 뽑기(drawRound)에는 쓰지 않는다. ----

  /// 1단계: 글자를 듣고 첫 자음 고르기.
  static const _firstSoundWords = <(String, String)>[
    ('가', 'ㄱ'),
    ('나', 'ㄴ'),
    ('다', 'ㄷ'),
    ('라', 'ㄹ'),
    ('마', 'ㅁ'),
    ('바', 'ㅂ'),
    ('사', 'ㅅ'),
    ('자', 'ㅈ'),
    ('차', 'ㅊ'),
    ('카', 'ㅋ'),
    ('타', 'ㅌ'),
    ('파', 'ㅍ'),
    ('하', 'ㅎ'),
  ];

  static final _stage1Extra = <KoreanHangulPracticeQuestion>[
    for (final (syllable, letter) in _firstSoundWords)
      _named(
        id: 'PRON-FIRST-$letter',
        prompt: '글자를 듣고 첫 자음을 골라 봐.',
        audio: syllable,
        answer: letter,
        pool: consonants,
        explanation:
            '‘$syllable’의 첫 자음은 ‘$letter’, 이름은 ${_say(consonantNames[letter]!)}',
      ),
  ];

  /// 2단계: 글자를 듣고 모음 고르기.
  static const _vowelInWords = <(String, String)>[
    ('마', 'ㅏ'),
    ('야', 'ㅑ'),
    ('너', 'ㅓ'),
    ('여', 'ㅕ'),
    ('도', 'ㅗ'),
    ('쇼', 'ㅛ'),
    ('무', 'ㅜ'),
    ('유', 'ㅠ'),
    ('스', 'ㅡ'),
    ('지', 'ㅣ'),
    ('바', 'ㅏ'),
    ('비', 'ㅣ'),
  ];

  static final _stage2Extra = <KoreanHangulPracticeQuestion>[
    for (final (syllable, letter) in _vowelInWords)
      _named(
        id: 'PRON-VOWEL-IN-$syllable',
        prompt: '글자를 듣고 모음을 골라 봐.',
        audio: syllable,
        answer: letter,
        pool: vowels,
        explanation:
            '‘$syllable’의 모음은 ‘$letter’, 이름은 ${_say(vowelNames[letter]!)}',
      ),
  ];

  /// 3단계: 글자를 듣고 겹모음 고르기. 소리가 같은 모음(ㅐ·ㅔ, ㅙ·ㅚ·ㅞ)은
  /// 한 문제의 보기에 함께 두지 않는다.
  static const _compoundInWords = <(String, String, List<String>)>[
    ('배', 'ㅐ', ['ㅐ', 'ㅘ', 'ㅝ', 'ㅢ']),
    ('쟤', 'ㅒ', ['ㅒ', 'ㅘ', 'ㅝ', 'ㅟ']),
    ('네', 'ㅔ', ['ㅔ', 'ㅒ', 'ㅘ', 'ㅢ']),
    ('계', 'ㅖ', ['ㅖ', 'ㅘ', 'ㅝ', 'ㅟ']),
    ('과', 'ㅘ', ['ㅘ', 'ㅐ', 'ㅟ', 'ㅢ']),
    ('돼', 'ㅙ', ['ㅙ', 'ㅘ', 'ㅝ', 'ㅢ']),
    ('되', 'ㅚ', ['ㅚ', 'ㅘ', 'ㅟ', 'ㅝ']),
    ('뭐', 'ㅝ', ['ㅝ', 'ㅘ', 'ㅟ', 'ㅐ']),
    ('궤', 'ㅞ', ['ㅞ', 'ㅘ', 'ㅟ', 'ㅢ']),
    ('쥐', 'ㅟ', ['ㅟ', 'ㅘ', 'ㅝ', 'ㅐ']),
    ('희', 'ㅢ', ['ㅢ', 'ㅘ', 'ㅟ', 'ㅐ']),
  ];

  static final _stage3Extra = <KoreanHangulPracticeQuestion>[
    for (final (syllable, letter, choices) in _compoundInWords)
      KoreanHangulPracticeQuestion(
        id: 'PRON-DIPH-IN-$syllable',
        type: KoreanHangulPracticeType.listening,
        prompt: '글자를 듣고 모음을 골라 봐.',
        audioText: syllable,
        choices: choices,
        answer: letter,
        explanation:
            '‘$syllable’의 모음은 ‘$letter’, 이름은 ${_say(compoundVowelNames[letter]!)}',
      ),
  ];

  /// 4단계: 받침 소리 구별.
  static final _stage4Extra = <KoreanHangulPracticeQuestion>[
    _syllable('강', const ['강', '간', '감', '갈']),
    _syllable('밥', const ['밥', '밤', '반', '방']),
    _syllable('집', const ['집', '진', '짐', '징']),
    _syllable('꿈', const ['꿈', '꿀', '꿍', '꾼']),
    _syllable('길', const ['길', '긴', '김', '깅']),
    _syllable('종', const ['종', '존', '졸', '좀']),
    _syllable('잠', const ['잠', '잔', '잘', '장']),
    _syllable('칼', const ['칼', '칸', '캄', '캉']),
  ];

  /// 5단계: 된소리 구별.
  static final _stage5Extra = <KoreanHangulPracticeQuestion>[
    _syllable('까', const ['까', '가', '카', '싸']),
    _syllable('뜨', const ['뜨', '드', '트', '쓰']),
    _syllable('빠', const ['빠', '바', '파', '짜']),
    _syllable('싸', const ['싸', '사', '자', '따']),
    _syllable('찌', const ['찌', '지', '치', '끼']),
    _syllable('꾸', const ['꾸', '구', '쿠', '뿌']),
    _syllable('뚜', const ['뚜', '두', '투', '쭈']),
    _syllable('뻐', const ['뻐', '버', '퍼', '써']),
    _syllable('끼', const ['끼', '기', '키', '찌']),
    _syllable('쌀', const ['쌀', '살', '딸', '쏠']),
    _syllable('뿔', const ['뿔', '불', '풀', '꿀']),
    _syllable('꼭', const ['꼭', '곡', '콕', '똑']),
  ];

  /// 6단계: 소리와 다르게 적는 낱말.
  static final _stage6Extra = <KoreanHangulPracticeQuestion>[
    _spellAuto('오시', '옷이', const ['옷이', '오시', '옫이', '옷히']),
    _spellAuto('부어케', '부엌에', const ['부엌에', '부어케', '부엌게', '부억에']),
    _spellAuto('바께', '밖에', const ['밖에', '바께', '박에', '밧에']),
    _spellAuto('나지', '낮이', const ['낮이', '나지', '낟이', '낫이']),
    _spellAuto('꼳또', '꽃도', const ['꽃도', '꼳또', '꽃또', '꼬또']),
    _spellAuto('학꾜', '학교', const ['학교', '학꾜', '핵교', '하교']),
    _spellAuto('책쌍', '책상', const ['책상', '책쌍', '채상', '책산']),
    _spellAuto('수피', '숲이', const ['숲이', '수피', '숩이', '숯이']),
    _spellAuto('아페', '앞에', const ['앞에', '아페', '압에', '앞헤']),
    _spellAuto('노아', '놓아', const ['놓아', '노아', '놓와', '녹아']),
    _spellAuto('이팍', '입학', const ['입학', '이팍', '인학', '입칵']),
  ];

  static KoreanHangulPracticeQuestion _spellAuto(
    String audio,
    String answer,
    List<String> choices,
  ) {
    final code = audio.runes.last;
    final batchim =
        code >= 0xAC00 && code <= 0xD7A3 && (code - 0xAC00) % 28 != 0;
    return _spell(
      id: 'PRON-SPELL-$answer',
      audio: audio,
      answer: answer,
      choices: choices,
      explanation: '소리는 [$audio]${batchim ? '이' : ''}지만 쓸 때는 ‘$answer’라고 써.',
    );
  }

  static KoreanHangulPracticeQuestion _listen(String id) {
    return KoreanElementaryGrammar.hangulPracticeBank.firstWhere(
      (question) => question.id == id,
    );
  }

  static KoreanHangulPracticeQuestion _sound(String answer) {
    final spoken = spokenLabel(answer);
    return KoreanHangulPracticeQuestion(
      id: 'PRON-PRESCHOOL-$answer',
      type: KoreanHangulPracticeType.listening,
      prompt: '발음을 듣고 같은 글자를 골라 봐.',
      audioText: spoken,
      choices: _mixedFour(answer),
      answer: answer,
      explanation:
          '들려준 이름은 ${_say(spoken)}. 글자는 ‘$answer’${_say(spoken).substring(spoken.length)}.',
    );
  }

  static KoreanHangulPracticeQuestion _syllable(
    String answer,
    List<String> choices,
  ) {
    return KoreanHangulPracticeQuestion(
      id: 'PRON-SYL-$answer',
      type: KoreanHangulPracticeType.listening,
      prompt: '소리를 듣고 같은 낱말을 골라 봐.',
      audioText: answer,
      choices: choices,
      answer: answer,
      explanation: '들려준 소리는 ${_say(answer)}.',
    );
  }

  static KoreanHangulPracticeQuestion _named({
    required String id,
    required String prompt,
    required String audio,
    required String answer,
    required List<String> pool,
    required String explanation,
  }) {
    return KoreanHangulPracticeQuestion(
      id: id,
      type: KoreanHangulPracticeType.listening,
      prompt: prompt,
      audioText: audio,
      choices: _four(pool, answer),
      answer: answer,
      explanation: explanation,
    );
  }

  static KoreanHangulPracticeQuestion _spell({
    required String id,
    required String audio,
    required String answer,
    required List<String> choices,
    required String explanation,
  }) {
    return KoreanHangulPracticeQuestion(
      id: id,
      type: KoreanHangulPracticeType.listening,
      prompt: '들리는 소리를 듣고, 적을 글자를 골라 봐.',
      audioText: audio,
      choices: choices,
      answer: answer,
      explanation: explanation,
    );
  }

  static String _say(String word) {
    final code = word.runes.last;
    final batchim =
        code >= 0xAC00 && code <= 0xD7A3 && (code - 0xAC00) % 28 != 0;
    return batchim ? '$word이야' : '$word야';
  }

  /// 정답에서 몇 칸씩 건너뛰어 이웃 글자만 모이지 않게 한다.
  static List<String> _four(List<String> letters, String answer) {
    final index = letters.indexOf(answer);
    final step = letters.length ~/ 4;
    final hopSize = step < 1 ? 1 : step;
    final picked = <String>[answer];
    var hop = hopSize;
    var guard = 0;
    while (picked.length < 4 && guard < letters.length) {
      final next = letters[(index + hop) % letters.length];
      if (!picked.contains(next)) picked.add(next);
      hop += hopSize;
      guard++;
    }
    return picked;
  }

  /// 같은 종류의 글자 둘과 다른 종류의 글자 하나를 보기로 둔다.
  static List<String> _mixedFour(String answer) {
    final vowel = vowels.contains(answer);
    final same = vowel ? vowels : consonants;
    final other = vowel ? consonants : vowels;
    final index = same.indexOf(answer);
    final step = same.length ~/ 3;
    final picked = <String>[
      answer,
      same[(index + step) % same.length],
      same[(index + step * 2) % same.length],
    ];
    for (var hop = 0; hop < other.length; hop++) {
      final candidate = other[(index * 3 + hop) % other.length];
      if (!picked.contains(candidate)) {
        picked.add(candidate);
        break;
      }
    }
    return picked;
  }
}
