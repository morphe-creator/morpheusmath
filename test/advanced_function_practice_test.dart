import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/advanced/function/advanced_function_units.dart';
import 'package:morpheusmath/features/math_training/data/function_definition_progress.dart';
import 'package:morpheusmath/features/math_training/data/high_function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/function_definition_type_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _typeIds = <String, List<String>>{
  'H-FN-23-1': ['adv_piece_fn', 'adv_dom_range_coeff', 'adv_cond_fn_count', 'adv_disc_still_fn', 'adv_boundary_include'],
  'H-FN-24-1': ['adv_oto_boundary', 'adv_oto_coeff_range', 'adv_oto_abs_finite', 'adv_oto_finite_count', 'adv_oto_eq_break'],
  'H-FN-24-2': ['adv_oto_restrict', 'adv_oto_quad_line', 'adv_oto_disjoint', 'adv_oto_half_axis', 'adv_oto_gap_ok'],
  'H-FN-25-1': ['adv_bij_judge', 'adv_bij_const_R', 'adv_bij_interval', 'adv_bij_boundary_owner', 'adv_bij_two_piece_const'],
  'H-FN-25-2': ['adv_bij_quad_ends', 'adv_bij_letter_dom', 'adv_bij_quad_line', 'adv_bij_half_line', 'adv_bij_convex'],
  'H-FN-27-1': ['adv_ci_coeff', 'adv_ci_compose', 'adv_ci_count_intersect', 'adv_ci_rational_const', 'adv_ci_comp_id'],
  'H-FN-28-1': ['adv_comp_table_graph', 'adv_comp_piece_coeff', 'adv_comp_eq_count', 'adv_comp_fn', 'adv_comp_graph_read'],
  'H-FN-29-1': ['adv_inv_exists', 'adv_inv_yx_meet', 'adv_inv_compose', 'adv_inv_self', 'adv_inv_meet_area'],
  'H-FN-53': ['exam_comp_inv', 'exam_oto_count', 'exam_graph_yx', 'exam_multi_cond', 'exam_inv_comp_val'],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('칸마다 유형 목록과 숫자 연습 없음, 통과 판정', () {
    for (final e in _typeIds.entries) {
      final u = AdvancedFunctionUnits.byLevel(e.key)!;
      expect(u.types.map((t) => t.id).toList(), e.value, reason: e.key);
      expect(AdvUnit.drillSourceIds, isEmpty);
      expect(u.totalCount, 50);
      expect(u.parseTypeIds('${e.value.first},x,${e.value.first}, ${e.value.last}'), [e.value.first, e.value.last]);
      expect(u.parseTypeIds(null), isEmpty);
      expect(u.countsForGate(e.value.first), isTrue);
      expect(u.countsForGate('drill:meaning'), isFalse);
      expect(u.countsForGate(null), isFalse);
      expect(u.roundPassed(8, 10), isFalse);
      expect(u.roundPassed(9, 10), isTrue);
      expect(u.roundPassed(9, 9), isFalse);
    }
    expect(AdvancedFunctionUnits.has('H-FN-29'), isFalse);
    expect(AdvancedFunctionUnits.levelIds, _typeIds.keys.toList());
  });

  test('통과 기록은 유형별로 쌓이고 모든 유형 통과 때만 allPassed', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = FunctionDefinitionProgressStore(prefs);
    final u = AdvancedFunctionUnits.byLevel('H-FN-29-1')!;
    final first = _typeIds['H-FN-29-1']!.first;
    final eight = store.merge('H-FN-29-1', {first: (correct: 8, total: 10)});
    expect(eight[first]!.passed, isFalse);
    await store.save('H-FN-29-1', eight);
    final nine = store.merge('H-FN-29-1', {first: (correct: 9, total: 10)});
    expect(nine[first]!.passed, isTrue);
    await store.save('H-FN-29-1', nine);
    final again = store.merge('H-FN-29-1', {first: (correct: 8, total: 10)});
    expect(again[first]!.passed, isTrue);
    expect(u.allPassed(again), isFalse);
  });

  test('Word 고정 문항 스냅샷: 정답이 Word와 같다', () {
    final u = AdvancedFunctionUnits.byLevel('H-FN-29-1')!;
    final b4 = u.fixed.firstWhere((f) => f.stem.startsWith('정수 a, b에 대하여 f(x)=ax+b (x<2)'));
    expect(b4.options[b4.answer - 1], '10');
    final u53 = AdvancedFunctionUnits.byLevel('H-FN-53')!;
    final b12 = u53.fixed.firstWhere((f) => f.stem.contains('삼각형 OPQ의 넓이'));
    expect(b12.options[b12.answer - 1], '8');
    final b4b = u53.fixed.firstWhere((f) => f.stem.startsWith('f(x)=x²−2x+3 (x≥1)과 일차함수'));
    expect(b4b.options[b4b.answer - 1], '−9');
    for (final unit in AdvancedFunctionUnits.all) {
      for (final f in unit.fixed) {
        expect(f.options, hasLength(5), reason: f.stem);
        expect(f.options.toSet(), hasLength(5), reason: f.stem);
      }
    }
  });

  test('여러 회차: 문어체 5지선다, 해설은 반말, 조사', () {
    for (final unit in AdvancedFunctionUnits.all) {
      for (var seed = 1; seed <= 4; seed++) {
        final all = unit.round(count: 40, random: Random(seed));
        final stems = <String>{};
        for (final problem in all) {
          final stem = problem.question.split('\n1.').first;
          expect(stems.add(stem), isTrue, reason: stem);
          expect(RegExp(r'습니다|입니다|합니다|세요|해요').hasMatch(problem.question), isFalse, reason: stem);
          final pane = DualPaneText.tryParse(problem.explanation);
          expect(pane, isNotNull, reason: stem);
          expect(RegExp(r'(야|어|아|해|돼)\.').hasMatch(pane!.right), isTrue, reason: stem);
          expectKoreanParticles('${problem.question}\n${problem.explanation}');
        }
      }
    }
  });

  test('생성기와 MathProblemGenerator는 심화 은행을 섞지 않고 그대로 쓴다', () {
    for (final e in _typeIds.entries) {
      final raw = HighFunctionProblemGenerator(random: Random(3)).generate(e.key, 30);
      expect(raw, hasLength(30), reason: e.key);
      expect(raw.map((p) => p.practiceTypeId).toSet(), e.value.toSet(), reason: e.key);
      final one = MathProblemGenerator().generate(e.key, 10, typeId: e.value.first);
      expect(one, hasLength(10));
      for (final p in one) {
        expect(p.practiceTypeId, e.value.first);
      }
    }
  });

  testWidgets('유형 목록: 숫자 연습 줄이 없고 10~40문항 안내', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 1600);
    await tester.binding.setSurfaceSize(const Size(1400, 1600));
    final u = AdvancedFunctionUnits.byLevel('H-FN-29-1')!;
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
                    types: u.types,
                    drillSourceIds: AdvUnit.drillSourceIds,
                    groupLabel: u.groupLabel,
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
    expect(find.textContaining('10문항부터 40문항까지'), findsOneWidget);
    expect(find.text('숫자 연습'), findsNothing);
    for (final type in u.types) {
      expect(find.byKey(ValueKey('fn23-type-${type.id}')), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('fn23-select-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fn23-start')));
    await tester.pumpAndSettle();
    expect(picked!.typeIds, _typeIds['H-FN-29-1']);
  });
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

  final direct = RegExp(r'(−)?(\d+)(이|가|은|는|과|와|을|를|로)(?!고|므로|면|에요|지|다)');
  for (final match in direct.allMatches(text)) {
    final n = int.parse(match.group(2)!) * (match.group(1) == null ? 1 : -1);
    check(n, match.group(3)!, match.group(0)!, match.start);
  }
}
