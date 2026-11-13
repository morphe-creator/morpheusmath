import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_progress.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/one_to_one_bank.dart';
import 'package:morpheusmath/features/math_training/data/one_to_one_drill.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/one_to_one_practice.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_definition_type_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const banned = '단사|전사|전단사|onto|대응 기계|입력|출력|수평선|도함수|상자의 말|⊆';

  test('함수2 개념은 Word의 네 단락과 개념이해 13문항을 따른다', () {
    final pages = HighFunctionTheoryPages.pagesFor('H-FN-24');
    final joined = pages.join('\n');
    expect(pages, hasLength(29));
    expect(joined.contains('hfn_link_square'), isTrue);
    expect(joined.contains('hfn_link_linear'), isTrue);
    expect(joined.contains('hfn_link_table'), isTrue);
    expect(joined.contains('y=x²'), isTrue);
    expect(joined.contains('두 직선으로 이루어진 함수'), isTrue);
    expect(joined.contains('일대일함수의 개수'), isTrue);
    expect(joined.contains('가로선'), isTrue);
    expect(joined.contains('증가·감소와 일대일'), isTrue);
    expect(joined.contains('일차함수의 기울기 조건'), isTrue);
    expect(RegExp(r'습니다|입니다|합니다|세요').hasMatch(joined), isFalse);
    expect(RegExp(banned).hasMatch(joined), isFalse);
    expectKoreanParticles(joined);
    final checks = [
      for (final raw in pages)
        if (TheoryMcPage.looksLike(raw)) TheoryMcPage.tryParse(raw),
    ].whereType<TheoryMcPage>().toList();
    expect(checks, hasLength(21));
    final conceptChecks = checks.take(13).toList();
    expect(conceptChecks.map((mc) => mc.badge).toList(), [
      '개념이해 1-1',
      '개념이해 1-2',
      '개념이해 1-3',
      '개념이해 2-1',
      '개념이해 2-2',
      '개념이해 2-3',
      '개념이해 3-1',
      '개념이해 3-2',
      '개념이해 3-3',
      '개념이해 3-4',
      '개념이해 4-1',
      '개념이해 4-2',
      '개념이해 4-3',
    ]);
    for (final mc in checks) {
      expect(mc.options.length, anyOf(2, 5));
      expect(mc.options.toSet(), hasLength(mc.options.length));
      expect(DualPaneText.tryParse(mc.explanation), isNotNull);
    }
    expect(conceptChecks.map((mc) => mc.correctIndex).toList(), [
      1,
      1,
      3,
      0,
      0,
      4,
      2,
      0,
      3,
      1,
      1,
      0,
      4,
    ]);
    expect(conceptChecks[3].options[0], 'y=−2x+5');
    expect(joined.contains('H-FN-'), isFalse);
    expect(
      highFunctionSkillLevels
          .firstWhere((level) => level.id == 'H-FN-24')
          .conceptRevised,
      isTrue,
    );
    expect(
      highFunctionSkillLevels
          .firstWhere((level) => level.id == 'H-FN-25')
          .conceptRevised,
      isTrue,
    );
    expect(
      highFunctionSkillLevels
          .firstWhere((level) => level.id == 'H-FN-26')
          .conceptRevised,
      isFalse,
    );
  });

  test('여덟 유형을 회차마다 고르게 뽑고 Word B 16문항을 보존한다', () {
    final round = OneToOneBank.round(count: 80, random: Random(1));
    final all = OneToOneBank.fixedPoolForAudit();
    expect(round, hasLength(80));
    expect(OneToOnePractice.totalCount, 80);
    expect(OneToOnePractice.drillSourceIds, [
      'meaning',
      'arrow',
      'hline',
      'expr',
      'domain',
      'mono',
    ]);
    final stems = <String>{};
    for (final type in OneToOnePractice.types) {
      final items = round.where((p) => p.practiceTypeId == type.id);
      expect(items, hasLength(10), reason: type.labelKo);
    }
    for (final problem in round) {
      final stem = problem.question.split('\n1.').first;
      expect(stems.add(stem), isTrue, reason: stem);
      final options = [
        for (final line in problem.question.split('\n'))
          if (RegExp(r'^\d+\. ').hasMatch(line))
            line.replaceFirst(RegExp(r'^\d+\. '), ''),
      ];
      const optionCount = 5;
      expect(options, hasLength(optionCount));
      expect(options.toSet(), hasLength(optionCount));
      expect(options.where((o) => o == chosen(problem)), hasLength(1));
      expect(problem.question.contains('(답:'), isFalse);
      expect(problem.horizontalLayout, isTrue);
      expect(problem.multipleChoiceGridLayout, isTrue);
      final pane = DualPaneText.tryParse(problem.explanation);
      expect(pane, isNotNull);
      expect(pane!.right.contains('<<<LEFT>>>'), isFalse);
      expect(pane.right.trim(), isNotEmpty);
      final text = '${problem.question}\n${problem.explanation}';
      expect(RegExp(banned).hasMatch(text), isFalse, reason: stem);
      expectKoreanParticles(text);
    }
    expect(
      chosen(all.firstWhere((p) => p.question.startsWith('일대일함수의 뜻으로 옳은'))),
      '서로 다른 x의 함숫값은 서로 다르다',
    );
    expect(
      chosen(all.firstWhere((p) => p.question.startsWith('다음 중 일대일함수의 뜻과'))),
      '같은 함숫값을 가지는 x가 둘 있어도 된다',
    );
    expect(
      chosen(all.firstWhere((p) => p.question.startsWith('f(2)=7, f(5)=7'))),
      '서로 다른 x의 함숫값이 같기 때문이다',
    );
    final model = all.firstWhere(
      (p) => p.question.startsWith('다음 함수모형 중 일대일함수 모형은?'),
    );
    expect(chosen(model), '1↦a, 2↦b, 3↦c');
    expect(model.multipleChoiceGridLayout, isTrue);
    expect(
      chosen(all.firstWhere((p) => p.question.contains('(그림: 위로 열린 포물선)'))),
      '함수이지만 가로선과 두 번 만날 수 있어 일대일함수가 아니다',
    );
    expect(
      chosen(all.firstWhere((p) => p.question.contains('가로선 y=4로 본'))),
      '세로선은 한 번, 가로선은 두 번이므로 함수이지만 일대일함수가 아니다',
    );
    expect(
      chosen(
        all.firstWhere((p) => p.question.startsWith('실수 전체에서 다음 중 일대일함수인')),
      ),
      'f(x)=3x+1',
    );
    expect(
      chosen(
        all.firstWhere((p) => p.question.startsWith('실수 전체에서 다음 중 일대일함수가 아닌')),
      ),
      'f(x)=x²+2',
    );
    expect(
      chosen(all.firstWhere((p) => p.question.contains('f(x)=−2x+5가'))),
      '기울기가 0이 아니기 때문이다',
    );
    expect(
      chosen(all.firstWhere((p) => p.question.startsWith('실수 전체에서 f(x)=x에'))),
      contains('f(1)≠f(−1)'),
    );
    expect(
      all
          .firstWhere((p) => p.question.startsWith('실수 전체에서 f(x)=x에'))
          .question
          .contains('항등함수'),
      isFalse,
    );
    expect(
      chosen(
        all.firstWhere(
          (p) => p.question.startsWith('f(x)=x²이고 정의역이 x≥0일 때, 이 함수'),
        ),
      ),
      'x≥0에서는 일대일함수이다',
    );
    expect(
      chosen(all.firstWhere((p) => p.question.contains('정의역이 x≥−2'))),
      'f(−2)=f(2)이므로 일대일함수가 아니다',
    );
    expect(
      chosen(all.firstWhere((p) => p.question.startsWith('정의역이 {3}'))),
      '서로 다른 x가 없어 일대일함수이다',
    );
    expect(
      chosen(all.firstWhere((p) => p.question.contains('−1≤x≤0'))),
      '이 구간에서 y가 줄어 일대일함수이다',
    );
    expect(
      chosen(all.firstWhere((p) => p.question.startsWith('증가와 감소로 일대일을'))),
      '계속 증가하거나 계속 감소하는 함수',
    );
    expect(
      chosen(all.firstWhere((p) => p.question.contains('계속 증가하거나 계속 감소하여'))),
      'f(x)=x+4',
    );

    const sketches = {
      '위로 열린 포물선': 'upParabola',
      '기울기가 0이 아닌 직선': 'line',
      '가로선 y=2': 'hline',
      'y=|x|': 'absX',
      'y=x³': 'cubic',
      'y=√x, x≥0': 'sqrtRay',
    };
    for (final entry in sketches.entries) {
      final problem = all.firstWhere(
        (p) => p.geometryExtras?.labels.contains(entry.key) ?? false,
      );
      expect(problem.geometryExtras?.kind, GeometryDiagramKind.relationSketch);
      expect(problem.geometryExtras?.labels.first, entry.value);
    }
    expect(all.where((p) => p.geometryExtras != null), hasLength(6));

    const wordBAnswers = {
      'X={1,2,3,4}에서 Y={a,b,c,d,e}로의 대응 중 일대일함수인 것은?': '1→c, 2→a, 3→e, 4→b',
      '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은?': 'ㄱ, ㄴ',
      '함수 f:X→Y가 일대일함수일 때, 〈보기〉에서 항상 옳은 것만을 있는 대로 고른 것은?': 'ㄱ, ㄷ',
      'f(x)=|x−1|+kx가 실수 전체에서 일대일함수가 되도록 하는 양의 정수 k의 최솟값은?': '2',
      '다음 중 실수 전체에서 일대일함수인 것은?': 'y=2x−1 (x≤2), y=5x−7 (x>2)',
      'y=2x+a (x<1), y=3x+1 (x≥1)이 일대일함수가 되도록 하는 정수 a의 최댓값은?': '2',
      'y=−2x+a (x≤3), y=−x+1 (x>3)이 일대일함수가 되기 위한 a의 범위는?': 'a≥4',
      'y=2x+1 (x≤c), y=3x−5 (x>c)가 일대일함수가 되도록 하는 실수 c의 최솟값은?': '6',
      '함수 f(x)=x²−6x+5가 일대일함수가 되도록 하는 정의역은?': 'x≥4',
      'f(x)=x²−(2a−4)x+1의 정의역이 x≥3일 때 일대일함수가 되도록 하는 정수 a의 최댓값은?': '5',
      'f(x)=x²−2x+3의 정의역이 {x|k≤x≤k+2}일 때, 일대일함수가 되도록 하는 k의 범위는?': 'k≤−1 또는 k≥1',
      'f(x)=−x²+6x+1의 정의역이 {x|−1≤x≤k}일 때, 일대일함수가 되도록 하는 정수 k(k>−1)의 개수는?': '4',
      'X={1,2,3}에서 Y={a,b,c,d,e}로의 일대일함수는 모두 몇 개인가?': '60',
      'X={1,2,3}에서 Y={1,2,3,4,5}로의 일대일함수 f 중 f(1)=3인 것은 모두 몇 개인가?': '12',
      'X={1,2,3}에서 Y={1,2,3,4,5}로의 함수 f 중 f(1)<f(2)<f(3)인 것은 모두 몇 개인가?': '10',
      'X={1,2,3,4}에서 Y={1,2,3,4,5}로의 일대일함수 f 중 f(1)≠1인 것은 모두 몇 개인가?': '96',
    };
    for (final entry in wordBAnswers.entries) {
      final problem = all.firstWhere(
        (candidate) => candidate.question.startsWith(entry.key),
      );
      expect(chosen(problem), entry.value, reason: entry.key);
    }

    final meaning = OneToOneBank.round(
      count: 10,
      typeId: 'meaning',
      random: Random(4),
    );
    final answers = meaning.map((p) => p.answer).toList();
    final answerCounts = <String, int>{};
    for (final answer in answers) {
      answerCounts[answer] = (answerCounts[answer] ?? 0) + 1;
    }
    expect(answerCounts.keys.toSet(), {'1', '2', '3', '4', '5'});
    expect(answerCounts.values.toSet(), {2});
    var doubles = 0;
    for (var i = 1; i < answers.length; i++) {
      if (answers[i] != answers[i - 1]) continue;
      doubles++;
      if (i >= 2) expect(answers[i - 2], isNot(answers[i]));
    }
    expect(doubles, lessThanOrEqualTo(2));
  });

  test('각 유형은 여러 회차에서 고유 발문 30개 이상과 세 가지 이상의 물음을 제공한다', () {
    for (final type in OneToOnePractice.types) {
      final allStems = <String>{};
      final shapes = <String>{};
      for (var seed = 1; seed <= 6; seed++) {
        final round = OneToOneBank.round(
          count: 40,
          typeId: type.id,
          random: Random(seed * 101),
        );
        expect(round, hasLength(40), reason: type.id);
        final local = <String>{};
        for (final problem in round) {
          final stem = problem.question.split('\n(답:').first.trim();
          expect(local.add(stem), isTrue, reason: '${type.id}: $stem');
          allStems.add(stem);
          shapes.add(
            stem
                .replaceAll(RegExp(r'−?\d+'), '#')
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim(),
          );
        }

        final slots = <String, int>{};
        final answers = round.map((problem) => problem.answer).toList();
        for (final answer in answers) {
          slots[answer] = (slots[answer] ?? 0) + 1;
        }
        expect(slots.keys.toSet(), {'1', '2', '3', '4', '5'});
        final counts = slots.values.toList()..sort();
        expect(counts.last - counts.first, lessThanOrEqualTo(1));
        var doubles = 0;
        for (var i = 1; i < answers.length; i++) {
          if (answers[i] != answers[i - 1]) continue;
          doubles++;
          if (i >= 2) expect(answers[i - 2], isNot(answers[i]));
        }
        expect(doubles, lessThanOrEqualTo(2), reason: type.id);
      }
      expect(allStems.length, greaterThanOrEqualTo(30), reason: type.id);
      expect(shapes.length, greaterThanOrEqualTo(3), reason: type.id);
    }
  });

  test('8/10은 통과가 아니고 여덟 유형이 모두 통과돼야 칸이 열린다', () async {
    expect(OneToOnePractice.roundPassed(8, 10), isFalse);
    expect(OneToOnePractice.roundPassed(9, 10), isTrue);
    expect(OneToOnePractice.roundPassed(9, 9), isFalse);
    expect(OneToOnePractice.countsForGate('meaning'), isTrue);
    expect(OneToOnePractice.countsForGate('drill:meaning'), isFalse);
    expect(OneToOnePractice.countsForGate('def'), isFalse);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = FunctionDefinitionProgressStore(prefs);
    final eight = store.merge('H-FN-24', {'meaning': (correct: 8, total: 10)});
    expect(eight['meaning']!.passed, isFalse);
    await store.save('H-FN-24', eight);
    final nine = store.merge('H-FN-24', {'meaning': (correct: 9, total: 10)});
    expect(nine['meaning']!.passed, isTrue);
    await store.save('H-FN-24', nine);
    final again = store.merge('H-FN-24', {'meaning': (correct: 8, total: 10)});
    expect(again['meaning']!.passed, isTrue);
    expect(again['meaning']!.correct, 8);
    expect(OneToOnePractice.allPassed(again), isFalse);
    expect(store.read('H-FN-23'), isEmpty);

    final done = {
      for (final type in OneToOnePractice.types)
        type.id: const FunctionTypeScore(correct: 9, total: 10, passed: true),
    };
    expect(OneToOnePractice.allPassed(done), isTrue);
    done.remove('mono');
    expect(OneToOnePractice.allPassed(done), isFalse);
  });

  test('생성기는 함수2 은행을 한 번만 섞고 옛 일대일 문장을 쓰지 않는다', () {
    final raw = HighFunctionProblemGenerator(
      random: Random(3),
    ).generate('H-FN-24', 80);
    expect(raw, hasLength(80));
    expect(raw.map((p) => p.practiceTypeId).toSet(), {
      'meaning',
      'arrow',
      'hline',
      'expr',
      'domain',
      'mono',
      'oto_mono',
      'oto_slope',
    });
    final viaMath = MathProblemGenerator().generate(
      'H-FN-24',
      10,
      typeId: 'expr',
    );
    expect(viaMath, hasLength(10));
    for (final problem in viaMath) {
      expect(problem.practiceTypeId, 'expr');
      expect(problem.explanation.contains('【쉽게 따라하기】'), isFalse);
      expect(problem.explanation.contains('[적용공식]'), isFalse);
      expect(problem.explanation.contains('서로 다른 두 입력'), isFalse);
    }
  });

  test('숫자 연습은 같은 판정의 다른 수이고 통과에 들어가지 않는다', () {
    expect(OneToOneDrill.meaningPair(2, 5, 7), isNull);
    final pair = OneToOneDrill.meaningPair(3, 8, 4)!;
    expect(chosen(pair), '서로 다른 x의 함숫값이 같아서');
    expect(pair.explanation.contains('f(3)=4'), isTrue);
    expect(pair.explanation.contains('함숫값이 4가'), isTrue);
    expect(pair.practiceTypeId, 'drill:meaning');

    final split = OneToOneDrill.arrowTwoValues(4, 1, 6, 8, 3)!;
    expect(chosen(split), '함수가 아니다. x=4의 값이 둘이다');
    expect(split.question.contains('함수이지만 일대일은 아니다'), isTrue);

    final line = OneToOneDrill.linearReason(4, -1)!;
    expect(chosen(line), '기울기가 0이 아니라서');
    expect(line.explanation.contains('f(1)=3'), isTrue);
    expect(line.explanation.contains('f(2)=7'), isTrue);
    expect(line.question.contains('항등함수'), isFalse);

    final abs = OneToOneDrill.absoluteReason(5, 2)!;
    expect(abs.explanation.contains('f(3)=2'), isTrue);
    expect(abs.explanation.contains('f(7)=2'), isTrue);

    final meet = OneToOneDrill.parabolaMeets(3, 2)!;
    expect(chosen(meet), 'x=1과 x=5에서 만나므로 일대일이 아니다');

    final cut = OneToOneDrill.rayNot(-3)!;
    expect(chosen(cut).contains('f(−3)=f(3)=9'), isTrue);

    final down = OneToOneDrill.decreasingReason(-4, 2)!;
    expect(down.explanation.contains('f(0)=2'), isTrue);
    expect(down.explanation.contains('f(1)=−2'), isTrue);
    expect(down.explanation.contains('도함수'), isFalse);

    for (final type in OneToOnePractice.drillSourceIds) {
      final items = OneToOneDrill.round(
        count: 10,
        typeId: type,
        random: Random(11),
      );
      expect(items, hasLength(10), reason: type);
      final answers = items.map((p) => p.answer).toList();
      final counts = <String, int>{};
      for (final answer in answers) {
        counts[answer] = (counts[answer] ?? 0) + 1;
      }
      expect(counts.keys.toSet(), {'1', '2', '3', '4', '5'});
      expect(counts.values.toSet(), {2});
      var doubles = 0;
      for (var i = 1; i < answers.length; i++) {
        if (answers[i] != answers[i - 1]) continue;
        doubles++;
        if (i >= 2) expect(answers[i - 2], isNot(answers[i]));
      }
      expect(doubles, lessThanOrEqualTo(2));
      for (final problem in items) {
        expect(problem.practiceTypeId, 'drill:$type');
        expect(problem.geometryExtras, isNull);
        expect(OneToOnePractice.countsForGate(problem.practiceTypeId), isFalse);
        final text = '${problem.question}\n${problem.explanation}';
        expect(RegExp(banned).hasMatch(text), isFalse, reason: text);
        expect(text.contains('일대일대응'), isFalse);
        expectKoreanParticles(text);
        final pane = DualPaneText.tryParse(problem.explanation);
        expect(pane, isNotNull);
        expect(RegExp(r'(야|어|아|해|돼)\.').hasMatch(pane!.right), isTrue);
      }
    }
  });

  testWidgets('함수2 유형 목록은 여덟 유형 80문항이고 숫자 연습은 통과에 넣지 않는다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 1600);
    await tester.binding.setSurfaceSize(const Size(1400, 1600));

    FunctionTypeSelection? picked;
    Future<void> open() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  picked = await showModalBottomSheet<FunctionTypeSelection>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => FunctionDefinitionTypeSheet(
                      scores: const {},
                      types: OneToOnePractice.types,
                      drillSourceIds: OneToOnePractice.drillSourceIds,
                      groupLabel: '여덟 유형',
                      drillNote:
                          ' 숫자 연습은 기존 여섯 유형의 수를 바꾼 문제이고 통과 기록에는 들어가지 않습니다.',
                      fixedSessionCount: null,
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    await open();
    expect(find.textContaining('여덟 유형'), findsWidgets);
    expect(find.textContaining('10문항부터 40문항까지'), findsOneWidget);
    for (final type in OneToOnePractice.types) {
      expect(find.byKey(ValueKey('fn23-type-${type.id}')), findsOneWidget);
    }
    expect(find.textContaining('통과 기록에는 들어가지 않습니다.'), findsOneWidget);
    expect(find.text('숫자 연습'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('fn23-type-meaning')));
    await tester.pumpAndSettle();
    expect(find.text('숫자 연습 · 10문항'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('fn23-drill')));
    await tester.pumpAndSettle();
    expect(picked!.typeIds, ['drill:meaning']);

    await open();
    await tester.tap(find.byKey(const ValueKey('fn23-type-meaning')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fn23-start')));
    await tester.pumpAndSettle();
    expect(picked!.typeIds, ['meaning']);

    await open();
    await tester.tap(find.byKey(const ValueKey('fn23-select-all')));
    await tester.pumpAndSettle();
    expect(find.text('시작 · 20문항'), findsOneWidget);
    expect(find.text('숫자 연습 · 60문항'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('fn23-start')));
    await tester.pumpAndSettle();
    expect(
      picked!.typeIds,
      OneToOnePractice.types.map((type) => type.id).toList(),
    );
  });

  testWidgets('작은 화면에서도 함수2의 마지막 유형까지 스크롤할 수 있다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    await tester.binding.setSurfaceSize(const Size(800, 600));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FunctionDefinitionTypeSheet(
            scores: {},
            types: OneToOnePractice.types,
            drillSourceIds: OneToOnePractice.drillSourceIds,
            groupLabel: '여덟 유형',
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('fn23-type-oto_slope')),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey('fn23-type-oto_slope')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

String chosen(MathProblem problem) {
  final line = problem.question
      .split('\n')
      .firstWhere((row) => row.startsWith('${problem.answer}. '));
  return line.substring('${problem.answer}. '.length);
}

void expectKoreanParticles(String text) {
  bool batchim(int n) {
    final abs = n.abs();
    if (abs % 10 == 0) return true;
    return const {1, 3, 6, 7, 8}.contains(abs % 10);
  }

  void check(int n, String particle, String sample, int at) {
    final has = batchim(n);
    final ok = switch (particle) {
      '이' || '은' || '과' || '을' => has,
      '가' || '는' || '와' || '를' => !has,
      '로' => n.abs() % 10 != 0 && n.abs() % 10 != 3 && n.abs() % 10 != 6,
      _ => false,
    };
    final from = at < 30 ? 0 : at - 30;
    final to = at + 30 > text.length ? text.length : at + 30;
    expect(ok, isTrue, reason: '$sample :: ${text.substring(from, to)}');
  }

  final direct = RegExp(
    r'(−)?(\d+)(이|가|은|는|과|와|을|를|로)(?!고|므로|면|에요|지|다)',
  );
  for (final match in direct.allMatches(text)) {
    final n = int.parse(match.group(2)!) * (match.group(1) == null ? 1 : -1);
    check(n, match.group(3)!, match.group(0)!, match.start);
  }
  final wrapped = RegExp(r',(−)?(\d+)\)(이|가|은|는|과|와)');
  for (final match in wrapped.allMatches(text)) {
    final n = int.parse(match.group(2)!) * (match.group(1) == null ? 1 : -1);
    check(n, match.group(3)!, match.group(0)!, match.start);
  }
}
