// 중과 (8) 물질의 특성 · 수학학습소 흐름: 원고 규칙 · 성취기준 용어 · 그림 등록 · 전 쪽 걸어 보기(넘침 0) · 두 번 풀이 · 단원 흐름 · 애니메이션 줄이기.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/flow.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_progress.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_rewards.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/math_nodes.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/screens.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2_u08_properties.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u08_math/g2u08_math.dart';

import 'mid_sci_v2_test_helpers.dart';

const sizes = [Size(800, 360), Size(915, 412), Size(1280, 800)];
const scales = [1.0, 1.3];

ElemLessonPlan only(ElemLessonPlan p, List<ElemConceptStep> steps) =>
    ElemLessonPlan(unitId: p.unitId, treeId: p.treeId, title: p.title, steps: steps);

/// 한 계획의 모든 쪽 · 모든 대사를 정답으로 넘기며 예외(넘침 포함)를 모은다.
Future<List<String>> walk(WidgetTester tester, ElemLessonPlan plan, Size size, double sc, String tag) async {
  final fails = <String>[];
  await pumpMidSciV2(tester, ElemStepConceptView(title: '물질의 특성 · 1차시 개념', plan: plan, finishLabel: '단원 지도로', onFinish: () {}), size, sc);
  void check(String where) {
    final ex = tester.takeException();
    if (ex != null) fails.add('$tag $where: ${ex.toString().split('\n').first}');
  }

  Future<void> tapKey(String k) async {
    final f = find.byKey(ValueKey(k));
    if (f.evaluate().isEmpty) return;
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.tap(f.first, warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  check('first');
  for (var s = 0; s < plan.steps.length; s++) {
    final step = plan.steps[s];
    for (var b = 0; b < step.beats.length; b++) {
      check('S$s B$b');
      final p = step.beats[b].prompt;
      if (p != null) {
        if (p.aid?.worked != null) {
          for (var i = 0; i < 8 && find.byKey(const ValueKey('elem-worked-next')).evaluate().isNotEmpty; i++) {
            await tapKey('elem-worked-next');
            check('S$s B$b worked$i');
          }
        } else if (p.isChoice) {
          var i = p.choices.indexOf(p.answer);
          if (i < 0) i = int.parse(p.answer);
          await tapKey('elem-step-choice-$i');
        } else {
          for (final ch in p.answer.split('')) {
            await tapKey(ch == '.' ? 'elem-key-dot' : 'elem-key-$ch');
          }
          await tapKey('elem-key-ok');
        }
        check('S$s B$b answered');
        expect(find.byKey(const ValueKey('elem-step-wrong')), findsNothing, reason: '$tag S$s B$b 정답 처리 실패 (${p.answer})');
      }
      if (s == plan.steps.length - 1 && b == step.beats.length - 1) break;
      await tapKey('elem-concept-next');
      await tester.pump(const Duration(milliseconds: 400));
      check('S$s B$b next');
    }
  }
  expect(find.byKey(const ValueKey('elem-concept-finish')), findsOneWidget, reason: '$tag 마지막 쪽까지 못 감');
  return fails;
}

void main() {
  setUpAll(loadMidSciV2Fonts);
  final ms = g2u08.mathStyle!;
  final plans = {for (final e in g2u08Sources.entries) e.key: g2u08Plan(e.value)};

  group('원고 규칙', () {
    test('6개 원고가 모두 읽히고 쪽 수가 맞다', () {
      expect(plans['lesson1']!.steps.where((s) => !s.isIntro).length, 7);
      expect(plans['lesson2a']!.steps.where((s) => !s.isIntro).length, 5);
      expect(plans['lesson2b']!.steps.where((s) => !s.isIntro).length, 9);
      expect(plans['wrap']!.steps.where((s) => !s.isIntro).length, 5);
      expect(plans['lesson1']!.supplements, hasLength(1));
      expect(plans['lesson2a']!.supplements, hasLength(1));
    });

    test('금지어: 장면 · 은설/흑설 · 고양이 귀 없음, 호롱이만 말한다', () {
      for (final e in g2u08Sources.entries) {
        for (final w in ['장면', '은설', '흑설', '고양이']) {
          expect(e.value.contains(w), isFalse, reason: '${e.key}: $w');
        }
        for (final line in e.value.split('\n')) {
          expect(RegExp(r'^(학생|선생님|은설|흑설)\s*:').hasMatch(line.trim()), isFalse, reason: '${e.key}: $line');
        }
      }
    });

    test('개념 쪽은 핵심 먼저 → 곳에서 시작(「첫 번째는 …이에요」)', () {
      for (final k in ['lesson1', 'lesson2a', 'lesson2b']) {
        final p = plans[k]!;
        final first = p.steps.firstWhere((s) => !s.isIntro);
        expect(first.beats.first.speech.contains('핵심부터'), isTrue, reason: '$k 첫 대사는 핵심부터');
        expect(p.steps.any((s) => s.beats.any((b) => b.speech.startsWith('첫 번째는'))), isTrue, reason: '$k 곳에서 시작');
      }
    });

    test('2022 성취기준 · 감사 빈칸 용어가 모두 들어 있다', () {
      final all = g2u08Sources.values.join('\n');
      const terms = [
        '물질의 특성', '순물질', '혼합물', '균일 혼합물', '불균일 혼합물', '밀도', '녹는점', '어는점', '끓는점', '가열 곡선',
        '용질', '용매', '용액', '농도', '용해도', '포화 용액', '용해도 곡선', '석출', '결정', '재결정', '기체의 용해도', '압력',
        '증류', '분별 증류', '분별 깔때기', '크로마토그래피', '거름', '증발', '자석', '변인', '대조군', '심화과정',
      ];
      for (final t in terms) {
        expect(all.contains(t), isTrue, reason: t);
      }
      // 교과서 밖은 심화과정 띠
      expect(plans['lesson1']!.supplements.single.title, contains('심화과정'));
      expect(plans['lesson2a']!.supplements.single.title, contains('심화과정'));
    });

    test('물음마다 정답 · 힌트 · 풀이가 있고 보기 정답은 보기 안에 있다', () {
      for (final e in plans.entries) {
        for (final s in [...e.value.steps, ...e.value.supplements]) {
          for (final b in s.beats) {
            final p = b.prompt;
            if (p == null || p.aid?.worked != null) continue;
            expect(p.hint, isNotEmpty, reason: '${e.key} ${s.title}');
            expect(p.reveal, isNotEmpty, reason: '${e.key} ${s.title}');
            if (p.isChoice) expect(p.choices.contains(p.answer) || int.tryParse(p.answer) != null, isTrue, reason: '${e.key} ${p.question}');
          }
        }
      }
    });

    test('그림: ext 그림은 모두 등록되어 있다', () {
      var n = 0;
      for (final p in plans.values) {
        for (final s in [...p.steps, ...p.supplements]) {
          for (final b in s.beats) {
            final f = b.figure;
            if (f is ElemExternalFigure) {
              n++;
              expect(ElemExternalFigures.has(f.name), isTrue, reason: f.name);
            }
          }
        }
      }
      expect(n, greaterThan(30));
    });

    test('두 번 풀이 답 = 직접 풀기 답, 계산이 맞다', () {
      final probs = [for (final n in ms.nodes) if (n.twoPass != null) n.twoPass!];
      expect(probs, hasLength(2));
      expect(probs[0].problem.answer, '${(120 - 50) * 2}');
      expect(probs[1].problem.answer, '${100 - 32}');
      for (final tp in probs) {
        final solve = tp.solve().steps.expand((s) => s.beats).map((b) => b.prompt).whereType<ElemStepPrompt>().single;
        expect(solve.answer, tp.problem.answer);
      }
    });

    test('노드 8개 · 학년 색(중2) · 23단원 학년 묶음', () {
      expect(UnitFlowScreen.nodeCount(g2u08), 8);
      expect(g2u08.accent, SciGrade.g2.color);
      for (final u in allUnits) {
        expect(u.accent, SciGrade.ofBook(u.book).color);
      }
      expect({for (final u in allUnits) u.accent}, hasLength(3));
    });
  });

  group('전 쪽 걸어 보기 (넘침 0)', () {
    for (final e in g2u08Sources.keys) {
      for (final size in sizes) {
        for (final sc in scales) {
          testWidgets('$e · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
            ElemPageMotion.enabled = false;
            final p = plans[e]!;
            final fails = await walk(tester, p, size, sc, e);
            if (p.supplements.isNotEmpty) fails.addAll(await walk(tester, only(p, p.supplements), size, sc, '$e 보충'));
            tester.view.resetPhysicalSize();
            ElemPageMotion.enabled = true;
            expect(fails, isEmpty, reason: fails.join('\n'));
          });
        }
      }
    }
  });

  group('두 번 풀이 · 문제 노드', () {
    for (final size in sizes) {
      for (final sc in scales) {
        testWidgets('두 번 풀이 끝까지 · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
          ElemPageMotion.enabled = false;
          final fails = <String>[];
          for (final n in ms.nodes.where((n) => n.twoPass != null)) {
            await pumpMidSciV2(tester, MathProblemNodeScreen(unit: g2u08, node: n), size, sc);
            Future<void> tap(String k) async {
              final f = find.byKey(ValueKey(k));
              expect(f, findsWidgets, reason: '${n.label} $k');
              await tester.ensureVisible(f.first);
              await tester.tap(f.first, warnIfMissed: false);
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 50));
              final ex = tester.takeException();
              if (ex != null) fails.add('${n.label} $k: ${ex.toString().split('\n').first}');
            }

            // 1회차: 호롱이 걸음마다 풀어 설명(칠판이 쌓임) → 2회차: 같은 걸음을 묻는다(학생 말풍선 없음)
            final steps = n.twoPass!.guide.steps;
            expect(steps.every((st) => (st.explain ?? '').isNotEmpty), isTrue, reason: '${n.label} 설명 글');
            await tap('elem-twopass-explain');
            for (var i = 1; i <= steps.length; i++) {
              await tap('elem-twopass-explain-next');
            }
            expect(find.byKey(ValueKey('elem-twopass-line-${steps.length - 1}')), findsOneWidget, reason: '${n.label} 1회차 칠판');
            await tap('elem-twopass-start');
            for (final st in steps) {
              await tap('elem-twopass-choice-${st.answer}');
              await tap('elem-twopass-choice-${st.answer}'); // 두 번 터치 확정(t3258u)
              expect(find.text('학생'), findsNothing, reason: '${n.label} 학생 말풍선');
              await tap('elem-twopass-next');
            }
            await tap('elem-twopass-go');
            expect(find.byKey(const ValueKey('mathSolve')), findsOneWidget);
          }
          tester.view.resetPhysicalSize();
          ElemPageMotion.enabled = true;
          expect(fails, isEmpty, reason: fails.join('\n'));
        });
      }
    }

    testWidgets('직접 풀기 → 변형 문제(Step 노드)로 이어진다', (tester) async {
      ElemPageMotion.enabled = false;
      final n = ms.nodes.firstWhere((n) => n.twoPass != null);
      await pumpMidSciV2(tester, MathProblemNodeScreen(unit: g2u08, node: n, initialPhase: 1), const Size(1280, 800), 1);
      for (final ch in '140'.split('')) {
        await tester.tap(find.byKey(ValueKey('elem-key-$ch')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const ValueKey('elem-step-correct')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-concept-finish')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(StepNodeScreen), findsOneWidget);
      ElemPageMotion.enabled = true;
      tester.view.resetPhysicalSize();
    });
  });

  group('단원 지도 · 흐름', () {
    for (final size in sizes) {
      for (final sc in scales) {
        testWidgets('지도 8노드 · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
          final fails = <String>[];
          for (final d in [0, 3, 7, 8]) {
            await pumpMidSciV2(tester, UnitRoadmapScreen(unit: g2u08, done: d), size, sc);
            final ex = tester.takeException();
            if (ex != null) fails.add('done$d: ${ex.toString().split('\n').first}');
          }
          for (var i = 0; i < 8; i++) {
            expect(find.byKey(ValueKey('roadNode$i')), findsOneWidget);
          }
          tester.view.resetPhysicalSize();
          expect(fails, isEmpty, reason: fails.join('\n'));
        });
      }
    }

    testWidgets('지도에서 노드를 열면 수학 개념 틀 · 두 번 풀이 · 인터랙션이 열린다', (tester) async {
      SharedPreferences.setMockInitialValues({'mid_sci_v2_prereq:${g2u08.badge}:${g2u08.title}': 'pass:1/1'});
      final kinds = <int, Type>{0: ElemStepConceptView, 2: ElemStepConceptView, 3: ElemStepConceptView, 7: ElemStepConceptView};
      for (final e in kinds.entries) {
        await pumpMidSciV2(tester, UnitFlowScreen(unit: g2u08, initialDone: 8), const Size(1280, 800), 1);
        await tester.ensureVisible(find.byKey(ValueKey('roadNode${e.key}'))); await tester.pump(); await tester.tap(find.byKey(ValueKey('roadNode${e.key}')));
        await tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 3));
        expect(find.byType(e.value), findsOneWidget, reason: 'node ${e.key}');
      }
      await pumpMidSciV2(tester, UnitFlowScreen(unit: g2u08, initialDone: 8), const Size(1280, 800), 1);
      await tester.ensureVisible(find.byKey(const ValueKey('roadNode4'))); await tester.pump(); await tester.tap(find.byKey(const ValueKey('roadNode4')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const ValueKey('mathTwoPass')), findsOneWidget);
      await pumpMidSciV2(tester, UnitFlowScreen(unit: g2u08, initialDone: 8), const Size(1280, 800), 1);
      await tester.ensureVisible(find.byKey(const ValueKey('roadNode6'))); await tester.pump(); await tester.tap(find.byKey(const ValueKey('roadNode6')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(InteractionScreen), findsOneWidget);
      tester.view.resetPhysicalSize();
    });
  });

  group('직접 해 보기 · 애니메이션 줄이기', () {
    Future<void> fig(WidgetTester tester, String id, {bool reduce = false}) async {
      registerFigures();
      final f = ElemExternalFigure(id.split(':').first, args: id.contains(':') ? id.split(':')[1].split(',') : const []);
      tester.view.physicalSize = const Size(800, 520);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(MediaQuery(
        data: MediaQueryData(size: const Size(800, 520), disableAnimations: reduce),
        child: MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 400, height: 260, child: Builder(builder: (c) => ElemExternalFigures.build(c, f)))))),
      ));
      await tester.pump();
    }

    testWidgets('저어 보기 · 돌 넣기 · 마개 열기 버튼이 동작한다', (tester) async {
      for (final (id, label) in [('sci_cup:stir', '저어 보기'), ('sci_cylinder', '돌 넣기'), ('sci_cup:funnel', '마개 열기')]) {
        await fig(tester, id);
        expect(find.textContaining(label), findsOneWidget, reason: id);
        await tester.tap(find.textContaining(label));
        await tester.pump(const Duration(seconds: 4));
        expect(tester.takeException(), isNull, reason: id);
      }
      tester.view.resetPhysicalSize();
    });

    testWidgets('애니메이션 줄이기: 바로 마지막 모습(프레임 예약 없음)', (tester) async {
      for (final id in ['sci_heat:mix', 'sci_solcurve:60,20,100', 'sci_distill', 'sci_chroma', 'sci_cool', 'sci_dissolve']) {
        await fig(tester, id, reduce: true);
        expect(tester.binding.hasScheduledFrame, isFalse, reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
      tester.view.resetPhysicalSize();
    });
  });

  group('다듬기 · 진도 이주', () {
    test('호롱이 얼굴 자산이 열린다', () async {
      registerFigures();
      final data = await rootBundle.load(kMidSciHorongFace);
      expect(data.lengthInBytes, greaterThan(1000));
    });

    testWidgets('개념 화면에 호롱이 얼굴이 보이고, A− A+는 한 줄, 칩은 한글 단계', (tester) async {
      ElemPageMotion.enabled = false;
      final n = ms.nodes.first;
      await pumpMidSciV2(tester, MathConceptNodeScreen(unit: g2u08, node: n), const Size(1280, 800), 1);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      final images = tester.widgetList<Image>(find.byType(Image));
      expect(
        images.any((i) => i.image is AssetImage && (i.image as AssetImage).assetName == kMidSciHorongFace),
        isTrue,
        reason: '호롱이 얼굴 자산이 Image에 있어야 해요',
      );
      expect(find.text('물질의 특성 · 1차시 개념'), findsOneWidget);
      expect(find.text('A−'), findsOneWidget);
      expect(find.text('A+'), findsOneWidget);
      expect(find.text('시작'), findsWidgets);
      expect(find.byKey(const ValueKey('elem-step-picker')), findsOneWidget); // t3232u: 단계는 상단 「단계 ▾」 칩
      expect(find.text('Step 1'), findsNothing);
      expect(find.text('이전'), findsOneWidget);
      expect(find.text('다음'), findsOneWidget);
      // 단추 글자가 한글 글꼴(Roboto로 올린 나눔)로 그려진다
      final next = tester.renderObject<RenderParagraph>(find.text('다음').first);
      final fam = next.text.style?.fontFamily ?? DefaultTextStyle.of(tester.element(find.text('다음').first)).style.fontFamily;
      expect(fam, isNotNull);
      expect(['Roboto', 'Nanum', 'K', 'Noto Sans KR'].contains(fam) || (next.text.style?.fontFamilyFallback ?? []).contains('Roboto'), isTrue, reason: 'fontFamily=$fam style=${next.text.style}');
      tester.view.resetPhysicalSize();
      ElemPageMotion.enabled = true;
    });

    test('예전 6칸 완주는 8칸 완주로 옮기고, 덜 마친 값은 그대로다', () async {
      expect(allUnits[7].title, '물질의 특성');
      expect(MidSciV2ProgressStore.migrateDone(g2u08, 6), 8);
      expect(MidSciV2ProgressStore.migrateDone(g2u08, 5), 5);
      expect(MidSciV2ProgressStore.migrateDone(g2u08, 0), 0);
      expect(MidSciV2ProgressStore.migrateDone(g2u08, 8), 8);
      final classic = allUnits.where((u) => u.mathStyle == null).toList(); // 칸 수가 그대로인 단원(모두 새 방식이면 건너뜀)
      if (classic.isNotEmpty) expect(MidSciV2ProgressStore.migrateDone(classic.first, 6), 6);
      SharedPreferences.setMockInitialValues({'mid_sci_v2_u08:done': 6});
      final sp = await SharedPreferences.getInstance();
      final store = MidSciV2ProgressStore(prefs: sp);
      expect(await store.load(7), 8);
      expect(sp.getInt('mid_sci_v2_u08:done'), 8);
    });

    test('이주로 완주가 되어도 구슬은 다시 주지 않는다', () async {
      final orbs = <String>[];
      final hook = MidSciV2RewardHook(
        earnOrb: (amount, {required reason, dedupeKey}) async {
          if (orbs.contains(dedupeKey)) return false;
          orbs.add(dedupeKey!);
          return true;
        },
        dropShard: ({required correct, required total, dedupeKey}) async => 0,
      );
      // 예전에 6칸 완주 보상을 이미 받음
      orbs.add(MidSciV2Rewards.unitKey(sciUnitId(7)));
      expect(await hook.onNodeDone(7, 8), isNull);
      expect(orbs, [MidSciV2Rewards.unitKey(sciUnitId(7))]);
    });
  });

}

void registerFigures() => g2u08Plan(g2u08Sources['lesson1']!);
