// 중등 과학(새 23단원) 수학학습소 흐름 단원 시험 공용 틀(배치 단원 g2u14 · … 에서 함께 쓴다).
// 원고 규칙 · 그림 등록 · 전 쪽 걸어 보기(3 크기 × 100/130 %) · 두 번 풀이 · 단원 흐름 · 직접 해 보기 · 움직임 줄이기 · 진도 이주 · 구슬.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_progress.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_rewards.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/flow.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/math_nodes.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/screens.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart';

import 'mid_sci_v2_test_helpers.dart';

const kitSizes = [Size(800, 360), Size(915, 412), Size(1280, 800)];
const kitScales = [1.0, 1.3];

class SciMathUnitCase {
  const SciMathUnitCase({
    required this.unit,
    required this.grade,
    required this.prefix,
    required this.sources,
    required this.plan,
    required this.figureNames,
    required this.doers,
    required this.stills,
    required this.terms,
    required this.advancedOnly,
    required this.directAnswer,
    required this.linksId,
  });
  final UnitSpec unit;
  final SciGrade grade;

  /// 그림 이름 · 단추 키 앞말(예: u14).
  final String prefix;
  final Map<String, String> sources;
  final ElemLessonPlan Function(String raw) plan;
  final List<String> figureNames;

  /// (그림 id, 움직임 단추 글) — 예상하기 쪽(try 빼면)에는 단추가 없어야 한다.
  final List<(String, String)> doers;

  /// 정지 그림 id(움직임 줄이기에서 프레임 예약 없음).
  final List<String> stills;

  /// 성취기준 · 감사 빈칸 용어.
  final List<String> terms;

  /// 본문(개념 대사)에는 나오면 안 되는 심화 · 범위 밖 말(보충 심화과정 쪽에만).
  final List<String> advancedOnly;

  /// 첫 두 번 풀이 문제를 직접 풀 때 누를 숫자.
  final String directAnswer;

  /// 넓은 연관 지도 그림 id(예: u14_links:11).
  final String linksId;
}

ElemLessonPlan _only(ElemLessonPlan p, List<ElemConceptStep> steps) => ElemLessonPlan(unitId: p.unitId, treeId: p.treeId, title: p.title, steps: steps);

