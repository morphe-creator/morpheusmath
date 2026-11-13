import 'dart:math';

/// 받아쓰기 한 회차. 은행 순서는 그대로 두고, 화면에 낼 목록만 섞는다.
List<T> shuffledDictationRound<T>(List<T> items, Random random) {
  return [...items]..shuffle(random);
}

class KoreanDictationTokenQuestion {
  const KoreanDictationTokenQuestion({
    required this.id,
    required this.answer,
    required this.choices,
  });

  final String id;
  final String answer;
  final List<String> choices;

  /// 원고 순서는 정답이 앞에 있어도, 화면에 낼 때는 네 칸을 섞는다.
  KoreanDictationTokenQuestion withShuffledChoices(Random random) {
    final next = [...choices]..shuffle(random);
    return KoreanDictationTokenQuestion(id: id, answer: answer, choices: next);
  }
}

class KoreanDictationSentenceQuestion {
  const KoreanDictationSentenceQuestion({
    required this.id,
    required this.levelNumber,
    required this.tokens,
  });

  final String id;
  final int levelNumber;
  final List<KoreanDictationTokenQuestion> tokens;

  String get sentence => tokens.map((token) => token.answer).join(' ');

  KoreanDictationSentenceQuestion withShuffledChoices(Random random) {
    return KoreanDictationSentenceQuestion(
      id: id,
      levelNumber: levelNumber,
      tokens: [for (final token in tokens) token.withShuffledChoices(random)],
    );
  }
}

/// 문장 전체를 먼저 듣고, 어절을 앞에서부터 하나씩 고르는 1차 문제은행.
/// 이후 공식 단어장과 품사별 문장 생성 결과로 확장한다.
const koreanDictationSentenceBank = <KoreanDictationSentenceQuestion>[
  KoreanDictationSentenceQuestion(
    id: 'sentence-001',
    levelNumber: 15,
    tokens: [
      KoreanDictationTokenQuestion(
        id: 'sentence-001-token-1',
        answer: '토끼가',
        choices: ['토끼가', '도끼가', '도기가', '또끼가'],
      ),
      KoreanDictationTokenQuestion(
        id: 'sentence-001-token-2',
        answer: '달려요',
        choices: ['달려요', '달러요', '달라요', '달아요'],
      ),
    ],
  ),
  KoreanDictationSentenceQuestion(
    id: 'sentence-002',
    levelNumber: 23,
    tokens: [
      KoreanDictationTokenQuestion(
        id: 'sentence-002-token-1',
        answer: '친구가',
        choices: ['친구가', '친구와', '진구가', '친구를'],
      ),
      KoreanDictationTokenQuestion(
        id: 'sentence-002-token-2',
        answer: '책을',
        choices: ['책을', '책이', '잭을', '책은'],
      ),
      KoreanDictationTokenQuestion(
        id: 'sentence-002-token-3',
        answer: '읽어요',
        choices: ['읽어요', '일어요', '잃어요', '있어요'],
      ),
    ],
  ),
  KoreanDictationSentenceQuestion(
    id: 'sentence-003',
    levelNumber: 29,
    tokens: [
      KoreanDictationTokenQuestion(
        id: 'sentence-003-token-1',
        answer: '강아지가',
        choices: ['강아지가', '강아지와', '강아지의', '강아치가'],
      ),
      KoreanDictationTokenQuestion(
        id: 'sentence-003-token-2',
        answer: '참',
        choices: ['참', '잠', '찬', '창'],
      ),
      KoreanDictationTokenQuestion(
        id: 'sentence-003-token-3',
        answer: '귀여워요',
        choices: ['귀여워요', '귀여어요', '귀여워', '기여워요'],
      ),
    ],
  ),
];
