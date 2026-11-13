import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_nonfiction_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/presentation/korean_expression_method_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_nonfiction_term_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('비문학 어휘는 분야별 한 답이고 설명은 반말이다', () {
    expect(
      KoreanNonfictionVocabulary.fields.map((field) => field.title).toList(),
      ['법률', '경제', '사회·문화', '과학', '예술', '철학'],
    );
    final words = KoreanNonfictionVocabulary.all
        .map((term) => term.word)
        .toSet();
    expect(
      words,
      containsAll(const [
        '선의',
        '악의',
        '과실',
        '관습법',
        '사실인 관습',
        '법률행위',
        '의사표시',
        '무효',
        '취소',
        '대리',
        '기회비용',
        '매몰비용',
        '외부효과',
        '공공재',
        '역선택',
        '도덕적 해이',
        '일(물리)',
        '동적 평형',
        '반감기',
        '항상성',
        '삼투',
        '촉매',
        '숭고',
        '아우라',
        '추상',
        '원근법',
        '여백',
        '카타르시스',
        '반증 가능성',
        '선험',
        '후험',
        '순환 논증',
        '당위',
        '실재론',
        '착오',
        '소멸시효',
        '입증책임',
        '표현대리',
        '불법행위',
        '비교우위',
        '한계효용',
        '인플레이션',
        '규모의 경제',
        '활성화 에너지',
        '피드백',
        '확산',
        '임계값',
        '미메시스',
        '패러디',
        '키치',
        '그로테스크',
        '관념론',
        '공리주의',
        '회의론',
        '결정론',
        '신의성실',
        '무권대리',
        '부당이득',
        '취득시효',
        '절대우위',
        '무임승차',
        '정보 비대칭',
        '디플레이션',
        '능동 수송',
        '환경 수용력',
        '자연선택',
        '도플러 효과',
        '아이러니',
        '콜라주',
        '레디메이드',
        '패스티시',
        '의무론',
        '자유의지',
        '검증 가능성',
        '상대주의',
        '법정대리',
        '채무불이행',
        '손해배상',
        '위법성',
        '계약해제',
        '수요',
        '공급',
        '가격탄력성',
        '기준금리',
        '국내총생산',
        '엔트로피',
        '관성',
        '유전자 발현',
        '생태계',
        '상전이',
        '모더니즘',
        '상징',
        '형식주의',
        '구도',
        '매체',
        '인식론',
        '존재론',
        '실존주의',
        '사회계약',
        '덕 윤리',
        '사회화',
        '규범',
        '일탈',
        '사회적 지위',
        '사회적 역할',
        '문화 상대주의',
        '자문화 중심주의',
        '문화 변동',
        '사회 계층',
        '사회 이동',
        '관료제',
        '다문화주의',
        '대중문화',
        '집단사고',
        '사회 자본',
        '사회 통제',
        '사회 집단',
        '문화 전파',
        '문화 지체',
      ]),
    );
    expect(KoreanNonfictionVocabulary.all, hasLength(119));
    expect(
      KoreanNonfictionVocabulary.fields
          .map((field) => field.terms.length)
          .toList(),
      [24, 19, 19, 19, 19, 19],
    );
    final economy = KoreanNonfictionVocabulary.fieldOf('economy');
    expect(economy.terms, hasLength(19));
    for (final term in economy.terms) {
      expect(term.glossary, isNotEmpty, reason: term.word);
      for (final item in term.glossary) {
        expect(item.term.trim(), isNotEmpty, reason: term.word);
        expect(item.explanation.trim(), isNotEmpty, reason: term.word);
      }
    }
    expect(
      KoreanNonfictionVocabulary.byId('law-good-faith').stageId,
      'kv:nfic:law-good-faith',
    );

    final polite = RegExp('습니다|입니다|합니다|하세요|해요|예요|습니까|십시오|이에요|네요');
    final caseAnswers = <String>[];
    for (final field in KoreanNonfictionVocabulary.fields) {
      final fieldWords = field.terms.map((term) => term.word).toSet();
      expect(
        field.terms.map((term) => term.id).toSet(),
        hasLength(field.terms.length),
      );
      for (final term in field.terms) {
        expect(term.paragraphs.length, greaterThanOrEqualTo(4));
        expect(term.paragraphs.last.startsWith('한 줄'), isTrue);
        for (final paragraph in term.paragraphs) {
          expect(polite.hasMatch(paragraph), isFalse, reason: term.word);
        }
        final round = KoreanNonfictionVocabulary.roundOf(term);
        expect(round, hasLength(5), reason: term.word);
        expect(round.first.stem, term.caseStem);
        expect(round[1].stem, KoreanNonfictionVocabulary.termStem);
        expect(round[1].passage, isNotNull);
        for (final question in round) {
          expect(question.choices, hasLength(4));
          expect(question.choices.toSet(), hasLength(4));
          expect(question.answerIndex, inInclusiveRange(0, 3));
          expect(question.note.trim(), isNotEmpty);
          expect(polite.hasMatch(question.note), isFalse, reason: term.word);
          if (question.passage != null) {
            expect(
              polite.hasMatch(question.passage!),
              isFalse,
              reason: term.word,
            );
          }
          if (question.stem == KoreanNonfictionVocabulary.termStem) {
            expect(question.answer, term.word);
            for (final choice in question.choices) {
              expect(fieldWords, contains(choice), reason: term.word);
            }
            if (term.word == '대리' || term.word == '의사표시') {
              expect(question.choices, isNot(contains('법률행위')));
            }
          } else {
            caseAnswers.add(question.answer);
          }
        }
      }
    }
    final seen = <String>{};
    for (final answer in caseAnswers) {
      expect(seen.add(answer), isTrue, reason: answer);
    }

    final renderedText = <String>[
      for (final term in KoreanNonfictionVocabulary.all) ...term.paragraphs,
      for (final term in KoreanNonfictionVocabulary.all)
        for (final question in KoreanNonfictionVocabulary.roundOf(term)) ...[
          ...question.choices,
          question.note,
        ],
    ];
    expect(
      renderedText.any(
        (text) => RegExp(r'(과정|기준|방식|현상|관점|자원)야').hasMatch(text),
      ),
      isFalse,
    );
    final economyRenderedText = <String>[
      for (final term in economy.terms) ...term.paragraphs,
      for (final term in economy.terms)
        for (final question in KoreanNonfictionVocabulary.roundOf(term)) ...[
          ...question.choices,
          question.note,
        ],
    ];
    expect(
      economyRenderedText.any(
        (text) => text.contains('구별되는 별도의 개념으로'),
      ),
      isFalse,
    );
    expect(
      economy.terms
          .firstWhere((term) => term.word == '역선택')
          .paragraphs
          .join(' '),
      contains('정보 비대칭 때문에 계약 전에 위험한 유형이 시장에 더 많이 남는 현상'),
    );
    expect(
      economy.terms
          .firstWhere((term) => term.word == '역선택')
          .paragraphs
          .join(' '),
      isNot(contains('정보가 적은 쪽이 계약 전에 나쁜 상대를 고르게')),
    );
    final elasticity = economy.terms.firstWhere(
      (term) => term.word == '가격탄력성',
    );
    expect(elasticity.paragraphs.join(' '), contains('수요량 변화율을 가격 변화율로 나눈 값'));
    expect(
      KoreanNonfictionVocabulary.roundOf(elasticity)
          .map((question) => question.choices)
          .expand((choices) => choices),
      contains('수요량 변화율 20% ÷ 가격 변화율 5% = 4로, 수요가 가격에 탄력적인 상황이다.'),
    );

    const distinctionIds = [
      'econ-opportunity',
      'econ-sunk',
      'econ-externality',
      'econ-public-good',
      'econ-adverse-selection',
      'econ-moral-hazard',
      'econ-comparative',
      'econ-marginal-utility',
      'econ-inflation',
      'econ-scale',
      'econ-absolute',
      'econ-free-rider',
      'econ-asymmetry',
      'econ-deflation',
    ];
    for (final id in distinctionIds) {
      final term = KoreanNonfictionVocabulary.byId(id);
      final readingQuestion = KoreanNonfictionVocabulary.roundOf(term).last;
      expect(readingQuestion.stem, '다음 상황을 바르게 구분한 것은?', reason: id);
    }

    const addedTemplateIds = [
      'law-legal-agency',
      'law-nonperformance',
      'law-damages',
      'law-illegality',
      'law-contract-rescission',
      'econ-demand',
      'econ-supply',
      'econ-price-elasticity',
      'econ-base-rate',
      'econ-gdp',
    ];
    for (final id in addedTemplateIds) {
      final term = KoreanNonfictionVocabulary.byId(id);
      final passages = KoreanNonfictionVocabulary.roundOf(term)
          .map((question) => question.passage)
          .whereType<String>()
          .toList();
      expect(passages, hasLength(3), reason: id);
      expect(passages.toSet(), hasLength(3), reason: id);
    }
  });

  test('비문학 분야별 총괄평가는 해당 트리 전체 문제를 문제 풀로 쓴다', () {
    for (final field in KoreanNonfictionVocabulary.fields) {
      final assessment = KoreanNonfictionVocabulary.assessmentOf(field.id);
      expect(assessment.termCount, greaterThanOrEqualTo(5));
      expect(assessment.term.questions, isNotEmpty);
      expect(assessment.sourceFieldTitles.first, field.title);
      final expected = <KoreanNonfictionQuestion>[
        for (final term in field.terms)
          ...KoreanNonfictionVocabulary.roundOf(term),
      ];
      String keyOf(KoreanNonfictionQuestion question) =>
          '${question.stem}|${question.passage}|${question.answer}|${question.note}';
      expect(
        assessment.term.questions.map(keyOf).toSet(),
        expected.map(keyOf).toSet(),
      );
    }
  });

  test('법률 비문학 문항은 정답 위치·조사·용어 정리가 안전하다', () {
    final law = KoreanNonfictionVocabulary.fieldOf('law');
    final counts = List<int>.filled(4, 0);
    final renderedText = <String>[];

    for (final term in law.terms) {
      expect(term.glossary, isNotEmpty, reason: term.word);
      for (final item in term.glossary) {
        expect(item.term.trim(), isNotEmpty, reason: term.word);
        expect(item.explanation.trim(), isNotEmpty, reason: term.word);
        renderedText.addAll([item.term, item.explanation]);
      }
      for (final question in KoreanNonfictionVocabulary.roundOf(term)) {
        expect(question.choices, hasLength(4), reason: term.word);
        expect(question.choices.toSet(), hasLength(4), reason: term.word);
        expect(question.answerIndex, inInclusiveRange(0, 3), reason: term.word);
        counts[question.answerIndex]++;
        renderedText.addAll([
          question.stem,
          if (question.passage != null) question.passage!,
          ...question.choices,
          question.note,
        ]);
      }
      renderedText.addAll(term.paragraphs);
    }

    final total = counts.fold(0, (sum, count) => sum + count);
    expect(total, greaterThan(0));
    expect(
      counts.every((count) => count / total >= 0.15),
      isTrue,
      reason: '법률 정답 위치 분포: $counts / $total',
    );
    for (final term in law.terms) {
      final word = term.word;
      final hasFinalConsonant = _hasFinalConsonant(word);
      final wrongParticles = hasFinalConsonant
          ? ['는 ', '와 ', '야 ']
          : ['은 ', '과 ', '이야 '];
      for (final particle in wrongParticles) {
        expect(
          renderedText.any((text) => text.contains('$word$particle')),
          isFalse,
          reason: '$word$particle',
        );
      }
    }
    expect(
      renderedText.any((text) => text.endsWith('다른 기준을 가리켜.')),
      isFalse,
    );
    for (final forbidden in [
      '이야이야',
      '고개짓',
      '지킬 원인',
      '처음으로 되돌렸어',
    ]) {
      expect(renderedText.any((text) => text.contains(forbidden)), isFalse);
    }
    expect(law.terms, hasLength(24));
  });

  testWidgets('비문학 어휘에서 선의 사례를 고르면 파란별이 하나 줄어', (tester) async {
    final prefs = await _walletPrefs(red: 4, blue: 3);
    await _pumpTree(tester, prefs);

    expect(
      find.byKey(const ValueKey('korean-vocab-nonfiction')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-vocab-expressions')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('korean-vocab-nonfiction')));
    await tester.pump();

    expect(find.byKey(const ValueKey('korean-vocab-initial-ㄱ')), findsNothing);
    expect(find.byKey(const ValueKey('korean-nfic-field-law')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('korean-nfic-node-law-good-faith')),
      findsOneWidget,
    );
    expect(find.text('비문학 어휘 · 법률'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('korean-nfic-field-science')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('korean-nfic-node-sci-catalyst')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-nfic-node-law-good-faith')),
      findsNothing,
    );

    await tester.tap(find.text('초등 고학년'));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('korean-vocab-initial-ㄱ')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('korean-nfic-field-law')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('korean-vocab-expressions')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('korean-expr-node-seolui')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('korean-nfic-node-law-good-faith')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('korean-vocab-nonfiction')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('korean-nfic-field-law')));
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey('korean-nfic-node-law-good-faith')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(KoreanNonfictionTermScreen), findsOneWidget);
    expect(find.byType(KoreanExpressionMethodScreen), findsNothing);
    expect(prefs.getInt(StorageKeys.blueStars), 2);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('korean-nfic-body')),
        matching: find.textContaining('도둑이 훔친 거였어'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('korean-nfic-glossary')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('korean-nfic-glossary')));
    await tester.pump();
    expect(find.text('등기부'), findsOneWidget);
    await tester.tap(find.byTooltip('닫기'));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('korean-nfic-start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final term = KoreanNonfictionVocabulary.byId('law-good-faith');
    final round = KoreanNonfictionVocabulary.roundOf(term);
    expect(round, hasLength(5));
    for (var i = 0; i < round.length; i++) {
      final question = round[i];
      expect(find.text(question.stem), findsOneWidget);
      if (i == 0) expect(question.stem, '다음 중 선의의 사례는?');
      if (i == 1) expect(question.stem, '이 상황에 알맞은 말은?');
      final passage = question.passage;
      if (passage != null) expect(find.text(passage), findsOneWidget);
      await tester.tap(
        find
            .ancestor(
              of: find.text(question.answer),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pump();
      await tester.tap(
        find
            .ancestor(
              of: find.text(question.answer),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pump();
      expect(find.text('맞았어.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('korean-nfic-next')));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('S'), findsOneWidget);
    expect(find.text('5문제 중 5문제를 맞혔어.'), findsOneWidget);
  });

  testWidgets('비문학 트리 마지막에는 10문제 총괄평가가 열린다', (tester) async {
    final law = KoreanNonfictionVocabulary.fieldOf('law');
    final prefs = await _walletPrefs(red: 2, blue: 2);
    await prefs.setString(
      StorageKeys.koreanVocabStars,
      jsonEncode({law.terms.last.stageId: 2}),
    );
    await _pumpTree(tester, prefs);

    await tester.tap(find.byKey(const ValueKey('korean-vocab-nonfiction')));
    await tester.pump();
    const assessmentId = 'kv:nfic:assessment-law';
    final node = find.byKey(
      const ValueKey('korean-vocab-assessment-$assessmentId'),
    );
    expect(node, findsOneWidget);
    expect(
      find.byKey(
        const ValueKey('korean-vocab-assessment-lock-$assessmentId'),
      ),
      findsNothing,
    );
    final inkWell = find.descendant(of: node, matching: find.byType(InkWell));
    tester.widget<InkWell>(inkWell).onTap!();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('법률 총괄평가'), findsOneWidget);
    expect(find.text('1/10'), findsOneWidget);
    expect(find.byKey(const ValueKey('korean-nfic-question')), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 1);
  });

  testWidgets('파란별이 없으면 비문학 어휘가 열리지 않아', (tester) async {
    final prefs = await _walletPrefs(red: 2, blue: 0);
    await _pumpTree(tester, prefs);

    await tester.tap(find.byKey(const ValueKey('korean-vocab-nonfiction')));
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey('korean-nfic-node-law-good-faith')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(KoreanNonfictionTermScreen), findsNothing);
    expect(find.text('파란별이 부족해.'), findsOneWidget);
    expect(prefs.getInt(StorageKeys.blueStars), 0);
  });

  testWidgets('경제 어휘 개념 화면에서 용어 정리를 열 수 있어', (tester) async {
    final prefs = await _walletPrefs(red: 2, blue: 2);
    await _pumpTree(tester, prefs);

    await tester.tap(find.byKey(const ValueKey('korean-vocab-nonfiction')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('korean-nfic-field-economy')));
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey('korean-nfic-node-econ-opportunity')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(KoreanNonfictionTermScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('korean-nfic-glossary')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('korean-nfic-glossary')));
    await tester.pump();
    expect(find.text('매몰비용'), findsWidgets);
    await tester.tap(find.byTooltip('닫기'));
    await tester.pump();
  });

  testWidgets('비문학 개념문제는 좁은 화면에서도 문제 왼쪽, 보기 오른쪽이다', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: KoreanNonfictionPracticeScreen(
          term: KoreanNonfictionVocabulary.byId('law-good-faith'),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    final question = tester.getRect(
      find.byKey(const ValueKey('korean-nfic-question')),
    );
    final choices = tester.getRect(
      find.byKey(const ValueKey('korean-nfic-choices')),
    );
    expect(choices.left, greaterThan(question.right - 1));
    expect((question.top - choices.top).abs(), lessThan(4));
    expect((question.height - choices.height).abs(), lessThan(4));
  });
}

bool _hasFinalConsonant(String word) {
  if (word.isEmpty) return false;
  final code = word.runes.last;
  return code >= 0xAC00 &&
      code <= 0xD7A3 &&
      ((code - 0xAC00) % 28 != 0);
}

Future<SharedPreferences> _walletPrefs({
  required int red,
  required int blue,
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.starsUnifiedMigrated: true,
    StorageKeys.starsTriColorMigrated: true,
    StorageKeys.starsStarterPackV2: true,
    StorageKeys.redStars: red,
    StorageKeys.blueStars: blue,
    StorageKeys.yellowStars: 0,
  });
  return SharedPreferences.getInstance();
}

Future<void> _pumpTree(WidgetTester tester, SharedPreferences prefs) async {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        home: KoreanVocabularyTreeScreen(
          entries: [
            KoreanVocabularyTrainingEntry(
              id: 'nfic-tree-가',
              band: KoreanVocabularyTrainingBand.elementary5to6,
              word: '가건물',
              meaning: '임시로 지은 건물.',
              partOfSpeech: '명사',
              source: '시험',
              example: '가건물은 임시로 지은 건물이다.',
            ),
          ],
          initialBand: KoreanVocabularyTrainingBand.elementary5to6,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
