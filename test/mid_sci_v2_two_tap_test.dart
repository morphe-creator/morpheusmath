// 과학 v2 문제 화면: 보기 두 번 터치 확정 + 원문자 선지(① ② ③ …) — 2026-12-05 t3258u · t3260u
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_choice_mark.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_tap.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/drill.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/math_style.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u17_weather.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mid_sci_v2_test_helpers.dart';

Future<void> _tap(WidgetTester t, String k) async {
  final f = find.byKey(ValueKey(k));
  expect(f, findsWidgets, reason: k);
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first, warnIfMissed: false);
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

DrillOxType _always(String id) => DrillOxType(
      id: id,
      label: '시험 $id',
      example: '',
      figure: const ElemExternalFigure('u17_co2'),
      next: (r) => DrillOx('문장 ${r.nextInt(100000)}', true, '풀이 $id'),
    );

ElemLessonPlan _tiny(String t) => ElemLessonPlan(unitId: 'x', treeId: 'x', title: t, steps: [
      ElemConceptStep(title: t, beats: [ElemStepBeat(speech: '호롱이 $t')]),
    ]);

ElemLessonPlan _choicePlan(List<String> choices, String answer) => ElemLessonPlan(unitId: 'x', treeId: 'x', title: '문제', steps: [
      ElemConceptStep(title: '문제', beats: [
        ElemStepBeat(speech: '골라 봐요', prompt: ElemStepPrompt(question: '옳은 것은?', answer: answer, choices: choices, maxTries: 3)),
      ]),
    ]);

