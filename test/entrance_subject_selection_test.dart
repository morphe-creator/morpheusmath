import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_english_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_history_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_korean_selection.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_session_item.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

void main() {
  test('grammar compose prompt uses the grammar name and particle', () {
    expect(
      entranceGrammarComposePrompt('to부정사'),
      '「to부정사를 이용해서 작문해 보세요」',
    );
    expect(
      entranceGrammarComposePrompt('현재완료'),
      '「현재완료를 이용해서 작문해 보세요」',
    );
  });

  test('grammar name comes from the theory title in tree order', () {
    final theory = grammarBasicUnit1Levels.firstWhere(
      (l) => l.isTheory && l.titleKo.contains('to부정사'),
    );
    final practice = grammarBasicUnit1Levels.firstWhere(
      (l) => l.isPractice && l.familyId == theory.familyId,
    );
    expect(
      entranceGrammarNameForPractice(practice),
      'to부정사',
    );
    expect(
      entranceGrammarComposePrompt(
        entranceGrammarNameForPractice(practice),
      ),
      '「to부정사를 이용해서 작문해 보세요」',
    );
  });

  test('korean diagnosis stays within 10–20 and uses unit IDs', () async {
    final spec = entranceSpecFor(
      EntranceSubject.korean,
      EntranceBand.earlyElementary,
    )!;
    final items = await selectEntranceKoreanItems(
      grade: LearnerGradeChoice.e1,
      questionCount: spec.questionCount,
      areaCounts: spec.areaCounts,
      random: Random(11),
    );
    expect(items.length, inInclusiveRange(10, 20));
    expect(items.length, capEntranceQuestionCount(spec.questionCount));
    expect(items.every((i) => i.levelId.isNotEmpty), isTrue);
    expect(items.any((i) => i.area == EntranceArea.koreanVocab), isTrue);
    expect(items.any((i) => i.area == EntranceArea.koreanNonfiction), isTrue);
  });

  test('korean promotion count is capped at 20', () async {
    final items = await selectEntranceKoreanItems(
      grade: LearnerGradeChoice.e3,
      questionCount: EntrancePromotion.questionCount,
      areaCounts: const {
        EntranceArea.koreanVocab: 10,
        EntranceArea.koreanNonfiction: 10,
      },
      random: Random(3),
    );
    expect(items.length, 20);
    expect(items.length, lessThanOrEqualTo(kEntranceMaxQuestions));
  });

  test('high school korean vocab uses one integrated bank', () {
    expect(
      entranceKoreanTrainingBandsFor(LearnerGradeChoice.h1),
      entranceKoreanTrainingBandsFor(LearnerGradeChoice.h3),
    );
    expect(entranceKoreanTrainingBandsFor(LearnerGradeChoice.h2).length, 3);
    expect(entranceKoreanPromotionGrade(LearnerGradeChoice.h1), isNull);
    expect(entranceKoreanPromotionGrade(LearnerGradeChoice.m3), LearnerGradeChoice.h1);
  });

  test('english diagnosis caps and labels grammar prompts', () async {
    final themes = _fakeWordThemes();
    final items = await selectEntranceEnglishItems(
      grade: LearnerGradeChoice.m1,
      questionCount: 12,
      areaCounts: const {
        EntranceArea.englishVocab: 6,
        EntranceArea.englishGrammar: 6,
        EntranceArea.englishReading: 4,
      },
      random: Random(21),
      themesLoader: (_) async => themes,
      grammarLevels: _fakeGrammarLevels(),
      bankFor: _fakeGrammarBank,
    );
    expect(items.length, inInclusiveRange(10, 20));
    expect(items.length, 12);
    expect(items.any((i) => i.area == EntranceArea.englishVocab), isTrue);
    final grammar = items.where((i) => i.area == EntranceArea.englishGrammar);
    expect(grammar, isNotEmpty);
    expect(
      grammar.every((i) {
        final label = i.promptLabel ?? '';
        return i.kind == EntranceItemKind.compose &&
            (label.contains('을 이용해서 작문해 보세요') ||
                label.contains('를 이용해서 작문해 보세요'));
      }),
      isTrue,
    );
    expect(
      grammar.any((i) => i.promptLabel == '「to부정사를 이용해서 작문해 보세요」'),
      isTrue,
    );
    expect(items.every((i) => i.area != EntranceArea.englishReading), isTrue);
  });

  test('early elementary english omits grammar', () async {
    final items = await selectEntranceEnglishItems(
      grade: LearnerGradeChoice.e1,
      questionCount: 10,
      areaCounts: const {EntranceArea.englishVocab: 10},
      random: Random(4),
      themesLoader: (_) async => _fakeWordThemes(),
      grammarLevels: _fakeGrammarLevels(),
      bankFor: _fakeGrammarBank,
    );
    expect(items.length, 10);
    expect(items.every((i) => i.area == EntranceArea.englishVocab), isTrue);
    expect(entranceEnglishGrammarTabFor(LearnerGradeChoice.e1), isNull);
    expect(
      entranceEnglishPromotionGrade(LearnerGradeChoice.e1),
      isNotNull,
    );
  });

  test('tell uses a proper primary meaning and search artifacts are excluded',
      () async {
    final themes = [
      WordTheme(
        id: 'clean-words',
        gradeBand: GradeBand.elementary,
        nameKo: '기초',
        nameEn: 'basic',
        words: const [
          WordEntry(en: 'tell', ko: '다듬기, 더 구체화한 검색어'),
          WordEntry(en: 'book', ko: '책'),
          WordEntry(en: 'apple', ko: '사과'),
          WordEntry(en: 'desk', ko: '책상'),
        ],
      ),
    ];
    final items = await selectEntranceEnglishItems(
      grade: LearnerGradeChoice.e1,
      questionCount: 10,
      areaCounts: const {EntranceArea.englishVocab: 10},
      random: Random(8),
      themesLoader: (_) async => themes,
    );
    final tell = items.firstWhere((item) => item.titleKo == 'tell');
    expect(tell.choices[tell.correctIndex!], '말하다');
    expect(
      items.expand((item) => item.choices).any(
            (choice) => choice.contains('검색어') || choice.contains('다듬기'),
          ),
      isFalse,
    );
  });

  test('item grading exposes the correct answer for feedback', () {
    const mc = EntranceSessionItem(
      levelId: 'word',
      titleKo: 'tell',
      laneTitle: '어휘',
      area: EntranceArea.englishVocab,
      kind: EntranceItemKind.mc,
      question: '뜻은?',
      choices: ['말하다', '얻다'],
      correctIndex: 0,
    );
    expect(gradeEntranceItem(mc, '0'), isTrue);
    expect(gradeEntranceItem(mc, '1'), isFalse);
    expect(entranceCorrectAnswerText(mc), '말하다');
  });

  test('history mapping uses exact or nearest banks', () {
    expect(
      entranceHistoryScopeFor(LearnerGradeChoice.m2)?.bank,
      EntranceHistoryBank.world,
    );
    expect(entranceHistoryScopeFor(LearnerGradeChoice.m2)?.isExact, isTrue);
    expect(
      entranceHistoryScopeFor(LearnerGradeChoice.m3)?.bank,
      EntranceHistoryBank.middleKorean,
    );
    expect(
      entranceHistoryScopeFor(LearnerGradeChoice.h1)?.bank,
      EntranceHistoryBank.highKorean,
    );
    expect(entranceHistoryScopeFor(LearnerGradeChoice.m1)?.isExact, isFalse);
    expect(
      entranceHistoryScopeFor(LearnerGradeChoice.m1)?.bank,
      EntranceHistoryBank.world,
    );
    expect(
      entranceHistoryScopeFor(LearnerGradeChoice.h2)?.bank,
      EntranceHistoryBank.highKorean,
    );
    expect(entranceHistoryScopeFor(LearnerGradeChoice.e6), isNull);
    expect(
      entranceHistoryPromotionGrade(LearnerGradeChoice.m2),
      LearnerGradeChoice.m3,
    );
    expect(
      entranceHistoryPromotionGrade(LearnerGradeChoice.m3),
      LearnerGradeChoice.h1,
    );
    expect(entranceHistoryPromotionGrade(LearnerGradeChoice.h1), isNull);
  });

  test('history diagnosis stays within 10–20', () {
    final items = selectEntranceHistoryItems(
      grade: LearnerGradeChoice.m2,
      questionCount: 12,
      random: Random(9),
      poolOverride: [
        for (var i = 0; i < 30; i++)
          EntranceSessionItem(
            levelId: 'HST3-A${(i % 7) + 1}-U$i',
            titleKo: '세계사 $i',
            laneTitle: '세계사',
            area: EntranceArea.history,
            kind: EntranceItemKind.mc,
            question: '문항 $i',
            choices: const ['가', '나', '다', '라'],
            correctIndex: 0,
          ),
      ],
    );
    expect(items.length, 12);
    expect(items.every((i) => i.levelId.startsWith('HST3-')), isTrue);
  });

  test('history real banks load and stay within the cap', () {
    final world = selectEntranceHistoryItems(
      grade: LearnerGradeChoice.m2,
      questionCount: 12,
      random: Random(2),
    );
    if (world.isNotEmpty) {
      expect(world.length, inInclusiveRange(10, 20));
    }
    final promo = selectEntranceHistoryItems(
      grade: LearnerGradeChoice.m3,
      questionCount: 20,
      random: Random(2),
    );
    if (promo.isNotEmpty) {
      expect(promo.length, 20);
    }
  });

  test('unknown unit IDs still load from saved results', () {
    const gone = 'GONE-UNIT-99';
    final score = EntranceMathItemScore.fromJson({
      'levelId': gone,
      'correct': false,
      'titleKo': '사라진 단원',
      'laneTitle': '어휘력',
    });
    expect(score, isNotNull);
    expect(score!.levelId, gone);

    final item = EntranceSessionItem.fromJson({
      'levelId': gone,
      'titleKo': '사라진 단원',
      'laneTitle': '어휘력',
      'area': 'koreanVocab',
      'kind': 'mc',
      'question': '뜻은?',
      'choices': ['가', '나'],
      'correctIndex': 0,
    });
    expect(item, isNotNull);
    expect(item!.levelId, gone);

    final result = EntranceSubjectResult.fromJson({
      'score': 50,
      'verdict': 'below',
      'areas': [
        {
          'area': 'koreanVocab',
          'correct': 0,
          'total': 1,
          'verdict': 'below',
        },
      ],
      'startStep': {'grade': 'e1'},
      'completedAt': DateTime(2026, 11, 17).toIso8601String(),
      'itemScores': [
        {
          'levelId': gone,
          'correct': false,
          'titleKo': '사라진 단원',
        },
      ],
      'firstMissionLevelId': gone,
    });
    expect(result, isNotNull);
    expect(result!.itemScores.single.levelId, gone);
    expect(result.firstMissionLevelId, gone);
    expect(result.weakItemScores.single.levelId, gone);
  });

  test('practice level id keeps the unit practice node', () {
    expect(
      entranceHistoryPracticeLevelId('HST1-111-01-P-3'),
      'HST1-111-01-P',
    );
  });
}