Future<List<String>> _walk(WidgetTester tester, ElemLessonPlan plan, Size size, double sc, String tag) async {
  final fails = <String>[];
  await pumpMidSciV2(tester, ElemStepConceptView(title: '개념', plan: plan, finishLabel: '단원 지도로', onFinish: () {}), size, sc);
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

void runSciMathUnitSuite(SciMathUnitCase u, {void Function()? extra}) {
  setUpAll(loadMidSciV2Fonts);
  final MathStyleSpec ms = u.unit.mathStyle!;
  final plans = {for (final e in u.sources.entries) e.key: u.plan(e.value)};
  final index = allUnits.indexOf(u.unit);
  int nodeOf(MathNodeKind k, [int nth = 0]) => [for (var i = 0; i < ms.nodes.length; i++) if (ms.nodes[i].kind == k) i][nth];

  group('원고 규칙', () {
    test('7개 원고가 모두 읽히고 쪽 수가 맞다(개념 6쪽 + 심화과정 보충 1, 정리 4쪽)', () {
      for (final k in ['lesson1', 'lesson2', 'lesson3', 'lesson4']) {
        expect(plans[k]!.steps.where((s) => !s.isIntro).length, 6, reason: k);
        expect(plans[k]!.supplements, hasLength(1), reason: k);
        expect(plans[k]!.supplements.single.title, contains('심화과정'), reason: k);
      }
      expect(plans['wrap']!.steps.where((s) => !s.isIntro).length, 4);
    });

    test('금지어: 장면 · 은설/흑설 · 고양이 없음, 호롱이만 말한다', () {
      for (final e in u.sources.entries) {
        for (final w in ['장면', '은설', '흑설', '고양이']) {
          expect(e.value.contains(w), isFalse, reason: '${e.key}: $w');
        }
        for (final line in e.value.split('\n')) {
          expect(RegExp(r'^(학생|선생님|은설|흑설)\s*:').hasMatch(line.trim()), isFalse, reason: '${e.key}: $line');
        }
      }
    });

    test('개념 쪽은 핵심 먼저 → 곳에서 시작(「첫 번째는 …」) → 까닭(왜 이걸 알아야)', () {
      for (final k in ['lesson1', 'lesson2', 'lesson3', 'lesson4']) {
        final p = plans[k]!;
        final first = p.steps.firstWhere((s) => !s.isIntro);
        expect(first.beats.first.speech.contains('핵심부터'), isTrue, reason: '$k 첫 대사는 핵심부터');
        expect(p.steps.any((s) => s.beats.any((b) => b.speech.startsWith('첫 번째는'))), isTrue, reason: '$k 곳에서 시작');
        expect(p.steps.any((s) => s.beats.any((b) => b.speech.contains('왜 이걸 알아야'))), isTrue, reason: '$k 까닭');
      }
    });

    test('표로 정리한 뒤에는 호롱이 까닭 · 원리를 풀어 준다', () {
      for (final k in ['lesson1', 'lesson2', 'lesson3', 'lesson4', 'wrap']) {
        for (final s in plans[k]!.steps) {
          for (var i = 0; i < s.beats.length; i++) {
            if (s.beats[i].figure is! ElemTableFigure) continue;
            final after = s.beats.skip(i).map((b) => b.speech).join(' ');
            expect(RegExp('까닭|원리|때문').hasMatch(after), isTrue, reason: '$k ${s.title}: 표 뒤 까닭 풀이');
          }
        }
      }
    });

    test('성취기준 · 감사 빈칸 용어가 모두 들어 있고, 심화 내용은 본문에 없다', () {
      final all = u.sources.values.join('\n');
      for (final t in [...u.terms, '심화과정']) {
        expect(all.contains(t), isTrue, reason: t);
      }
      for (final k in plans.keys) {
        for (final s in plans[k]!.steps) {
          for (final b in s.beats) {
            for (final w in u.advancedOnly) {
              expect(b.speech.contains(w), isFalse, reason: '$k ${s.title}: 본문에 심화 내용 $w');
            }
          }
        }
      }
    });

    test('단위는 숫자와 띄어 쓰고, 빼기는 − · 곱하기는 × 기호를 쓴다', () {
      for (final e in u.sources.entries) {
        for (final line in e.value.split('\n')) {
          if (line.startsWith('그림: ext:')) continue;
          expect(RegExp(r'\d(cm|%|mA|kWh|Wh|Ω|V\b|W\b)').hasMatch(line), isFalse, reason: '${e.key}: 단위 띄어쓰기 $line');
          expect(RegExp(r'\d\s-\s\d').hasMatch(line), isFalse, reason: '${e.key}: 하이픈 빼기 $line');
          expect(RegExp(r'\d\s?[x*]\s?\d').hasMatch(line), isFalse, reason: '${e.key}: 곱하기는 × $line');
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
            if (p.isChoice) expect(p.choices.contains(p.answer), isTrue, reason: '${e.key} ${p.question}');
          }
        }
      }
    });

    test('예상하기: 직접 해 보기 그림(try)은 예상 물음 뒤에만 나온다(답이 먼저 안 보임)', () {
      for (final e in plans.entries) {
        for (final s in e.value.steps) {
          final beats = s.beats;
          for (var i = 0; i < beats.length; i++) {
            final f = beats[i].figure;
            if (f is ElemExternalFigure && f.args.contains('try')) {
              expect(beats.take(i).any((b) => b.prompt?.isChoice ?? false), isTrue, reason: '${e.key} ${s.title}: ${f.name} 앞에 예상 물음');
            }
          }
        }
      }
    });

    test('그림: ext 그림은 모두 등록되어 있고, 이름은 단원 앞말로 시작한다', () {
      var n = 0;
      for (final p in plans.values) {
        for (final s in [...p.steps, ...p.supplements]) {
          for (final b in s.beats) {
            final f = b.figure;
            if (f is ElemExternalFigure) {
              n++;
              expect(ElemExternalFigures.has(f.name), isTrue, reason: f.name);
              expect(f.name.startsWith('${u.prefix}_') || f.name == 'msci_branch', isTrue, reason: f.name);
              if (f.name != 'msci_branch') expect(u.figureNames, contains(f.name));
            }
          }
        }
      }
      expect(n, greaterThan(25));
    });

    test('두 번 풀이 2개: 1회차 설명 3가지 · 2회차 걸음마다 보기 · 답 = 직접 풀기 답 · 다른 방법 비교', () {
      final probs = [for (final n in ms.nodes) if (n.twoPass != null) n.twoPass!];
      expect(probs, hasLength(2));
      for (final tp in probs) {
        expect(tp.guide.asked, isNotEmpty);
        expect(tp.guide.data, isNotEmpty);
        expect(tp.guide.firstMove, isNotEmpty);
        expect(tp.guide.steps.length, inInclusiveRange(2, 4));
        for (final st in tp.guide.steps) {
          expect(st.answer, inInclusiveRange(0, st.choices.length - 1));
          expect(st.ifRight, isNotEmpty);
          expect(st.ifWrong, isNotEmpty);
        }
        expect(tp.guide.handoff.contains('다른 방법'), isTrue);
        final solve = tp.solve().steps.expand((s) => s.beats).map((b) => b.prompt).whereType<ElemStepPrompt>().single;
        expect(solve.answer, tp.problem.answer);
      }
      expect(probs.first.problem.answer, u.directAnswer);
    });

    test('노드 9개 · 학년 색 · 문제 노드는 기존 Step 3개를 모두 쓴다 · 문장형 보기 넓게', () {
      expect(UnitFlowScreen.nodeCount(u.unit), 9);
      expect(u.unit.accent, u.grade.color);
      expect({for (final n in ms.nodes) if (n.step != null) n.step}, {0, 1, 2});
      expect(ms.wideChoices, isTrue);
      expect(ms.nodes.where((n) => n.kind == MathNodeKind.concept), hasLength(4));
      expect(ms.nodes.last.kind, MathNodeKind.wrap);
    });
    extra?.call();
  });

  group('전 쪽 걸어 보기 (넘침 0)', () {
    for (final e in u.sources.keys) {
      for (final size in kitSizes) {
        for (final sc in kitScales) {
          testWidgets('$e · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
            ElemPageMotion.enabled = false;
            final p = plans[e]!;
            final fails = await _walk(tester, p, size, sc, e);
            if (p.supplements.isNotEmpty) fails.addAll(await _walk(tester, _only(p, p.supplements), size, sc, '$e 보충'));
            tester.view.resetPhysicalSize();
            ElemPageMotion.enabled = true;
            expect(fails, isEmpty, reason: fails.join('\n'));
          });
        }
      }
    }
  });

  group('두 번 풀이 · 문제 노드', () {
    for (final size in kitSizes) {
      for (final sc in kitScales) {
        testWidgets('두 번 풀이 끝까지 · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
          ElemPageMotion.enabled = false;
          final fails = <String>[];
          for (final n in ms.nodes.where((n) => n.twoPass != null)) {
            await pumpMidSciV2(tester, MathProblemNodeScreen(unit: u.unit, node: n), size, sc);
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
      await pumpMidSciV2(tester, MathProblemNodeScreen(unit: u.unit, node: n, initialPhase: 1), const Size(1280, 800), 1);
      for (final ch in u.directAnswer.split('')) {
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
    for (final size in kitSizes) {
      for (final sc in kitScales) {
        testWidgets('지도 9노드 · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
          final fails = <String>[];
          for (final d in [0, 4, 8, 9]) {
            await pumpMidSciV2(tester, UnitRoadmapScreen(unit: u.unit, done: d), size, sc);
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

    testWidgets('지도에서 노드를 열면 수학 개념 틀 · 두 번 풀이 · Step · 인터랙션이 열린다', (tester) async {
      SharedPreferences.setMockInitialValues({'mid_sci_v2_prereq:${u.unit.badge}:${u.unit.title}': 'pass:1/1'});
      final concept = [for (var i = 0; i < ms.nodes.length; i++) if (ms.nodes[i].lesson != null) i];
      for (final i in concept) {
        await pumpMidSciV2(tester, UnitFlowScreen(unit: u.unit, initialDone: 9), const Size(1280, 800), 1);
        await tester.ensureVisible(find.byKey(ValueKey('roadNode$i'))); await tester.pump(); await tester.tap(find.byKey(ValueKey('roadNode$i')));
        await tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 3));
        expect(find.byType(ElemStepConceptView), findsOneWidget, reason: 'node $i');
      }
      for (var i = 0; i < ms.nodes.length; i++) {
        final n = ms.nodes[i];
        if (n.kind != MathNodeKind.problem) continue;
        await pumpMidSciV2(tester, UnitFlowScreen(unit: u.unit, initialDone: 9), const Size(1280, 800), 1);
        await tester.ensureVisible(find.byKey(ValueKey('roadNode$i'))); await tester.pump(); await tester.tap(find.byKey(ValueKey('roadNode$i')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        if (n.twoPass != null) {
          expect(find.byKey(const ValueKey('mathTwoPass')), findsOneWidget, reason: 'node $i');
        } else {
          expect(find.byType(StepNodeScreen), findsOneWidget, reason: 'node $i');
        }
      }
      await pumpMidSciV2(tester, UnitFlowScreen(unit: u.unit, initialDone: 9), const Size(1280, 800), 1);
      await tester.ensureVisible(find.byKey(ValueKey('roadNode${nodeOf(MathNodeKind.play)}'))); await tester.pump(); await tester.tap(find.byKey(ValueKey('roadNode${nodeOf(MathNodeKind.play)}')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(InteractionScreen), findsOneWidget);
      tester.view.resetPhysicalSize();
    });
  });

  group('직접 해 보기 · 움직임 줄이기', () {
    Future<void> fig(WidgetTester tester, String id, {bool reduce = false, Size box = const Size(400, 260)}) async {
      u.plan(u.sources['lesson1']!);
      final f = ElemExternalFigure(id.split(':').first, args: id.contains(':') ? id.split(':')[1].split(',') : const []);
      tester.view.physicalSize = const Size(800, 520);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(MediaQuery(
        data: MediaQueryData(size: const Size(800, 520), disableAnimations: reduce),
        child: MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: box.width, height: box.height, child: Builder(builder: (c) => ElemExternalFigures.build(c, f)))))),
      ));
      await tester.pump();
    }

    testWidgets('직접 해 보기 단추가 동작하고, 예상하기 쪽(try 없음)에는 단추가 없다', (tester) async {
      for (final (id, label) in u.doers) {
        await fig(tester, id);
        expect(find.textContaining(label), findsOneWidget, reason: id);
        await tester.tap(find.textContaining(label));
        await tester.pump();
        await tester.pump(const Duration(seconds: 7));
        expect(tester.takeException(), isNull, reason: id);
        expect(find.text('다시 해 보기'), findsOneWidget, reason: id);
        final plain = id.replaceAll(',try', '').replaceAll(':try', '');
        await fig(tester, plain);
        expect(find.byType(FilledButton), findsNothing, reason: plain);
        expect(find.byType(IconButton), findsNothing, reason: plain);
        expect(tester.takeException(), isNull, reason: plain);
      }
      tester.view.resetPhysicalSize();
    });

    testWidgets('−/+ 단추로 값을 바꾸면 값 글이 바뀌고 예외가 없다', (tester) async {
      for (final (id, label) in u.doers) {
        await fig(tester, id);
        final inc = find.byKey(ValueKey('${u.prefix}-inc-0'));
        if (inc.evaluate().isEmpty) continue;
        final before = tester.widget<Text>(find.byKey(ValueKey('${u.prefix}-val-0'))).data;
        final dec = find.byKey(ValueKey('${u.prefix}-dec-0'));
        final canInc = tester.widget<IconButton>(inc).onPressed != null;
        await tester.tap(canInc ? inc : dec, warnIfMissed: false);
        await tester.pump();
        final after = tester.widget<Text>(find.byKey(ValueKey('${u.prefix}-val-0'))).data;
        expect(after, isNot(before), reason: id);
        await tester.tap(find.textContaining(label));
        await tester.pump(const Duration(seconds: 7));
        expect(tester.takeException(), isNull, reason: id);
      }
      tester.view.resetPhysicalSize();
    });

    testWidgets('움직임 줄이기: 단추를 누르면 바로 마지막 모습(프레임 예약 없음)', (tester) async {
      for (final (id, label) in u.doers) {
        await fig(tester, id, reduce: true);
        await tester.tap(find.textContaining(label));
        await tester.pump();
        expect(find.text('다시 해 보기'), findsOneWidget, reason: id);
        await tester.pump(const Duration(seconds: 2));
        expect(tester.binding.hasScheduledFrame, isFalse, reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
      for (final id in u.stills) {
        await fig(tester, id, reduce: true);
        expect(tester.binding.hasScheduledFrame, isFalse, reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
      tester.view.resetPhysicalSize();
    });

    testWidgets('연관 지도: 낮고 넓은 칸이면 넓은 배치(640 × 220)로 바꿔 그린다', (tester) async {
      for (final box in [const Size(410, 140), const Size(400, 260), const Size(600, 380)]) {
        await fig(tester, u.linksId, box: box);
        expect(tester.takeException(), isNull, reason: '$box');
        final stage = tester.widget<ElemFigureStage>(find.byType(ElemFigureStage));
        expect(stage.design, ElemFigureStageAdaptive.isWide(box) ? const Size(640, 220) : const Size(400, 260), reason: '$box');
      }
      tester.view.resetPhysicalSize();
    });
  });

  group('진도 이주 · 구슬', () {
    test('예전 6칸 완주는 9칸 완주로 옮기고, 덜 마친 값은 그대로다', () async {
      expect(index, greaterThanOrEqualTo(0));
      expect(MidSciV2ProgressStore.migrateDone(u.unit, 6), 9);
      expect(MidSciV2ProgressStore.migrateDone(u.unit, 5), 5);
      expect(MidSciV2ProgressStore.migrateDone(u.unit, 0), 0);
      expect(MidSciV2ProgressStore.migrateDone(u.unit, 9), 9);
      final key = MidSciV2Keys.done(sciUnitId(index));
      SharedPreferences.setMockInitialValues({key: 6});
      final sp = await SharedPreferences.getInstance();
      final store = MidSciV2ProgressStore(prefs: sp);
      expect(await store.load(index), 9);
      expect(sp.getInt(key), 9);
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
      orbs.add(MidSciV2Rewards.unitKey(sciUnitId(index)));
      expect(await hook.onNodeDone(index, 9), isNull);
      expect(orbs, [MidSciV2Rewards.unitKey(sciUnitId(index))]);
    });
  });
}
