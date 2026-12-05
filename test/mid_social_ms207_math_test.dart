// 중사2-07 국제 거래와 환율 · 수학학습소 흐름: 원고 규칙 · 성취기준 용어 · 그림 등록 · 전 쪽 걸어 보기(넘침 0)
// · 두 번 풀이 · 단원 지도(노드 · 진도 · 빠른 복습) · 직접 해 보기 · 움직임 줄이기 · 2-07 고친 단계 글 · 문항(감사 빈칸 · 보기 용어) · 공용 그림판.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart' show CausalRole;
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
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_branch.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_screens.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_style.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_soc_horong_face.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_concept_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_unit_map_screen.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_source.dart';
import 'package:morpheusmath/features/social/middle/units/ms101_math/ms101_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms101_math/ms101_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms102_math/ms102_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms102_math/ms102_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms103_math/ms103_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms103_math/ms103_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms104_math/ms104_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms104_math/ms104_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms105_math/ms105_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms105_math/ms105_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms106_math/ms106_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms106_math/ms106_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms107_math/ms107_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms107_math/ms107_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms108_math/ms108_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms108_math/ms108_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms109_math/ms109_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms109_math/ms109_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms110_math/ms110_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms110_math/ms110_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms201_math/ms201_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms201_math/ms201_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms202_math/ms202_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms202_math/ms202_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms203_math/ms203_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms203_math/ms203_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms204_math/ms204_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms204_math/ms204_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms205_math/ms205_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms205_math/ms205_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms206_math/ms206_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms206_math/ms206_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms207_math/ms207_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms207_math/ms207_devices.dart';
import 'package:morpheusmath/features/social/middle/units/ms207_math/ms207_sources.g.dart';
import 'package:morpheusmath/features/social/middle/units/ms207_math/ms207_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms208_math/ms208_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms208_math/ms208_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms209_math/ms209_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms209_math/ms209_math.dart';
import 'package:morpheusmath/features/social/middle/units/ms210_math/ms210_figures.dart';
import 'package:morpheusmath/features/social/middle/units/ms210_math/ms210_math.dart';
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
  ms207FigureFont = 'K';
}

