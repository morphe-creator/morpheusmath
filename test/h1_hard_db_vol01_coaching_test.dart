import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_equation_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_polynomial_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_study_catalog.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_polynomial.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_study_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_coaching_screen.dart';

void _assertCleanMath(String text, String where) {
  expect(text.contains(''), isFalse, reason: 'Broken KaTeX char in $where');
  expect(text.contains('A^c'), isFalse, reason: 'Raw A^c in $where');
  // No lone √ followed by digit/letter without { }
  expect(
    RegExp(r'√(?![{])').hasMatch(text),
    isFalse,
    reason: 'Lone √ without { } in $where: $text',
  );
}

const _legacyIds = <String, Map<int, List<String>>>{
  'h1-polynomial': {2: ['h1_poly_hd_03','h1_poly_hd_06'], 3: ['h1_poly_hd_01','h1_poly_hd_02','h1_poly_hd_05'], 4: ['h1_poly_hd_04','h1_poly_hd_07']},
  'h1-equation': {2: ['h1_eq_hd_09'], 3: ['h1_eq_hd_08','h1_eq_hd_10','h1_eq_hd_12'], 4: ['h1_eq_hd_11','h1_eq_hd_13'], 5: ['h1_eq_hd_14','h1_eq_hd_15']},
};

void main() {
  group('01권 고1 다항식과 방정식 고난도 DB (15유형) 검증', () {
    test('레지스트리에 h1-polynomial, h1-equation 사다리가 등록되어 있다', () {
      expect(ElemAdvancedRegistry.forUnit('h1-polynomial'), same(h1PolynomialLadder));
      expect(ElemAdvancedRegistry.forUnit('h1-equation'), same(h1EquationLadder));
    });

    test('15개 전체 유형의 변형문제 생성 · 5지선다 · 정답 포함 · 수식 조판 검증', () {
      final ladders = [h1PolynomialLadder, h1EquationLadder];
      var totalTypes = 0;

      for (final ladder in ladders) {
        for (final step in ladder.steps) {
          final plans = ElemAdvancedStudyCatalog.plans(ladder.unitId, step);
          expect(plans, isNotNull, reason: '${ladder.unitId} Lv${step.level.number} plans missing');
          expect(plans!.length, step.typeTitles.length);

          final legacy = _legacyIds[ladder.unitId]![step.level.number]!;
          expect(plans.take(legacy.length).map((plan) => plan.coaching!.typeId), orderedEquals(legacy));
          for (var typeIdx = 0; typeIdx < legacy.length; typeIdx++) {
            totalTypes += 1;
            final plan = plans[typeIdx];
            final slot = plan.slots.first;
            final prompts = <String>{};

            for (var seed = 0; seed < 40; seed++) {
              final item = step.gen(Random(seed), slot);
              final p = item.problem;
              prompts.add(p.prompt);
              final choices = p.choices;
              expect(choices, isNotNull);
              expect(choices!.length, 5, reason: '${ladder.unitId} slot $slot choices != 5');
              expect(choices.toSet().length, 5, reason: '${ladder.unitId} slot $slot duplicate choices');
              expect(choices.contains(p.answer), isTrue, reason: '${ladder.unitId} slot $slot answer not in choices');
              expect(p.explanation.trim().isNotEmpty, isTrue);

              _assertCleanMath(p.prompt, '${ladder.unitId} slot $slot prompt');
              _assertCleanMath(p.answer, '${ladder.unitId} slot $slot answer');
              _assertCleanMath(p.explanation, '${ladder.unitId} slot $slot explanation');
              for (final c in choices) {
                _assertCleanMath(c, '${ladder.unitId} slot $slot choice');
              }
            }
            // 각 유형은 최소 5개의 서로 다른 변형문제를 생성한다
            expect(
              prompts.length,
              greaterThanOrEqualTo(5),
              reason: '${ladder.unitId} Lv${step.level.number} type $typeIdx has < 5 variants',
            );
          }
        }
      }
      expect(totalTypes, 15);
    });

    test('15개 전체 유형의 단계별 유추 코칭 대본 무결성 검증', () {
      final seenIds = <String>{};
      for (final ladder in [h1PolynomialLadder, h1EquationLadder]) {
        for (final step in ladder.steps) {
          final plans = ElemAdvancedStudyCatalog.plans(ladder.unitId, step)!;
          final legacy = _legacyIds[ladder.unitId]![step.level.number]!;
          expect(plans.take(legacy.length).map((plan) => plan.coaching!.typeId), orderedEquals(legacy));
          for (final plan in plans.take(legacy.length)) {
            final coach = plan.coaching;
            expect(coach, isNotNull);
            expect(seenIds.add(coach!.typeId), isTrue, reason: 'Duplicate typeId ${coach.typeId}');
            expect(coach.steps.length, inInclusiveRange(4, 5));
            expect(coach.finalSummary.trim().isNotEmpty, isTrue);
            _assertCleanMath(coach.representativeProblem, '${coach.typeId} problem');
            _assertCleanMath(coach.finalSummary, '${coach.typeId} summary');

            for (var s = 0; s < coach.steps.length; s++) {
              final st = coach.steps[s];
              expect(st.options.length, greaterThanOrEqualTo(2));
              expect(st.correctIndex, inInclusiveRange(0, st.options.length - 1));
              expect(st.keyTakeaway.trim().isNotEmpty, isTrue);
              _assertCleanMath(st.horongPrompt, '${coach.typeId} step $s prompt');
              _assertCleanMath(st.keyTakeaway, '${coach.typeId} step $s takeaway');
              for (final opt in st.options) {
                expect(opt.text.trim().isNotEmpty, isTrue);
                expect(opt.feedback.trim().isNotEmpty, isTrue);
                _assertCleanMath(opt.text, '${coach.typeId} step $s opt');
                _assertCleanMath(opt.feedback, '${coach.typeId} step $s feedback');
              }
            }
          }
        }
      }
      expect(seenIds.length, 15);
    });

    testWidgets('ElemAdvancedStudyScreen 유형 목록 · 설명듣기(유추 코칭) · 문제풀기 흐름 검증', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final step = h1PolynomialLadder.step(3)!;
      final plans = ElemAdvancedStudyCatalog.plans('h1-polynomial', step)!;
      final baseTree = unitH1Polynomial.trees.first;

      await tester.pumpWidget(
        MaterialApp(
          home: ElemAdvancedStudyScreen(
            base: baseTree,
            step: step,
            plans: plans,
            store: null,
            enableSound: false,
            practiceCount: 5,
            levelLabel: '심화 Lv1',
            contentGrade: 10,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 유형 목록과 설명듣기/문제풀기 버튼이 모두 배치되어 있는지 확인
      expect(find.text('설명듣기'), findsNWidgets(3));
      expect(find.text('문제풀기'), findsNWidgets(3));

      // 첫 번째 유형의 '설명듣기' 탭 -> ElemCoachingScreen 진입
      await tester.tap(find.byKey(const ValueKey('elem-advanced-study-guide-0')));
      await tester.pumpAndSettle();
      expect(find.byType(ElemCoachingScreen), findsOneWidget);
      expect(find.text('Step 1 / 4'), findsOneWidget);

      // 오답(함정) 선택지 B를 고르면 피드백이 뜨고 다음 단계 버튼은 비활성화 유지
      await tester.tap(find.byKey(const ValueKey('elem-coaching-option-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-coaching-feedback')), findsOneWidget);
      expect(find.textContaining('함정이 있어요'), findsOneWidget);
      final nextBtnDisabled = tester.widget<FilledButton>(find.byKey(const ValueKey('elem-coaching-next')));
      expect(nextBtnDisabled.onPressed, isNull);

      // 정답 선택지 A를 고르면 활성화되고 4단계 모두 통과해 핵심 전략 정리 + 문제풀기 버튼 도달
      for (var s = 0; s < 4; s++) {
        await tester.tap(find.byKey(const ValueKey('elem-coaching-option-0')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('elem-coaching-next')));
        await tester.pumpAndSettle();
      }

      expect(find.byKey(const ValueKey('elem-coaching-summary')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-coaching-start-practice')), findsOneWidget);
    });
  });
}
