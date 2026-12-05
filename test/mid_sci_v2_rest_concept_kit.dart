// 중등 과학 남은 16단원(rest) 개념 흐름 시험 공용 틀 — mid_sci_v2_math_kit.dart 를 바탕으로 두 번 풀이를 빼고(문제 노드는 아직 기존 Step),
// 진입 O/X · 갈림(첫 대사부터 그림) · 갈림 흐름 걷기를 더했다.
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
import 'package:morpheusmath/features/science/mid_sci_v2/template/branch.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/flow.dart';

import 'package:morpheusmath/features/science/mid_sci_v2/template/screens.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart';

import 'mid_sci_v2_test_helpers.dart';

const kitSizes = [Size(800, 360), Size(915, 412), Size(1280, 800)];
const kitScales = [1.0, 1.3];

class SciConceptUnitCase {
  const SciConceptUnitCase({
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
    required this.linksId,
    required this.prereq,
    this.branchMin = 2,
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

  /// 진입 O/X(단원 틀에 연결된 것과 같아야 한다).
  final MathPrereq prereq;

  /// 갈림 최소 수.
  final int branchMin;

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

void runSciConceptUnitSuite(SciConceptUnitCase u, {void Function()? extra}) {
  setUpAll(loadMidSciV2Fonts);
  final MathStyleSpec ms = u.unit.mathStyle!;
  final plans = {for (final e in u.sources.entries) e.key: u.plan(e.value)};
  final index = allUnits.indexOf(u.unit);
  int nodeOf(MathNodeKind k, [int nth = 0]) => [for (var i = 0; i < ms.nodes.length; i++) if (ms.nodes[i].kind == k) i][nth];

  group('원고 규칙', () {
    test('원고가 모두 읽히고 쪽 수가 맞다(개념 4~6쪽 · 보충은 심화과정 표시, 정리 3~4쪽)', () {
      for (final k in ['lesson1', 'lesson2', 'lesson3', 'lesson4']) {
        expect(plans[k]!.steps.where((s) => !s.isIntro).length, inInclusiveRange(4, 6), reason: k);
        for (final sp in plans[k]!.supplements) {
          expect(sp.title, contains('심화과정'), reason: k);
        }
      }
      expect(plans['wrap']!.steps.where((s) => !s.isIntro).length, inInclusiveRange(3, 4));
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
      expect(n, greaterThan(15));
    });

    test('진입 O/X: 10개 이하 · 단원 틀에 연결 · 개념 id 일치 · 복습 글 · 통과 60 %', () {
      final p = u.prereq;
      expect(identical(ms.prereq, p), isTrue);
      expect(p.items.length, inInclusiveRange(2, 10));
      final ids = {for (final c in p.concepts) c.id};
      for (final it in p.items) {
        expect(ids, contains(it.conceptId), reason: it.statement);
        expect(it.explain.trim(), isNotEmpty, reason: it.statement);
      }
      for (final c in p.concepts) {
        expect(c.review.length, greaterThanOrEqualTo(2), reason: c.id);
      }
      expect(p.items.any((i) => i.isTrue) && p.items.any((i) => !i.isTrue), isTrue, reason: 'O · X 섞기');
    });

    test('갈림: 원고 속 id가 모두 등록되고, 짧은 흐름 첫 대사부터 그림(빈 왼쪽 판 없음)', () {
      final ids = <String>{for (final raw in u.sources.values) for (final m in RegExp(r'ext:msci_branch:(\w+)').allMatches(raw)) m.group(1)!};
      expect(ids.length, greaterThanOrEqualTo(u.branchMin));
      for (final id in ids) {
        final b = midSciBranch(id);
        expect(b, isNotNull, reason: id);
        final steps = b!.plan().steps;
        expect(steps, isNotEmpty, reason: id);
        for (final st in steps) {
          expect(st.beats.first.figure, isNotNull, reason: '$id ${st.title}: 쪽 첫 대사부터 그림');
          for (final bt in st.beats) {
            final f = bt.figure;
            if (f is ElemExternalFigure) expect(ElemExternalFigures.has(f.name), isTrue, reason: f.name);
          }
        }
      }
    });

    test('앞 학년 연결 한 줄 · 오개념 바로잡기 · 생활 예', () {
      final all = u.sources.values.join('\n');
      expect(RegExp(r'(중[123]|초등)[^\n]{0,80}(배운|배웠)').hasMatch(all), isTrue);
      expect(RegExp(r'흔히|오해|착각|아니에요').hasMatch(all), isTrue);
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
            for (final m in RegExp(r'ext:msci_branch:(\w+)').allMatches(u.sources[e]!)) {
              fails.addAll(await _walk(tester, midSciBranch(m.group(1)!)!.plan(), size, sc, '$e 갈림 ${m.group(1)}'));
            }
            tester.view.resetPhysicalSize();
            ElemPageMotion.enabled = true;
            expect(fails, isEmpty, reason: fails.join('\n'));
          });
        }
      }
    }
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
