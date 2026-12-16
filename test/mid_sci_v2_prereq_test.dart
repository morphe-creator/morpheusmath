// 단원 들어가기 전 연관 개념 O/X (2026-12-05)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart'
    show ElemBubble;
import 'package:morpheusmath/features/science/mid_sci_v2/template/flow.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/math_style.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/prereq_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/screens.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart'
    show allUnits;
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u22_disaster.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u23_future.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u17_weather.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u17_math/g3u17_math.dart';

import 'mid_sci_v2_test_helpers.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// 거꾸로 쌓인 대화 목록을 위로 훑어 모든 호롱 말풍선 글을 모은다.
Future<List<String>> _bubbles(WidgetTester t) async {
  final out = <String>{};
  void grab() {
    for (final w in t.widgetList<ElemBubble>(find.byType(ElemBubble))) {
      out.add(w.text);
    }
  }

  grab();
  final list = find
      .descendant(
        of: find.byKey(const ValueKey('msciPrereq')),
        matching: find.byType(Scrollable),
      )
      .last;
  for (var i = 0; i < 25; i++) {
    await t.drag(list, const Offset(0, 300));
    await t.pump(const Duration(milliseconds: 50));
    grab();
  }
  return out.toList();
}

Future<void> _openFirst(
  WidgetTester t, {
  Size size = const Size(1280, 800),
  double scale = 1,
}) async {
  await pumpMidSciV2(
    t,
    UnitFlowScreen(unit: g3u17, initialDone: 9),
    size,
    scale,
  );
  await t.ensureVisible(find.byKey(const ValueKey('roadNode0')));
  await t.pump();
  await t.tap(find.byKey(const ValueKey('roadNode0')));
  await _settle(t);
}

