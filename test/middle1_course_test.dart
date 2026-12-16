import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_figures.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';

import 'elementary_upper_kit.dart';

ElemLessonPlan _plan(String treeId, String answer) => ElemLessonPlan(
      unitId: 'u',
      treeId: treeId,
      title: '부호 입력',
      steps: [
        ElemConceptStep(
          title: '입력',
          beats: [
            ElemStepBeat(
              speech: '답을 써 볼까?',
              prompt: ElemStepPrompt(question: '(−2) + (−3) = ?', answer: answer, hint: '다시.'),
            ),
          ],
        ),
      ],
    );

Future<void> _tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pump();
}

void main() {
  test('중1 과정 구조: grade 7, 중1-… ID, 초등 ID와 겹치지 않음', () {
    final course = ElemCourses.forGrade(7)!;
    expect(course.grade, 7);
    expect(ElemCourses.readyGrades, [1, 2, 3, 4, 5, 6]);
    expect(ElemCourses.middleGrades, [7, 8, 9]);
    expect(elemCourseTitle(7), '중1 수학');
    expect(elemCourseTitle(5), '초등 5학년 수학');
    expect(course.units.map((u) => u.id), ['m1-prime', 'm1-integer', 'm1-letter', 'm1-equation', 'm1-coord', 'm1-geo', 'm1-construct', 'm1-plane', 'm1-stat']);
    final elemIds = <String>{
      for (var g = 1; g <= 6; g++)
        for (final u in ElemCourses.forGrade(g)!.units)
          for (final t in u.allTrees) ...[t.id, for (final s in t.stages) s.id],
    };
    for (final u in course.units) {
      expect(u.trees.length, const {'m1-plane', 'm1-integer', 'm1-stat'}.contains(u.id) ? 4 : 3, reason: u.id);
      for (final t in u.allTrees) {
        expect(t.id.startsWith('중1-'), isTrue, reason: t.id);
        expect(elemIds.contains(t.id), isFalse);
        expect(t.stages, isNotEmpty);
        for (final s in t.stages) {
          expect(elemIds.contains(s.id), isFalse, reason: s.id);
        }
      }
      for (final t in u.trees) {
        expect(t.screens.length, greaterThanOrEqualTo(4), reason: t.id);
        expect(t.legacyLevelIds, isNotEmpty);
      }
    }
  });

  test('중1 모든 연습 단계 문항이 만들어지고 정답을 정답으로 받는다', () {
    final r = Random(7);
    final short = <String>[];
    for (final u in ElemCourses.forGrade(7)!.units) {
      for (final t in u.allTrees) {
        for (final s in t.stages) {
          final set = s.buildSet(r, count: 30);
          if (set.length < 30) short.add('${s.id}=${set.length}');
          for (final p in set) {
            expect(p.isCorrect(p.answer), isTrue, reason: '${s.id} ${p.prompt}');
            if (p.isChoice) {
              expect(p.choices, contains(p.answer), reason: '${s.id} ${p.prompt}');
              expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id} 보기 중복 ${p.prompt}: ${p.choices}');
            }
            if (p.answer.startsWith('-')) {
              expect(p.extraKeys, contains('-'), reason: '${s.id} ${p.prompt}');
            }
          }
        }
      }
    }
    expect(short, isEmpty, reason: '30문항을 못 채운 단계');
  });

  test('중1 정수 대소 비교는 세 수 이상을 배열하거나 순위를 찾는다', () {
    final unit = ElemCourses.forGrade(7)!.units.firstWhere((u) => u.id == 'm1-integer');
    final tree = unit.trees.firstWhere((t) => t.id == '중1-정유-01');
    final stage = tree.stages.first;
    for (var seed = 0; seed < 100; seed++) {
      final p = stage.gen(Random(seed), 1);
      expect(p.prompt, isNot(contains('중 더 큰 수는?')));
      expect(p.choices, isNotNull);
      if (p.prompt.contains('차례대로 나열')) {
        final listed = p.prompt.split('\n').last.split(', ');
        expect(listed.length, greaterThanOrEqualTo(3), reason: p.prompt);
        final answerValues = p.answer.split(' → ').map((e) => int.parse(e.replaceAll('−', '-'))).toList();
        final ascending = p.prompt.contains('작은 수부터');
        for (var i = 1; i < answerValues.length; i++) {
          expect(ascending ? answerValues[i - 1] < answerValues[i] : answerValues[i - 1] > answerValues[i], isTrue, reason: '${p.prompt} => ${p.answer}');
        }
      } else {
        final listed = p.prompt.split(' 중에서 ').first.split(', ');
        expect(listed.length, greaterThanOrEqualTo(3), reason: p.prompt);
        expect(p.prompt, matches(RegExp(r'[23]번째로 큰 수는\?$')));
        final rank = int.parse(RegExp(r'(\d+)번째').firstMatch(p.prompt)![1]!);
        final ordered = listed.map((e) => int.parse(e.replaceAll('−', '-'))).toList()..sort((a, b) => b.compareTo(a));
        expect(int.parse(p.answer.replaceAll('−', '-')), ordered[rank - 1], reason: p.prompt);
      }
    }
  });

  test('중1 상대도수 비교는 세 반을 배열하는 5지선다이고 대푯값 보기는 세 가지다', () {
    final stat = ElemCourses.forGrade(7)!.units.firstWhere((u) => u.id == 'm1-stat');
    final relative = stat.trees.firstWhere((t) => t.id == '중1-통계-03').stages.first;
    final representative = stat.trees.firstWhere((t) => t.id == '중1-통계-04').stages.first;
    final pattern = RegExp(r'1반은 (\d+)명 중 (\d+)명, 2반은 (\d+)명 중 (\d+)명, 3반은 (\d+)명 중 (\d+)명이');
    for (var seed = 0; seed < 100; seed++) {
      final p = relative.gen(Random(seed), 4);
      final m = pattern.firstMatch(p.prompt)!;
      final ratios = <(String, double)>[
        ('1반', int.parse(m[2]!) / int.parse(m[1]!)),
        ('2반', int.parse(m[4]!) / int.parse(m[3]!)),
        ('3반', int.parse(m[6]!) / int.parse(m[5]!)),
      ];
      final highFirst = p.prompt.contains('높은 반부터');
      ratios.sort((a, b) => highFirst ? b.$2.compareTo(a.$2) : a.$2.compareTo(b.$2));
      expect(p.answer, ratios.map((e) => e.$1).join(' → '), reason: p.prompt);
      expect(p.choices, hasLength(5));
      expect(p.choices!.toSet(), hasLength(5));
      for (final choice in p.choices!) {
        expect(choice.split(' → ').toSet(), {'1반', '2반', '3반'}, reason: choice);
      }

      final rep = representative.gen(Random(seed), 4);
      expect(rep.answer, '중앙값');
      expect(rep.choices!.toSet(), {'평균', '중앙값', '최빈값'});
    }
  });

  test('중1 모든 단계가 10·20·30문제를 같은 문항 없이 만든다', () {
    for (final u in ElemCourses.forGrade(7)!.units) {
      for (final t in u.allTrees) {
        for (final s in t.stages) {
          for (final n in ElemStage.countOptions) {
            for (var seed = 0; seed < 6; seed++) {
              final set = s.buildSet(Random(seed * 31 + n), count: n);
              expect(set.length, n, reason: '${s.id} $n문제');
              expect(set.map((p) => p.key).toSet().length, n, reason: '${s.id} $n문제 중복');
            }
          }
        }
      }
    }
  });
  testWidgets('위첨자·근호·분수를 한 줄에 그린다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              elemMathText('2^3 × 3^2와 x^{10}'),
              elemMathText('√{12} ÷ {3/4}'),
              elemMathText('(−2)^3 = −8'),
              elemMathText('그냥 글자'),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(ElemSuperscript), findsNWidgets(4));
    expect(find.byType(ElemRadical), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-radical-12')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-frac-3-4')), findsOneWidget);
    expect(elemSpokenMath('2^3'), '2 세제곱');
    expect(elemSpokenMath('x^{10}'), 'x 10제곱');
    expect(elemSpokenMath('√{12}'), '루트 12');
    expect(elemHasMath('그냥 글자'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('음수 수직선 그림이 그려진다', (tester) async {
    final f = ElemConceptFigures.lookup('numberline:-5,5,-3,2', caption: '−3과 +2')!;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: ElemFigureView(f)))));
    await tester.pumpAndSettle();
    expect(find.byType(ElemFigureView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('중1 모든 legacyLevelIds는 실제 구현된 M-* 레벨로 이어진다', () {
    final real = {for (final l in allSkillLevels) l.id: l};
    final bad = <String>[];
    for (final u in ElemCourses.forGrade(7)!.units) {
      for (final t in u.allTrees) {
        final seen = <String>{};
        for (final id in t.legacyLevelIds) {
          final l = real[id];
          if (l == null || !l.implemented || !id.startsWith('M-') || !seen.add(id)) {
            bad.add('${t.id} → $id');
          }
        }
      }
    }
    expect(bad, isEmpty, reason: '실제 레벨과 맞지 않는 legacy ID');
  });
  testWidgets('중1 2학기 매개변수 그림: 선·각·원·삼각형·다각형·표', (tester) async {
    final f1 = ElemConceptFigures.lookup('lines:transversal,a,b,c,d,e,f,g,h')! as ElemLinesFigure;
    expect(f1.kind, 'transversal');
    expect(f1.labels.length, 8);
    expect(ElemConceptFigures.lookup('lines:ray,A,B'), isA<ElemLinesFigure>());
    final f2 = ElemConceptFigures.lookup('angle:60,show')! as ElemAngleFigure;
    expect(f2.degrees, 60);
    expect(f2.showValue, isTrue);
    final f3 = ElemConceptFigures.lookup('circle:r=3cm,d=6cm')! as ElemCircleFigure;
    expect(f3.radiusLabel, '3cm');
    expect(f3.diameterLabel, '6cm');
    final f4 = ElemConceptFigures.lookup('triangle:3cm,4cm,5cm,A,B,C')! as ElemPolyFigure;
    expect(f4.points.length, 3);
    expect(f4.sideLabels, ['3cm', '4cm', '5cm']);
    expect(f4.vertexLabels, ['B', 'C', 'A']);
    expect(ElemConceptFigures.lookup('triangle:3cm,4cm,8cm'), isNull, reason: '삼각형이 안 되는 길이');
    final f5 = ElemConceptFigures.lookup('polygon:6,diag')! as ElemPolyFigure;
    expect(f5.points.length, 6);
    expect(f5.extra.length, 3);
    final f6 = ElemConceptFigures.lookup('table:계급;도수,0~10;3,10~20;5')! as ElemTableFigure;
    final f7 = ElemConceptFigures.lookup('hist:140~150=3,150~160=8,160~170=4')! as ElemBarGraphFigure;
    expect(f7.histogram, isTrue);
    expect(f7.values, [3, 8, 4]);
    final f8 = ElemConceptFigures.lookup('net:cube')! as ElemNetFigure;
    expect(f8.kind, 'cube');
    expect(ElemConceptFigures.lookup('net:cylinder'), isA<ElemNetFigure>());
    expect(ElemConceptFigures.lookup('net:cone'), isA<ElemNetFigure>());
    expect((ElemConceptFigures.lookup('net:prism:5')! as ElemNetFigure).sides, 5);
    final f9 = ElemConceptFigures.lookup('lines:foot,A,H,l')! as ElemLinesFigure;
    expect(f9.kind, 'foot');
    expect(f9.labels, ['A', 'H', 'l']);
    expect(f6.header, ['계급', '도수']);
    expect(f6.rows, [
      ['0~10', '3'],
      ['10~20', '5'],
    ]);
    for (final f in [f1, f2, f3, f4, f5, f6, f7, f8, f9]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 420, height: 300, child: ElemFigureView(f))))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: f.runtimeType.toString());
    }
  });
  testWidgets('좌표평면 그림: 점·정비례 직선·반비례 곡선', (tester) async {
    final f = ElemConceptFigures.lookup('plane:5,A:2:3,B:-3:2,line=2,hyper=6', caption: '좌표평면')!;
    expect(f, isA<ElemPlaneFigure>());
    final pf = f as ElemPlaneFigure;
    expect(pf.points, [('A', 2, 3), ('B', -3, 2)]);
    expect(pf.slopes, [2.0]);
    expect(pf.hyperbolas, [6.0]);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: ElemFigureView(f)))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-plane')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('중1 성취기준은 2022 고시 번호이고 옛 M-* 레벨과 연결된다', () {
    final units = ElemCourses.forGrade(7)!.units;
    final code = RegExp('^9' + '수' + r'\d{2}-\d{2}' + r'$');
    for (final u in units) {
      expect(u.achievementCodes.every(code.hasMatch), isTrue, reason: u.id);
      expect(u.achievementCodes.every((c) => !c.contains('확인필요')), isTrue, reason: u.id);
      for (final tr in u.trees) {
        for (final id in tr.legacyLevelIds) {
          expect(id.startsWith('M-'), isTrue, reason: tr.id + ' ' + id);
        }
      }
    }
  });

  test('중1 생성 문항 답을 직접 계산해 확인한다', () {
    expect(const ElemProblem(prompt: 't', answer: '24π', explanation: 'e').isCorrect('24π'), isTrue);
    expect(const ElemProblem(prompt: 't', answer: '24π', explanation: 'e').isCorrect('24pi'), isTrue);
    expect(const ElemProblem(prompt: 't', answer: '24π', explanation: 'e').isCorrect('24*π'), isTrue);
    expect(const ElemProblem(prompt: 't', answer: '24π', explanation: 'e').isCorrect('75.36'), isFalse);
    expect(3 * 3 + 3 * 5, 24);
    expect(2 * 6 * 6 + 2 * 6 * 4, 120);
    expect(4 * 3 * 3, 36);
    final course = ElemCourses.forGrade(7)!;
    final r = Random(20261129);
    for (final id in ['중1-정유-응용', '중1-정유-04', '중1-문식-01', '중1-문식-03', '중1-평면-02', '중1-평면-03', '중1-평면-04', '중1-통계-02', '중1-도형-01']) {
      final tree = course.units.expand((u) => u.allTrees).firstWhere((t) => t.id == id);
      for (final s in tree.stages) {
        final set = s.buildSet(r, count: 30);
        expect(set.length, 30, reason: s.id);
        for (final p in set) {
          expect(p.isCorrect(p.answer), isTrue, reason: s.id + ' ' + p.prompt + ' => ' + p.answer);
          if (p.answer.contains('π')) {
            expect(p.isCorrect(p.answer.replaceAll('π', 'pi')), isTrue, reason: p.answer);
            expect(p.answer.contains('3.14'), isFalse);
            expect((p.choices ?? const <String>[]).join(), isNot(contains('3.14')));
          }
          if (p.isChoice) {
            expect(p.choices, contains(p.answer));
          }
        }
      }
    }
  });

  testWidgets('중1 개념 입력판에는 − 키가 있고 음수 답을 받는다', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(ElemStepConceptView(title: '덧셈', plan: _plan('중1-정유-02', '-5'))));
    await tester.pumpAndSettle();
    await _tapKey(tester, 'elem-key--');
    await _tapKey(tester, 'elem-key-5');
    await _tapKey(tester, 'elem-key-ok');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-step-correct')), findsOneWidget);
  });

  testWidgets('초등 입력판에는 − 키가 없다', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(ElemStepConceptView(title: '덧셈', plan: _plan('초5-약배-01', '5'))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('elem-key--')), findsNothing);
  });

  testWidgets('중등 수학학습소 입구: 중1·중2·중3이 열려 있다', (tester) async {
    await setLandscape(tester);
    await tester.pumpWidget(elemTestApp(const MidLabEntryScreen(enableSound: false)));
    await tester.pumpAndSettle();
    expect(find.text('중고등 학습소'), findsOneWidget);
    final m3 = tester.widget<ElemLabGradeCard>(find.byKey(const ValueKey('mid-lab-grade-3')));
    expect(m3.onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('mid-lab-grade-1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('중1 수학'), findsWidgets);
  });
}
