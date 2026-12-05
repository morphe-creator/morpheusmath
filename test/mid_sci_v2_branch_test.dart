// 「알아요 / 잘 모르겠어요」 갈림 — g3u17 1차시 Step 3 반사 · 흡수 (2026-12-05)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/branch.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/math_nodes.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u17_weather.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u17_math/g3u17_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u17_math/g3u17_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u17_math/g3u17_sources.g.dart';

import 'mid_sci_v2_test_helpers.dart';

const _id = 'u17_reflect';

Future<void> _p(WidgetTester t, [int n = 4]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first, warnIfMissed: false);
  await _p(t);
}

void main() {
  final l1 = g3u17Plan(kG3u17Lesson1);
  final si = l1.steps.indexWhere((s) => s.title.startsWith('복사 평형'));
  final step = l1.steps[si];
  int beatOf(String fig) => step.beats.indexWhere((b) => b.figure is ElemExternalFigure && (b.figure! as ElemExternalFigure).name == fig);

  setUp(midSciBranchPicks.clear);

  group('원고', () {
    test('Step 3: 갈림 물음 → (바로 다음) 지구 에너지 100 그림 · 두 길 모두 읽히는 대사', () {
      final br = beatOf('msci_branch');
      final bu = beatOf('u17_budget');
      expect(br, greaterThan(0));
      expect(bu, br + 1, reason: '「알아요」 → 다음이 바로 에너지 그림');
      expect(step.beats[br].speech, contains('햇빛이 반사된다, 흡수된다는 게 무슨 뜻인지 알 것 같아요?'));
      expect(step.beats[bu].speech, contains('30은 구름과 지표에서 튕겨 나가'));
      expect(step.beats[bu].speech, contains('나머지 70만'));
      expect(step.beats[bu + 1].speech, contains('데워진 지구는 그 70만큼을 다시 우주로 내보내요.'));
      expect(midSciBranch(_id), isNotNull);
    });

    test('짧은 흐름: 예상 물음(흰 | 검은 | 똑같아요) · 해 보기 · 흡수/반사 · 스키장 · 지구 연결', () {
      final p = g3u17BranchReflectPlan();
      final beats = [for (final s in p.steps) ...s.beats];
      final q = beats.firstWhere((b) => b.prompt != null).prompt!;
      expect(q.choices, ['흰 티셔츠', '검은 티셔츠', '똑같아요']);
      expect(q.answer, '검은 티셔츠');
      for (final c in q.choices) {
        expect(q.reactions[c], isNotNull, reason: c);
      }
      final figs = [for (final b in beats) if (b.figure is ElemExternalFigure) (b.figure! as ElemExternalFigure)];
      expect(figs.any((f) => f.name == 'u17_tshirt' && f.args.contains('try')), isTrue);
      final all = beats.map((b) => b.speech).join('\n');
      for (final s in [
        '이렇게 빛이 물체 속으로 들어가 그 물체를 데우는 게 흡수예요.',
        '흰색은 햇빛을 대부분 튕겨 내요. 이게 반사예요. 튕겨 나간 빛은 티셔츠를 데우지 못해요.',
        '눈 덮인 스키장에서 눈이 부신 것도 같은 까닭이에요.',
        '구름, 눈, 얼음은 흰 티셔츠처럼 햇빛을 반사하고, 바다, 숲, 땅은 검은 티셔츠처럼 햇빛을 흡수해요.',
      ]) {
        expect(all, contains(s));
      }
      expect(all.contains('장면') || all.contains('학생'), isFalse);
      expect(kG3u17Lesson1, contains('흰 티셔츠를 벗고 검은 티셔츠로 갈아입는 셈이에요.'));
    });

    test('Step 4 이산화 탄소: 「궁금해요 / 넘어갈게요」 갈림 → 두 길 모두 O/X(X) · 짧은 흐름 2줄 · 「가장 강한 기체」 표현 없음', () {
      final s4 = l1.steps.firstWhere((s) => s.title.startsWith('온실 효과'));
      final br = s4.beats.indexWhere((b) => b.figure is ElemExternalFigure && (b.figure! as ElemExternalFigure).name == 'msci_branch' && (b.figure! as ElemExternalFigure).args.first == 'u17_co2why');
      expect(br, greaterThan(0));
      expect(s4.beats[br].speech, '그런데 뉴스에서는 왜 늘 이산화 탄소 이야기만 할까요?');
      final ox = s4.beats[br + 1].prompt!;
      expect(ox.choices, ['O', 'X']);
      expect(ox.answer, 'X');
      expect(ox.reactions['X'], contains('효과는 메테인이, 양은 수증기가 더 커요. 이산화 탄소는 사람이 가장 많이 늘린 기체라서 중요해요.'));
      expect(ox.reactions['O'], contains('효과는 메테인이, 양은 수증기가 더 커요.'));
      final b = midSciBranch('u17_co2why')!;
      expect((b.knowLabel, b.unsureLabel, b.enterFirst), ('넘어갈게요', '궁금해요', true));
      final mini = [for (final s in g3u17BranchCo2Plan().steps) ...s.beats].map((e) => e.speech).join('\n');
      expect(mini, contains('온실 효과에 가장 많이 기여하는 건 사실 수증기예요.'));
      expect(mini, contains('그래서 지구 온난화를 막으려면 이산화 탄소부터 줄여야 해요.'));
      final all = g3u17Sources.values.join('\n');
      expect(RegExp(r'이산화 탄소[^.\n]{0,12}(가장 강한|가장 많은|온실 효과도 사라)').hasMatch(all), isFalse);
    });

    test('온도계 어림값: 25 °C → 흰 30 °C · 검은 40 °C', () {
      expect(u17ShirtTemp(black: false, t: 0), 25);
      expect(u17ShirtTemp(black: true, t: 0), 25);
      expect(u17ShirtTemp(black: false, t: 1), 30);
      expect(u17ShirtTemp(black: true, t: 1), 40);
    });
  });

  group('화면', () {
    Future<void> toBranch(WidgetTester t, Size size, double sc) async {
      await pumpMidSciV2(t, MathConceptNodeScreen(unit: g3u17, node: g3u17.mathStyle!.nodes.first), size, sc);
      await _tap(t, find.byKey(const ValueKey('elem-step-picker')));
      await _tap(t, find.byKey(ValueKey('elem-step-chip-$si')));
      for (var i = 0; i < beatOf('msci_branch'); i++) {
        await _tap(t, find.byKey(const ValueKey('elem-concept-next')));
      }
      expect(find.byKey(const ValueKey('branch-know-$_id')), findsOneWidget);
      expect(find.byKey(const ValueKey('branch-unsure-$_id')), findsOneWidget);
    }

    testWidgets('「알아요」 → 짧은 흐름 없이 곧바로(「다음」 없이) 에너지 100 그림', (t) async {
      ElemPageMotion.enabled = false;
      await toBranch(t, const Size(1280, 800), 1);
      await _tap(t, find.byKey(const ValueKey('branch-know-$_id')));
      expect(find.byKey(const ValueKey('msciBranch-$_id')), findsNothing);
      expect(midSciBranchPicks[_id], MidSciBranchPick.know);
      // 과학 개념 노드는 figureCanAdvance: 「다음」 없이 곧바로 다음 대사
      expect(find.textContaining('30은 구름과 지표에서 튕겨 나가'), findsWidgets);
      expect(find.byKey(const ValueKey('branch-know-$_id')), findsNothing);
      expect(t.takeException(), isNull);
      ElemPageMotion.enabled = true;
      t.view.resetPhysicalSize();
    });

    testWidgets('「잘 모르겠어요」 → 예상 · 햇볕 쬐기 · 설명 → 돌아오면 곧바로 에너지 100 그림', (t) async {
      ElemPageMotion.enabled = false;
      await toBranch(t, const Size(1280, 800), 1);
      await _tap(t, find.byKey(const ValueKey('branch-unsure-$_id')));
      expect(find.byKey(const ValueKey('msciBranch-$_id')), findsOneWidget);
      // 예상: 흰 티셔츠(틀림 → 짧은 반응) → 검은 티셔츠
      await _tap(t, find.byKey(const ValueKey('elem-step-choice-0')));
      expect(find.textContaining('흰 티셔츠는 오히려 덜 뜨거워져요'), findsWidgets);
      await _tap(t, find.byKey(const ValueKey('elem-step-choice-1')));
      await _tap(t, find.byKey(const ValueKey('elem-concept-next')));
      // 해 보기: 애니메이션 줄이기면 바로 끝 모습
      await _tap(t, find.byKey(const ValueKey('u17-do-햇볕 쬐기')));
      expect(find.text('다시 해 보기'), findsOneWidget);
      for (var i = 0; i < 10 && find.byKey(const ValueKey('elem-concept-finish')).evaluate().isEmpty; i++) {
        await _tap(t, find.byKey(const ValueKey('elem-concept-next')));
      }
      expect(find.text('원래 그림으로'), findsOneWidget);
      await _tap(t, find.byKey(const ValueKey('elem-concept-finish')));
      await _p(t, 6);
      expect(find.byKey(const ValueKey('msciBranch-$_id')), findsNothing);
      expect(midSciBranchPicks[_id], MidSciBranchPick.learned);
      // 돌아오면 곧바로 다음 대사
      expect(find.textContaining('30은 구름과 지표에서 튕겨 나가'), findsWidgets);
      expect(t.takeException(), isNull);
      ElemPageMotion.enabled = true;
      t.view.resetPhysicalSize();
    });

    Future<void> toCo2(WidgetTester t) async {
      final s4i = l1.steps.indexWhere((s) => s.title.startsWith('온실 효과'));
      final br = l1.steps[s4i].beats.indexWhere((b) => b.figure is ElemExternalFigure && (b.figure! as ElemExternalFigure).args.contains('u17_co2why'));
      await pumpMidSciV2(t, MathConceptNodeScreen(unit: g3u17, node: g3u17.mathStyle!.nodes.first), const Size(1280, 800), 1);
      await _tap(t, find.byKey(const ValueKey('elem-step-picker')));
      await _tap(t, find.byKey(ValueKey('elem-step-chip-$s4i')));
      for (var i = 0; i < br; i++) {
        await _tap(t, find.byKey(const ValueKey('elem-concept-next')));
      }
      expect(find.text('궁금해요'), findsOneWidget);
      expect(find.text('넘어갈게요'), findsOneWidget);
    }

    testWidgets('이산화 탄소 「넘어갈게요」 → 바로 O/X · X 반응이 짧게 설명', (t) async {
      ElemPageMotion.enabled = false;
      await toCo2(t);
      await _tap(t, find.byKey(const ValueKey('branch-know-u17_co2why')));
      expect(find.byKey(const ValueKey('msciBranch-u17_co2why')), findsNothing);
      expect(find.textContaining('이산화 탄소가 주된 온실 기체로 꼽히는 까닭은'), findsOneWidget);
      await _tap(t, find.byKey(const ValueKey('elem-step-choice-1')));
      expect(find.textContaining('사람이 가장 많이 늘린 기체라서 중요해요'), findsWidgets);
      expect(t.takeException(), isNull);
      ElemPageMotion.enabled = true;
      t.view.resetPhysicalSize();
    });

    testWidgets('이산화 탄소 「궁금해요」 → 두 줄 설명 → 돌아오면 곧바로 O/X', (t) async {
      ElemPageMotion.enabled = false;
      await toCo2(t);
      await _tap(t, find.byKey(const ValueKey('branch-unsure-u17_co2why')));
      expect(find.byKey(const ValueKey('msciBranch-u17_co2why')), findsOneWidget);
      expect(find.textContaining('온실 효과에 가장 많이 기여하는 건 사실 수증기예요'), findsWidgets);
      for (var i = 0; i < 6 && find.byKey(const ValueKey('elem-concept-finish')).evaluate().isEmpty; i++) {
        await _tap(t, find.byKey(const ValueKey('elem-concept-next')));
      }
      expect(find.text('원래 흐름으로'), findsOneWidget);
      await _tap(t, find.byKey(const ValueKey('elem-concept-finish')));
      await _p(t, 6);
      // 돌아오면 곧바로 O/X
      await _tap(t, find.byKey(const ValueKey('elem-step-choice-0')));
      expect(find.textContaining('효과는 메테인이, 양은 수증기가 더 커요'), findsWidgets);
      expect(t.takeException(), isNull);
      ElemPageMotion.enabled = true;
      t.view.resetPhysicalSize();
    });

    for (final s in const [Size(800, 360), Size(915, 412), Size(1280, 800)]) {
      for (final sc in const [1.0, 1.3]) {
        testWidgets('넘침 없음 ${s.width.toInt()}x${s.height.toInt()} @$sc (갈림 카드 · 짧은 흐름)', (t) async {
          ElemPageMotion.enabled = false;
          final fails = <String>[];
          void check(String w) {
            final ex = t.takeException();
            if (ex != null) fails.add('$w: ${ex.toString().split('\n').first}');
          }

          await toBranch(t, s, sc);
          check('card');
          await _tap(t, find.byKey(const ValueKey('branch-unsure-$_id')));
          check('open');
          await _tap(t, find.byKey(const ValueKey('elem-step-choice-1')));
          check('predict');
          for (var i = 0; i < 10 && find.byKey(const ValueKey('elem-concept-finish')).evaluate().isEmpty; i++) {
            final go = find.byKey(const ValueKey('u17-do-햇볕 쬐기'));
            if (go.evaluate().isNotEmpty) await _tap(t, go);
            await _tap(t, find.byKey(const ValueKey('elem-concept-next')));
            check('beat$i');
          }
          await _tap(t, find.byKey(const ValueKey('elem-concept-finish')));
          await _p(t, 6);
          check('back');
          expect(find.textContaining('30은 구름과 지표에서 튕겨 나가'), findsWidgets);
          ElemPageMotion.enabled = true;
          t.view.resetPhysicalSize();
          expect(fails, isEmpty, reason: fails.join('\n'));
        });
      }
    }
  });
}