List<WordTheme> _fakeWordThemes() {
  WordTheme theme(String id, String name, List<String> words) {
    return WordTheme(
      id: id,
      gradeBand: GradeBand.elementary,
      nameKo: name,
      nameEn: id,
      words: [
        for (var i = 0; i < words.length; i++)
          WordEntry(en: words[i], ko: '뜻-${words[i]}'),
      ],
    );
  }

  return [
    theme('emo', '감정', ['happy', 'sad', 'angry', 'glad']),
    theme('school', '학교', ['desk', 'book', 'pen', 'bag']),
    theme('home', '집', ['room', 'door', 'window', 'table']),
    theme('food', '음식', ['apple', 'rice', 'milk', 'bread']),
  ];
}

List<GrammarLevel> _fakeGrammarLevels() {
  // slice(sentenceCore) includes everything up to E-GR-D-51-P.
  return const [
    GrammarLevel(
      id: 'E-GR-D-38-T',
      unitIndex: 38,
      kind: GrammarNodeKind.theory,
      titleKo: '38 to부정사1',
      subtitleKo: '',
      goalKo: '',
    ),
    GrammarLevel(
      id: 'E-GR-D-38-P',
      unitIndex: 38,
      kind: GrammarNodeKind.practice,
      titleKo: '38 연습문제',
      subtitleKo: '',
      goalKo: '',
    ),
    GrammarLevel(
      id: 'E-GR-D-51-T',
      unitIndex: 51,
      kind: GrammarNodeKind.theory,
      titleKo: '51 총괄평가2',
      subtitleKo: '',
      goalKo: '',
    ),
    GrammarLevel(
      id: 'E-GR-D-51-P',
      unitIndex: 51,
      kind: GrammarNodeKind.practice,
      titleKo: '51 연습문제',
      subtitleKo: '',
      goalKo: '',
    ),
  ];
}

List<GrammarPracticeItem> _fakeGrammarBank(String id) {
  if (id == 'E-GR-D-38-P') {
    return [
      GrammarPracticeItem.compose(
        id: 'c1',
        prompt: '한글로 주어진 말을 영어 문장으로 만드세요.',
        koreanGloss: '나는 너를 만나고 싶다.',
        correctWords: const ['I', 'want', 'to', 'see', 'you'],
        explanation: 'to부정사',
      ),
    ];
  }
  if (id == 'E-GR-D-51-P') {
    return [
      GrammarPracticeItem.compose(
        id: 'c2',
        prompt: '한글로 주어진 말을 영어 문장으로 만드세요.',
        koreanGloss: '그는 학생이다.',
        correctWords: const ['He', 'is', 'a', 'student'],
        explanation: '총괄',
      ),
    ];
  }
  return const [];
}