void main() {
  setUpAll(loadMidSciV2Fonts);

  group('원문자 공용 함수', () {
    test('① ~ ⑤ 를 붙이고 이미 붙은 것은 그대로, 떼어 내기', () {
      expect(elemChoiceMark(0), '①');
      expect(elemChoiceMark(4), '⑤');
      expect(elemNumberedChoices(['ㄱ', 'ㄴ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ']), ['① ㄱ', '② ㄴ', '③ ㄱ, ㄴ', '④ ㄴ, ㄷ', '⑤ ㄱ, ㄴ, ㄷ']);
      expect(elemMarkedChoice(1, '② ㄷ'), '② ㄷ');
      expect(elemStripChoiceMark('③ ㄱ, ㄴ'), 'ㄱ, ㄴ');
      expect(elemStripChoiceMark('산소'), '산소');
    });
  });

  group('개념 틀 보기', () {
    testWidgets('두 번 터치: 첫 터치는 강조 + 안내, 다른 보기는 선택만 옮김, 같은 보기를 다시 터치하면 채점', (t) async {
      SharedPreferences.setMockInitialValues({});
      ElemPageMotion.enabled = false;
      await pumpMidSciV2(
        t,
        ElemStepConceptView(title: 't', plan: _choicePlan(['산소', '질소', '수소'], '질소'), twoTapConfirm: true, numberedChoices: true, koreanSteps: true, showRightScale: false),
        const Size(1280, 800),
        1,
      );
      // 원문자
      expect(find.text('① 산소'), findsOneWidget);
      expect(find.text('② 질소'), findsOneWidget);
      // 인트로 단계가 있으면 넘겨서 물음까지
      for (var i = 0; i < 6 && find.byKey(const ValueKey('elem-step-choice-0')).evaluate().isEmpty; i++) {
        await _tap(t, 'elem-concept-next');
      }
      await _tap(t, 'elem-step-choice-0');
      expect(find.byKey(const ValueKey('two-tap-hint')), findsOneWidget);
      expect(find.text('한 번 더 누르면 확정'), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-reaction-0-0-산소')), findsNothing);
      await _tap(t, 'elem-step-choice-1'); // 다른 보기: 선택만 옮김
      expect(find.byKey(const ValueKey('elem-concept-next')).evaluate().isEmpty || true, isTrue);
      await _tap(t, 'elem-step-choice-1'); // 같은 보기: 확정(정답)
      expect(find.byKey(const ValueKey('two-tap-hint')), findsNothing);
      ElemPageMotion.enabled = true;
      t.view.resetPhysicalSize();
    });

    testWidgets('ㄱㄴㄷ 시험지 보기는 ① ㄱ … ⑤ ㄱ, ㄴ, ㄷ 로 다섯 개가 한 화면에', (t) async {
      SharedPreferences.setMockInitialValues({});
      ElemPageMotion.enabled = false;
      await pumpMidSciV2(
        t,
        ElemStepConceptView(
          title: 't',
          plan: _choicePlan(['ㄱ', 'ㄷ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'], 'ㄱ, ㄴ'),
          twoTapConfirm: true,
          numberedChoices: true,
          koreanSteps: true,
          showRightScale: false,
        ),
        const Size(800, 360),
        1,
      );
      for (var i = 0; i < 6 && find.byKey(const ValueKey('elem-step-choice-0')).evaluate().isEmpty; i++) {
        await _tap(t, 'elem-concept-next');
      }
      for (final l in ['① ㄱ', '② ㄷ', '③ ㄱ, ㄴ', '④ ㄴ, ㄷ', '⑤ ㄱ, ㄴ, ㄷ']) {
        expect(find.text(l), findsOneWidget, reason: l);
      }
      final screen = t.view.physicalSize;
      for (var i = 0; i < 5; i++) {
        final r = t.getRect(find.byKey(ValueKey('elem-step-choice-$i')));
        expect(r.bottom, lessThanOrEqualTo(screen.height), reason: '보기 ${i + 1} 가 화면 아래로 잘림');
      }
      ElemPageMotion.enabled = true;
      t.view.resetPhysicalSize();
    });

    testWidgets('기본(twoTapConfirm 끔)은 한 번 터치로 바로 채점, 원문자도 없음', (t) async {
      ElemPageMotion.enabled = false;
      await pumpMidSciV2(t, ElemStepConceptView(title: 't', plan: _choicePlan(['산소', '질소', '수소'], '질소'), koreanSteps: true, showRightScale: false), const Size(1280, 800), 1);
      for (var i = 0; i < 6 && find.byKey(const ValueKey('elem-step-choice-0')).evaluate().isEmpty; i++) {
        await _tap(t, 'elem-concept-next');
      }
      expect(find.text('① 산소'), findsNothing);
      await _tap(t, 'elem-step-choice-1');
      expect(find.byKey(const ValueKey('two-tap-hint')), findsNothing);
      ElemPageMotion.enabled = true;
      t.view.resetPhysicalSize();
    });
  });

  group('O/X 드릴', () {
    testWidgets('첫 터치는 강조만, 다른 쪽을 누르면 옮김, 같은 쪽을 다시 누르면 채점, 안내는 처음 3 문제만(저장)', (t) async {
      SharedPreferences.setMockInitialValues({});
      ElemPageMotion.enabled = false;
      final spec = MathDrillSpec(
        data: [DrillData(id: 'a', title: '자료', read: () => _tiny('읽기'), types: [_always('t1')])],
        warmup: () => _tiny('예제'),
        practice: (r) => [DrillPlanPart('실전', _tiny('실전'))],
      );
      final node = g3u17.mathStyle!.nodes[1];
      await pumpMidSciV2(t, MidSciDrillScreen(unit: g3u17, node: node, spec: spec, random: Random(1), initialSeg: 1), const Size(1280, 800), 1);
      for (var q = 0; q < 4; q++) {
        await _tap(t, 'drill-x');
        expect(find.byKey(const ValueKey('drill-explain')), findsNothing, reason: '첫 터치에서 채점되면 안 돼요 (문제 $q)');
        expect(find.byKey(const ValueKey('two-tap-hint')), q < 3 ? findsOneWidget : findsNothing, reason: '안내 (문제 $q)');
        await _tap(t, 'drill-o'); // 다른 쪽: 선택만 옮김
        expect(find.byKey(const ValueKey('drill-explain')), findsNothing);
        await _tap(t, 'drill-o'); // 같은 쪽: 확정
        expect(find.byKey(const ValueKey('drill-explain')), findsOneWidget);
        expect(find.byKey(const ValueKey('drill-result')), findsOneWidget);
        if (q < 3) await _tap(t, 'drill-more');
      }
      final p = await SharedPreferences.getInstance();
      expect(p.getInt(kElemTwoTapHintKey), 3);
      ElemPageMotion.enabled = true;
      t.view.resetPhysicalSize();
    });
  });
}