MidSocialUnit get unit => MidSocialCourses.soc2.units.firstWhere((u) => u.id == 'ms2-07');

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
  await pumpAt(tester, ElemHollongFaceScope(asset: kMidSocHorongAvatar, child: ElemStepConceptView(title: '우리나라의 자연환경과 지역 특성 · 1차시 개념 ①', plan: plan, finishLabel: '단원 지도로', onFinish: () {}, showRightScale: false, koreanSteps: true, wideChoices: true)), size, sc);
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
  final ms = ms207MathStyle;
  final plans = {for (final e in ms207Sources.entries) e.key: ms207Plan(e.value)};
  group('원고 규칙', () {
    test('7개 원고가 모두 읽히고 쪽 수가 맞다', () {
      int n(String k) => plans[k]!.steps.where((s) => !s.isIntro).length;
      expect([n('lesson1'), n('lesson2'), n('lesson3'), n('lesson4'), n('solve1'), n('solve2'), n('wrap')], [5, 5, 5, 5, 2, 2, 4]);
    });

    test('금지어: 장면 · 은설/흑설 없음, 호롱이만 말한다', () {
      for (final e in ms207Sources.entries) {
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
      final all = ms207Sources.values.join('\n');
      const terms = [
        '국제 거래', '비교 우위', '기회비용', '특화', '환율', '외환 시장', '외화 수요', '외화 공급',
        '환율 상승', '환율 하락', '원화 가치', '관세', '보호 무역', '자유 무역 협정', '세계 무역 기구',
        '심화과정', '절대 우위',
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
      for (final e in ms207Sources.entries) {
        for (final line in e.value.split('\n').where((l) => l.trim().startsWith('반응'))) {
          expect(RegExp(r'^반응 [가-힣A-Za-z0-9 ]+?\s*[:：]').hasMatch(line.trim()), isTrue, reason: '${e.key}: $line');
        }
      }
    });

    test('그림: ext 그림은 모두 등록되어 있고, 사슬 · 대비 · 만약 이름이 있다', () {
      registerMidSocMs207Figures();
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
            if (f.name == 'msoc_branch' || f.name == 'msoc_ox') {
              if (f.name == 'msoc_branch') expect(ElemBranches.of(f.args.first), isNotNull, reason: f.args.first);
              continue;
            }
            expect(kMidSocMs207FigureNames, contains(f.name));
            final a = f.args.isEmpty ? '' : f.args.first;
            if (f.name == 'fx_chain') expect(ms207Chains.containsKey(a), isTrue, reason: a);
            if (f.name == 'fx_contrast') expect(ms207Contrasts.containsKey(a), isTrue, reason: a);
            if (f.name == 'fx_whatif') expect(ms207WhatIfs.containsKey(a), isTrue, reason: a);
          }
        }
      }
      expect(n, greaterThan(15));
    });

    test('다른 단원과 그림 이름이 겹치지 않는다(fx_ 앞머리)', () {
      for (final n in kMidSocMs207FigureNames) {
        expect(n.startsWith('fx_'), isTrue, reason: n);
        expect(kMidSocMs101FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs102FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs103FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs105FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs106FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs107FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs109FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs110FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs201FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs202FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs206FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs210FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs203FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs204FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs104FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs208FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs205FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs108FigureNames.contains(n), isFalse, reason: n);
        expect(kMidSocMs209FigureNames.contains(n), isFalse, reason: n);
      }
    });

    test('예상 물음 앞에는 답을 보여 주는 그림이 없다(예상 → 해 보기 → 확인)', () {
      var n = 0;
      for (final e in plans.entries) {
        for (final s in e.value.steps) {
          final i = s.beats.indexWhere((b) => b.prompt?.question.contains('먼저 예상') ?? false);
          if (i < 0) continue;
          n++;
          for (var k = 0; k <= i; k++) {
            expect(midSocIsCaseCard(s.beats[k].figure) ? null : s.beats[k].figure, isNull, reason: '${e.key} ${s.title} B$k');
          }
        }
      }
      expect(n, greaterThanOrEqualTo(12));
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

    test('「사슬」 장치 데이터', () {
      for (final k in ['trade', 'rise', 'export', 'free', 'gain', 'value', 'debt', 'tariff']) {
        final c = ms207Chains[k]!;
        expect(c.nodes.length, inInclusiveRange(3, 4), reason: k);
        expect(c.nodes.first.role, CausalRole.cause, reason: k);
        expect(c.nodes.last.role, CausalRole.result, reason: k);
      }
    });

    test('노드 7개(개념 4 · 문제 2 · 최종정리 1) · 사회② 과목 색 · 지도에 연결', () {
      // 10:36: 단원 마무리(wrap 바로 앞)를 끼워 넣었어요. 원래 노드 순서는 그대로예요.
      expect(ms.nodes[ms.nodes.length - 2].kind, MidSocMathKind.quiz);
      expect(ms.nodes.where((n) => n.kind != MidSocMathKind.quiz && n.kind != MidSocMathKind.practice).map((n) => n.kind), [
        MidSocMathKind.concept, MidSocMathKind.concept, MidSocMathKind.problem,
        MidSocMathKind.concept, MidSocMathKind.concept, MidSocMathKind.problem, MidSocMathKind.wrap,
      ]);
      expect(ms.accent, midSocCourseAccent(2));
      expect(midSocCourseAccent(2), 0xFF2F5D8A, reason: '사회② 과목 색');
      expect(ms.course, 2);
      expect(midSocMathStyleFor('ms2-07'), same(ms));
      expect(midSocMathStyleFor('ms1-01'), same(ms101MathStyle));
      expect(midSocMathStyleFor('ms1-02'), same(ms102MathStyle));
      expect(midSocMathStyleFor('ms1-03'), same(ms103MathStyle));
      expect(midSocMathStyleFor('ms1-05'), same(ms105MathStyle));
      expect(midSocMathStyleFor('ms1-06'), same(ms106MathStyle));
      expect(midSocMathStyleFor('ms1-07'), same(ms107MathStyle));
      expect(midSocMathStyleFor('ms1-09'), same(ms109MathStyle));
      expect(midSocMathStyleFor('ms1-10'), same(ms110MathStyle));
      expect(midSocMathStyleFor('ms2-01'), same(ms201MathStyle));
      expect(midSocMathStyleFor('ms2-02'), same(ms202MathStyle));
      expect(midSocMathStyleFor('ms2-06'), same(ms206MathStyle));
      expect(midSocMathStyleFor('ms2-10'), same(ms210MathStyle));
      expect(midSocMathStyleFor('ms2-03'), same(ms203MathStyle));
      expect(midSocMathStyleFor('ms2-04'), same(ms204MathStyle));
      expect(midSocMathStyleFor('ms1-04'), same(ms104MathStyle));
      expect(midSocMathStyleFor('ms2-08'), same(ms208MathStyle));
      expect(midSocMathStyleFor('ms2-05'), same(ms205MathStyle));
      expect(midSocMathStyleFor('ms1-08'), same(ms108MathStyle));
      expect(midSocMathStyleFor('ms2-09'), same(ms209MathStyle));
      expect(kMidSocMathUnitIds, contains(ms.unitId));
      for (final u in MidSocialCourses.all.expand((c) => c.units)) {
        if (!kMidSocMathUnitIds.contains(u.id)) expect(midSocMathStyleFor(u.id), isNull, reason: u.id);
      }
    });
  });

  group('단계 글 · 문항(삭제 없음)', () {
    test('옛 5단계 · 문항 수는 그대로(삭제 없음) · 부제', () {
      expect(unit.steps, hasLength(5));
      expect(unit.problems.where((p) => p.id.startsWith('ms2-07-c')), hasLength(16));
      expect(unit.subtitle, contains('비교 우위와 특화'));
    });
    test('핵심 용어: 국제 거래와 환율은 개념정리에서 설명', () {
      final all = ms207Sources.values.join();
      expect(all, allOf(contains('비교 우위'), contains('환율'), contains('자유 무역 협정')));
    });
  });

  group('전 쪽 걸어 보기 (넘침 0)', () {
    for (final e in ms207Sources.keys) {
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
      await open('mid-soc-node-math${ms.nodes.indexWhere((n) => n.kind == MidSocMathKind.problem)}');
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
      expect(MidSocialKeys.owns(MidSocialKeys.node('ms2-07', 'quiz')), isTrue);

      final old = MidSocialProgressStore(prefs: await _prefs({'mid_social_v1:ms2-07:concept': true}));
      expect((await old.load(unit)).conceptDone, isTrue);
      expect((await old.loadNodes(unit, req)).values, everyElement(isFalse));
    });

  });

  group('직접 해 보기 · 움직임 줄이기', () {
    Widget fig(String name, [List<String> args = const []]) {
      registerMidSocMs207Figures();
      return Scaffold(body: Center(child: SizedBox(width: 520, height: 340, child: Builder(builder: (c) => ElemExternalFigures.build(c, ElemExternalFigure(name, args: args))))));
    }

    for (final (n, label, ms) in <(String, String, int)>[]) {
      testWidgets('$label 단추: 움직인 뒤 「처음부터」', (tester) async {
        await pumpAt(tester, fig(n), const Size(1280, 800), 1);
        await tester.tap(find.byKey(ValueKey('fx-do-$label')));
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
        await tester.tap(find.byKey(ValueKey('fx-do-$label')));
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('처음부터'), findsOneWidget, reason: '애니메이션 없이 곧바로 끝 모습');
        ElemPageMotion.enabled = true;
        tester.view.resetPhysicalSize();
      });
    }

    testWidgets('모든 그림이 넘침 없이 그려진다(800×360 · 130%)', (tester) async {
      final all = <(String, List<String>)>[
        ('fx_adv', []), ('fx_rate', []), ('fx_effect', []), ('fx_pact', []), ('fx_links', ['1']), ('fx_links', ['5']), ('fx_links', ['9']), ('fx_links', ['6']),
        for (final k in ms207Chains.keys) ('fx_chain', [k]),
        for (final k in ms207Contrasts.keys) ('fx_contrast', [k]),
        for (final k in ms207WhatIfs.keys) ('fx_whatif', [k]),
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
  group('갈림 · 들어가기 O/X · 두 번 풀이 설명 (08:02 규칙 3 · 7 · 8)', () {
    bool hasFig(ElemConceptStep st) => st.beats.any((b) => b.figure != null || b.boardExpr.isNotEmpty || b.boardWork.isNotEmpty || b.boardRule.isNotEmpty);
    test('갈림: 1개 이상 · 원고 물음 바로 뒤 · 짧은 흐름의 쪽마다 그림이나 칠판(빈 왼쪽 칸 없음)', () {
      expect(kMs207Branches, isNotEmpty);
      for (final (id, topic, know, unsure, raw) in kMs207Branches) {
        final b = ElemBranches.of(id) ?? (() { ms207Plan(kMs207Lesson1); return ElemBranches.of(id); })();
        expect(b, isNotNull, reason: id);
        expect(topic.length, lessThanOrEqualTo(16), reason: '머리말 짧게(가로 폰 카드): $topic');
        final plan = b!.plan();
        expect(plan.steps, isNotEmpty);
        for (final st in plan.steps) {
          expect(hasFig(st), isTrue, reason: '$id ${st.title}');
          for (final bt in st.beats) {
            final f = bt.figure;
            if (f is ElemExternalFigure) expect(ElemExternalFigures.has(f.name), isTrue, reason: '$id ${f.name}');
          }
        }
        expect(plan.steps.expand((s) => s.beats).any((bt) => bt.prompt != null), isTrue, reason: '$id 짧은 확인');
      }
    });
    test('들어가기 O/X: 10개 이하 · 문장마다 O/X · 까닭 · 왼쪽 카드', () {
      final ms = ms207MathStyle;
      expect(ms.prereq, isNotNull);
      final plan = ms.prereq!();
      final qs = plan.steps.expand((s) => s.beats).where((b) => b.prompt != null).toList();
      expect(qs.length, inInclusiveRange(3, 10));
      for (final q in qs) {
        expect(q.prompt!.choices, ['O', 'X']);
      }
      for (final st in plan.steps) {
        expect(st.beats.any((b) => b.figure is ElemExternalFigure && (b.figure! as ElemExternalFigure).name == 'msoc_ox'), isTrue, reason: st.title);
      }
    });
    test('두 번 풀이: 걸음마다 1회차 호롱이 설명 글', () {
      for (final n in ms207MathStyle.nodes.where((n) => n.twoPass != null)) {
        for (final st in n.twoPass!.guide.steps) {
          expect((st.explain ?? '').length, greaterThan(20), reason: '${n.label} ${st.ask}');
          expect(st.explain, isNot(contains('학생')));
        }
      }
    });
  });
}