Future<void> _answer(WidgetTester t, List<bool> os) async {
  final next = find.byKey(const ValueKey('prereq-next'));
  expect(find.byKey(const ValueKey('prereq-o')), findsNothing);
  await t.tap(next);
  await _settle(t);
  for (final o in os) {
    final pick = find.byKey(ValueKey(o ? 'prereq-o' : 'prereq-x'));
    await t.tap(pick);
    await _settle(t);
    expect(next, findsNothing, reason: '첫 터치는 답 선택만');
    await t.tap(pick);
    await _settle(t);
    expect(find.byKey(const ValueKey('prereq-o')), findsNothing);
    expect(next, findsOneWidget);
    expect(find.textContaining('준비 완료!'), findsNothing);
    await t.tap(next);
    await _settle(t);
  }
  while (next.evaluate().isNotEmpty) {
    await t.tap(next);
    await _settle(t);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('데이터', () {
    test('통과 기준은 60% 올림 (3/5, 2/3, 3/4, 1/1, 6/10)', () {
      MathPrereq p(int n) => MathPrereq(
        items: [
          for (var i = 0; i < n; i++)
            MathPrereqItem(
              statement: 's$i',
              isTrue: true,
              explain: 'e',
              conceptId: 'c',
            ),
        ],
        concepts: [
          MathPrereqConcept(
            id: 'c',
            unitLabel: '중1 「열」',
            name: '복사',
            review: const ['r'],
          ),
        ],
      );
      expect(p(5).passMark, 3);
      expect(p(3).passMark, 2);
      expect(p(4).passMark, 3);
      expect(p(1).passMark, 1);
      expect(p(10).passMark, 6);
      expect(p(5).passed(3), isTrue);
      expect(p(5).passed(2), isFalse);
    });

    test('g3u17: 4~6문장 · 복사/대류/액화/기체 압력·부피 · 개념마다 복습 줄 · 앞 단원 연결', () {
      final p = g3u17MathStyle.prereq!;
      expect(p.items.length, inInclusiveRange(4, 6));
      expect(p.items.length, lessThanOrEqualTo(10));
      final ids = {for (final c in p.concepts) c.id};
      expect(
        ids,
        containsAll(['radiation', 'convection', 'liquefaction', 'gas']),
      );
      for (final it in p.items) {
        expect(ids, contains(it.conceptId));
        expect(it.explain.trim(), isNotEmpty);
      }
      for (final c in p.concepts) {
        expect(c.review.length, inInclusiveRange(1, 3));
        expect(c.linkUnit, isNotNull);
        expect(c.linkUnit!().badge, isNotEmpty);
      }
      expect(
        p.items.any((e) => e.isTrue) && p.items.any((e) => !e.isTrue),
        isTrue,
        reason: 'O와 X가 섞여 있다',
      );
      final intro = midSciPrereqIntro(p);
      expect(intro, contains('중1 「열」의 복사와 대류'));
      expect(intro, endsWith('먼저 O/X로 가볍게 확인해 볼까요?'));
      final all = [
        intro,
        for (final i in p.items) ...[i.statement, i.explain],
        for (final c in p.concepts) ...c.review,
      ].join('\n');
      expect(all.contains('장면'), isFalse);
      expect(all.contains('학생'), isFalse);
    });

    test('모든 단원이 O/X 데이터를 가진다', () {
      // rest(2026-12-05): 마지막 단원(g3u22 · g3u23)까지 새 방식으로 끝나 「데이터 없는 단원」이 더는 없음
      for (final u in allUnits) {
        expect(u.mathStyle?.prereq, isNotNull, reason: u.title);
      }
    });
  });

  group('화면', () {
    testWidgets('처음 첫 노드를 열면 O/X 가 먼저 · 점 4개 · 모두 맞히면 준비 완료! → 단원 시작', (
      t,
    ) async {
      await _openFirst(t);
      expect(find.byKey(const ValueKey('msciPrereq')), findsOneWidget);
      final n = g3u17Prereq.items.length;
      for (var i = 0; i < n; i++) {
        expect(find.byKey(ValueKey('prereq-dot-$i')), findsOneWidget);
      }
      expect(find.byKey(ValueKey('prereq-dot-$n')), findsNothing);
      expect(find.byKey(const ValueKey('prereq-skip')), findsOneWidget);
      await _answer(t, [for (final it in g3u17Prereq.items) it.isTrue]);
      expect(find.textContaining('준비 완료!'), findsOneWidget);
      expect(find.byKey(const ValueKey('prereq-link-0')), findsNothing);
      expect(find.byIcon(Icons.check_circle_rounded), findsWidgets);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(MidSciPrereqStore.key(g3u17)), 'pass:$n/$n');
      await t.tap(find.byKey(const ValueKey('prereq-start')));
      await _settle(t);
      expect(find.byKey(const ValueKey('msciPrereq')), findsNothing);
      expect(find.byType(ElemStepConceptView), findsOneWidget);
    });

    testWidgets('기준 미달이면 틀린 개념 복습만 · 앞 단원 버튼 · 그냥 시작', (t) async {
      await _openFirst(t);
      // 복사(X)·기체(X) 를 틀리고 대류(O)·액화(O) 는 맞힌다 → 2/4 < 3
      await _answer(t, [for (final _ in g3u17Prereq.items) true]);
      final texts = await _bubbles(t);
      final p = g3u17Prereq;
      final missed = {
        for (final it in p.items)
          if (it.isTrue != true) it.conceptId,
      };
      expect(missed, {'radiation', 'gas'});
      for (final c in p.concepts) {
        for (final l in c.review) {
          expect(
            texts.contains(l),
            missed.contains(c.id),
            reason: '${c.id}: $l',
          );
        }
      }
      expect(texts.any((s) => s.startsWith('아쉬워요. 답은 X예요.')), isTrue);
      expect(texts.any((s) => s.contains('준비 완료!')), isFalse);
      expect(find.byKey(const ValueKey('prereq-link-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('prereq-link-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('prereq-link-2')), findsNothing);
      expect(find.text('중1 「열」 개념정리 전체 보기'), findsOneWidget);
      expect(find.text('중1 「기체의 성질」 개념정리 전체 보기'), findsOneWidget);
      expect(find.text('그냥 시작'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(MidSciPrereqStore.key(g3u17)), 'review:2/4');
      // 앞 단원 개념 흐름으로 갔다가 돌아오면 「단원 시작」
      await t.tap(find.byKey(const ValueKey('prereq-link-0')));
      await _settle(t);
      // retro: 중1 「열」(g1u03)이 수학학습소 틀이 되어 첫 개념 노드(ElemStepConceptView)로 열린다
      final dest = find.byType(ConceptStudyScreen).evaluate().isNotEmpty
          ? find.byType(ConceptStudyScreen)
          : find.byType(ElemStepConceptView);
      expect(dest, findsOneWidget);
      expect(
        find.byKey(const ValueKey('msciPrereq')),
        findsNothing,
        reason: '앞 단원 링크는 그 단원의 O/X 를 다시 묻지 않는다',
      );
      Navigator.of(t.element(dest)).pop();
      await _settle(t);
      expect(find.text('단원 시작'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('prereq-start')));
      await _settle(t);
      expect(find.byType(ElemStepConceptView), findsOneWidget);
    });

    testWidgets('건너뛰기 → 바로 단원 · skip 저장 · 다시 열면 묻지 않는다 · 칩으로 다시 열기', (t) async {
      await _openFirst(t);
      await t.tap(find.byKey(const ValueKey('prereq-skip')));
      await _settle(t);
      expect(find.byKey(const ValueKey('msciPrereq')), findsNothing);
      expect(find.byType(ElemStepConceptView), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(MidSciPrereqStore.key(g3u17)), 'skip');

      await _openFirst(t);
      expect(
        find.byKey(const ValueKey('msciPrereq')),
        findsNothing,
        reason: '처음에만 묻는다',
      );
      expect(find.byType(ElemStepConceptView), findsOneWidget);

      await pumpMidSciV2(
        t,
        UnitFlowScreen(unit: g3u17, initialDone: 9),
        const Size(1280, 800),
        1,
      );
      expect(find.byKey(const ValueKey('msciPrereqChip')), findsOneWidget);
      expect(find.text('연관 개념 확인'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('msciPrereqChip')));
      await _settle(t);
      expect(find.byKey(const ValueKey('msciPrereq')), findsOneWidget);
      await _answer(t, [for (final it in g3u17Prereq.items) it.isTrue]);
      expect(find.text('단원 지도로'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('prereq-start')));
      await _settle(t);
      expect(find.byKey(const ValueKey('roadNode0')), findsOneWidget);
    });

    testWidgets('마지막 단원(g3u22 · g3u23)도 칩과 O/X 가 있다', (t) async {
      for (final u in [g3u22, g3u23]) {
        await pumpMidSciV2(
          t,
          UnitFlowScreen(unit: u, initialDone: 9),
          const Size(1280, 800),
          1,
        );
        expect(find.byKey(const ValueKey('msciPrereqChip')), findsOneWidget);
        await t.ensureVisible(find.byKey(const ValueKey('roadNode0')));
        await t.pump();
        await t.tap(find.byKey(const ValueKey('roadNode0')));
        await _settle(t);
        expect(find.byKey(const ValueKey('msciPrereq')), findsOneWidget);
      }
    });

    for (final s in const [Size(800, 360), Size(915, 412), Size(1280, 800)]) {
      for (final sc in const [1.0, 1.3]) {
        testWidgets(
          '넘침 없음 ${s.width.toInt()}x${s.height.toInt()} @$sc (묻기 · 복습)',
          (t) async {
            final fails = <String>[];
            await pumpMidSciV2(
              t,
              MidSciPrereqScreen(
                unit: g3u17,
                prereq: g3u17Prereq,
                onStart: () {},
              ),
              s,
              sc,
            );
            await _settle(t);
            var ex = t.takeException();
            if (ex != null)
              fails.add('ask: ${ex.toString().split('\n').first}');
            await _answer(t, [for (final _ in g3u17Prereq.items) true]);
            ex = t.takeException();
            if (ex != null)
              fails.add('review: ${ex.toString().split('\n').first}');
            expect(find.byKey(const ValueKey('prereq-start')), findsOneWidget);
            t.view.resetPhysicalSize();
            expect(fails, isEmpty, reason: fails.join('\n'));
          },
        );
      }
    }
  });
}
