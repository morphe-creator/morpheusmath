// 중사2-02 헌법과 국가 기관 · 수학학습소 흐름: 원고 규칙 · 성취기준 용어 · 그림 등록 · 전 쪽 걸어 보기(넘침 0)
// · 두 번 풀이 · 단원 지도(노드 · 진도 · 빠른 복습) · 직접 해 보기 · 움직임 줄이기 · 2-02/2-09 고친 문항.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_progress.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_screens.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_style.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_soc_horong_face.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_concept_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_unit_map_screen.dart';
import 'package:morpheusmath/features/social/middle/units/ms202_math/ms202_devices.dart';
import 'package:morpheusmath/features/social/middle/units/ms202_math/ms202_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms202_math/ms202_math.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mid_social_math_units.dart';

const sizes = [Size(800, 360), Size(915, 412), Size(1280, 800)];
const scales = [1.0, 1.3];

const _fontDir = 'test/fixtures/mid_sci_v2_fonts';

/// 넘침을 실제 한글 글꼴로 잰다(폴더가 없으면 기본 글꼴 그대로).
Future<void> _fonts() async {
  if (!Directory(_fontDir).existsSync()) return;
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(Future.value(ByteData.view(File('$_fontDir/$f').readAsBytesSync().buffer)));
    }
    await l.load();
  }

  await load('K', ['GothicA1-Regular.ttf', 'GothicA1-Bold.ttf', 'GothicA1-ExtraBold.ttf']);
  await load('Roboto', ['GothicA1-Regular.ttf', 'GothicA1-Bold.ttf', 'GothicA1-ExtraBold.ttf']);
  await load('Noto Sans KR', ['GothicA1-Regular.ttf', 'GothicA1-Bold.ttf']);
  ms202FigureFont = 'K';
}

MidSocialUnit get unit => MidSocialCourses.soc2.units.firstWhere((u) => u.id == 'ms2-02');

Future<SharedPreferences> _prefs([Map<String, Object> v = const {}]) async {
  SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled: false, ...v});
  return SharedPreferences.getInstance();
}

Future<void> pumpAt(WidgetTester tester, Widget w, Size size, double sc, {SharedPreferences? prefs}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  final p = prefs ?? await _prefs();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(p),
      midSocialProgressProvider.overrideWithValue(MidSocialProgressStore(prefs: p)),
    ],
    child: MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(sc)),
      child: MaterialApp(key: UniqueKey(), debugShowCheckedModeBanner: false, theme: ThemeData(fontFamily: 'K', useMaterial3: true), home: w),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

ElemLessonPlan only(ElemLessonPlan p, List<ElemConceptStep> steps) => ElemLessonPlan(unitId: p.unitId, treeId: p.treeId, title: p.title, steps: steps);

