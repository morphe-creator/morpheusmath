// 중과 (17) 날씨와 기후변화 · 수학학습소 흐름: 원고 규칙 · 성취기준 용어 · 단위 표기 · 그림 등록 · 전 쪽 걸어 보기(넘침 0) · 두 번 풀이 · 단원 흐름 · 직접 해 보기 · 애니메이션 줄이기 · 진도 이주 · 넓은 연관 지도.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/graph.dart' show monotoneSlopes;
import 'package:morpheusmath/features/science/mid_sci_v2/template/flow.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_progress.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_rewards.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/drill.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/math_nodes.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/screens.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/template/spec.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3_u17_weather.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u17_math/g3u17_math.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/units/g3u17_math/g3u17_figures.dart';

import 'mid_sci_v2_test_helpers.dart';

const sizes = [Size(800, 360), Size(915, 412), Size(1280, 800)];
const scales = [1.0, 1.3];

ElemLessonPlan only(ElemLessonPlan p, List<ElemConceptStep> steps) =>
    ElemLessonPlan(unitId: p.unitId, treeId: p.treeId, title: p.title, steps: steps);

/// 한 계획의 모든 쪽 · 모든 대사를 정답으로 넘기며 예외(넘침 포함)를 모은다.
Future<List<String>> walk(WidgetTester tester, ElemLessonPlan plan, Size size, double sc, String tag) async {
  final fails = <String>[];
  await pumpMidSciV2(tester, ElemStepConceptView(title: '날씨와 기후변화 · 1차시 개념', plan: plan, finishLabel: '단원 지도로', onFinish: () {}), size, sc);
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
  final ms = g3u17.mathStyle!;
  final plans = {for (final e in g3u17Sources.entries) e.key: g3u17Plan(e.value)};
  final u17Index = allUnits.indexOf(g3u17);

  group('원고 규칙', () {
    test('7개 원고가 모두 읽히고 쪽 수가 맞다', () {
      for (final k in ['lesson1', 'lesson2', 'lesson3', 'lesson4']) {
        // 1차시: 복사 평형 계산 · 이산화 탄소 그래프 읽기는 1차시 문제 노드로 옮겨 5쪽
        expect(plans[k]!.steps.where((s) => !s.isIntro).length, k == 'lesson1' ? 5 : 6, reason: k);
        expect(plans[k]!.supplements, hasLength(1), reason: k);
        expect(plans[k]!.supplements.single.title, contains('심화과정'), reason: k);
      }
      expect(plans['wrap']!.steps.where((s) => !s.isIntro).length, 4);
      // 1차시 문제 원고: 자료 읽기 5쪽 + 호롱이 예제 1쪽
      expect(plans['lesson1_problems']!.steps.where((s) => !s.isIntro).length, 6);
    });

    test('금지어: 장면 · 은설/흑설 · 고양이 귀 없음, 호롱이만 말한다', () {
      for (final e in g3u17Sources.entries) {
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

    test('2022 성취기준(9과17-01~04) · 감사 빈칸 용어가 모두 들어 있다', () {
      final all = g3u17Sources.values.join('\n');
      const terms = [
        // 17-01 대기권 · 복사 평형 · 온실 효과 · 지구 온난화
        '대류권', '성층권', '중간권', '열권', '오존층', '복사 평형', '온실 효과', '온실 기체', '지구 온난화', '이산화 탄소', '탄소 중립',
        // 17-02 대기 대순환(감사에서 통째로 비었던 성취기준)
        '대기 대순환', '무역풍', '편서풍', '극동풍',
        // 17-03 상대습도 · 구름 · 강수
        '포화 수증기량', '상대습도', '이슬점', '응결', '단열 팽창', '빙정설', '병합설', '적운형', '층운형',
        // 17-04 기압 · 바람 · 기단 · 전선 · 일기도
        'hPa', '해풍', '육풍', '계절풍', '기단', '한랭 전선', '온난 전선', '정체 전선', '장마', '일기도', '등압선', '고기압', '저기압', '위성', '레이더',
        '시베리아', '오호츠크', '북태평양', '양쯔강',
        '심화과정', '전향력', '폐색', '되먹임', '숨은열',
      ];
      for (final t in terms) {
        expect(all.contains(t), isTrue, reason: t);
      }
      // 사실 점검
      expect(all.contains('흡수하는 복사 에너지양과 방출하는 복사 에너지양이 같아'), isTrue);
      expect(all.contains('고기압: 하강 기류 · 맑음'), isTrue);
      expect(all.contains('저기압: 상승 기류 · 흐리거나 비'), isTrue);
      // 2015 · 해설 밖 내용(전향력 · 폐색 전선 · 숨은열 · 순환 이름 · 되먹임)은 심화과정 쪽에만, 회전 방향은 본문에서 다루지 않는다
      for (final k in plans.keys) {
        for (final s in plans[k]!.steps) {
          for (final b in s.beats) {
            for (final w in ['전향력', '폐색', '숨은열', '해들리', '페렐', '되먹임', '시계 방향']) {
              // 1차시 문제의 층별 에너지 흐름 그림(사용자 요청)은 전도 · 대류 · 숨은열 화살표를 읽어야 한다
              if (k == 'lesson1_problems' && w == '숨은열') continue;
              expect(b.speech.contains(w), isFalse, reason: '$k ${s.title}: 본문에 심화 내용 $w');
            }
          }
        }
      }
    });

    test('단위는 숫자와 띄어 쓰고(1 cm · 25 %), 빼기는 − 기호를 쓴다', () {
      for (final e in g3u17Sources.entries) {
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

    test('그림: ext 그림은 모두 등록되어 있고, 이름은 u17_ 로 시작한다(공통 갈림 msci_branch 는 예외)', () {
      var n = 0;
      for (final p in plans.values) {
        for (final s in [...p.steps, ...p.supplements]) {
          for (final b in s.beats) {
            final f = b.figure;
            if (f is ElemExternalFigure) {
              n++;
              expect(ElemExternalFigures.has(f.name), isTrue, reason: f.name);
              expect(f.name.startsWith('u17_') || f.name == 'msci_branch', isTrue, reason: f.name);
              expect(kMidSciG3u17FigureNames, contains(f.name));
            }
          }
        }
      }
      expect(n, greaterThan(30));
    });

    test('두 번 풀이 답 = 직접 풀기 답, 계산이 맞다', () {
      final probs = [for (final n in ms.nodes) if (n.twoPass != null) n.twoPass!];
      expect(probs, hasLength(2));
      expect(probs[0].problem.answer, '${15 - 8}');
      expect(probs[1].problem.answer, '${(26 - 18) * 100}');
      expect(probs[0].problem.answer, '${(15 - u17Sat(10)).round()}');
      expect(probs[1].problem.answer, '${u17CloudBase(26, 18)}');
      for (final tp in probs) {
        final solve = tp.solve().steps.expand((s) => s.beats).map((b) => b.prompt).whereType<ElemStepPrompt>().single;
        expect(solve.answer, tp.problem.answer);
      }
    });

    test('그림 계산: 대기권 · 온실 효과 · 위도별 에너지 · 포화 수증기량 · 구름 밑면', () {
      expect(u17LayerName(5), '대류권');
      expect(u17LayerName(30), '성층권');
      expect(u17LayerName(60), '중간권');
      expect(u17LayerName(95), '열권');
      expect(u17LayerTemp(0), 15);
      expect(u17LayerTemp(11), -56);
      expect(u17LayerTemp(50) > u17LayerTemp(20), isTrue);
      expect(u17LayerTemp(80) < u17LayerTemp(50), isTrue);
      expect(u17LayerTemp(100) > u17LayerTemp(85), isTrue);
      expect(u17GreenhouseTemp(0), contains('−18'));
      expect(u17GreenhouseTemp(1), contains('15'));
      expect(u17GreenhouseBack(2) > u17GreenhouseBack(1), isTrue);
      // 저위도는 흡수 > 방출(남음), 고위도는 흡수 < 방출(모자람)
      expect(u17Absorb(0) > u17Emit(0), isTrue);
      expect(u17Absorb(80) < u17Emit(80), isTrue);
      for (var i = 0; i < kU17SatTemps.length; i++) {
        expect(u17Sat(kU17SatTemps[i].toDouble()), kU17SatGrams[i]);
      }
      expect(u17Rh(10, 20).round(), 67);
      expect(u17Rh(15, 25), 75);
      expect(u17Rh(20, 25), 100);
      expect(u17CloudBase(20, 14), 600);
      expect(u17CloudBase(26, 18), 800);
      expect(kU17Winds.map((w) => w.$1), ['무역풍', '편서풍', '극동풍']);
    });

    test('노드 9개 · 학년 색(중3) · 문제 노드는 기존 Step 3개를 모두 쓴다', () {
      expect(UnitFlowScreen.nodeCount(g3u17), 9);
      expect(g3u17.accent, SciGrade.g3.color);
      expect(g3u17.accent, const Color(0xFFB4541C));
      expect({for (final n in ms.nodes) if (n.step != null) n.step}, {0, 1, 2});
      // 문장형 보기는 한 줄에 하나씩 크게.
      expect(ms.wideChoices, isTrue);
    });
  });

  group('전 쪽 걸어 보기 (넘침 0)', () {
    for (final e in g3u17Sources.keys) {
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
            await pumpMidSciV2(tester, MathProblemNodeScreen(unit: g3u17, node: n), size, sc);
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
      await pumpMidSciV2(tester, MathProblemNodeScreen(unit: g3u17, node: n, initialPhase: 1), const Size(1280, 800), 1);
      for (final ch in ['7']) {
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
            await pumpMidSciV2(tester, UnitRoadmapScreen(unit: g3u17, done: d), size, sc);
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
      // 연관 개념 O/X 는 이미 본 것으로(그 흐름은 mid_sci_v2_prereq_test 에서)
      SharedPreferences.setMockInitialValues({'mid_sci_v2_prereq:${g3u17.badge}:${g3u17.title}': 'pass:4/4'});
      for (final i in [0, 2, 3, 6, 8]) {
        await pumpMidSciV2(tester, UnitFlowScreen(unit: g3u17, initialDone: 9), const Size(1280, 800), 1);
        await tester.ensureVisible(find.byKey(ValueKey('roadNode$i'))); await tester.pump(); await tester.tap(find.byKey(ValueKey('roadNode$i')));
        await tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 3));
        expect(find.byType(ElemStepConceptView), findsOneWidget, reason: 'node $i');
      }
      for (final i in [4, 5]) {
        await pumpMidSciV2(tester, UnitFlowScreen(unit: g3u17, initialDone: 9), const Size(1280, 800), 1);
        await tester.ensureVisible(find.byKey(ValueKey('roadNode$i'))); await tester.pump(); await tester.tap(find.byKey(ValueKey('roadNode$i')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byKey(const ValueKey('mathTwoPass')), findsOneWidget, reason: 'node $i');
      }
      await pumpMidSciV2(tester, UnitFlowScreen(unit: g3u17, initialDone: 9), const Size(1280, 800), 1);
      await tester.ensureVisible(find.byKey(const ValueKey('roadNode1'))); await tester.pump(); await tester.tap(find.byKey(const ValueKey('roadNode1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(MidSciDrillScreen), findsOneWidget);
      await pumpMidSciV2(tester, UnitFlowScreen(unit: g3u17, initialDone: 9), const Size(1280, 800), 1);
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
      ('u17_layers:try', '올라가 보기'), ('u17_greenhouse:1,try', '에너지 흘려 보기'), ('u17_cells:try', '공기 돌리기'),
      ('u17_bottle:try', '뚜껑 열기'), ('u17_cloud:24,try', '공기 올려 보내기'), ('u17_breeze:0,try', '바람 불기'), ('u17_front:0,try', '전선 움직이기'),
    ];

    testWidgets('직접 해 보기 단추 7개가 동작하고, 예상하기 쪽에는 단추가 없다', (tester) async {
      for (final (id, label) in doers) {
        await fig(tester, id);
        expect(find.textContaining(label), findsOneWidget, reason: id);
        await tester.tap(find.textContaining(label));
        await tester.pump();
        await tester.pump(const Duration(seconds: 7));
        expect(tester.takeException(), isNull, reason: id);
        expect(find.text('다시 해 보기'), findsOneWidget, reason: id);
      }
      for (final id in ['u17_layers', 'u17_greenhouse:1', 'u17_cells', 'u17_bottle', 'u17_cloud:20', 'u17_cloud:26,q', 'u17_breeze:1', 'u17_front:1']) {
        await fig(tester, id);
        expect(find.byType(FilledButton), findsNothing, reason: id);
        expect(find.byType(IconButton), findsNothing, reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
      tester.view.resetPhysicalSize();
    });

    testWidgets('값 바꾸기: 기온 · 온실 기체 · 낮과 밤 · 전선 종류', (tester) async {
      await fig(tester, 'u17_sat:try');
      expect(find.text('25 °C'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const ValueKey('u17-dec-0')));
        await tester.pump();
      }
      expect(find.text('15 °C'), findsOneWidget);
      // 최소 10 °C 에서 − 는 꺼진다
      await tester.tap(find.byKey(const ValueKey('u17-dec-0')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('u17-dec-0')), warnIfMissed: false);
      await tester.pump();
      expect(find.text('10 °C'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await fig(tester, 'u17_greenhouse:1,try');
      await tester.tap(find.byKey(const ValueKey('u17-inc-0')));
      await tester.pump();
      expect(find.text('많아짐'), findsOneWidget);
      await tester.tap(find.textContaining('에너지 흘려 보기'));
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);

      await fig(tester, 'u17_breeze:0,try');
      await tester.tap(find.byKey(const ValueKey('u17-inc-0')));
      await tester.pump();
      expect(find.text('밤'), findsOneWidget);
      await tester.tap(find.textContaining('바람 불기'));
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);

      await fig(tester, 'u17_front:0,try');
      await tester.tap(find.byKey(const ValueKey('u17-inc-0')));
      await tester.pump();
      expect(find.text('온난 전선'), findsOneWidget);
      await tester.tap(find.textContaining('전선 움직이기'));
      await tester.pump(const Duration(seconds: 6));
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
      for (final id in ['u17_budget', 'u17_budget:hi', 'u17_co2', 'u17_energy', 'u17_jet', 'u17_sat:15,25,dew', 'u17_sat:15,25,q', 'u17_sat:15,25,cool', 'u17_rain', 'u17_column', 'u17_airmass', 'u17_map', 'u17_highlow', 'u17_links:11', 'u17_chain:cloud', 'u17_contrast:front']) {
        await fig(tester, id, reduce: true);
        expect(tester.binding.hasScheduledFrame, isFalse, reason: id);
        expect(tester.takeException(), isNull, reason: id);
      }
      tester.view.resetPhysicalSize();
    });

    testWidgets('연관 지도: 낮고 넓은 칸이면 넓은 배치(640 × 220)로 바꿔 그린다', (tester) async {
      for (final box in [const Size(410, 140), const Size(400, 260), const Size(600, 380)]) {
        await fig(tester, 'u17_links:11', box: box);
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
      await pumpMidSciV2(tester, MathConceptNodeScreen(unit: g3u17, node: ms.nodes[8]), const Size(1280, 800), 1);
      await tester.tap(find.byKey(const ValueKey('elem-step-picker')));
      for (var k = 0; k < 10; k++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.tap(find.byKey(ValueKey('elem-step-chip-$si')));
      await tester.pump(const Duration(milliseconds: 200));
      final qb = p.steps[si].beats.indexWhere((b) => b.prompt?.isChoice ?? false);
      for (var i = 0; i < qb; i++) {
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
      await pumpMidSciV2(tester, MathConceptNodeScreen(unit: g3u17, node: ms.nodes.first), const Size(1280, 800), 1);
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
      expect(u17Index, 16);
      expect(MidSciV2ProgressStore.migrateDone(g3u17, 6), 9);
      expect(MidSciV2ProgressStore.migrateDone(g3u17, 5), 5);
      expect(MidSciV2ProgressStore.migrateDone(g3u17, 0), 0);
      expect(MidSciV2ProgressStore.migrateDone(g3u17, 9), 9);
      SharedPreferences.setMockInitialValues({'mid_sci_v2_u17:done': 6});
      final sp = await SharedPreferences.getInstance();
      final store = MidSciV2ProgressStore(prefs: sp);
      expect(await store.load(u17Index), 9);
      expect(sp.getInt('mid_sci_v2_u17:done'), 9);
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
      orbs.add(MidSciV2Rewards.unitKey(sciUnitId(u17Index)));
      expect(await hook.onNodeDone(u17Index, 9), isNull);
      expect(orbs, [MidSciV2Rewards.unitKey(sciUnitId(u17Index))]);
    });
  });
  group('두 번 풀이 · 말풍선 없이 고른 보기 표시', () {
    testWidgets('틀린 보기는 ✗ 칩으로 남고 다시 누를 수 없다(학생 말풍선 없음)', (tester) async {
      ElemPageMotion.enabled = false;
      final n = ms.nodes.firstWhere((n) => n.twoPass != null);
      await pumpMidSciV2(tester, MathProblemNodeScreen(unit: g3u17, node: n), const Size(1280, 800), 1);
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

  group('곡선: 포화 수증기량 · 위도별 에너지는 꺾이지 않는다', () {
    test('포화 수증기량은 표 점을 지나고, 단조 증가 · 점에서 기울기가 끊기지 않는다', () {
      double d(double t, double h) => (u17Sat(t + h) - u17Sat(t - h)) / (2 * h);
      for (var t = 10.0; t < 30; t += .25) {
        expect(u17Sat(t + .25) > u17Sat(t), isTrue, reason: '$t');
      }
      for (final t in [15.0, 20.0, 25.0]) {
        final left = (u17Sat(t) - u17Sat(t - 1e-3)) / 1e-3, right = (u17Sat(t + 1e-3) - u17Sat(t)) / 1e-3;
        expect((left - right).abs() < 1e-2, isTrue, reason: '$t °C 에서 꺾임: $left vs $right');
      }
      // 기온이 오를수록 가팔라진다(지수 꼴)
      expect(d(27.5, .5) > d(12.5, .5), isTrue);
      expect(u17Sat(12.5) > 8 && u17Sat(12.5) < 10, isTrue);
    });
    test('위도별 흡수 · 방출은 휘는 곡선이고 약 38° 에서 만난다', () {
      expect(u17EnergyCross().round(), 38);
      // 직선이면 가운데 값 = 양 끝 평균. 곡선이라 다르다.
      expect((u17Absorb(45) - (u17Absorb(0) + u17Absorb(90)) / 2).abs() > 10, isTrue);
    });
    test('GLine(smooth) 기울기: 봉우리 · 평평한 구간은 0, 점은 그대로 지난다', () {
      final m = monotoneSlopes(const [(0, 90), (30, 150), (120, 90), (210, 90)]);
      expect(m[1], 0);
      expect(m[2], 0);
      expect(m[3], 0);
      final m2 = monotoneSlopes(const [(0, 20), (20, 30), (40, 50), (60, 80), (80, 120)]);
      expect(m2.every((x) => x > 0), isTrue);
    });
  });

}

void registerFigures() => g3u17Plan(g3u17Sources['lesson1']!);
