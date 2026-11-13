import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/correspondence_bank.dart';
import 'package:morpheusmath/features/math_training/data/correspondence_drill.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_progress.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_function_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/correspondence_practice.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_definition_type_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const banned = '단사|전사|전단사|onto|대응 기계|입력|출력|수평선|도함수|상자의 말|⊆';

  test('함수3 개념 쪽은 Word 동기화 뒤의 여덟 유형 안내를 따른다', () {
    final pages = HighFunctionTheoryPages.pagesFor('H-FN-25');
    final joined = pages.join('\n');
    expect(pages, isNotEmpty);
    expect(joined.contains('hfn_link_bij'), isTrue);
    expect(joined.contains('8개 유형'), isTrue);
    expect(joined.contains('80문항'), isTrue);
    expect(joined.contains('9개 이상'), isTrue);
    expect(joined.contains('f⁻¹'), isFalse);
    expect(RegExp(r'습니다|입니다|합니다|세요').hasMatch(joined), isFalse);
    expect(RegExp(banned).hasMatch(joined), isFalse);
    expectKoreanParticles(joined);
    final checks = [
      for (final raw in pages)
        if (TheoryMcPage.looksLike(raw)) TheoryMcPage.tryParse(raw),
    ].whereType<TheoryMcPage>().toList();
    expect(checks, isNotEmpty);
    for (final mc in checks) {
      expect(mc.options.length, anyOf(2, 5));
      expect(mc.options.toSet(), hasLength(mc.options.length));
      expect(DualPaneText.tryParse(mc.explanation), isNotNull);
    }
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

  test('여덟 유형 80문항이고 발문·보기는 문어체이며 해설은 반말이다', () {
    final all = CorrespondenceBank.round(count: 80, random: Random(1));
    expect(all, hasLength(80));
    expect(CorrespondencePractice.totalCount, 80);
    expect(CorrespondencePractice.drillSourceIds, [
      'meaning',
      'arrow',
      'range',
      'expr',
      'codomain',
      'count',
    ]);
    final stems = <String>{};
    for (final type in CorrespondencePractice.types) {
      final items = all.where((p) => p.practiceTypeId == type.id);
      expect(items, hasLength(10), reason: type.labelKo);
    }
    for (final problem in all) {
      final stem = problem.question.split('\n1.').first;
      expect(stems.add(stem), isTrue, reason: stem);
      final options = [
        for (final line in problem.question.split('\n'))
          if (RegExp(r'^\d+\. ').hasMatch(line))
            line.replaceFirst(RegExp(r'^\d+\. '), ''),
      ];
      expect(options, hasLength(5));
      expect(options.toSet(), hasLength(5));
      expect(options.where((o) => o == chosen(problem)), hasLength(1));
      expect(problem.question.contains('(답:'), isFalse);
      expect(problem.horizontalLayout, isTrue);
      expect(problem.multipleChoiceGridLayout, isTrue);
      final pane = DualPaneText.tryParse(problem.explanation);
      expect(pane, isNotNull);
      expect(pane!.right.contains('<<<LEFT>>>'), isFalse);
      expect(RegExp(r'(야|어|아|해|돼)\.').hasMatch(pane.right), isTrue);
      final text = '${problem.question}\n${problem.explanation}';
      expect(RegExp(banned).hasMatch(text), isFalse, reason: stem);
      expect(text.contains('역함수'), isFalse, reason: stem);
      expect(text.contains('항등함수'), isFalse, reason: stem);
      expect(text.contains('상수함수'), isFalse, reason: stem);
      expect(text.contains('f⁻¹'), isFalse, reason: stem);
      expectKoreanParticles(text);
    }
    final fixed = CorrespondenceBank.fixedPoolForAudit();
    expect(
      chosen(fixed.firstWhere((p) => p.question.startsWith('일대일대응의 뜻으로 옳은'))),
      '일대일함수이고 치역이 공역과 같다',
    );
    expect(
      chosen(
        fixed.firstWhere(
          (p) => p.question.startsWith('f(x)=x+1의 정의역이 {x|0≤x≤2}, 공역이'),
        ),
      ),
      '치역은 {y|1≤y≤3}이고 공역과 다르다',
    );
    expect(
      chosen(
        fixed.firstWhere(
          (p) => p.question.startsWith('f(x)=2x−1의 정의역이 {x|1≤x≤3}이고 공역이 실수'),
        ),
      ),
      '{y|1≤y≤5}',
    );
    expect(fixed.where((p) => p.geometryExtras != null), hasLength(2));
  });
  test('8/10은 통과가 아니고 여덟 유형 통과 기록을 센다', () async {
    expect(CorrespondencePractice.roundPassed(8, 10), isFalse);
    expect(CorrespondencePractice.roundPassed(9, 10), isTrue);
    expect(CorrespondencePractice.roundPassed(9, 9), isFalse);
    expect(CorrespondencePractice.countsForGate('meaning'), isTrue);
    expect(CorrespondencePractice.countsForGate('expr'), isTrue);
    expect(CorrespondencePractice.countsForGate('hline'), isFalse);
    expect(CorrespondencePractice.countsForGate('def'), isFalse);
    expect(CorrespondencePractice.countsForGate('drill:meaning'), isFalse);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = FunctionDefinitionProgressStore(prefs);
    final eight = store.merge('H-FN-25', {'meaning': (correct: 8, total: 10)});
    expect(eight['meaning']!.passed, isFalse);
    await store.save('H-FN-25', eight);
    final nine = store.merge('H-FN-25', {'meaning': (correct: 9, total: 10)});
    expect(nine['meaning']!.passed, isTrue);
    await store.save('H-FN-25', nine);
    final again = store.merge('H-FN-25', {'meaning': (correct: 8, total: 10)});
    expect(again['meaning']!.passed, isTrue);
    expect(again['meaning']!.correct, 8);
    expect(CorrespondencePractice.allPassed(again), isFalse);
    expect(store.read('H-FN-24'), isEmpty);
    expect(store.read('H-FN-23'), isEmpty);

    final done = {
      for (final type in CorrespondencePractice.types)
        type.id: const FunctionTypeScore(correct: 9, total: 10, passed: true),
    };
    expect(CorrespondencePractice.allPassed(done), isTrue);
    done.remove('count');
    expect(CorrespondencePractice.allPassed(done), isFalse);
  });

  test('생성기는 함수3 은행을 한 번만 섞고 옛 일대일대응 문장을 쓰지 않는다', () {
    final raw = HighFunctionProblemGenerator(
      random: Random(3),
    ).generate('H-FN-25', 80);
    expect(raw, hasLength(80));
    expect(raw.map((p) => p.practiceTypeId).toSet(), {
      'meaning',
      'arrow',
      'range',
      'expr',
      'codomain',
      'count',
      'bij_range_eq',
      'bij_shrink_codomain',
    });
    final viaMath = MathProblemGenerator().generate(
      'H-FN-25',
      10,
      typeId: 'expr',
    );
    expect(viaMath, hasLength(10));
    for (final problem in viaMath) {
      expect(problem.practiceTypeId, 'expr');
      expect(problem.explanation.contains('【쉽게 따라하기】'), isFalse);
      expect(problem.explanation.contains('[적용공식]'), isFalse);
      expect(problem.explanation.contains('서로 다른 두 입력'), isFalse);
      expect(problem.explanation.contains('f⁻¹'), isFalse);
    }
  });

  test('숫자 연습은 같은 판정의 다른 수이고 통과에 들어가지 않는다', () {
    expect(CorrespondenceDrill.filledPair(1, 2, 4, 5), isNull);
    expect(CorrespondenceDrill.linearBijection(2, 1), isNull);
    expect(CorrespondenceDrill.constantNot(4), isNull);
    expect(CorrespondenceDrill.arrowNotFunction(1, 2, 5, 2, 5), isNull);

    final pair = CorrespondenceDrill.filledPair(2, 6, 3, 8)!;
    expect(chosen(pair), '일대일대응이다. 치역이 {3,8}이다');
    expect(pair.explanation.contains('f(2)=3'), isTrue);
    expect(pair.explanation.contains('f(6)=8'), isTrue);
    expect(pair.practiceTypeId, 'drill:meaning');

    final hole = CorrespondenceDrill.missingValue(2, 4, 1, 7, 9)!;
    expect(chosen(hole), '일대일함수이지만 일대일대응은 아니다. 9가 치역에 없다');
    expect(hole.explanation.contains('9는 함숫값으로 나오지 않아'), isTrue);

    final split = CorrespondenceDrill.arrowNotFunction(4, 1, 6, 8, 3)!;
    expect(chosen(split), '함수가 아니다. x=4의 값이 둘이다');
    expect(split.question.contains('함수이지만 일대일대응은 아니다'), isTrue);

    final line = CorrespondenceDrill.linearBijection(3, -2)!;
    expect(chosen(line), '일대일대응이다. 치역이 실수 전체이다');
    expect(line.explanation.contains('f(1)=1'), isTrue);
    expect(line.explanation.contains('f(2)=4'), isTrue);
    expect(line.question.contains('항등함수'), isFalse);
    expect(line.question.contains('역함수'), isFalse);

    final steady = CorrespondenceDrill.constantNot(7)!;
    expect(chosen(steady), '함수이지만 일대일대응은 아니다. 치역은 {7}이다');
    expect(steady.explanation.contains('상수함수'), isFalse);
    expect(steady.question.contains('함수가 아니다. 상수이다'), isTrue);

    final cut = CorrespondenceDrill.shiftedSquare(2)!;
    expect(chosen(cut).contains('1은 정의역에 없고'), isTrue);
    expect(cut.practiceTypeId, 'drill:codomain');

    final count = CorrespondenceDrill.countHole(2, 5)!;
    expect(chosen(count), '일대일대응이 될 수 없다. 공역의 하나가 반드시 빠진다');
    expect(count.explanation.contains('많아야 2개야'), isTrue);

    for (final type in CorrespondencePractice.drillSourceIds) {
      final items = CorrespondenceDrill.round(
        count: 10,
        typeId: type,
        random: Random(11),
      );
      expect(items, hasLength(10), reason: type);
      final answers = items.map((p) => p.answer).toList();
      for (final slot in ['1', '2', '3', '4', '5']) {
        expect(answers.where((a) => a == slot), hasLength(2), reason: '$answers');
      }
      for (var i = 2; i < answers.length; i++) {
        expect(answers[i] == answers[i - 1] && answers[i] == answers[i - 2], isFalse);
      }
      for (final problem in items) {
        expect(problem.practiceTypeId, 'drill:$type');
        expect(problem.geometryExtras, isNull);
        expect(
          CorrespondencePractice.countsForGate(problem.practiceTypeId),
          isFalse,
        );
        final text = '${problem.question}\n${problem.explanation}';
        expect(RegExp(banned).hasMatch(text), isFalse, reason: text);
        expect(text.contains('역함수'), isFalse, reason: text);
        expect(text.contains('항등함수'), isFalse, reason: text);
        expect(text.contains('상수함수'), isFalse, reason: text);
        expect(text.contains('f⁻¹'), isFalse, reason: text);
        expectKoreanParticles(text);
        final pane = DualPaneText.tryParse(problem.explanation);
        expect(pane, isNotNull);
        expect(
          RegExp(r'(야|어|아|해|돼)\.').hasMatch(pane!.right),
          isTrue,
        );
      }
    }
  });

  testWidgets('함수3 유형 목록은 여덟 유형이고 숫자 연습은 통과에 넣지 않는다', (tester) async {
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
                      types: CorrespondencePractice.types,
                      drillSourceIds: CorrespondencePractice.drillSourceIds,
                      groupLabel: '여덟 유형',
                      drillNote: ' 숫자 연습은 기존 여섯 유형의 수를 바꾼 문제이고 통과 기록에는 들어가지 않아.',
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
    for (final type in CorrespondencePractice.types) {
      expect(find.byKey(ValueKey('fn23-type-${type.id}')), findsOneWidget);
    }
    expect(find.textContaining('통과 기록에는 들어가지 않아.'), findsOneWidget);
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
      CorrespondencePractice.types.map((type) => type.id).toList(),
    );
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
