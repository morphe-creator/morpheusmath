// 중과 (11) 물질의 구성 · 수학학습소 흐름: 원고 규칙 · 성취기준 용어 · 화학식 표기 · 그림 등록 · 전 쪽 걸어 보기(넘침 0) · 두 번 풀이 · 단원 흐름 · 직접 해 보기 · 애니메이션 줄이기 · 진도 이주.
import 'package:flutter/material.dart';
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
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2_u11_atoms_ions.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u11_math/g2u11_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g2u11_math/g2u11_figures.dart' show kU11Elements;

import 'mid_sci_v2_test_helpers.dart';

const sizes = [Size(800, 360), Size(915, 412), Size(1280, 800)];
const scales = [1.0, 1.3];

ElemLessonPlan only(ElemLessonPlan p, List<ElemConceptStep> steps) =>
    ElemLessonPlan(unitId: p.unitId, treeId: p.treeId, title: p.title, steps: steps);

/// 한 계획의 모든 쪽 · 모든 대사를 정답으로 넘기며 예외(넘침 포함)를 모은다.
Future<List<String>> walk(WidgetTester tester, ElemLessonPlan plan, Size size, double sc, String tag) async {
  final fails = <String>[];
  await pumpMidSciV2(tester, ElemStepConceptView(title: '물질의 구성 · 1차시 개념', plan: plan, finishLabel: '단원 지도로', onFinish: () {}), size, sc);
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
  final ms = g2u11.mathStyle!;
  final plans = {for (final e in g2u11Sources.entries) e.key: g2u11Plan(e.value)};
  final u11Index = allUnits.indexOf(g2u11);

  group('원고 규칙', () {
    test('7개 원고가 모두 읽히고 쪽 수가 맞다', () {
      expect(plans['lesson1']!.steps.where((s) => !s.isIntro).length, 7);
      expect(plans['lesson2']!.steps.where((s) => !s.isIntro).length, 5);
      expect(plans['lesson3']!.steps.where((s) => !s.isIntro).length, 6);
      expect(plans['lesson4']!.steps.where((s) => !s.isIntro).length, 7);
      expect(plans['wrap']!.steps.where((s) => !s.isIntro).length, 4);
      for (final k in ['lesson1', 'lesson2', 'lesson4']) {
        expect(plans[k]!.supplements, hasLength(1), reason: k);
      }
    });

    test('금지어: 장면 · 은설/흑설 · 고양이 귀 없음, 호롱이만 말한다', () {
      for (final e in g2u11Sources.entries) {
        for (final w in ['장면', '은설', '흑설', '고양이']) {
          expect(e.value.contains(w), isFalse, reason: '${e.key}: $w');
        }
        for (final line in e.value.split('\n')) {
          expect(RegExp(r'^(학생|선생님|은설|흑설)\s*:').hasMatch(line.trim()), isFalse, reason: '${e.key}: $line');
        }
      }
    });

    test('개념 쪽은 핵심 먼저 → 곳에서 시작(「첫 번째는 …이에요」)', () {
      for (final k in ['lesson1', 'lesson2', 'lesson3', 'lesson4']) {
        final p = plans[k]!;
        final first = p.steps.firstWhere((s) => !s.isIntro);
        expect(first.beats.first.speech.contains('핵심부터'), isTrue, reason: '$k 첫 대사는 핵심부터');
        expect(p.steps.any((s) => s.beats.any((b) => b.speech.startsWith('첫 번째는'))), isTrue, reason: '$k 곳에서 시작');
      }
    });

    test('2022 성취기준(9과11-01~04) · 감사 빈칸 용어가 모두 들어 있다', () {
      final all = g2u11Sources.values.join('\n');
      const terms = [
        '원소', '원소 기호', '화합물', '혼합물', '전기 분해', '화학식', '원자', '원자핵', '양성자', '중성자', '전자', '중성', '원자 번호', '원자 모형',
        '주기율표', '주기', '족', '금속', '비금속', '알칼리 금속', '비활성 기체', '분자', '이온', '양이온', '음이온', '염화 이온', '나트륨 이온',
        '전류', '전기력', '과망가니즈산 이온', '구리 이온', '염화 나트륨', '심화과정', '불꽃 반응', '앙금',
      ];
      for (final t in terms) {
        expect(all.contains(t), isTrue, reason: t);
      }
      for (final k in ['lesson1', 'lesson2', 'lesson4']) {
        expect(plans[k]!.supplements.single.title, contains('심화과정'), reason: k);
      }
      // 2015 개정 내용(불꽃 반응 · 앙금)은 심화과정 쪽에만
      for (final k in plans.keys) {
        for (final s in plans[k]!.steps) {
          for (final b in s.beats) {
            expect(b.speech.contains('불꽃 반응') || b.speech.contains('앙금'), isFalse, reason: '$k ${s.title}: 본문에 2015 내용');
          }
        }
      }
    });

    test('화학식 · 이온은 아래 · 위 첨자로 쓴다(H2O · Na+ 같은 평문 없음)', () {
      for (final e in g2u11Sources.entries) {
        for (final line in e.value.split('\n')) {
          if (line.startsWith('그림: ext:')) continue;
          expect(RegExp(r'\b(H|O|C|N|Cl|Na|Mg|Ca|Cu|S)\d').hasMatch(line), isFalse, reason: '${e.key}: $line');
          expect(RegExp(r'\b(Na|Cl|Mg|Ca|Cu|K|O|S)(\+|-|\^)').hasMatch(line), isFalse, reason: '${e.key}: $line');
        }
      }
    });

    test('물음마다 정답 · 힌트 · 풀이가 있고 보기 정답은 보기 안에 있다, 수 답은 깔끔한 정수', () {
      for (final e in plans.entries) {
        for (final s in [...e.value.steps, ...e.value.supplements]) {
          for (final b in s.beats) {
            final p = b.prompt;
            if (p == null) continue;
            if (!p.isChoice) expect(int.tryParse(p.answer), isNotNull, reason: '${e.key} ${p.question} = ${p.answer}');
            if (p.aid?.worked != null) continue;
            expect(p.hint, isNotEmpty, reason: '${e.key} ${s.title}');
            expect(p.reveal, isNotEmpty, reason: '${e.key} ${s.title}');
            if (p.isChoice) expect(p.choices.contains(p.answer) || int.tryParse(p.answer) != null, isTrue, reason: '${e.key} ${p.question}');
          }
        }
      }
    });

    test('그림: ext 그림은 모두 등록되어 있고, 물질의 특성 그림 이름과 겹치지 않는다', () {
      var n = 0;
      for (final p in plans.values) {
        for (final s in [...p.steps, ...p.supplements]) {
          for (final b in s.beats) {
            final f = b.figure;
            if (f is ElemExternalFigure) {
              n++;
              expect(ElemExternalFigures.has(f.name), isTrue, reason: f.name);
              expect(f.name.startsWith('u11_') || f.name == 'msci_branch', isTrue, reason: f.name);
            }
          }
        }
      }
      expect(n, greaterThan(30));
    });

    test('두 번 풀이 답 = 직접 풀기 답, 계산이 맞다', () {
      final probs = [for (final n in ms.nodes) if (n.twoPass != null) n.twoPass!];
      expect(probs, hasLength(2));
      expect(probs[0].problem.answer, '${20 - 18}');
      expect(probs[1].problem.answer, '${40 ~/ (3 + 2)}');
      for (final tp in probs) {
        final solve = tp.solve().steps.expand((s) => s.beats).map((b) => b.prompt).whereType<ElemStepPrompt>().single;
        expect(solve.answer, tp.problem.answer);
      }
    });

    test('노드 9개 · 학년 색(중2) · 문제 노드는 기존 Step 3개를 모두 쓴다', () {
      expect(UnitFlowScreen.nodeCount(g2u11), 9);
      expect(g2u11.accent, SciGrade.g2.color);
      expect({for (final n in ms.nodes) if (n.step != null) n.step}, {0, 1, 2});
    });
  });

  group('전 쪽 걸어 보기 (넘침 0)', () {
    for (final e in g2u11Sources.keys) {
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
            await pumpMidSciV2(tester, MathProblemNodeScreen(unit: g2u11, node: n), size, sc);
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
      await pumpMidSciV2(tester, MathProblemNodeScreen(unit: g2u11, node: n, initialPhase: 1), const Size(1280, 800), 1);
      await tester.tap(find.byKey(const ValueKey('elem-key-2')));
      await tester.pump();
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
        testWidgets('지도 9노드 · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
          final fails = <String>[];
          for (final d in [0, 4, 8, 9]) {
            await pumpMidSciV2(tester, UnitRoadmapScreen(unit: g2u11, done: d), size, sc);
            final ex = tester.takeException();
            if (ex != null) fails.add('done$d: ${ex.toString().split('\n').first}');
          }
          for (var i = 0; i < 9; i++) {
            expect(find.byKey(ValueKey('roadNode$i')), findsOneWidget);
          }
          tester.view.resetPhysicalSize();
          expect(fails, isEmpty, reason: fails.join('\n'));
        });
      }
    }

    testWidgets('지도에서 노드를 열면 수학 개념 틀 · 두 번 풀이 · 인터랙션이 열린다', (tester) async {
      SharedPreferences.setMockInitialValues({'mid_sci_v2_prereq:${g2u11.badge}:${g2u11.title}': 'pass:1/1'});
      for (final i in [0, 1, 2, 4, 8]) {
        await pumpMidSciV2(tester, UnitFlowScreen(unit: g2u11, initialDone: 9), const Size(1280, 800), 1);
        await tester.ensureVisible(find.byKey(ValueKey('roadNode$i'))); await tester.pump(); await tester.tap(find.byKey(ValueKey('roadNode$i')));
        await tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 3));
        expect(find.byType(ElemStepConceptView), findsOneWidget, reason: 'node $i');
      }
      for (final i in [5, 6]) {
        await pumpMidSciV2(tester, UnitFlowScreen(unit: g2u11, initialDone: 9), const Size(1280, 800), 1);
        await tester.ensureVisible(find.byKey(ValueKey('roadNode$i'))); await tester.pump(); await tester.tap(find.byKey(ValueKey('roadNode$i')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byKey(const ValueKey('mathTwoPass')), findsOneWidget, reason: 'node $i');
      }
      await pumpMidSciV2(tester, UnitFlowScreen(unit: g2u11, initialDone: 9), const Size(1280, 800), 1);
      await tester.ensureVisible(find.byKey(const ValueKey('roadNode3'))); await tester.pump(); await tester.tap(find.byKey(const ValueKey('roadNode3')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(StepNodeScreen), findsOneWidget);
      await pumpMidSciV2(tester, UnitFlowScreen(unit: g2u11, initialDone: 9), const Size(1280, 800), 1);
      await tester.ensureVisible(find.byKey(const ValueKey('roadNode7'))); await tester.pump(); await tester.tap(find.byKey(const ValueKey('roadNode7')));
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

    const doers = [
      ('u11_water:on', '전원 켜기'), ('u11_build:1,try', '양성자 넣기'), ('u11_alkali:on', '물에 넣기'), ('u11_split:on', '쪼개 보기'),
      ('u11_ionize:na,try', '전자 옮기기'), ('u11_ionize:cl,try', '전자 옮기기'), ('u11_conduct:on', '스위치 켜기'), ('u11_migrate:on', '전원 켜기'),
    ];

    testWidgets('직접 해 보기 단추 8개가 동작하고, 예상하기 쪽(off)에는 단추가 없다', (tester) async {
      for (final (id, label) in doers) {
        await fig(tester, id);
        expect(find.textContaining(label), findsOneWidget, reason: id);
        await tester.tap(find.textContaining(label));
        await tester.pump();
        await tester.pump(const Duration(seconds: 5));
        expect(tester.takeException(), isNull, reason: id);
        if (!id.startsWith('u11_build')) expect(find.text('다시 해 보기'), findsOneWidget, reason: id);
      }
      for (final id in ['u11_water:off', 'u11_alkali:off', 'u11_split:off', 'u11_conduct:off', 'u11_migrate:off', 'u11_build:1']) {
        await fig(tester, id);
        expect(find.byType(FilledButton), findsNothing, reason: id);
      }
      tester.view.resetPhysicalSize();
    });

    testWidgets('양성자 넣기: 1 → 2 → 3 이면 수소 → 헬륨 → 리튬', (tester) async {
      registerFigures();
      expect(kU11Elements[0].$2, '수소');
      expect(kU11Elements[1].$2, '헬륨');
      expect(kU11Elements[2].$2, '리튬');
      await fig(tester, 'u11_build:1,try');
      await tester.tap(find.textContaining('양성자 넣기'));
      await tester.pump();
      await tester.tap(find.textContaining('양성자 넣기'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      tester.view.resetPhysicalSize();
    });

    testWidgets('애니메이션 줄이기: 단추를 누르면 바로 마지막 모습(프레임 예약 없음)', (tester) async {
      for (final (id, label) in doers) {
        await fig(tester, id, reduce: true);
        await tester.tap(find.textContaining(label));
        await tester.pump();
        // 움직임 줄이기: 한 번 그리면 곧바로 끝 모습(「다시 해 보기」)
        if (!id.startsWith('u11_build')) expect(find.text('다시 해 보기'), findsOneWidget, reason: id);
        await tester.pump(const Duration(seconds: 2)); // 단추 물결(잉크) 효과가 끝나면
        expect(tester.binding.hasScheduledFrame, isFalse, reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
      for (final id in ['u11_ptable:metal', 'u11_mol:h2,o2,h2o,co2', 'u11_mol:nacl', 'u11_formula', 'u11_ionize:mg,ion', 'u11_migline:3,2,4', 'u11_links:10', 'u11_atom:3,8,10', 'u11_scale']) {
        await fig(tester, id, reduce: true);
        expect(tester.binding.hasScheduledFrame, isFalse, reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
      tester.view.resetPhysicalSize();
    });
  });

  group('다듬기 · 진도 이주', () {
    testWidgets('개념 화면에 호롱이 얼굴 · 한글 단계 칩 · 제목', (tester) async {
      ElemPageMotion.enabled = false;
      await pumpMidSciV2(tester, MathConceptNodeScreen(unit: g2u11, node: ms.nodes.first), const Size(1280, 800), 1);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      final images = tester.widgetList<Image>(find.byType(Image));
      expect(images.any((i) => i.image is AssetImage && (i.image as AssetImage).assetName == kMidSciHorongFace), isTrue);
      expect(find.byKey(const ValueKey('elem-step-picker')), findsOneWidget); // t3232u: 단계는 상단 「단계 ▾」 칩
      expect(find.text('Step 1'), findsNothing);
      ElemPageMotion.enabled = true;
      tester.view.resetPhysicalSize();
    });

    test('예전 6칸 완주는 9칸 완주로 옮기고, 덜 마친 값은 그대로다', () async {
      expect(u11Index, 10);
      expect(MidSciV2ProgressStore.migrateDone(g2u11, 6), 9);
      expect(MidSciV2ProgressStore.migrateDone(g2u11, 5), 5);
      expect(MidSciV2ProgressStore.migrateDone(g2u11, 0), 0);
      expect(MidSciV2ProgressStore.migrateDone(g2u11, 9), 9);
      SharedPreferences.setMockInitialValues({'mid_sci_v2_u11:done': 6});
      final sp = await SharedPreferences.getInstance();
      final store = MidSciV2ProgressStore(prefs: sp);
      expect(await store.load(u11Index), 9);
      expect(sp.getInt('mid_sci_v2_u11:done'), 9);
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
      orbs.add(MidSciV2Rewards.unitKey(sciUnitId(u11Index)));
      expect(await hook.onNodeDone(u11Index, 9), isNull);
      expect(orbs, [MidSciV2Rewards.unitKey(sciUnitId(u11Index))]);
    });
  });
}

void registerFigures() => g2u11Plan(g2u11Sources['lesson1']!);
