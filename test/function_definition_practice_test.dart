import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_drill.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_progress.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_definition_diagrams.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_definition_type_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('함수1 개념은 X가 고르고 Y가 선택받는 모형이다', () {
    final pages = HighFunctionTheoryPages.pagesFor('H-FN-23');
    final joined = pages.join('\n');
    expect(pages, hasLength(42));
    expect(joined.contains('x²+y²=25'), isTrue);
    expect(joined.contains('x=y²'), isTrue);
    expect(joined.contains('함수모형'), isTrue);
    expect(joined.contains('X의 원소'), isTrue);
    expect(joined.contains('선택받'), isTrue);
    expect(joined.contains('정의역'), isTrue);
    expect(joined.contains('공역'), isTrue);
    expect(joined.contains('치역'), isTrue);
    expect(joined.contains('y=1/x'), isTrue);
    expect(joined.contains('y=2'), isTrue);
    expect(joined.contains('x²−y²=1'), isTrue);
    expect(joined.contains('hfn_model_grid'), isTrue);
    expect(
      pages.where((page) => page.trim().startsWith('__DIAGRAM:')).toList(),
      [
        '__DIAGRAM:hfn_model_basic__',
        '__DIAGRAM:hfn_model_grid__',
        '__DIAGRAM:hfn_model_rows__',
        '__DIAGRAM:hfn_model_range__',
        '__DIAGRAM:hfn_vertical_test__',
        '__DIAGRAM:hfn_circle__',
        '__DIAGRAM:hfn_function_graphs__',
        '__DIAGRAM:hfn_nonfunction_graphs__',
      ],
    );
    for (final raw in pages) {
      if (raw.trim().startsWith('__DIAGRAM:')) continue;
      if (TheoryMcPage.looksLike(raw)) continue;
      expect(raw.contains('__DIAGRAM:'), isFalse, reason: raw);
    }
    expect(joined.contains('x²=y 이고 y²=x'), isFalse);
    expect(joined.contains('입력'), isFalse);
    expect(joined.contains('출력'), isFalse);
    expect(joined.contains('H-FN-'), isFalse);
    expect(RegExp(r'습니다|입니다|합니다|세요').hasMatch(joined), isFalse);
    final checks = [
      for (final raw in pages)
        if (TheoryMcPage.looksLike(raw)) TheoryMcPage.tryParse(raw),
    ].whereType<TheoryMcPage>().toList();
    expect(checks, hasLength(24));
    final concepts = checks.take(13).toList();
    expect(concepts.map((mc) => mc.badge).toList(), [
      '개념이해',
      'OX',
      '개념이해',
      '개념이해',
      'OX',
      '개념이해',
      '개념이해',
      'OX',
      '개념이해',
      '개념이해',
      'OX',
      '개념이해',
      '개념이해',
    ]);
    expect(concepts.map((mc) => mc.correctIndex).toList(), [
      2,
      1,
      4,
      0,
      0,
      3,
      1,
      1,
      4,
      0,
      0,
      2,
      1,
    ]);
    for (final mc in checks) {
      expect(mc.options.length, anyOf(2, 5));
      expect(DualPaneText.tryParse(mc.explanation), isNotNull);
    }
    final older = TheoryMcPage.tryParse(
      HighFunctionTheoryPages.pagesFor(
        'H-FN-26',
      ).firstWhere(TheoryMcPage.looksLike),
    );
    expect(older!.options, hasLength(4));
    final level = highFunctionSkillLevels.firstWhere(
      (level) => level.id == 'H-FN-23',
    );
    expect(level.conceptRevised, isTrue);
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

  testWidgets('함수 정의 그림은 칸 안과 스크롤 안에서도 그려진다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 700);
    await tester.binding.setSurfaceSize(const Size(800, 700));
    for (final kind in FunctionDefinitionDiagramKind.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 720,
              height: 560,
              child: FunctionDefinitionDiagram(
                kind: kind,
                compact: kind == FunctionDefinitionDiagramKind.graphChoices,
              ),
            ),
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    }
    for (final id in ['square', 'comp', 'review', 'const', 'inv']) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 720,
              height: 560,
              child: FunctionDefinitionDiagram(
                kind: FunctionDefinitionDiagramKind.linkBoard,
                linkId: id,
              ),
            ),
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 640,
            child: FunctionDefinitionDiagram(
              kind: FunctionDefinitionDiagramKind.modelRows,
            ),
          ),
        ),
      ),
    );
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      const MaterialApp(
        home: SingleChildScrollView(
          child: FunctionDefinitionDiagram(
            kind: FunctionDefinitionDiagramKind.modelBasic,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('원이 있는 쪽은 칸을 누르면 이유를 보여 준다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 700);
    await tester.binding.setSurfaceSize(const Size(900, 700));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FunctionDefinitionDiagram(
            kind: FunctionDefinitionDiagramKind.circle,
          ),
        ),
      ),
    );
    await tester.tap(find.text('1  원  x²+y²=25'));
    await tester.pumpAndSettle();
    expect(find.textContaining('4 또는 −4'), findsOneWidget);
    await tester.tap(find.text('닫기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4  x=1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('세로선 그 자체'), findsOneWidget);
    expect(find.textContaining('함수가 아니야'), findsWidgets);
  });

  test('개념문제는 정답 전에 다음 페이지로 넘기지 않는다', () {
    expect(
      FunctionDefinitionPractice.conceptPageBlocks('개념문제1', null, 1),
      isTrue,
    );
    expect(FunctionDefinitionPractice.conceptPageBlocks('개념문제2', 0, 1), isTrue);
    expect(
      FunctionDefinitionPractice.conceptPageBlocks('개념문제3', 1, 1),
      isFalse,
    );
    expect(
      FunctionDefinitionPractice.conceptPageBlocks('개념이해', null, 0),
      isFalse,
    );
  });

  test('유형은 열하나이고 유형당 10문항, 정답 문장은 문제마다 다른 번호에 있다', () {
    final all = FunctionDefinitionBank.round(count: 110, random: Random(1));
    expect(all, hasLength(110));
    expect(FunctionDefinitionPractice.totalCount, 20);
    for (final type in FunctionDefinitionPractice.types) {
      final items = all.where((p) => p.practiceTypeId == type.id);
      expect(items, hasLength(FunctionDefinitionPractice.perTypeCount), reason: type.labelKo);
    }
    String chosen(MathProblem problem) {
      final line = problem.question
          .split('\n')
          .firstWhere((row) => row.startsWith('${problem.answer}. '));
      return line.substring('${problem.answer}. '.length);
    }

    bool hasStemAnswer(String stemPrefix, String answerText) {
      return all.any((p) {
        if (!p.question.startsWith(stemPrefix)) return false;
        return chosen(p) == answerText;
      });
    }

    expect(
      hasStemAnswer(
        '함수가 되려면 어떤 조건이 있어야 것인가?',
        '정의역의 각 x는 공역의 y를 하나만 골라.',
      ),
      isTrue,
    );
    expect(
      hasStemAnswer(
        'X={1,2,3}, Y={a,b,c}에서 대응 1→a, 2→a, 3→b',
        '함수이다. 각 x에 y가 하나씩 있다.',
      ),
      isTrue,
    );
    expect(
      hasStemAnswer(
        'X={1,2}, Y={3,4,5}, f(1)=3, f(2)=4',
        '치역은 {3,4}이고 공역은 {3,4,5}이다.',
      ),
      isTrue,
    );
    expect(hasStemAnswer('정의역 X={1,2,3,4}', '{2,4,6}'), isTrue);
    expect(
      hasStemAnswer('이 중에서 y가 x의 함수인 식은?', 'y=√(x+1), x≥−1'),
      isTrue,
    );
    expect(hasStemAnswer('정의역이 x≥0인 실수일 때', 'a>0'), isTrue);
    expect(
      hasStemAnswer('다음 관계가 모든 실수에서 함수가 되도록', '2'),
      isTrue,
    );
    expect(
      hasStemAnswer(
        '정의역이 모든 실수일 때 다음 관계가 함수가 아닌 이유는?',
        'x=1에서 함수값이 없다.',
      ) ||
          hasStemAnswer(
            '정의역이 모든 실수일 때 다음 관계가 함수가 아닌 이유는?',
            'x=1에서 함수값이 없어.',
          ),
      isTrue,
    );
    final sketches = all
        .where((p) => p.practiceTypeId == 'graph')
        .map((p) => p.geometryExtras!.labels.first)
        .toSet();
    expect(sketches.length, greaterThanOrEqualTo(5));
    expect(
      all
          .where((p) => p.practiceTypeId == 'graph')
          .every(
            (p) => p.geometryExtras!.kind == GeometryDiagramKind.relationSketch,
          ),
      isTrue,
    );
    final yes = all.where((p) => p.practiceTypeId == 'yesGraph').toList();
    expect(
      yes.map((p) => p.geometryExtras!.labels.first).toSet().length,
      greaterThanOrEqualTo(5),
    );
    expect(hasStemAnswer('f(x)=2x+1일 때 f(3)', '7'), isTrue);
    expect(
      hasStemAnswer(
        '다음 함수모형 중 함수인 것은?',
        '1 > f(1) > 2, 2 > f(2) > 2, 3 > f(3) > 4',
      ),
      isTrue,
    );
    expect(
      hasStemAnswer('함수모형 1 > f(1) > 3, 2 > f(2) > 5', '5'),
      isTrue,
    );
    expect(
      hasStemAnswer(
            '순서쌍 (1,2), (1,5)',
            'x=1에 y=2와 y=5가 함께 있어서 그래.',
          ) ||
          hasStemAnswer(
            '순서쌍 (1,2), (1,5)',
            'x=1에 y=2와 y=5가 함께 있어서 그렇다.',
          ),
      isTrue,
    );
    final graphs = FunctionDefinitionBank.round(
      count: 10,
      typeId: 'graph',
      random: Random(3),
    );
    final graphSlots = [for (final p in graphs) int.parse(p.answer)];
    final gCounts = <int, int>{};
    for (final s in graphSlots) {
      gCounts[s] = (gCounts[s] ?? 0) + 1;
    }
    final gVals = gCounts.values.toList()..sort();
    expect(gVals.last - gVals.first, lessThanOrEqualTo(1));
    var gDoubles = 0;
    for (var i = 1; i < graphSlots.length; i++) {
      if (graphSlots[i] == graphSlots[i - 1]) {
        gDoubles++;
        if (i >= 2) {
          expect(graphSlots[i - 1] == graphSlots[i - 2], isFalse);
        }
      }
    }
    expect(gDoubles, lessThanOrEqualTo(2));
    final choiceLine = RegExp(r'^([1-5])\. (.*)$');
    for (final problem in all) {
      expect(DualPaneText.tryParse(problem.explanation), isNotNull);
      expect(problem.question.contains('1.'), isTrue);
      expect(problem.question.contains('5.'), isTrue);
      final choices = <String>[];
      for (final row in problem.question.split('\n')) {
        final match = choiceLine.firstMatch(row);
        if (match != null) choices.add(match.group(2)!);
      }
      expect(choices, hasLength(5), reason: problem.question);
      expect(choices.toSet(), hasLength(5), reason: problem.question);
      for (final choice in choices) {
        expect(choice.contains('본 설명'), isFalse, reason: choice);
        expect(choice.contains('놓친 설명'), isFalse, reason: choice);
        expect(choice.contains('섞은 설명'), isFalse, reason: choice);
      }
      final correct = choices[int.parse(problem.answer) - 1];
      if (problem.practiceTypeId == 'graph' ||
          problem.practiceTypeId == 'yesGraph') {
        continue;
      }
      final sentence = RegExp(r'[가-힣]');
      bool spoken(String text) => sentence.hasMatch(text) && text.contains(' ');
      if (!spoken(correct)) continue;
      final lengths = choices.where(spoken).map((text) => text.length).toList()
        ..sort();
      if (lengths.length < 2) continue;
      final longest = lengths.last;
      final next = lengths[lengths.length - 2];
      expect(
        correct.length == longest && longest - next >= 8,
        isFalse,
        reason: correct,
      );
    }
    final picked = MathProblemGenerator().generate(
      'H-FN-23',
      30,
      typeId: 'def,names,graph',
    );
    expect(picked, hasLength(30));
    final defined = picked.firstWhere(
      (p) => p.question.startsWith('함수가 되려면 어떤 조건이 있어야 것인가?'),
    );
    expect(
      defined.question
          .split('\n')
          .firstWhere((row) => row.startsWith('${defined.answer}. ')),
      '${defined.answer}. 정의역의 각 x는 공역의 y를 하나만 골라.',
    );
  });

  test('8/10은 그 유형만 남고 9/10은 통과가 유지된다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = FunctionDefinitionProgressStore(prefs);
    final eight = store.merge('H-FN-23', {'def': (correct: 8, total: 10)});
    expect(eight['def']!.passed, isFalse);
    await store.save('H-FN-23', eight);
    final nine = store.merge('H-FN-23', {'def': (correct: 9, total: 10)});
    expect(nine['def']!.passed, isTrue);
    await store.save('H-FN-23', nine);
    final again = store.merge('H-FN-23', {'def': (correct: 8, total: 10)});
    expect(again['def']!.passed, isTrue);
    expect(again['def']!.correct, 8);
    expect(FunctionDefinitionPractice.allPassed(again), isFalse);
    final done = Map<String, FunctionTypeScore>.from(again);
    for (final type in FunctionDefinitionPractice.types) {
      done[type.id] = const FunctionTypeScore(
        correct: 9,
        total: 10,
        passed: true,
      );
    }
    expect(FunctionDefinitionPractice.allPassed(done), isTrue);
  });

  testWidgets('유형 목록에 문항 수가 있고 하나·여러 개·전부를 고른다', (tester) async {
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
                    builder: (_) =>
                        const FunctionDefinitionTypeSheet(scores: {}),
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
    expect(find.textContaining('10개'), findsWidgets);
    expect(find.textContaining('110문항'), findsNothing);
    expect(find.textContaining('고유 문항 약'), findsNothing);
    expect(find.textContaining('아직 없음'), findsWidgets);
    expect(find.text('20문항'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('fn23-count-up')));
    await tester.pumpAndSettle();
    expect(find.text('25문항'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('fn23-count-down')));
    await tester.tap(find.byKey(const ValueKey('fn23-count-down')));
    await tester.pumpAndSettle();
    expect(find.text('15문항'), findsWidgets);
    // reset to default 20 for later start-button checks
    await tester.tap(find.byKey(const ValueKey('fn23-count-up')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fn23-type-def')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fn23-start')));
    await tester.pumpAndSettle();
    expect(picked!.typeIds, ['def']);

    await open();
    await tester.tap(find.byKey(const ValueKey('fn23-type-def')));
    await tester.tap(find.byKey(const ValueKey('fn23-type-graph')));
    await tester.pumpAndSettle();
    expect(find.text('시작 · 20문항'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('fn23-start')));
    await tester.pumpAndSettle();
    expect(picked!.typeIds, ['def', 'graph']);

    await open();
    await tester.tap(find.byKey(const ValueKey('fn23-select-all')));
    await tester.pumpAndSettle();
    expect(find.text('시작 · 20문항'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('fn23-start')));
    await tester.pumpAndSettle();
    expect(
      picked!.typeIds,
      FunctionDefinitionPractice.types.map((t) => t.id).toList(),
    );
  });

  testWidgets('작은 화면에서도 열한 유형을 스크롤해 선택할 수 있다', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    await tester.binding.setSurfaceSize(const Size(800, 600));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: FunctionDefinitionTypeSheet(scores: {})),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('fn23-type-codomain_range_myth')),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.byKey(const ValueKey('fn23-type-codomain_range_myth')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test('숫자 연습은 같은 풀이의 다른 수이고 통과에 들어가지 않는다', () {
    expect(FunctionDefinitionPractice.countsForGate('value'), isTrue);
    expect(FunctionDefinitionPractice.countsForGate('rational'), isTrue);
    expect(FunctionDefinitionPractice.countsForGate('piece'), isTrue);
    expect(FunctionDefinitionPractice.countsForGate('drill:value'), isFalse);
    expect(FunctionDefinitionPractice.countsForGate('def'), isTrue);
    expect(FunctionDefinitionPractice.countsForGate(null), isFalse);
    expect(
      FunctionDefinitionPractice.allPassed({
        'drill:value': const FunctionTypeScore(
          correct: 10,
          total: 10,
          passed: true,
        ),
      }),
      isFalse,
    );

    String chosen(MathProblem problem) {
      final line = problem.question
          .split('\n')
          .firstWhere((row) => row.startsWith('${problem.answer}. '));
      return line.substring('${problem.answer}. '.length);
    }

    String rightOf(MathProblem problem) =>
        DualPaneText.tryParse(problem.explanation)!.right;

    void expectFive(MathProblem problem) {
      final options = [
        for (final line in problem.question.split('\n'))
          if (RegExp(r'^\d+\. ').hasMatch(line))
            line.replaceFirst(RegExp(r'^\d+\. '), ''),
      ];
      expect(options, hasLength(5));
      expect(options.toSet(), hasLength(5));
      expect(problem.question.contains('(답: 번호만 1~5)'), isTrue);
    }

    final linear = FunctionDefinitionDrill.linearValue(3, -2, 4)!;
    expect(linear.answer, '1');
    expect(linear.practiceTypeId, 'drill:value');
    expect(chosen(linear), '${3 * 4 - 2}');
    expect(rightOf(linear), contains('3·4−2=12−2=10'));
    expectFive(linear);

    final plain = FunctionDefinitionDrill.linearValue(2, 0, 1)!;
    expect(chosen(plain), '2');
    expect(rightOf(plain), contains('2·1=2야'));
    expectFive(plain);
    expect(FunctionDefinitionDrill.linearValue(2, 1, 3), isNull);

    final square = FunctionDefinitionDrill.squareValue(-3, 2)!;
    expect(chosen(square), '${(-3) * (-3) - 2}');
    expect(rightOf(square), contains('(−3)²−2=9−2=7'));
    expectFive(square);
    final squarePlain = FunctionDefinitionDrill.squareValue(-1, 0)!;
    expect(chosen(squarePlain), '1');
    expect(rightOf(squarePlain), contains('(−1)²=1이야'));
    expect(FunctionDefinitionDrill.squareValue(-2, 1), isNull);

    final absolute = FunctionDefinitionDrill.absoluteValue(5, 1)!;
    expect(chosen(absolute), '4');
    expect(rightOf(absolute), contains('|−4|=4'));
    expect(rightOf(absolute), contains('−4는'));
    expect(rightOf(absolute), contains('다른 보기'));
    expectFive(absolute);
    final absoluteReady = FunctionDefinitionDrill.absoluteValue(3, 7)!;
    expect(chosen(absoluteReady), '4');
    expect(rightOf(absoluteReady), contains('이미 0 이상'));
    expect(rightOf(absoluteReady).contains('다른 보기'), isFalse);
    expect(FunctionDefinitionDrill.absoluteValue(2, 0), isNull);

    final pole = FunctionDefinitionDrill.simplePole(4)!;
    expect(pole.answer, '2');
    expect(chosen(pole), 'x≠4인 실수');
    expect(rightOf(pole), contains('그래서 정의역은 x≠4인 실수야.'));
    expect(FunctionDefinitionDrill.simplePole(3), isNull);

    final everywhere = FunctionDefinitionDrill.poleOnAllReals(4)!;
    expect(chosen(everywhere), '함수가 아니다. x=4에서 분모가 0이다.');
    expect(rightOf(everywhere), contains('x=4에서 분모가 0이야.'));
    expect(FunctionDefinitionDrill.poleOnAllReals(2), isNull);

    expect(FunctionDefinitionDrill.cancelled(2, -1), isNull);
    final cancelled = FunctionDefinitionDrill.cancelled(3, -1)!;
    expect(cancelled.question, contains('f(x) = (x−3) / ((x−3)(x+1))'));
    expect(chosen(cancelled), 'x≠3, −1');
    expect(rightOf(cancelled), contains('x=3과 x=−1은'));
    expect(rightOf(cancelled), contains('x≠3, −1'));

    expect(FunctionDefinitionDrill.finitePole([3, 1, 2]), isNull);
    final finite = FunctionDefinitionDrill.finitePole([4, 0, 2])!;
    expect(finite.question, contains('X={0,2,4}'));
    expect(chosen(finite), 'a∉{0,2,4}');
    expect(rightOf(finite), contains('a는 {0,2,4}에 들어가면 안 돼.'));

    expect(
      FunctionDefinitionDrill.halfLinePole(edge: 0, atLeast: true),
      isNull,
    );
    final half = FunctionDefinitionDrill.halfLinePole(edge: 2, atLeast: true)!;
    expect(chosen(half), 'a>−2');
    expect(rightOf(half), contains('a=−2이면 그 점이 x=2가 되어'));
    expect(rightOf(half), contains('a>−2'));
    final low = FunctionDefinitionDrill.halfLinePole(edge: -1, atLeast: false)!;
    expect(low.question, contains('x≤−1'));
    expect(chosen(low), 'a<1');
    expect(rightOf(low), contains('a=1이면 그 점이 x=−1이 되어'));

    expect(FunctionDefinitionDrill.overlapEqual(boundary: 1, add: 1), isNull);
    final same = FunctionDefinitionDrill.overlapEqual(boundary: 1, add: 3)!;
    expect(chosen(same), 'x=1에서 두 식 모두 4이므로 함수');
    expect(rightOf(same), contains('1+3=4'));
    expect(rightOf(same), contains('2·1+2=4'));
    final negative = FunctionDefinitionDrill.overlapEqual(
      boundary: -2,
      add: 1,
    )!;
    expect(rightOf(negative), contains('−2+1=−1'));
    expect(rightOf(negative), contains('2·(−2)+3=−1'));

    final differ = FunctionDefinitionDrill.overlapDiffers(boundary: 0, add: 2)!;
    expect(chosen(differ), 'x=0에서 2와 5 두 값');
    expect(rightOf(differ), contains('0+2=2'));
    expect(rightOf(differ), contains('2·0+5=5'));

    expect(FunctionDefinitionDrill.gapAt(1), isNull);
    final gap = FunctionDefinitionDrill.gapAt(2)!;
    expect(chosen(gap), 'x=2에서 함수값이 없다.');
    expect(rightOf(gap), contains('x=2는'));

    expect(FunctionDefinitionDrill.solveBoundary(add: 1, rightAdd: -1), isNull);
    final solved = FunctionDefinitionDrill.solveBoundary(add: 5, rightAdd: 1)!;
    expect(chosen(solved), '${5 - 1}');
    expect(rightOf(solved), contains('a+5와'));
    expect(rightOf(solved), contains('a+5=2a+1'));
    expect(rightOf(solved), contains('a=4야.'));
    expect(rightOf(solved), contains('공통 함수값은 9야.'));

    final round = FunctionDefinitionDrill.round(
      count: 30,
      typeId: 'value,rational,piece',
      random: Random(2),
    );
    expect(round, hasLength(30));
    for (final id in ['value', 'rational', 'piece']) {
      expect(
        round.where((problem) => problem.practiceTypeId == 'drill:$id'),
        hasLength(10),
        reason: id,
      );
    }
    final answers = [
      for (final problem in round) int.parse(problem.answer),
    ];
    for (var i = 1; i < answers.length; i++) {
      expect(answers[i] == answers[i - 1] && i >= 2 && answers[i - 1] == answers[i - 2], isFalse);
    }
    final counts = <int, int>{};
    for (final s in answers) {
      counts[s] = (counts[s] ?? 0) + 1;
    }
    final vals = counts.values.toList()..sort();
    expect(vals.last - vals.first, lessThanOrEqualTo(1));
    final authored = FunctionDefinitionBank.round(
      count: 90,
      random: Random(1),
    ).map((problem) => problem.question.split('\n(답:').first).toSet();
    for (final problem in round) {
      expectFive(problem);
      expect(
        FunctionDefinitionPractice.countsForGate(problem.practiceTypeId),
        isFalse,
      );
      expect(rightOf(problem).trim(), isNotEmpty);
      expect(authored.contains(problem.question.split('\n(답:').first), isFalse);
      expectKoreanParticles('${problem.question}\n${problem.explanation}');
    }

    var rangeNotes = 0;
    for (var seed = 0; seed < 15; seed++) {
      final items = FunctionDefinitionDrill.round(
        count: 12,
        typeId: 'value',
        random: Random(seed),
      );
      expect(items, hasLength(12));
      for (final problem in items) {
        expectKoreanParticles('${problem.question}\n${problem.explanation}');
        for (final line in problem.question.split('\n')) {
          if (!line.contains('치역이 {')) continue;
          rangeNotes++;
          final inside = RegExp(r'\{([^}]+)\}').firstMatch(line)!.group(1)!;
          final parts = inside.split(',');
          expect(parts.toSet(), hasLength(parts.length), reason: line);
        }
      }
    }
    expect(rangeNotes, greaterThan(0));

    final onlyValue = FunctionDefinitionDrill.round(
      count: 10,
      typeId: 'def,value',
      random: Random(1),
    );
    expect(onlyValue, hasLength(10));
    expect(
      onlyValue.every((problem) => problem.practiceTypeId == 'drill:value'),
      isTrue,
    );
  });

  testWidgets('숫자 연습은 함숫값·유리식·구간식만 연다', (tester) async {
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
                    builder: (_) =>
                        const FunctionDefinitionTypeSheet(scores: {}),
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
    await tester.tap(find.byKey(const ValueKey('fn23-type-def')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const ValueKey('fn23-drill')))
          .onPressed,
      isNull,
    );
    expect(find.text('숫자 연습'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('fn23-start')));
    await tester.pumpAndSettle();
    expect(picked!.typeIds, ['def']);

    await open();
    await tester.tap(find.byKey(const ValueKey('fn23-type-value')));
    await tester.pumpAndSettle();
    expect(find.text('숫자 연습 · 10문항'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('fn23-drill')));
    await tester.pumpAndSettle();
    expect(picked!.typeIds, ['drill:value']);

    await open();
    await tester.tap(find.byKey(const ValueKey('fn23-type-rational')));
    await tester.tap(find.byKey(const ValueKey('fn23-type-piece')));
    await tester.tap(find.byKey(const ValueKey('fn23-type-value')));
    await tester.pumpAndSettle();
    expect(find.text('숫자 연습 · 30문항'), findsOneWidget);
    expect(find.text('시작 · 20문항'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('fn23-drill')));
    await tester.pumpAndSettle();
    expect(picked!.typeIds, ['drill:rational', 'drill:piece', 'drill:value']);
  });
}

void expectKoreanParticles(String text) {
  bool batchim(int n) {
    final abs = n.abs();
    if (abs % 10 == 0) return true;
    return const {1, 3, 6, 7, 8}.contains(abs % 10);
  }

  void check(int n, String particle, String sample) {
    final has = batchim(n);
    final ok = switch (particle) {
      '이' || '은' || '과' || '을' => has,
      '가' || '는' || '와' || '를' => !has,
      '로' => n.abs() % 10 != 0 && n.abs() % 10 != 3 && n.abs() % 10 != 6,
      _ => false,
    };
    expect(ok, isTrue, reason: sample);
  }

  final direct = RegExp(r'(−)?(\d+)(이|가|은|는|과|와|을|를|로)(?!고|므로|면|에요)');
  for (final match in direct.allMatches(text)) {
    final n = int.parse(match.group(2)!) * (match.group(1) == null ? 1 : -1);
    check(n, match.group(3)!, match.group(0)!);
  }
  final wrapped = RegExp(r',(−)?(\d+)\)(이|가|은|는|과|와)');
  for (final match in wrapped.allMatches(text)) {
    final n = int.parse(match.group(2)!) * (match.group(1) == null ? 1 : -1);
    check(n, match.group(3)!, match.group(0)!);
  }
}
