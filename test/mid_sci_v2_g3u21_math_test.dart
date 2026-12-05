// 중과 (21) 생식과 유전 · 수학학습소 흐름: 원고 규칙 · 성취기준 용어 · 단위 표기 · 그림 등록 · 전 쪽 걸어 보기(넘침 0) · 두 번 풀이 · 단원 흐름 · 직접 해 보기 · 애니메이션 줄이기 · 진도 이주 · 넓은 연관 지도.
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
import 'package:morpheusmath/features/science/mid_sci_v2/units/g1_u05_force.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u21_heredity.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u21_math/g3u21_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u21_math/g3u21_figures.dart';

import 'mid_sci_v2_test_helpers.dart';

const sizes = [Size(800, 360), Size(915, 412), Size(1280, 800)];
const scales = [1.0, 1.3];

ElemLessonPlan only(ElemLessonPlan p, List<ElemConceptStep> steps) =>
    ElemLessonPlan(unitId: p.unitId, treeId: p.treeId, title: p.title, steps: steps);

/// 한 계획의 모든 쪽 · 모든 대사를 정답으로 넘기며 예외(넘침 포함)를 모은다.
Future<List<String>> walk(WidgetTester tester, ElemLessonPlan plan, Size size, double sc, String tag) async {
  final fails = <String>[];
  await pumpMidSciV2(tester, ElemStepConceptView(title: '생식과 유전 · 1차시 개념', plan: plan, finishLabel: '단원 지도로', onFinish: () {}), size, sc);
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
  final ms = g3u21.mathStyle!;
  final plans = {for (final e in g3u21Sources.entries) e.key: g3u21Plan(e.value)};
  final u21Index = allUnits.indexOf(g3u21);

  group('원고 규칙', () {
    test('7개 원고가 모두 읽히고 쪽 수가 맞다', () {
      for (final k in ['lesson1', 'lesson2', 'lesson3', 'lesson4']) {
        expect(plans[k]!.steps.where((s) => !s.isIntro).length, 6, reason: k);
        expect(plans[k]!.supplements, hasLength(1), reason: k);
        expect(plans[k]!.supplements.single.title, contains('심화과정'), reason: k);
      }
      expect(plans['wrap']!.steps.where((s) => !s.isIntro).length, 4);
    });

    test('금지어: 장면 · 은설/흑설 · 고양이 귀 없음, 호롱이만 말한다', () {
      for (final e in g3u21Sources.entries) {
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
        expect(p.steps.any((s) => s.beats.any((b) => b.speech.contains('왜 이걸 알아야'))), isTrue, reason: '$k 까닭');
      }
    });

    test('2022 성취기준(9과21-01~05) · 감사 빈칸 용어가 모두 들어 있다', () {
      final all = g3u21Sources.values.join('\n');
      const terms = [
        // 21-01
        '표면적 ÷ 부피', '물질 교환', '생장', '세포 분열',
        // 21-02
        '염색체', 'DNA', '유전자', '단백질', '상동 염색체', '염색 분체', '상염색체', '성염색체', '46개', 'XX', 'XY',
        '간기', '전기', '중기', '후기', '말기', '세포질 분열', '세포판', '생장점',
        '고정', '해리', '묽은 염산', '아세트산 카민', '분리', '압착',
        '생식세포 분열', '2가 염색체', '1분열', '2분열', '딸세포 4개', '정소', '난소',
        // 21-03
        '수정', '수정란', '발생', '난할',
        // 21-04
        '형질', '대립 형질', '대립 유전자', '유전자형', '표현형', '순종', '잡종', '우성', '열성', '자가 수분', '타가 수분',
        '우열의 원리', '분리의 법칙', '3 : 1', '1 : 2 : 1', '기니피그', '초파리',
        // 21-05
        '가계도', '쌍둥이', '1란성', '2란성', '집단 조사', 'DNA 분석', '귓불', 'ABO 식 혈액형', '적록 색맹', '반성 유전', '보인자',
        '개인정보', '동의',
        '심화과정', '검정 교배', '독립의 법칙', '9 : 3 : 3 : 1', '착상',
      ];
      for (final t in terms) {
        expect(all.contains(t), isTrue, reason: t);
      }
      // 사실 점검
      expect(all.contains('후기에는 염색 분체가 갈라져'), isTrue);
      expect(all.contains('1분열에서 상동 염색체가 갈라져'), isTrue);
      expect(all.contains('2분열 전에는 DNA를 복제하지 않아요'), isTrue);
      expect(all.contains('적록 색맹 유전자는 X 염색체에 있고 정상에 대해 열성'), isTrue);
      // 고등 · 2015 내용(독립의 법칙 · 9:3:3:1 · 검정 교배 · 착상 · 다운 증후군)은 심화과정 쪽에만
      for (final k in plans.keys) {
        for (final s in plans[k]!.steps) {
          for (final b in s.beats) {
            for (final w in ['독립의 법칙', '9 : 3 : 3 : 1', '검정 교배', '착상', '다운 증후군', '혈우병']) {
              expect(b.speech.contains(w), isFalse, reason: '$k ${s.title}: 본문에 심화 내용 $w');
            }
          }
        }
      }
    });

    test('단위는 숫자와 띄어 쓰고(1 cm · 25 %), 빼기는 − 기호를 쓴다', () {
      for (final e in g3u21Sources.entries) {
        for (final line in e.value.split('\n')) {
          if (line.startsWith('그림: ext:')) continue;
          expect(RegExp(r'\d(cm|%)').hasMatch(line), isFalse, reason: '${e.key}: $line');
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
            if (p.isChoice) expect(p.choices.contains(p.answer) || int.tryParse(p.answer) != null, isTrue, reason: '${e.key} ${p.question}');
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

    test('그림: ext 그림은 모두 등록되어 있고, 이름은 u21_ 로 시작한다', () {
      var n = 0;
      for (final p in plans.values) {
        for (final s in [...p.steps, ...p.supplements]) {
          for (final b in s.beats) {
            final f = b.figure;
            if (f is ElemExternalFigure) {
              n++;
              expect(ElemExternalFigures.has(f.name), isTrue, reason: f.name);
              expect(f.name.startsWith('u21_') || f.name == 'msci_branch', isTrue, reason: f.name);
              if (f.name != 'msci_branch') expect(kMidSciG3u21FigureNames, contains(f.name));
            }
          }
        }
      }
      expect(n, greaterThan(30));
    });

    test('두 번 풀이 답 = 직접 풀기 답, 계산이 맞다', () {
      final probs = [for (final n in ms.nodes) if (n.twoPass != null) n.twoPass!];
      expect(probs, hasLength(2));
      expect(probs[0].problem.answer, '${46 ~/ 2 + 46 ~/ 2}');
      expect(probs[1].problem.answer, '${600 ~/ 3 * 2}');
      for (final tp in probs) {
        final solve = tp.solve().steps.expand((s) => s.beats).map((b) => b.prompt).whereType<ElemStepPrompt>().single;
        expect(solve.answer, tp.problem.answer);
      }
    });

    test('그림 계산: 세포 모형 · 교배 · 분열 단계 · 난할 · 가계도', () {
      expect(u21Cube(1), (6, 1, 6));
      expect(u21Cube(2), (24, 8, 3));
      expect(u21Cube(3), (54, 27, 2));
      expect(u21CrossCounts('Rr', 'Rr'), {'RR': 1, 'Rr': 2, 'rr': 1});
      expect(u21PhenoLine('Rr', 'Rr'), '둥근 : 주름진 = 3 : 1');
      expect(u21GenoLine('Rr', 'Rr'), 'RR : Rr : rr = 1 : 2 : 1');
      expect(u21PhenoLine('RR', 'rr'), '모두 둥근');
      expect(u21GenoLine('RR', 'rr'), '모두 Rr');
      expect(u21PhenoLine('Rr', 'rr'), '둥근 : 주름진 = 1 : 1');
      expect(u21PhenoLine('rr', 'rr'), '모두 주름진');
      expect(u21GenoLine('Aa', 'Aa'), 'AA : Aa : aa = 1 : 2 : 1');
      expect(u21MitosisPhase(0), '간기');
      expect(u21MitosisPhase(1), '세포질 분열');
      expect(u21MeiosisPhase(0), '시작');
      expect(u21MeiosisPhase(1), '2분열');
      expect(u21CleaveCells(3, 0), 1);
      expect(u21CleaveCells(3, 1), 8);
      expect(u21CleaveCells(4, 1), 16);
      expect(u21PedigreeRevealed(0), isEmpty);
      expect(u21PedigreeRevealed(1), {1: 'A_', 2: 'aa', 3: 'Aa', 4: 'Aa', 5: 'A_', 6: 'A_', 7: 'aa'});
    });

    test('노드 9개 · 학년 색(중3) · 문제 노드는 기존 Step 3개를 모두 쓴다', () {
      expect(UnitFlowScreen.nodeCount(g3u21), 9);
      expect(g3u21.accent, SciGrade.g3.color);
      expect(g3u21.accent, const Color(0xFFB4541C));
      expect({for (final n in ms.nodes) if (n.step != null) n.step}, {0, 1, 2});
      // 문장형 보기는 한 줄에 하나씩 크게. u201 곁가지 고침으로 g1u05 · g2u08 · g2u11 도 켰다(기본값은 여전히 false).
      expect(ms.wideChoices, isTrue);
      expect(g1u05.mathStyle!.wideChoices, isTrue);
    });
  });

  group('전 쪽 걸어 보기 (넘침 0)', () {
    for (final e in g3u21Sources.keys) {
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
            await pumpMidSciV2(tester, MathProblemNodeScreen(unit: g3u21, node: n), size, sc);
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

            // 1회차: 호롱이 걸음마다 풀어 설명(칠판이 쌓임) → 정리
            final steps = n.twoPass!.guide.steps;
            expect(steps.every((st) => (st.explain ?? '').isNotEmpty), isTrue, reason: '${n.label} 설명 글');
            await tap('elem-twopass-explain');
            for (var i = 1; i <= steps.length; i++) {
              await tap('elem-twopass-explain-next');
            }
            expect(find.byKey(ValueKey('elem-twopass-line-${steps.length - 1}')), findsOneWidget, reason: '${n.label} 1회차 칠판');
            // 2회차: 빈 칠판에서 같은 걸음을 묻는다
            await tap('elem-twopass-start');
            expect(find.byKey(const ValueKey('elem-twopass-line-0')), findsNothing, reason: '${n.label} 2회차 칠판 비움');
            for (final st in steps) {
              await tap('elem-twopass-choice-${st.answer}');
              await tap('elem-twopass-choice-${st.answer}'); // 두 번 터치 확정(t3258u)
              // 호롱이만 말한다: 학생 말풍선 없이 고른 보기 칩(✓)만
              expect(find.text('학생'), findsNothing, reason: '${n.label} 학생 말풍선');
              expect(find.byIcon(Icons.check_circle_rounded), findsWidgets, reason: '${n.label} 고른 보기 표시');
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
      await pumpMidSciV2(tester, MathProblemNodeScreen(unit: g3u21, node: n, initialPhase: 1), const Size(1280, 800), 1);
      for (final ch in ['4', '6']) {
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
        testWidgets('지도 9노드 · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
          final fails = <String>[];
          for (final d in [0, 4, 8, 9]) {
            await pumpMidSciV2(tester, UnitRoadmapScreen(unit: g3u21, done: d), size, sc);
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
      SharedPreferences.setMockInitialValues({'mid_sci_v2_prereq:${g3u21.badge}:${g3u21.title}': 'pass:1/1'});
      for (final i in [0, 2, 4, 6, 8]) {
        await pumpMidSciV2(tester, UnitFlowScreen(unit: g3u21, initialDone: 9), const Size(1280, 800), 1);
        await tester.ensureVisible(find.byKey(ValueKey('roadNode$i'))); await tester.pump(); await tester.tap(find.byKey(ValueKey('roadNode$i')));
        await tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 3));
        expect(find.byType(ElemStepConceptView), findsOneWidget, reason: 'node $i');
      }
      for (final i in [3, 5]) {
        await pumpMidSciV2(tester, UnitFlowScreen(unit: g3u21, initialDone: 9), const Size(1280, 800), 1);
        await tester.ensureVisible(find.byKey(ValueKey('roadNode$i'))); await tester.pump(); await tester.tap(find.byKey(ValueKey('roadNode$i')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byKey(const ValueKey('mathTwoPass')), findsOneWidget, reason: 'node $i');
      }
      await pumpMidSciV2(tester, UnitFlowScreen(unit: g3u21, initialDone: 9), const Size(1280, 800), 1);
      await tester.ensureVisible(find.byKey(const ValueKey('roadNode1'))); await tester.pump(); await tester.tap(find.byKey(const ValueKey('roadNode1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(StepNodeScreen), findsOneWidget);
      await pumpMidSciV2(tester, UnitFlowScreen(unit: g3u21, initialDone: 9), const Size(1280, 800), 1);
      await tester.ensureVisible(find.byKey(const ValueKey('roadNode7'))); await tester.pump(); await tester.tap(find.byKey(const ValueKey('roadNode7')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(InteractionScreen), findsOneWidget);
      tester.view.resetPhysicalSize();
    });
  });

  group('직접 해 보기 · 애니메이션 줄이기', () {
    Future<void> fig(WidgetTester tester, String id, {bool reduce = false, Size box = const Size(400, 260)}) async {
      registerFigures();
      final f = ElemExternalFigure(id.split(':').first, args: id.contains(':') ? id.split(':')[1].split(',') : const []);
      tester.view.physicalSize = const Size(800, 520);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(MediaQuery(
        data: MediaQueryData(size: const Size(800, 520), disableAnimations: reduce),
        child: MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: box.width, height: box.height, child: Builder(builder: (c) => ElemExternalFigures.build(c, f)))))),
      ));
      await tester.pump();
    }

    // 움직임 단추가 있는 그림
    const doers = [
      ('u21_mitosis:try', '분열시키기'), ('u21_meiosis:try', '분열시키기'), ('u21_cleave:3,try', '난할시키기'),
      ('u21_cross:Rr,Rr,try', '교배하기'), ('u21_pedigree:ear,try', '유전자 따라가기'),
    ];

    testWidgets('직접 해 보기 단추 5개가 동작하고, 예상하기 쪽에는 단추가 없다', (tester) async {
      for (final (id, label) in doers) {
        await fig(tester, id);
        expect(find.textContaining(label), findsOneWidget, reason: id);
        await tester.tap(find.textContaining(label));
        await tester.pump();
        await tester.pump(const Duration(seconds: 7));
        expect(tester.takeException(), isNull, reason: id);
        expect(find.text('다시 해 보기'), findsOneWidget, reason: id);
      }
      for (final id in ['u21_mitosis', 'u21_meiosis', 'u21_cube:1', 'u21_cross:RR,rr', 'u21_pedigree:ear', 'u21_cleave:4,q']) {
        await fig(tester, id);
        expect(find.byType(FilledButton), findsNothing, reason: id);
        expect(find.byType(IconButton), findsNothing, reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
      tester.view.resetPhysicalSize();
    });

    testWidgets('값 바꾸기: 세포 모형 한 변 · 난할 횟수 · 부모 유전자형', (tester) async {
      await fig(tester, 'u21_cube:1,try');
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const ValueKey('u21-inc-0')));
        await tester.pump();
      }
      expect(find.text('3 cm'), findsOneWidget);
      // 최대 3 cm 에서 + 는 꺼진다
      await tester.tap(find.byKey(const ValueKey('u21-inc-0')), warnIfMissed: false);
      await tester.pump();
      expect(find.text('3 cm'), findsOneWidget);

      await fig(tester, 'u21_cleave:3,try');
      await tester.tap(find.byKey(const ValueKey('u21-inc-0')));
      await tester.pump();
      expect(find.text('4 번'), findsOneWidget);
      await tester.tap(find.textContaining('난할시키기'));
      await tester.pump(const Duration(seconds: 4));
      expect(tester.takeException(), isNull);

      await fig(tester, 'u21_cross:Rr,Rr,try');
      await tester.tap(find.byKey(const ValueKey('u21-inc-1')));
      await tester.pump();
      expect(find.text('rr'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('u21-dec-0')));
      await tester.pump();
      expect(find.text('RR'), findsOneWidget);
      await tester.tap(find.textContaining('교배하기'));
      await tester.pump(const Duration(seconds: 4));
      expect(tester.takeException(), isNull);
      tester.view.resetPhysicalSize();
    });

    testWidgets('애니메이션 줄이기: 단추를 누르면 바로 마지막 모습(프레임 예약 없음)', (tester) async {
      for (final (id, label) in doers) {
        await fig(tester, id, reduce: true);
        await tester.tap(find.textContaining(label));
        await tester.pump();
        expect(find.text('다시 해 보기'), findsOneWidget, reason: id);
        await tester.pump(const Duration(seconds: 2)); // 단추 물결(잉크) 효과가 끝나면
        expect(tester.binding.hasScheduledFrame, isFalse, reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
      for (final id in ['u21_cube:2,cut', 'u21_dna', 'u21_pair', 'u21_karyo:m', 'u21_onion', 'u21_fert', 'u21_terms', 'u21_punnett:Rr,Rr', 'u21_punnett:Aa,Aa', 'u21_punnett:Rr,Rr,round', 'u21_xlink', 'u21_xlink:q', 'u21_links:11', 'u21_cleave:4,q']) {
        await fig(tester, id, reduce: true);
        expect(tester.binding.hasScheduledFrame, isFalse, reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
      tester.view.resetPhysicalSize();
    });

    testWidgets('연관 지도: 낮고 넓은 칸이면 넓은 배치(640 × 220)로 바꿔 그린다', (tester) async {
      for (final box in [const Size(410, 140), const Size(400, 260), const Size(600, 380)]) {
        await fig(tester, 'u21_links:11', box: box);
        expect(tester.takeException(), isNull, reason: '$box');
        final stage = tester.widget<ElemFigureStage>(find.byType(ElemFigureStage));
        expect(stage.design, ElemFigureStageAdaptive.isWide(box) ? const Size(640, 220) : const Size(400, 260), reason: '$box');
      }
      tester.view.resetPhysicalSize();
    });
  });

  group('다듬기 · 진도 이주', () {
    testWidgets('문장형 보기는 한 줄에 하나씩 칸 너비로(글씨가 줄어들지 않음)', (tester) async {
      ElemPageMotion.enabled = false;
      final p = plans['wrap']!;
      final si = p.steps.indexWhere((s) => s.title.contains('한 장으로'));
      await pumpMidSciV2(tester, MathConceptNodeScreen(unit: g3u21, node: ms.nodes[8]), const Size(1280, 800), 1);
      await tester.tap(find.byKey(const ValueKey('elem-step-picker')));
      for (var k = 0; k < 10; k++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.tap(find.byKey(ValueKey('elem-step-chip-$si')));
      await tester.pump(const Duration(milliseconds: 200));
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const ValueKey('elem-concept-next')));
        await tester.pump(const Duration(milliseconds: 200));
      }
      final b = find.byKey(const ValueKey('elem-step-choice-0'));
      expect(b, findsOneWidget);
      expect(tester.getSize(b).width, greaterThan(300));
      expect(find.descendant(of: b, matching: find.byType(FittedBox)), findsNothing);
      expect(tester.takeException(), isNull);
      ElemPageMotion.enabled = true;
      tester.view.resetPhysicalSize();
    });

    testWidgets('개념 화면에 호롱이 얼굴 · 한글 단계 칩 · 제목', (tester) async {
      ElemPageMotion.enabled = false;
      await pumpMidSciV2(tester, MathConceptNodeScreen(unit: g3u21, node: ms.nodes.first), const Size(1280, 800), 1);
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
      expect(u21Index, 20);
      expect(MidSciV2ProgressStore.migrateDone(g3u21, 6), 9);
      expect(MidSciV2ProgressStore.migrateDone(g3u21, 5), 5);
      expect(MidSciV2ProgressStore.migrateDone(g3u21, 0), 0);
      expect(MidSciV2ProgressStore.migrateDone(g3u21, 9), 9);
      SharedPreferences.setMockInitialValues({'mid_sci_v2_u21:done': 6});
      final sp = await SharedPreferences.getInstance();
      final store = MidSciV2ProgressStore(prefs: sp);
      expect(await store.load(u21Index), 9);
      expect(sp.getInt('mid_sci_v2_u21:done'), 9);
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
      orbs.add(MidSciV2Rewards.unitKey(sciUnitId(u21Index)));
      expect(await hook.onNodeDone(u21Index, 9), isNull);
      expect(orbs, [MidSciV2Rewards.unitKey(sciUnitId(u21Index))]);
    });
  });
  group('두 번 풀이 · 말풍선 없이 고른 보기 표시', () {
    testWidgets('틀린 보기는 ✗ 칩으로 남고 다시 누를 수 없다(학생 말풍선 없음)', (tester) async {
      ElemPageMotion.enabled = false;
      final n = ms.nodes.firstWhere((n) => n.twoPass != null);
      await pumpMidSciV2(tester, MathProblemNodeScreen(unit: g3u21, node: n), const Size(1280, 800), 1);
      Future<void> tap(String k) async {
        final f = find.byKey(ValueKey(k));
        await tester.ensureVisible(f.first);
        await tester.tap(f.first, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 50));
      }

      await tap('elem-twopass-explain');
      for (var i = 1; i <= n.twoPass!.guide.steps.length; i++) {
        await tap('elem-twopass-explain-next');
      }
      await tap('elem-twopass-start');
      final st = n.twoPass!.guide.steps.first;
      final wrong = st.answer == 0 ? 1 : 0;
      await tap('elem-twopass-choice-$wrong');
      await tap('elem-twopass-choice-$wrong'); // 두 번 터치 확정(t3258u)
      expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
      expect(find.text('학생'), findsNothing);
      final btn = tester.widget<OutlinedButton>(find.byKey(ValueKey('elem-twopass-choice-$wrong')));
      expect(btn.onPressed, isNull);
      await tap('elem-twopass-choice-${st.answer}');
      await tap('elem-twopass-choice-${st.answer}'); // 두 번 터치 확정(t3258u)
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-twopass-next')), findsOneWidget);
      ElemPageMotion.enabled = true;
      tester.view.resetPhysicalSize();
    });
  });

}

void registerFigures() => g3u21Plan(g3u21Sources['lesson1']!);
