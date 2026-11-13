import 'package:morpheusmath/features/korean/data/korean_dictation_sentence_bank.dart';
import 'package:morpheusmath/features/korean/data/korean_foundation_vocabulary.dart';

class _SentenceTemplate {
  const _SentenceTemplate({
    required this.id,
    required this.levelNumber,
    required this.requiredWords,
    required this.tokens,
  });

  final String id;
  final int levelNumber;
  final List<String> requiredWords;
  final List<KoreanDictationTokenQuestion> tokens;
}

/// 공식 어휘에 실제로 존재하는 낱말만 사용해 문장 문제를 만든다.
/// 활용형은 초등 받아쓰기에서 필요한 표면형으로 별도 관리한다.
class KoreanDictationGeneratedBank {
  KoreanDictationGeneratedBank._();

  static Future<List<KoreanDictationSentenceQuestion>> load() async {
    final entries = await KoreanFoundationVocabularyRepository.load();
    final officialWords = entries.map((entry) => entry.word).toSet();
    final result = <KoreanDictationSentenceQuestion>[];
    for (final template in _templates) {
      if (template.requiredWords.every(officialWords.contains) &&
          _isValidTemplate(template)) {
        result.add(
          KoreanDictationSentenceQuestion(
            id: template.id,
            levelNumber: template.levelNumber,
            tokens: template.tokens,
          ),
        );
      }
    }
    return result.isEmpty ? koreanDictationSentenceBank : result;
  }

  static bool _isValidTemplate(_SentenceTemplate template) {
    if (template.tokens.isEmpty) return false;
    final ids = <String>{};
    for (final token in template.tokens) {
      if (token.id.isEmpty || !ids.add(token.id)) return false;
      if (token.answer.trim().isEmpty || token.choices.length != 4) {
        return false;
      }
      final choices = token.choices.map((choice) => choice.trim()).toSet();
      if (choices.length != 4 || !choices.contains(token.answer)) return false;
    }
    return true;
  }

