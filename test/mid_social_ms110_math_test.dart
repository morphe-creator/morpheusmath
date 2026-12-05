// 중사1-10 도시화와 도시 문제, 자원의 분포와 갈등 · 수학학습소 흐름: 원고 규칙 · 성취기준 용어 · 그림 등록 · 전 쪽 걸어 보기(넘침 0)
// · 두 번 풀이 · 단원 지도(노드 · 진도 · 빠른 복습) · 직접 해 보기 · 움직임 줄이기 · 1-10 고친 문항(심화과정 · 보기 용어) · 공용 그림판.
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
import 'package:morpheusmath/features/social/middle/units/ms110_math/ms110_devices.dart';
import 'package:morpheusmath/features/social/middle/units/ms110_math/ms110_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms110_math/ms110_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms106_math/ms106_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms106_math/ms106_math.dart';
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
  ms110FigureFont = 'K';
}

MidSocialUnit get unit => MidSocialCourses.soc1.units.firstWhere((u) => u.id == 'ms1-10');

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
  await pumpAt(tester, ElemHollongFaceScope(asset: kMidSocHorongAvatar, child: ElemStepConceptView(title: '도시화와 도시 문제 · 1차시 개념 ①', plan: plan, finishLabel: '단원 지도로', onFinish: () {}, showRightScale: false, koreanSteps: true, wideChoices: true)), size, sc);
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
  final ms = ms110MathStyle;
  final plans = {for (final e in ms110Sources.entries) e.key: ms110Plan(e.value)};
  group('원고 규칙', () {
    test('7개 원고가 모두 읽히고 쪽 수가 맞다', () {
      int n(String k) => plans[k]!.steps.where((s) => !s.isIntro).length;
      expect([n('lesson1'), n('lesson2'), n('lesson3'), n('lesson4'), n('solve1'), n('solve2'), n('wrap')], [5, 5, 5, 5, 2, 2, 4]);
    });

    test('금지어: 장면 · 은설/흑설 없음, 호롱이만 말한다', () {
      for (final e in ms110Sources.entries) {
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
      final all = ms110Sources.values.join('\n');
      const terms = [
        // [9사(지리)03-02] 유럽 도시 · 지속 가능한 도시
        '도시화', '이촌향도', '도시 문제', '주택', '교통 혼잡', '열섬', '과도시화', '불량 주거 지역', '도시 재생', '역사 도시', '산업 도시', '세계 도시',
        '기후 위기', '온실가스', '지속 가능한 도시', '프라이부르크', '코펜하겐', '쿠리치바', '대중교통', '자전거',
        // [12-01] 우리나라 식량 · 에너지 자원 소비 · 수입국 · 확보 방안
        '쌀', '밀', '옥수수', '콩', '사료', '수입', '원유', '천연가스', '석탄', '사우디아라비아', '오스트레일리아', '호르무즈 해협', '말라카 해협',
        '비축', '수입국', '신재생 에너지', '자원 민족주의', '남중국해', '북극해', '카스피해',
        // [12-02 · 03] 개발과 보존 · 글로컬 · 지역 문제 해결
        '간척', '갯벌', '철새', '글로컬', '순천만', '환경 영향 평가', '지속 가능한 발전', '감천 문화 마을', '빌바오', '주민',
        // 범위 밖은 심화과정으로 남긴다
        '심화과정', '도심', '부도심', '개발 제한 구역', '인구 공동화', '가속화 단계', '종착 단계', '교외화', '역도시화', '유한성', '편재성', '가변성', '셰일가스',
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
      for (final e in ms110Sources.entries) {
        for (final line in e.value.split('\n').where((l) => l.trim().startsWith('반응'))) {
          expect(RegExp(r'^반응 [가-힣A-Za-z0-9 ]+?\s*[:：]').hasMatch(line.trim()), isTrue, reason: '${e.key}: $line');
        }
      }
    });

    test('그림: ext 그림은 모두 등록되어 있고, 사슬 · 대비 · 만약 이름이 있다', () {
      registerMidSocMs110Figures();
      var n = 0;
      for (final p in plans.values) {
        for (final s in [...p.steps, ...p.supplements]) {
          for (final b in s.beats) {
            final f = b.figure;
            if (f is! ElemExternalFigure) continue;
            n++;
            expect(ElemExternalFigures.has(f.name), isTrue, reason: f.name);
            if (f.name == 'msoc_source') {
              expect(MidSocSources.of(f.args.first), isNotNull);
              continue;
            }
            expect(kMidSocMs110FigureNames, contains(f.name));
            final a = f.args.isEmpty ? '' : f.args.first;
            if (f.name == 'ur_chain') expect(ms110Chains.containsKey(a), isTrue, reason: a);
            if (f.name == 'ur_contrast') expect(ms110Contrasts.containsKey(a), isTrue, reason: a);
            if (f.name == 'ur_whatif') expect(ms110WhatIfs.containsKey(a), isTrue, reason: a);
          }
        }
      }
      expect(n, greaterThan(25));
    });

    test('다른 단원과 그림 이름이 겹치지 않는다(ur_ 앞머리)', () {
      for (final n in kMidSocMs110FigureNames) {
        expect(n.startsWith('ur_'), isTrue, reason: n);
        expect(kMidSocMs202FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs106FigureNames.contains(n), isFalse, reason: n);
      }
    });

    test('두 번 풀이: 2개 · 안내 답이 보기 안 · 직접 풀기 첫 물음 답이 문제 답과 같다', () {
      final probs = [for (final n in ms.nodes) if (n.twoPass != null) n.twoPass!];
      expect(probs, hasLength(2));
      for (final tp in probs) {
        final first = tp.solve().steps.expand((s) => s.beats).map((b) => b.prompt).whereType<ElemStepPrompt>().first;
        expect(first.answer, tp.problem.answer);
        for (final st in tp.guide.steps) {
          expect(st.answer, inInclusiveRange(0, st.choices.length - 1));
        }
      }
    });

    test('「만약」 장치: 자동차 출근 비율 · 버스 차로 → 혼잡 · 온실가스 / 한 지역 기대기 · 비축 → 모자라는 양', () {
      expect(ms110CarShare(70, false), 70);
      expect(ms110CarShare(70, true), 49);
      expect(ms110Jam(70, true), lessThan(ms110Jam(70, false)));
      expect(ms110Co2(0, false), 10, reason: '버스도 연료를 써서 바닥은 10');
      expect(ms110Co2(70, true), lessThan(ms110Co2(70, false)));
      final c = ms110WhatIfs['commute']!;
      expect(c.goal!([40, 1]), isTrue);
      expect(c.goal!([40, 0]), isFalse);
      expect(c.goal!([70, 1]), isFalse);
      expect(ms110Shortage(70, false), 70);
      expect(ms110Shortage(70, true), 28);
      final q = ms110WhatIfs['supply']!;
      expect(q.goal!([30, 1]), isTrue);
      expect(q.goal!([30, 0]), isFalse);
      for (final v in [for (var a = 0.0; a <= 100; a += 10) for (final b in [0.0, 1.0]) [a, b]]) {
        expect(c.caption(v), isNotEmpty);
        expect(q.caption(v), isNotEmpty);
      }
    });

    test('노드 7개(개념 4 · 문제 2 · 최종정리 1) · 사회① 과목 색 · 지도에 연결', () {
      // 10:36: 단원 마무리(wrap 바로 앞)를 끼워 넣었어요. 원래 노드 순서는 그대로예요.
      expect(ms.nodes[ms.nodes.length - 2].kind, MidSocMathKind.quiz);
      expect(ms.nodes.where((n) => n.kind != MidSocMathKind.quiz && n.kind != MidSocMathKind.practice).map((n) => n.kind), [
        MidSocMathKind.concept, MidSocMathKind.concept, MidSocMathKind.problem,
        MidSocMathKind.concept, MidSocMathKind.concept, MidSocMathKind.problem, MidSocMathKind.wrap,
      ]);
      expect(ms.accent, midSocCourseAccent(1));
      expect(midSocCourseAccent(1), isNot(midSocCourseAccent(2)));
      expect(midSocMathStyleFor('ms1-10'), same(ms));
      expect(midSocMathStyleFor('ms2-02'), same(ms202MathStyle));
      expect(midSocMathStyleFor('ms1-06'), same(ms106MathStyle));
      for (final u in MidSocialCourses.all.expand((c) => c.units)) {
        if (!kMidSocMathUnitIds.contains(u.id)) expect(midSocMathStyleFor(u.id), isNull, reason: u.id);
      }
    });
  });

  group('고친 문항(감사 · 보기 용어 규칙 · 심화과정 표시)', () {
    String ex(String id) => unit.problems.firstWhere((p) => p.id == id).explain;
    test('2015 구조(도시 내부 구조 · 도시화 단계 · 자원 3특성)는 지우지 않고 (심화과정)', () {
      expect(unit.steps, hasLength(5), reason: '단계는 그대로(삭제 없음)');
      expect(unit.steps[0].point, startsWith('(심화과정)'));
      expect(unit.steps[0].point, contains('인구 공동화'));
      expect(unit.steps[1].point, contains('(심화과정) 도시화는 초기 단계'));
      expect(unit.steps[3].point, contains('(심화과정) 자원은 매장량이'));
      for (final id in ['ms1-10-o1', 'ms1-10-o2', 'ms1-10-o4', 'ms1-10-o9', 'ms1-10-o10', 'ms1-10-o12', 'ms1-10-c1', 'ms1-10-c2', 'ms1-10-c6', 'ms1-10-c9', 'ms1-10-c10']) {
        expect(ex(id), startsWith('(심화과정)'), reason: id);
      }
    });
    test('감사 빈칸: 코펜하겐 · 우리나라 에너지 · 곡물 수입 · 개발과 보존이 단계 글에 들어감', () {
      expect(unit.steps[2].point, contains('코펜하겐'));
      expect(unit.steps[3].point, allOf(contains('90% 넘게'), contains('사우디아라비아'), contains('밀·옥수수')));
      expect(unit.steps[4].point, allOf(contains('갯벌'), contains('주민이 참여')));
    });
    test('보기 용어: c3 해설에 역도시화 · 교외화 · 지역화 · 세계화 설명 · c13은 판의 경계 대신 화산 활동', () {
      expect(ex('ms1-10-c3'), allOf(contains('역도시화는'), contains('교외화는'), contains('지역화와 세계화')));
      expect(ex('ms1-10-c13'), isNot(contains('판의 경계')));
      expect(ex('ms1-10-c13'), contains('화산 활동'));
    });
  });

  group('전 쪽 걸어 보기 (넘침 0)', () {
    for (final e in ms110Sources.keys) {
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
      expect(MidSocialKeys.owns(MidSocialKeys.node('ms1-10', 'quiz')), isTrue);

      final old = MidSocialProgressStore(prefs: await _prefs({'mid_social_v1:ms1-10:concept': true}));
      expect((await old.load(unit)).conceptDone, isTrue);
      expect((await old.loadNodes(unit, req)).values, everyElement(isFalse));
    });

    testWidgets('옛 번호 키 6칸 → 지도에서 마지막 노드를 마치면 진도 1/6 · 마무리 노드는 안 함 그대로', (tester) async {
      final prefs = await _prefs({for (var i = 0; i < 6; i++) 'mid_social_v1:ms1-10:math$i': true});
      await pumpAt(tester, MidSocialUnitMapScreen(unit: unit), const Size(1280, 800), 1, prefs: prefs);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('진도 0 / 6'), findsOneWidget);
      expect(prefs.getBool(MidSocialKeys.progressV2), isTrue);
      expect(prefs.getBool(MidSocialKeys.node('ms1-10', ms.nodes.first.id)), isTrue);
      expect(prefs.getBool(MidSocialKeys.node('ms1-10', 'quiz')), isNull);
      final req = ms.nodes.where((n) => n.requiredForConcept).map((n) => n.id).toList();
      final screen = midSocMathNodeScreen(unit, ms.nodes.last, onFinished: () async {
        await MidSocialProgressStore(prefs: prefs).markNode(unit, ms.nodes.last.id, req);
      });
      expect(screen, isA<MidSocMathConceptScreen>());
      (screen as MidSocMathConceptScreen).onFinished!.call();
      await tester.pump(const Duration(milliseconds: 100));
      expect(prefs.getBool('mid_social_v1:ms1-10:concept'), isTrue);
      tester.view.resetPhysicalSize();
    });
  });

  group('직접 해 보기 · 움직임 줄이기', () {
    Widget fig(String name, [List<String> args = const []]) {
      registerMidSocMs110Figures();
      return Scaffold(body: Center(child: SizedBox(width: 520, height: 340, child: Builder(builder: (c) => ElemExternalFigures.build(c, ElemExternalFigure(name, args: args))))));
    }

    for (final (n, label, ms) in [('ur_move', '사람 모이기', 4200), ('ur_ship', '유조선 출발', 4800)]) {
      testWidgets('$label 단추: 움직인 뒤 「처음부터」', (tester) async {
        await pumpAt(tester, fig(n), const Size(1280, 800), 1);
        await tester.tap(find.byKey(ValueKey('ur-do-$label')));
        await tester.pump();
        expect(find.text('처음부터'), findsNothing, reason: '움직이는 동안은 아직');
        await tester.pump(Duration(milliseconds: ms + 300));
        expect(find.text('처음부터'), findsOneWidget);
        expect(tester.takeException(), isNull);
        tester.view.resetPhysicalSize();
      });
      testWidgets('$label · 움직임 줄이기: 단추를 누르면 바로 끝 모습', (tester) async {
        ElemPageMotion.enabled = false;
        await pumpAt(tester, fig(n), const Size(1280, 800), 1);
        await tester.tap(find.byKey(ValueKey('ur-do-$label')));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('처음부터'), findsOneWidget, reason: '애니메이션 없이 곧바로 끝 모습');
        ElemPageMotion.enabled = true;
        tester.view.resetPhysicalSize();
      });
    }

    testWidgets('모든 그림이 넘침 없이 그려진다(800×360 · 130%)', (tester) async {
      final all = <(String, List<String>)>[
        ('ur_move', []), ('ur_ship', []), ('ur_food', []), ('ur_green', []), ('ur_regen', []), ('ur_slum', []),
        ('ur_oilmap', ['1']), ('ur_oilmap', ['2']), ('ur_inner', []), ('ur_curve', []), ('ur_links', ['5']), ('ur_links', ['9']),
        for (final k in ms110Chains.keys) ('ur_chain', [k]),
        for (final k in ms110Contrasts.keys) ('ur_contrast', [k]),
        for (final k in ms110WhatIfs.keys) ('ur_whatif', [k]),
      ];
      for (final (n, a) in all) {
        await pumpAt(tester, fig(n, a), const Size(800, 360), 1.3);
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull, reason: '$n $a');
      }
      tester.view.resetPhysicalSize();
    });
  });

  group('공용 그림판(수학 · 과학 · 사회 함께)', () {
    test('이름표 최소 크기: 작게 줄어든 그림에서도 화면 글자 10.5 이상', () {
      ElemFigureLabels.paintAt(0.7, () {
        expect(ElemFigureLabels.size(12) * 0.7, greaterThanOrEqualTo(10.5 - 0.01));
      });
      ElemFigureLabels.paintAt(0.4, () {
        expect(ElemFigureLabels.size(12), closeTo(12 * 1.45, 0.01), reason: '너무 작은 그림은 1.45배까지만 키운다');
      });
      ElemFigureLabels.paintAt(1.0, () {
        expect(ElemFigureLabels.size(12), 12);
      });
      ElemFigureLabels.paintAt(0.5, () {
        TextSpan sp(double z) => TextSpan(text: '짧은 이름', style: TextStyle(fontSize: z));
        expect(ElemFigureLabels.fit(sp, 12, maxW: 200).text!.style!.fontSize, greaterThan(12), reason: '빈 자리가 있으면 키운다');
        final long = ElemFigureLabels.fit((z) => TextSpan(text: '아주 긴 이름표가 여기에 들어가요', style: TextStyle(fontSize: z)), 12, maxW: 150);
        final one = TextPainter(text: TextSpan(text: '아주 긴 이름표가 여기에 들어가요', style: const TextStyle(fontSize: 12)), textDirection: TextDirection.ltr)..layout(maxWidth: 150);
        expect(long.computeLineMetrics().length, one.computeLineMetrics().length, reason: '키워도 줄 수는 그대로(겹침 막기)');
      });
      expect(elemFigureWidgetBoost(1.0), 1.0);
      expect(elemFigureWidgetBoost(0.4), lessThanOrEqualTo(1.45));
    });

    testWidgets('800×360 · 130%: 지금 단계 칩이 「다음」에 가리지 않는다', (tester) async {
      ElemPageMotion.enabled = false;
      await pumpAt(tester, ElemStepConceptView(title: 't', plan: plans['wrap']!, finishLabel: 'f', onFinish: () {}, showRightScale: false, koreanSteps: true, wideChoices: true), const Size(800, 360), 1.3);
      await tester.pump(const Duration(milliseconds: 100));
      final last = plans['wrap']!.steps.length - 1;
      final chip = find.byKey(ValueKey('elem-step-chip-$last'));
      await tester.tap(chip, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      final next = find.byKey(const ValueKey('elem-concept-next'));
      final finish = find.byKey(const ValueKey('elem-concept-finish'));
      final btn = next.evaluate().isNotEmpty ? next : finish;
      final c = tester.getRect(chip);
      final b = tester.getRect(btn.first);
      expect(c.right <= b.left + 0.5 || c.bottom <= b.top + 0.5, isTrue, reason: 'chip $c / button $b');
      ElemPageMotion.enabled = true;
      tester.view.resetPhysicalSize();
    });
  });
}
