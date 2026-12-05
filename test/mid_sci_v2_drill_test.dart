// 1차시 문제 노드(자료 읽기 → 유형별 O/X → 호롱이 예제 → 실전) — 2026-12-05
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/drill.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/exam_page.dart' show kSciGndChoices;
import 'package:morpheusmath/features/science/mid_sci_v2/template/math_style.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u17_weather.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u17_math/g3u17_figures.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u17_math/g3u17_l1_drill.dart';

import 'mid_sci_v2_test_helpers.dart';

Future<void> _p(WidgetTester t, [int n = 4]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester t, String k) async {
  final f = find.byKey(ValueKey(k));
  expect(f, findsWidgets, reason: k);
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first, warnIfMissed: false);
  await _p(t);
}

/// 늘 참인 문장만 내는 유형(연속 정답 테스트용).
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

void main() {
  setUpAll(loadMidSciV2Fonts);
  final node = g3u17.mathStyle!.nodes[1];

  group('자료 · 수', () {
    test('에너지 흐름 네 벌 모두 지구 전체 · 대기 · 지표에서 들어온 양 = 나간 양', () {
      for (final f in U17Flow.all) {
        expect(f.balanced, isTrue, reason: f.id);
        expect(f.reflect + f.absorbed, 100, reason: f.id);
        expect(f.surfIn, f.surfOut, reason: f.id);
        expect(f.atmIn, f.atmOut, reason: f.id);
        expect(f.absorbed, f.earthRad, reason: f.id);
      }
      expect(U17Flow.base.reflect, 30);
      expect(U17Flow.base.aa, 20);
      expect(U17Flow.base.as_, 50);
      // 바뀐 경우: 반사가 줄면 지표가 더 뜨겁고(지표 복사↑), 늘면 덜 뜨겁다. 온실 기체가 늘면 흡수는 같고 지표가 더 뜨겁다.
      expect(U17Flow.ice.sTot, greaterThan(U17Flow.base.sTot));
      expect(U17Flow.cloud.sTot, lessThan(U17Flow.base.sTot));
      expect(U17Flow.ghg.absorbed, U17Flow.base.absorbed);
      expect(U17Flow.ghg.back, greaterThan(U17Flow.base.back));
      expect(U17Flow.ghg.sSp, lessThan(U17Flow.base.sSp));
    });

    test('깔끔한 수: 이산화 탄소 320 → 410, 실험 곡선은 8분부터 평형', () {
      expect(kU17Co2.first.$2, 320);
      expect(kU17Co2.last.$2, 410);
      expect(u17CupTemp(20, 8), 40);
      expect(u17CupTemp(20, 20), 40);
      expect(u17CupTemp(30, 8), 32);
    });

    test('숫자 뒤 조사 맞추기', () {
      expect(drillJosa('반사가 30에서 25이 되면'), '반사가 30에서 25가 되면');
      expect(drillJosa('흡수는 80가 된다'), '흡수는 80이 된다');
      expect(drillJosa('94 → 100로 늘었어요'), '94 → 100으로 늘었어요');
      expect(drillJosa('12에서 9으로'), '12에서 9로');
      expect(drillJosa('70예요. 75이에요.'), '70이에요. 75예요.');
      expect(drillJosa('7로 · 8로 · 1로'), '7로 · 8로 · 1로');
    });
  });

  group('O/X 은행', () {
    final types = [for (final l in kU17DrillTypes.values) ...l];
    test('유형 13개 · 유형마다 O와 X가 모두 나오고 문장이 여러 가지 · 풀이가 늘 있다', () {
      expect(types.length, 13);
      final r = Random(7);
      for (final t in types) {
        final texts = <String>{};
        var o = 0, x = 0;
        for (var i = 0; i < 300; i++) {
          final it = t.next(r);
          expect(it.text.trim(), isNotEmpty, reason: t.id);
          expect(it.explain.trim().length, greaterThan(15), reason: '${t.id}: ${it.text}');
          for (final w in ['장면', '은설', '흑설', '고양이']) {
            expect(it.text.contains(w) || it.explain.contains(w), isFalse);
          }
          texts.add(it.text);
          it.isTrue ? o++ : x++;
        }
        expect(o, greaterThan(30), reason: '${t.id} O');
        expect(x, greaterThan(30), reason: '${t.id} X');
        expect(texts.length, greaterThanOrEqualTo(6), reason: '${t.id} 문장 수 ${texts.length}');
      }
    });

    test('빈칸 유형: 문장의 수가 층별 수지로 구한 값과 같을 때만 O', () {
      final t = types.firstWhere((t) => t.id == 'blank');
      final r = Random(3);
      for (var i = 0; i < 400; i++) {
        final it = t.next(r);
        final fig = it.figure! as ElemExternalFigure;
        final f = U17Flow.of(fig.args[0]);
        final v = int.parse(RegExp(r'값은 (\d+)이다').firstMatch(it.text)!.group(1)!);
        expect(it.isTrue, v == f.value(fig.args[1]), reason: it.text);
      }
    });

    test('반사가 바뀐 유형: 흡수 = 방출 = 100 − 반사로 참 · 거짓이 정해진다', () {
      final t = types.firstWhere((t) => t.id == 'reflect');
      final r = Random(11);
      final re = RegExp(r'반사가 30에서 (\d+)[이가] (?:되면|된 뒤 새 복사 평형을 이루면), 지구가 (?:흡수하는 태양 복사 에너지는|내보내는 지구 복사 에너지는) (\d+)');
      var n = 0;
      for (var i = 0; i < 600; i++) {
        final it = t.next(r);
        final m = re.firstMatch(drillJosa(it.text));
        if (m == null) continue;
        n++;
        expect(it.isTrue, int.parse(m[2]!) == 100 - int.parse(m[1]!), reason: it.text);
      }
      expect(n, greaterThan(50));
    });
  });

  group('실전', () {
    test('실전: 호롱이 예제 + 생성 12문제 + 두 번 풀이 2개, 답이 보기 안에 있고 수 답은 숫자', () {
      final spec = node.drill!();
      expect(spec.data, hasLength(5));
      final warm = spec.warmup();
      expect(warm.steps.single.beats.any((b) => b.prompt?.aid?.worked != null), isTrue);
      final gndHits = {for (final c in kSciGndChoices) c: 0};
      for (var seed = 0; seed < 60; seed++) {
        final parts = spec.practice(Random(seed));
        final plans = [for (final p in parts) if (p is DrillPlanPart) p.plan];
        final tps = [for (final p in parts) if (p is DrillTwoPassPart) p];
        expect(plans.fold<int>(0, (a, p) => a + p.steps.length), 12);
        expect(tps, hasLength(2));
        for (final pl in plans) {
          for (final s in pl.steps) {
            final pr = s.beats.single.prompt!;
            if (pr.choices.isEmpty) {
              expect(int.tryParse(pr.answer), isNotNull, reason: pr.question);
            } else {
              expect(pr.choices, contains(pr.answer), reason: pr.question);
              expect(pr.choices.toSet().length, pr.choices.length);
              if (s.title.contains('ㄱㄴㄷ')) {
                expect(pr.choices, kSciGndChoices, reason: 'seed $seed ${s.title}');
                gndHits[pr.answer] = gndHits[pr.answer]! + 1;
              }
            }
            expect(pr.reactions[pr.answer], startsWith('맞아요!'));
            expect(pr.reveal, isNotEmpty);
          }
        }
        for (final tp in tps) {
          for (final st in tp.guide.steps) {
            expect(st.answer, inInclusiveRange(0, st.choices.length - 1));
            expect((st.explain ?? '').trim(), isNotEmpty);
          }
        }
      }
      final gndTotal = gndHits.values.reduce((a, b) => a + b);
      expect(gndTotal, 300); // 60 씨앗 × ㄱㄴㄷ 5문항
      for (final e in gndHits.entries) {
        expect(e.value, greaterThan(0), reason: '${e.key} 한 번도 안 나옴 $gndHits');
        expect(e.value / gndTotal, lessThan(0.45), reason: '${e.key} 쏠림 $gndHits');
      }
    });
  });

  group('화면', () {
    testWidgets('5번 연속 정답이면 「다음 유형으로 / 더 연습할게요」, 풀이는 늘 보인다, 「다음 유형」은 언제든', (t) async {
      ElemPageMotion.enabled = false;
      final spec = MathDrillSpec(
        data: [DrillData(id: 'a', title: '자료', read: () => _tiny('읽기'), types: [_always('t1'), _always('t2')])],
        warmup: () => _tiny('예제'),
        practice: (r) => [DrillPlanPart('실전', _tiny('실전'))],
      );
      await pumpMidSciV2(t, MidSciDrillScreen(unit: g3u17, node: node, spec: spec, random: Random(1), initialSeg: 1), const Size(1280, 800), 1);
      final st = t.state<MidSciDrillScreenState>(find.byType(MidSciDrillScreen));
      expect(st.segCount, 5); // 읽기 · 유형 2 · 예제 · 실전
      expect(find.byKey(const ValueKey('drill-ox-t1')), findsOneWidget);
      // 틀려도 풀이가 보인다
      await _tap(t, 'drill-x');
      await _tap(t, 'drill-x'); // 두 번 터치 확정(t3258u)
      expect(find.byKey(const ValueKey('drill-explain')), findsOneWidget);
      expect(find.text('풀이 t1'), findsOneWidget);
      await _tap(t, 'drill-more');
      for (var i = 0; i < 5; i++) {
        await _tap(t, 'drill-o');
        await _tap(t, 'drill-o'); // 두 번 터치 확정(t3258u)
        expect(find.byKey(const ValueKey('drill-explain')), findsOneWidget);
        if (i < 4) {
          expect(find.byKey(const ValueKey('drill-pop')), findsNothing);
          await _tap(t, 'drill-more');
        }
      }
      expect(find.byKey(const ValueKey('drill-pop')), findsOneWidget);
      await _tap(t, 'drill-pop-more');
      expect(find.byKey(const ValueKey('drill-pop')), findsNothing);
      expect(find.byKey(const ValueKey('drill-ox-t1')), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        await _tap(t, 'drill-more');
        await _tap(t, 'drill-o');
        await _tap(t, 'drill-o'); // 두 번 터치 확정(t3258u)
      }
      await _tap(t, 'drill-pop-next');
      expect(st.segIndex, 2);
      expect(find.byKey(const ValueKey('drill-ox-t2')), findsOneWidget);
      // 연속 정답 없이도 넘어간다
      await _tap(t, 'drill-next-type');
      expect(st.segIndex, 3);
      expect(find.byKey(const ValueKey('drill-warmup')), findsOneWidget);
      ElemPageMotion.enabled = true;
      t.view.resetPhysicalSize();
    });

    testWidgets('지도 노드 1은 문제 노드(drill)이고 보상 Step 번호를 그대로 쓴다', (t) async {
      expect(node.kind, MathNodeKind.drill);
      expect(node.step, 2);
    });

    for (final size in const [Size(800, 360), Size(915, 412), Size(1280, 800)]) {
      for (final sc in const [1.0, 1.3]) {
        testWidgets('모든 구간 넘침 없음 ${size.width.toInt()}x${size.height.toInt()} @$sc', (t) async {
          ElemPageMotion.enabled = false;
          final fails = <String>[];
          await pumpMidSciV2(t, MidSciDrillScreen(unit: g3u17, node: node, random: Random(5)), size, sc);
          final n = t.state<MidSciDrillScreenState>(find.byType(MidSciDrillScreen)).segCount;
          expect(n, 5 + 13 + 1 + 5);
          for (var i = 0; i < n; i++) {
            await pumpMidSciV2(t, MidSciDrillScreen(key: ValueKey('d$i'), unit: g3u17, node: node, random: Random(i), initialSeg: i), size, sc);
            var ex = t.takeException();
            if (ex != null) fails.add('seg $i: ${ex.toString().split('\n').first}');
            if (find.byKey(const ValueKey('drill-o')).evaluate().isNotEmpty) {
              await _tap(t, 'drill-o');
              await _tap(t, 'drill-o'); // 두 번 터치 확정(t3258u)
              ex = t.takeException();
              if (ex != null) fails.add('seg $i 풀이: ${ex.toString().split('\n').first}');
            }
            if (find.byType(ElemStepConceptView).evaluate().isNotEmpty) {
              // 실전 묶음은 쪽마다(문제마다) 넘겨 보며 넘침 확인
              for (var k = 0; k < 6 && find.byKey(const ValueKey('elem-step-chip-1')).evaluate().isNotEmpty; k++) {
                final chip = find.byKey(ValueKey('elem-step-chip-${k + 1}'));
                if (chip.evaluate().isEmpty) break;
                await t.tap(chip.first, warnIfMissed: false);
                await _p(t, 3);
                ex = t.takeException();
                if (ex != null) fails.add('seg $i 쪽 ${k + 1}: ${ex.toString().split('\n').first}');
              }
            }
          }
          ElemPageMotion.enabled = true;
          t.view.resetPhysicalSize();
          expect(fails, isEmpty, reason: fails.join('\n'));
        });
      }
    }
  });
}