  static const _templates = <_SentenceTemplate>[
    _SentenceTemplate(
      id: 'noun-check-001',
      levelNumber: 15,
      requiredWords: ['토끼', '달리다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'noun-check-001-1', answer: '토끼가', choices: ['토끼가', '도끼가', '도기가', '또끼가']),
        KoreanDictationTokenQuestion(id: 'noun-check-001-2', answer: '달려요', choices: ['달려요', '달러요', '달라요', '달아요']),
      ],
    ),
    _SentenceTemplate(
      id: 'noun-check-002',
      levelNumber: 15,
      requiredWords: ['친구', '책', '읽다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'noun-check-002-1', answer: '친구가', choices: ['친구가', '친구와', '진구가', '친구를']),
        KoreanDictationTokenQuestion(id: 'noun-check-002-2', answer: '책을', choices: ['책을', '책이', '잭을', '책은']),
        KoreanDictationTokenQuestion(id: 'noun-check-002-3', answer: '읽어요', choices: ['읽어요', '일어요', '잃어요', '있어요']),
      ],
    ),
    _SentenceTemplate(
      id: 'noun-check-003',
      levelNumber: 15,
      requiredWords: ['엄마', '사과', '먹다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'noun-check-003-1', answer: '엄마가', choices: ['엄마가', '엄마와', '엄마를', '엄마의']),
        KoreanDictationTokenQuestion(id: 'noun-check-003-2', answer: '사과를', choices: ['사과를', '사과가', '사과와', '사고를']),
        KoreanDictationTokenQuestion(id: 'noun-check-003-3', answer: '먹어요', choices: ['먹어요', '머거요', '먹어여', '먹어요?']),
      ],
    ),
    _SentenceTemplate(
      id: 'noun-check-004',
      levelNumber: 15,
      requiredWords: ['아빠', '학교', '가다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'noun-check-004-1', answer: '아빠가', choices: ['아빠가', '아빠와', '아빠를', '아바가']),
        KoreanDictationTokenQuestion(id: 'noun-check-004-2', answer: '학교에', choices: ['학교에', '학꾜에', '학교가', '학교를']),
        KoreanDictationTokenQuestion(id: 'noun-check-004-3', answer: '가요', choices: ['가요', '가오', '거요', '나요']),
      ],
    ),
    _SentenceTemplate(
      id: 'noun-check-005',
      levelNumber: 15,
      requiredWords: ['새', '나무', '있다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'noun-check-005-1', answer: '새가', choices: ['새가', '세가', '새와', '새를']),
        KoreanDictationTokenQuestion(id: 'noun-check-005-2', answer: '나무에', choices: ['나무에', '나무가', '나무를', '너무에']),
        KoreanDictationTokenQuestion(id: 'noun-check-005-3', answer: '있어요', choices: ['있어요', '이써요', '있어오', '잇어요']),
      ],
    ),
    _SentenceTemplate(
      id: 'noun-check-006',
      levelNumber: 15,
      requiredWords: ['고양이', '집', '오다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'noun-check-006-1', answer: '고양이가', choices: ['고양이가', '고양이와', '고양이를', '고양이의']),
        KoreanDictationTokenQuestion(id: 'noun-check-006-2', answer: '집에', choices: ['집에', '집이', '집을', '짚에']),
        KoreanDictationTokenQuestion(id: 'noun-check-006-3', answer: '와요', choices: ['와요', '워요', '와오', '봐요']),
      ],
    ),
    _SentenceTemplate(
      id: 'noun-check-007',
      levelNumber: 15,
      requiredWords: ['아이', '공', '보다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'noun-check-007-1', answer: '아이가', choices: ['아이가', '아이와', '아이를', '아기의']),
        KoreanDictationTokenQuestion(id: 'noun-check-007-2', answer: '공을', choices: ['공을', '공이', '콩을', '공은']),
        KoreanDictationTokenQuestion(id: 'noun-check-007-3', answer: '봐요', choices: ['봐요', '바요', '봐오', '와요']),
      ],
    ),
    _SentenceTemplate(
      id: 'noun-check-008',
      levelNumber: 15,
      requiredWords: ['나비', '꽃', '앉다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'noun-check-008-1', answer: '나비가', choices: ['나비가', '나비와', '나비를', '나미가']),
        KoreanDictationTokenQuestion(id: 'noun-check-008-2', answer: '꽃에', choices: ['꽃에', '꼬체', '꽃이', '꽃을']),
        KoreanDictationTokenQuestion(id: 'noun-check-008-3', answer: '앉아요', choices: ['앉아요', '안자요', '앉어요', '않아요']),
      ],
    ),
    _SentenceTemplate(
      id: 'noun-check-009',
      levelNumber: 15,
      requiredWords: ['동생', '물', '마시다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'noun-check-009-1', answer: '동생이', choices: ['동생이', '동생은', '동생을', '동새이']),
        KoreanDictationTokenQuestion(id: 'noun-check-009-2', answer: '물을', choices: ['물을', '무를', '물이', '물은']),
        KoreanDictationTokenQuestion(id: 'noun-check-009-3', answer: '마셔요', choices: ['마셔요', '마서요', '마셔오', '맞혀요']),
      ],
    ),
    _SentenceTemplate(
      id: 'noun-check-010',
      levelNumber: 15,
      requiredWords: ['아빠', '학교', '가다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'noun-check-010-1', answer: '아빠가', choices: ['아빠가', '아빠와', '아빠를', '아바가']),
        KoreanDictationTokenQuestion(id: 'noun-check-010-2', answer: '학교에', choices: ['학교에', '학꾜에', '학교가', '학교를']),
        KoreanDictationTokenQuestion(id: 'noun-check-010-3', answer: '가요', choices: ['가요', '가오', '거요', '나요']),
      ],
    ),
    _SentenceTemplate(
      id: 'verb-check-001',
      levelNumber: 23,
      requiredWords: ['강아지', '밥', '먹다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'verb-check-001-1', answer: '강아지가', choices: ['강아지가', '강아지와', '강아지의', '강아치가']),
        KoreanDictationTokenQuestion(id: 'verb-check-001-2', answer: '밥을', choices: ['밥을', '밤을', '밥이', '밭을']),
        KoreanDictationTokenQuestion(id: 'verb-check-001-3', answer: '먹어요', choices: ['먹어요', '머거요', '먹어요?', '먹어오']),
      ],
    ),
    _SentenceTemplate(
      id: 'verb-check-002',
      levelNumber: 23,
      requiredWords: ['엄마', '사과', '먹다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'verb-check-002-1', answer: '엄마가', choices: ['엄마가', '엄마와', '엄마를', '엄마의']),
        KoreanDictationTokenQuestion(id: 'verb-check-002-2', answer: '사과를', choices: ['사과를', '사과가', '사과와', '사고를']),
        KoreanDictationTokenQuestion(id: 'verb-check-002-3', answer: '먹어요', choices: ['먹어요', '머거요', '먹어여', '먹어요?']),
      ],
    ),
    _SentenceTemplate(
      id: 'verb-check-003',
      levelNumber: 23,
      requiredWords: ['아이', '공', '보다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'verb-check-003-1', answer: '아이가', choices: ['아이가', '아이와', '아이를', '아기의']),
        KoreanDictationTokenQuestion(id: 'verb-check-003-2', answer: '공을', choices: ['공을', '공이', '콩을', '공은']),
        KoreanDictationTokenQuestion(id: 'verb-check-003-3', answer: '봐요', choices: ['봐요', '바요', '봐오', '와요']),
      ],
    ),
    _SentenceTemplate(
      id: 'verb-check-004',
      levelNumber: 23,
      requiredWords: ['나비', '꽃', '앉다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'verb-check-004-1', answer: '나비가', choices: ['나비가', '나비와', '나비를', '나미가']),
        KoreanDictationTokenQuestion(id: 'verb-check-004-2', answer: '꽃에', choices: ['꽃에', '꼬체', '꽃이', '꽃을']),
        KoreanDictationTokenQuestion(id: 'verb-check-004-3', answer: '앉아요', choices: ['앉아요', '안자요', '앉어요', '않아요']),
      ],
    ),
    _SentenceTemplate(
      id: 'verb-check-005',
      levelNumber: 23,
      requiredWords: ['동생', '물', '마시다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'verb-check-005-1', answer: '동생이', choices: ['동생이', '동생은', '동생을', '동새이']),
        KoreanDictationTokenQuestion(id: 'verb-check-005-2', answer: '물을', choices: ['물을', '무를', '물이', '물은']),
        KoreanDictationTokenQuestion(id: 'verb-check-005-3', answer: '마셔요', choices: ['마셔요', '마서요', '마셔오', '맞혀요']),
      ],
    ),
    _SentenceTemplate(
      id: 'verb-check-006',
      levelNumber: 23,
      requiredWords: ['아빠', '학교', '가다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'verb-check-006-1', answer: '아빠가', choices: ['아빠가', '아빠와', '아빠를', '아바가']),
        KoreanDictationTokenQuestion(id: 'verb-check-006-2', answer: '학교에', choices: ['학교에', '학꾜에', '학교가', '학교를']),
        KoreanDictationTokenQuestion(id: 'verb-check-006-3', answer: '가요', choices: ['가요', '가오', '거요', '나요']),
      ],
    ),
    _SentenceTemplate(
      id: 'verb-check-007',
      levelNumber: 23,
      requiredWords: ['토끼', '달리다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'verb-check-007-1', answer: '토끼가', choices: ['토끼가', '도끼가', '도기가', '또끼가']),
        KoreanDictationTokenQuestion(id: 'verb-check-007-2', answer: '달려요', choices: ['달려요', '달러요', '달라요', '달아요']),
      ],
    ),
    _SentenceTemplate(
      id: 'verb-check-008',
      levelNumber: 23,
      requiredWords: ['고양이', '집', '오다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'verb-check-008-1', answer: '고양이가', choices: ['고양이가', '고양이와', '고양이를', '고양이의']),
        KoreanDictationTokenQuestion(id: 'verb-check-008-2', answer: '집에', choices: ['집에', '집이', '집을', '짚에']),
        KoreanDictationTokenQuestion(id: 'verb-check-008-3', answer: '와요', choices: ['와요', '워요', '와오', '봐요']),
      ],
    ),
    _SentenceTemplate(
      id: 'verb-check-009',
      levelNumber: 23,
      requiredWords: ['새', '나무', '있다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'verb-check-009-1', answer: '새가', choices: ['새가', '세가', '새와', '새를']),
        KoreanDictationTokenQuestion(id: 'verb-check-009-2', answer: '나무에', choices: ['나무에', '나무가', '나무를', '너무에']),
        KoreanDictationTokenQuestion(id: 'verb-check-009-3', answer: '있어요', choices: ['있어요', '이써요', '있어오', '잇어요']),
      ],
    ),
    _SentenceTemplate(
      id: 'verb-check-010',
      levelNumber: 23,
      requiredWords: ['친구', '책', '읽다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'verb-check-010-1', answer: '친구가', choices: ['친구가', '친구와', '진구가', '친구를']),
        KoreanDictationTokenQuestion(id: 'verb-check-010-2', answer: '책을', choices: ['책을', '책이', '잭을', '책은']),
        KoreanDictationTokenQuestion(id: 'verb-check-010-3', answer: '읽어요', choices: ['읽어요', '일어요', '잃어요', '있어요']),
      ],
    ),
    _SentenceTemplate(
      id: 'adjective-check-001',
      levelNumber: 29,
      requiredWords: ['강아지', '귀엽다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'adjective-check-001-1', answer: '강아지가', choices: ['강아지가', '강아지와', '강아지의', '강아치가']),
        KoreanDictationTokenQuestion(id: 'adjective-check-001-2', answer: '참', choices: ['참', '잠', '찬', '창']),
        KoreanDictationTokenQuestion(id: 'adjective-check-001-3', answer: '귀여워요', choices: ['귀여워요', '귀여어요', '귀여워', '기여워요']),
      ],
    ),
    _SentenceTemplate(
      id: 'adjective-check-002',
      levelNumber: 29,
      requiredWords: ['사과', '크다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'adjective-check-002-1', answer: '사과가', choices: ['사과가', '사과와', '사고가', '사과를']),
        KoreanDictationTokenQuestion(id: 'adjective-check-002-2', answer: '커요', choices: ['커요', '켜요', '코요', '커여']),
      ],
    ),
    _SentenceTemplate(
      id: 'adjective-check-003',
      levelNumber: 29,
      requiredWords: ['하늘', '파랗다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'adjective-check-003-1', answer: '하늘이', choices: ['하늘이', '하늘은', '하늘을', '하느리']),
        KoreanDictationTokenQuestion(id: 'adjective-check-003-2', answer: '파래요', choices: ['파래요', '팔아요', '파라요', '파레요']),
      ],
    ),
    _SentenceTemplate(
      id: 'adjective-check-004',
      levelNumber: 29,
      requiredWords: ['꽃', '예쁘다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'adjective-check-004-1', answer: '꽃이', choices: ['꽃이', '꽃을', '꼬치', '꽃은']),
        KoreanDictationTokenQuestion(id: 'adjective-check-004-2', answer: '예뻐요', choices: ['예뻐요', '예뻐오', '여뻐요', '예뽀요']),
      ],
    ),
    _SentenceTemplate(
      id: 'adjective-check-005',
      levelNumber: 29,
      requiredWords: ['날씨', '좋다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'adjective-check-005-1', answer: '날씨가', choices: ['날씨가', '날씨와', '날씨를', '날시가']),
        KoreanDictationTokenQuestion(id: 'adjective-check-005-2', answer: '좋아요', choices: ['좋아요', '조아요', '좋아오', '조와요']),
      ],
    ),
    _SentenceTemplate(
      id: 'adjective-check-006',
      levelNumber: 29,
      requiredWords: ['가방', '무겁다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'adjective-check-006-1', answer: '가방이', choices: ['가방이', '가방은', '가방을', '가반이']),
        KoreanDictationTokenQuestion(id: 'adjective-check-006-2', answer: '무거워요', choices: ['무거워요', '무거어요', '무거워오', '무거요']),
      ],
    ),
    _SentenceTemplate(
      id: 'adjective-check-007',
      levelNumber: 29,
      requiredWords: ['길', '길다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'adjective-check-007-1', answer: '길이', choices: ['길이', '길은', '길을', '기리']),
        KoreanDictationTokenQuestion(id: 'adjective-check-007-2', answer: '길어요', choices: ['길어요', '기러요', '길어오', '길어요?']),
      ],
    ),
    _SentenceTemplate(
      id: 'adjective-check-008',
      levelNumber: 29,
      requiredWords: ['물', '차갑다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'adjective-check-008-1', answer: '물이', choices: ['물이', '물을', '무리', '물은']),
        KoreanDictationTokenQuestion(id: 'adjective-check-008-2', answer: '차가워요', choices: ['차가워요', '차거워요', '차가어요', '자가워요']),
      ],
    ),
    _SentenceTemplate(
      id: 'adjective-check-009',
      levelNumber: 29,
      requiredWords: ['토끼', '빠르다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'adjective-check-009-1', answer: '토끼가', choices: ['토끼가', '도끼가', '토끼를', '토끼와']),
        KoreanDictationTokenQuestion(id: 'adjective-check-009-2', answer: '빨라요', choices: ['빨라요', '팔라요', '빨아요', '빨러요']),
      ],
    ),
    _SentenceTemplate(
      id: 'adjective-check-010',
      levelNumber: 29,
      requiredWords: ['방', '깨끗하다'],
      tokens: [
        KoreanDictationTokenQuestion(id: 'adjective-check-010-1', answer: '방이', choices: ['방이', '방은', '방을', '방에']),
        KoreanDictationTokenQuestion(id: 'adjective-check-010-2', answer: '깨끗해요', choices: ['깨끗해요', '깨끗해오', '깨끋해요', '깨끗어요']),
      ],
    ),
  ];
}