/// 한 계획의 모든 쪽 · 모든 대사를 정답으로 넘기며 예외(넘침 포함)를 모은다.
Future<List<String>> walk(WidgetTester tester, ElemLessonPlan plan, Size size, double sc, String tag) async {
  final fails = <String>[];
  await pumpAt(tester, ElemHollongFaceScope(asset: kMidSocHorongAvatar, child: ElemStepConceptView(title: '헌법과 국가 기관 · 1차시 개념 ①', plan: plan, finishLabel: '단원 지도로', onFinish: () {}, showRightScale: false, koreanSteps: true, wideChoices: true)), size, sc);
  void check(String where) {
    final ex = tester.takeException();
    if (ex != null) fails.add('$tag $where: ${ex.toString().split('\n').first}');
  }

  Future<void> tapKey(String k) async {
    final f = find.byKey(ValueKey(k));
    if (f.evaluate().isEmpty) return;
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300)); // 「아래 내용 있음」 알림이 사라질 때까지
    await tester.tap(f.first);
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
  setUpAll(_fonts);
  final ms = ms202MathStyle;
  final plans = {for (final e in ms202Sources.entries) e.key: ms202Plan(e.value)};

  group('원고 규칙', () {
    test('7개 원고가 모두 읽히고 쪽 수가 맞다', () {
      int n(String k) => plans[k]!.steps.where((s) => !s.isIntro).length;
      expect([n('lesson1'), n('lesson2'), n('lesson3'), n('lesson4'), n('solve1'), n('solve2'), n('wrap')], [6, 5, 5, 5, 2, 2, 4]);
    });

    test('금지어: 장면 · 은설/흑설 없음, 호롱이만 말한다', () {
      for (final e in ms202Sources.entries) {
        for (final w in ['장면', '은설', '흑설']) {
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

    test('호롱이 한 마디는 「다음」으로 나눌 만큼 짧다(150자 이하)', () {
      for (final e in plans.entries) {
        for (final s in e.value.steps) {
          for (final b in s.beats) {
            expect(b.speech.length, lessThanOrEqualTo(150), reason: '${e.key} ${s.title}: ${b.speech}');
          }
        }
      }
    });

    test('2022 성취기준 · 감사 빈칸 용어가 모두 들어 있다', () {
      final all = ms202Sources.values.join('\n');
      const terms = [
        // [일사07-01~03]
        '대통령제', '의원 내각제', '정부 형태', '국가 원수', '행정부 수반', '단임', '국무총리', '국무 회의', '행정 각부', '감사원',
        '발의', '상임 위원회', '본회의', '공포', '법률안 거부권', '재의결', '예산안', '국정 감사', '탄핵 소추', '임명 동의',
        '사법권의 독립', '3심제', '항소', '상고', '대법원', '헌법재판소', '위헌 법률 심판', '탄핵 심판', '정당 해산 심판', '권한 쟁의 심판', '헌법 소원 심판',
        '명령', '규칙', '권력 분립', '견제',
        // [일사03-01~03] 민주주의와 시민
        '정치', '민주주의', '직접 민주주의', '대의 민주주의', '시민 혁명', '보통 선거', '인간의 존엄성', '국민 주권', '국민 자치', '입헌주의',
        '다수결', '소수', '시민의 역할',
      ];
      for (final t in terms) {
        expect(all.contains(t), isTrue, reason: t);
      }
    });

    test('물음마다 정답 · 힌트 · 풀이가 있고, 보기 정답은 보기 안 · 오답마다 반응이 있다', () {
      var asks = 0;
      for (final e in plans.entries) {
        for (final s in e.value.steps) {
          for (final b in s.beats) {
            final p = b.prompt;
            if (p == null || p.aid?.worked != null) continue;
            asks++;
            expect(p.hint, isNotEmpty, reason: '${e.key} ${s.title}');
            expect(p.reveal, isNotEmpty, reason: '${e.key} ${s.title}');
            if (p.isChoice) {
              expect(p.choices.contains(p.answer), isTrue, reason: '${e.key} ${p.question}');
              // 「반응 보기: 말」은 첫 ':'에서 나뉘므로 보기 글자에 ':'가 있으면 반응이 사라진다.
              expect(p.choices.any((c) => c.contains(':')), isFalse, reason: '${e.key} ${p.question}');
              for (final c in p.choices.where((c) => c != p.answer)) {
                expect(p.reactions.containsKey(c), isTrue, reason: '${e.key} ${p.question} 반응 없음: $c');
              }
            }
          }
        }
      }
      expect(asks, greaterThanOrEqualTo(25));
    });

    test('「반응 …:」 줄이 모두 읽힌다(태그에는 한글 · 영문 · 숫자 · 빈칸만)', () {
      for (final e in ms202Sources.entries) {
        for (final line in e.value.split('\n').where((l) => l.trim().startsWith('반응'))) {
          expect(RegExp(r'^반응 [가-힣A-Za-z0-9 ]+?\s*[:：]').hasMatch(line.trim()), isTrue, reason: '${e.key}: $line');
        }
      }
    });

    test('그림: ext 그림은 모두 등록되어 있고, 사슬 · 대비 · 만약 이름이 있다', () {
      var n = 0;
      for (final p in plans.values) {
        for (final s in p.steps) {
          for (final b in s.beats) {
            final f = b.figure;
            if (f is! ElemExternalFigure) continue;
            n++;
            expect(ElemExternalFigures.has(f.name), isTrue, reason: f.name);
            if (f.name == 'msoc_source') {
              expect(MidSocSources.of(f.args.first), isNotNull);
              continue;
            }
            expect(kMidSocMs202FigureNames, contains(f.name));
            final a = f.args.isEmpty ? '' : f.args.first;
            if (f.name == 'soc_chain') expect(ms202Chains.containsKey(a), isTrue, reason: a);
            if (f.name == 'soc_contrast') expect(ms202Contrasts.containsKey(a), isTrue, reason: a);
            if (f.name == 'soc_whatif') expect(ms202WhatIfs.containsKey(a), isTrue, reason: a);
          }
        }
      }
      expect(n, greaterThan(25));
    });

    test('두 번 풀이 계산이 맞고, 직접 풀기 첫 물음 답과 같다', () {
      expect(210 * 2 ~/ 3, 140);
      expect(135 < 140, isTrue);
      expect(270 * 2 ~/ 3, 180);
      expect(240 * 2 ~/ 3, 160);
      final probs = [for (final n in ms.nodes) if (n.twoPass != null) n.twoPass!];
      expect(probs, hasLength(2));
      for (final tp in probs) {
        final first = tp.solve().steps.expand((s) => s.beats).map((b) => b.prompt).whereType<ElemStepPrompt>().first;
        expect(first.answer, contains(tp.problem.answer.split(' · ').first.replaceAll('확정되지 않아요', '법률로 확정되지 않아요')));
        for (final st in tp.guide.steps) {
          expect(st.answer, inInclusiveRange(0, st.choices.length - 1));
        }
      }
    });

    test('「만약」 장치: 권력 스위치 3개 → 위험 최고, 재의결 막대 계산', () {
      final p = ms202WhatIfs['power']!;
      expect(p.goal!([1, 1, 1]), isTrue);
      expect(p.gauges.first.value([1, 1, 1]), 3);
      expect(p.caption([0, 0, 0]), contains('나뉘어'));
      final o = ms202WhatIfs['override']!;
      expect(o.goal!([240, 160]), isTrue);
      expect(o.goal!([240, 159]), isFalse);
      expect(o.goal!([140, 140]), isFalse, reason: '출석이 과반수 미만');
      expect(o.caption([210, 135]), contains('확정되지 않아요'));
    });

    test('노드 7개(개념 4 · 문제 2 · 최종정리 1) · 사회② 과목 색', () {
      // 10:36: 단원 마무리(wrap 바로 앞)를 끼워 넣었어요. 원래 노드 순서는 그대로예요.
      expect(ms.nodes[ms.nodes.length - 2].kind, MidSocMathKind.quiz);
      expect(ms.nodes.where((n) => n.kind != MidSocMathKind.quiz && n.kind != MidSocMathKind.practice).map((n) => n.kind), [
        MidSocMathKind.concept, MidSocMathKind.concept, MidSocMathKind.problem,
        MidSocMathKind.concept, MidSocMathKind.concept, MidSocMathKind.problem, MidSocMathKind.wrap,
      ]);
      expect(ms.accent, midSocCourseAccent(2));
      expect(midSocMathStyleFor('ms2-02'), same(ms));
      for (final u in MidSocialCourses.all.expand((c) => c.units)) {
        if (!kMidSocMathUnitIds.contains(u.id)) expect(midSocMathStyleFor(u.id), isNull, reason: u.id);
      }
    });
  });

  group('고친 문항(보기 용어 규칙 · 2-09 세대 내 이동)', () {
    test('2-02 해설에 보기 용어 설명이 있다', () {
      String ex(String id) => unit.problems.firstWhere((p) => p.id == id).explain;
      expect(ex('ms2-02-c1'), contains('감사원'));
      expect(ex('ms2-02-c5'), contains('상임 위원회'));
      expect(ex('ms2-02-c14'), contains('국민 투표 부의'));
      expect(ex('ms2-02-c15'), allOf(contains('가정 법원'), contains('행정 법원')));
      expect(ex('ms2-02-c16'), contains('상임 위원회'));
    });

    test('2-09 S5 확인 문제는 한 사람의 일생 안의 상승(세대 내)', () {
      final u = MidSocialCourses.soc2.units.firstWhere((u) => u.id == 'ms2-09');
      final c = u.steps[4].check!;
      expect(c.ask, contains('회사원으로 일하던 사람이'));
      expect(c.choices[c.answer], '세대 내 상승 이동');
      expect(c.ask.contains('가난한 집에서 자라'), isFalse);
    });
  });

  group('전 쪽 걸어 보기 (넘침 0)', () {
    for (final e in ms202Sources.keys) {
      for (final size in sizes) {
        for (final sc in scales) {
          testWidgets('$e · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
            ElemPageMotion.enabled = false;
            final fails = await walk(tester, plans[e]!, size, sc, e);
            tester.view.resetPhysicalSize();
            ElemPageMotion.enabled = true;
            expect(fails, isEmpty, reason: fails.join('\n'));
          });
        }
      }
    }
  });

  group('긴 보기(공용 틀)', () {
    const md = """# 단원 시험
@unit ms2-02
@tree mid_social
@title 시험

## Step 1 긴 보기
호롱: 첫 번째는 교실이에요.
물음: 왜 권력을 나눌까요?
보기: 나랏일을 더 빨리 처리하려고 | 권력 남용을 막아 국민의 자유를 지키려고 | 공무원 수를 늘리려고
정답: 권력 남용을 막아 국민의 자유를 지키려고
힌트: 남용
풀이: 권력 남용을 막으려고 나눠요.

## Step 2 짧은 보기
호롱: 이번엔 짧은 보기예요.
물음: 2 + 3 = ?
보기: 4 | 5 | 6
정답: 5
힌트: 더해요
풀이: 5예요.
""";
    for (final sc in scales) {
      testWidgets('문장형 보기는 한 줄에 하나씩 넓게 · 수 보기는 80칸 그대로 · ${(sc * 100).round()}%', (tester) async {
        await pumpAt(tester, ElemStepConceptView(title: 't', plan: ms202Plan(md), finishLabel: 'f', onFinish: () {}, showRightScale: false, koreanSteps: true, wideChoices: true), const Size(800, 360), sc);
        await tester.pump(const Duration(milliseconds: 100));
        final f = find.byKey(const ValueKey('elem-step-choice-1'));
        await tester.ensureVisible(f);
        await tester.pump();
        expect(tester.getSize(f).width, greaterThan(200));
        expect(tester.getTopLeft(find.byKey(const ValueKey('elem-step-choice-1'))).dy, greaterThan(tester.getTopLeft(find.byKey(const ValueKey('elem-step-choice-0'))).dy));
        await tester.tap(f);
        await tester.pump();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('elem-step-chip-1')));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.getSize(find.byKey(const ValueKey('elem-step-choice-1'))).width, 80);
        tester.view.resetPhysicalSize();
      });
    }
    testWidgets('수학 · 과학(기본값 wideChoices: false)은 긴 보기도 예전 80칸 그대로', (tester) async {
      await pumpAt(tester, ElemStepConceptView(title: 't', plan: ms202Plan(md), finishLabel: 'f', onFinish: () {}), const Size(800, 360), 1);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getSize(find.byKey(const ValueKey('elem-step-choice-1'))).width, 80);
      tester.view.resetPhysicalSize();
    });
  });

  group('두 번 풀이 · 문제 노드', () {
    for (final size in sizes) {
      for (final sc in scales) {
        testWidgets('두 번 풀이 끝까지 → 직접 풀기 · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
          ElemPageMotion.enabled = false;
          final fails = <String>[];
          for (final n in ms.nodes.where((n) => n.twoPass != null)) {
            await pumpAt(tester, MidSocMathProblemScreen(unit: unit, node: n), size, sc);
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
            await tap('elem-twopass-explain');
            for (var i = 1; i <= steps.length; i++) {
              await tap('elem-twopass-explain-next');
            }
            expect(find.byKey(ValueKey('elem-twopass-line-${steps.length - 1}')), findsOneWidget, reason: '${n.label} 1회차 칠판');
            await tap('elem-twopass-start');
            for (final st in steps) {
              await tap('elem-twopass-choice-${st.answer}');
              expect(find.text('학생'), findsNothing, reason: '${n.label} 학생 말풍선');
              await tap('elem-twopass-next');
            }
            await tap('elem-twopass-go');
            expect(find.byKey(const ValueKey('midSocSolve')), findsOneWidget);
          }
          tester.view.resetPhysicalSize();
          ElemPageMotion.enabled = true;
          expect(fails, isEmpty, reason: fails.join('\n'));
        });
      }
    }
  });

  group('단원 지도 · 진도', () {
    for (final size in sizes) {
      for (final sc in scales) {
        testWidgets('지도: 수학 노드 7 + 연습 4 + 마무리 + 빠른 복습 · ${size.width.toInt()}×${size.height.toInt()} · ${(sc * 100).round()}%', (tester) async {
          await pumpAt(tester, MidSocialUnitMapScreen(unit: unit), size, sc);
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          expect(find.byKey(const ValueKey('mid-soc-node-concept')), findsNothing);
          for (var i = 0; i < 7; i++) {
            expect(find.byKey(ValueKey('mid-soc-node-math$i')), findsOneWidget);
          }
          expect(find.byKey(const ValueKey('mid-soc-node-review')), findsOneWidget);
          expect(find.byKey(const ValueKey('mid-soc-node-set1')), findsOneWidget);
          tester.view.resetPhysicalSize();
        });
      }
    }

    testWidgets('노드를 열면 수학 개념 틀 · 두 번 풀이 · 예전 대화가 열린다', (tester) async {
      await pumpAt(tester, MidSocialUnitMapScreen(unit: unit), const Size(1280, 800), 1);
      await tester.pump(const Duration(milliseconds: 300));
      Future<void> open(String k) async {
        await tester.ensureVisible(find.byKey(ValueKey(k)));
        await tester.tap(find.byKey(ValueKey(k)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }

      Future<void> back() async {
        Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }

      await open('mid-soc-node-math0');
      expect(find.byType(ElemStepConceptView), findsOneWidget);
      expect(find.byType(ElemHollongFaceScope), findsWidgets);
      await back();
      await open('mid-soc-node-math2');
      expect(find.byKey(const ValueKey('midSocTwoPass')), findsOneWidget);
      await back();
      await open('mid-soc-node-review');
      expect(find.byType(MidSocialConceptScreen), findsOneWidget);
      tester.view.resetPhysicalSize();
    });

    test('노드를 모두 마치면 개념 칸도 끝(진도 6칸 그대로) · 마무리 · 연습은 덤 · 예전 개념 완료는 그대로 (v2 노드 id 키)', () async {
      final prefs = await _prefs();
      final store = MidSocialProgressStore(prefs: prefs);
      final req = ms.nodes.where((n) => n.requiredForConcept).map((n) => n.id).toList();
      expect(req, hasLength(7));
      for (final n in ms.nodes.where((n) => !n.requiredForConcept)) {
        await store.markNode(unit, n.id, req);
        expect((await store.load(unit)).conceptDone, isFalse, reason: n.id);
      }
      for (var i = 0; i < req.length - 1; i++) {
        await store.markNode(unit, req[i], req);
        expect((await store.load(unit)).conceptDone, isFalse);
      }
      await store.markNode(unit, req.last, req);
      expect((await store.load(unit)).conceptDone, isTrue);
      expect((await store.loadNodes(unit, ms.nodes.map((n) => n.id))).values, everyElement(isTrue));
      expect(MidSocialUnitProgress.totalSteps, 6);
      expect(MidSocialKeys.owns(MidSocialKeys.node('ms2-02', 'quiz')), isTrue);

      final old = MidSocialProgressStore(prefs: await _prefs({'mid_social_v1:ms2-02:concept': true}));
      expect((await old.load(unit)).conceptDone, isTrue);
      expect((await old.loadNodes(unit, req)).values, everyElement(isFalse));
    });

    testWidgets('옛 번호 키 6칸 → 지도에서 마지막 노드를 마치면 진도 1/6 · 마무리 노드는 안 함 그대로', (tester) async {
      final prefs = await _prefs({for (var i = 0; i < 6; i++) 'mid_social_v1:ms2-02:math$i': true});
      await pumpAt(tester, MidSocialUnitMapScreen(unit: unit), const Size(1280, 800), 1, prefs: prefs);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('진도 0 / 6'), findsOneWidget);
      expect(prefs.getBool(MidSocialKeys.progressV2), isTrue);
      expect(prefs.getBool(MidSocialKeys.node('ms2-02', ms.nodes.first.id)), isTrue);
      expect(prefs.getBool(MidSocialKeys.node('ms2-02', 'quiz')), isNull);
      final req = ms.nodes.where((n) => n.requiredForConcept).map((n) => n.id).toList();
      final screen = midSocMathNodeScreen(unit, ms.nodes.last, onFinished: () async {
        await MidSocialProgressStore(prefs: prefs).markNode(unit, ms.nodes.last.id, req);
      });
      expect(screen, isA<MidSocMathConceptScreen>());
      (screen as MidSocMathConceptScreen).onFinished!.call();
      await tester.pump(const Duration(milliseconds: 100));
      expect(prefs.getBool('mid_social_v1:ms2-02:concept'), isTrue);
      tester.view.resetPhysicalSize();
    });
  });

  group('직접 해 보기 · 움직임 줄이기', () {
    Widget fig(String name, [List<String> args = const []]) {
      registerMidSocMs202Figures();
      return Scaffold(body: Center(child: SizedBox(width: 520, height: 340, child: Builder(builder: (c) => ElemExternalFigures.build(c, ElemExternalFigure(name, args: args))))));
    }

    testWidgets('법률안 보내기 · 재판 다시 청하기 단추가 동작한다', (tester) async {
      await pumpAt(tester, fig('soc_law'), const Size(1280, 800), 1);
      await tester.tap(find.byKey(const ValueKey('soc-do-법률안 보내기')));
      await tester.pump();
      expect(find.text('처음부터'), findsNothing, reason: '움직이는 동안은 아직');
      await tester.pump(const Duration(milliseconds: 4500));
      expect(find.text('처음부터'), findsOneWidget);
      await pumpAt(tester, fig('soc_court'), const Size(1280, 800), 1);
      await tester.tap(find.byKey(const ValueKey('soc-do-재판 다시 청하기')));
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.tap(find.byKey(const ValueKey('soc-do-재판 다시 청하기')));
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.text('처음부터'), findsOneWidget);
      tester.view.resetPhysicalSize();
    });

    testWidgets('움직임 줄이기: 단추를 누르면 바로 끝 모습', (tester) async {
      ElemPageMotion.enabled = false;
      await pumpAt(tester, fig('soc_law'), const Size(1280, 800), 1);
      await tester.tap(find.byKey(const ValueKey('soc-do-법률안 보내기')));
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('처음부터'), findsOneWidget, reason: '애니메이션 없이 곧바로 끝 모습');
      ElemPageMotion.enabled = true;
      tester.view.resetPhysicalSize();
    });

    testWidgets('모든 그림이 넘침 없이 그려진다(800×360 칸)', (tester) async {
      final all = <(String, List<String>)>[
        ('soc_powers', ['plain']), ('soc_powers', ['checks']), ('soc_powers', ['assembly']), ('soc_powers', ['gov']), ('soc_powers', ['court']),
        ('soc_class', []), ('soc_demo', ['1']), ('soc_demo', ['3']), ('soc_gov', []), ('soc_vote', ['300', '210', '135']), ('soc_links', ['9']),
        for (final k in ms202Chains.keys) ('soc_chain', [k]),
        for (final k in ms202Contrasts.keys) ('soc_contrast', [k]),
        for (final k in ms202WhatIfs.keys) ('soc_whatif', [k]),
      ];
      for (final (n, a) in all) {
        await pumpAt(tester, fig(n, a), const Size(800, 360), 1.3);
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull, reason: '$n $a');
      }
      tester.view.resetPhysicalSize();
    });
  });
}
