import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/review_function_bank.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_progress.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/review_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_definition_type_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const typeIds = <String>['rev_judge_view', 'rev_comp_inv', 'rev_cond_count', 'rev_inv_of_comp', 'rev_unknown', 'rev_meet_yx'];

  test('30 유형 목록과 숫자 연습 없음', () {
    expect(ReviewFunctionPractice.levelId, 'H-FN-30');
    expect(ReviewFunctionPractice.types.map((t) => t.id).toList(), typeIds);
    expect(ReviewFunctionPractice.drillSourceIds, isEmpty);
    expect(ReviewFunctionPractice.totalCount, 6 * 10);
    expect(ReviewFunctionPractice.parseTypeIds('rev_judge_view,x,rev_judge_view, rev_meet_yx'), ['rev_judge_view', 'rev_meet_yx']);
    expect(ReviewFunctionPractice.parseTypeIds(null), isEmpty);
    expect(ReviewFunctionPractice.countsForGate('rev_judge_view'), isTrue);
    expect(ReviewFunctionPractice.countsForGate('drill:meaning'), isFalse);
    expect(ReviewFunctionPractice.roundPassed(8, 10), isFalse);
    expect(ReviewFunctionPractice.roundPassed(9, 10), isTrue);
    expect(ReviewFunctionPractice.roundPassed(9, 9), isFalse);
  });

  test('통과 기록은 유형별로 쌓이고 모든 유형 통과 때만 allPassed', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = FunctionDefinitionProgressStore(prefs);
    final eight = store.merge('H-FN-30', {'rev_judge_view': (correct: 8, total: 10)});
    expect(eight['rev_judge_view']!.passed, isFalse);
    await store.save('H-FN-30', eight);
    final nine = store.merge('H-FN-30', {'rev_judge_view': (correct: 9, total: 10)});
    expect(nine['rev_judge_view']!.passed, isTrue);
    await store.save('H-FN-30', nine);
    final again = store.merge('H-FN-30', {'rev_judge_view': (correct: 8, total: 10)});
    expect(again['rev_judge_view']!.passed, isTrue);
    expect(ReviewFunctionPractice.allPassed(again), isFalse);
    final done = {
      for (final id in typeIds)
        id: const FunctionTypeScore(correct: 9, total: 10, passed: true),
    };
    expect(ReviewFunctionPractice.allPassed(done), isTrue);
    done.remove('rev_meet_yx');
    expect(ReviewFunctionPractice.allPassed(done), isFalse);
  });

  test('Word 고정 문항 스냅샷', () {
    final fixed = ReviewFunctionBank.fixedPoolForAudit();
    for (final id in typeIds) {
      expect(fixed.where((p) => p.practiceTypeId == id).length, greaterThanOrEqualTo(1), reason: id);
    }
    final first = fixed.firstWhere((p) => p.question.startsWith('다음 설명 중 옳지 않은 것만을 있는 대로 고른 것은?'));
    expect(chosen(first), 'ㄴ');
  });

  test('여러 회차: 문어체 5지선다, 해설은 반말, 조사, 금지어', () {
    for (var seed = 1; seed <= 6; seed++) {
      final all = ReviewFunctionBank.round(count: 6 * 10, random: Random(seed));
      final stems = <String>{};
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
        expect(problem.question.contains('(답:'), isFalse);
        final pane = DualPaneText.tryParse(problem.explanation);
        expect(pane, isNotNull);
        expect(RegExp(r'(야|어|아|해|돼)\.').hasMatch(pane!.right), isTrue);
        final text = '${problem.question}\n${problem.explanation}';
        expect(RegExp(r'습니다|입니다|합니다|세요|해요').hasMatch(problem.question), isFalse, reason: stem);
        expectKoreanParticles(text);
      }
    }
  });

  test('생성기와 MathProblemGenerator는 새 은행을 섞지 않고 그대로 쓴다', () {
    final raw = HighFunctionProblemGenerator(random: Random(3)).generate('H-FN-30', 30);
    expect(raw, hasLength(30));
    expect(raw.map((p) => p.practiceTypeId).toSet(), typeIds.toSet());
    final one = MathProblemGenerator().generate('H-FN-30', 10, typeId: 'rev_judge_view');
    expect(one, hasLength(10));
    for (final p in one) {
      expect(p.practiceTypeId, 'rev_judge_view');
    }
  });

  testWidgets('유형 목록: 숫자 연습 줄이 없고 10~40문항 안내', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 1600);
    await tester.binding.setSurfaceSize(const Size(1400, 1600));
    FunctionTypeSelection? picked;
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
                    types: ReviewFunctionPractice.types,
                    drillSourceIds: ReviewFunctionPractice.drillSourceIds,
                    groupLabel: '여섯 유형',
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
    expect(find.textContaining('10문항부터 40문항까지'), findsOneWidget);
    expect(find.text('숫자 연습'), findsNothing);
    for (final type in ReviewFunctionPractice.types) {
      expect(find.byKey(ValueKey('fn23-type-${type.id}')), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('fn23-select-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fn23-start')));
    await tester.pumpAndSettle();
    expect(picked!.typeIds, typeIds);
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
}