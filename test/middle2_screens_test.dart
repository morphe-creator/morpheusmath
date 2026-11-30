import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';

import 'elementary_upper_kit.dart';

/// 중2(grade 8) 과정 화면 검사: 과정 화면, 개념 화면(Step 칩), 그림, 숫자판 입력.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  upperScreenTests(
    8,
    figureKinds: const [ElemTableFigure, ElemPlaneFigure, ElemIneqLineFigure, ElemGeoFigure],
    keypadTreeIds: const ['중2-순환-01', '중2-순환-02', '중2-식-02', '중2-부등식-01', '중2-부등식-02', '중2-연립-02', '중2-일차함수-02', '중2-함수방정식-02', '중2-삼각형-01', '중2-삼각형-02', '중2-삼각형-03', '중2-사각형-01', '중2-사각형-02', '중2-닮음-01', '중2-닮음-04', '중2-피타고라스-01', '중2-피타고라스-03', '중2-확률-01', '중2-확률-03'],
  );

  testWidgets('중2 개념 Step 그림과 그림 객관식 보기 그림이 오류 없이 그려진다', (tester) async {
    final course = ElemCourses.forGrade(8)!;
    final figures = <ElemFigure>[];
    for (final u in course.units) {
      for (final t in u.trees) {
        final plan = t.screens.map((s) => s.lessonPlan).whereType<ElemLessonPlan>().firstOrNull;
        for (final st in plan?.steps ?? const <ElemConceptStep>[]) {
          for (final b in st.beats) {
            if (b.figure != null) figures.add(b.figure!);
          }
        }
      }
    }
    expect(figures.whereType<ElemPlaneFigure>().where((f) => f.lines.isNotEmpty), isNotEmpty);
    expect(figures.whereType<ElemIneqLineFigure>().length, greaterThanOrEqualTo(3));
    expect(figures.whereType<ElemPlaneFigure>().where((f) => f.verticals.isNotEmpty), isNotEmpty); // x = p 그래프
    expect(figures.whereType<ElemGeoFigure>().length, greaterThanOrEqualTo(110)); // 삼각형 · 사각형의 성질, 도형의 닮음, 피타고라스 정리, 경우의 수(나뭇가지 · 길 · 원)
    for (final f in figures) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: Center(child: SizedBox(width: 420, height: 300, child: ElemFigureView(f)))),
      ));
      expect(tester.takeException(), isNull, reason: f.runtimeType.toString());
    }
    // 그림 객관식 보기: 단추 크기(가로 약 3분의 1)에서도 그려진다.
    final ineq = course.units.firstWhere((u) => u.id == 'm2-ineq').trees[1];
    final choiceFigs = [
      for (final p in ineq.stages.first.buildSet(Random(2), count: 30)) ...?p.choiceFigures,
    ];
    expect(choiceFigs, isNotEmpty);
    for (final f in choiceFigs.take(12)) {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: Center(child: SizedBox(width: 240, height: 90, child: ElemFigureView(f, showCaption: false)))),
      ));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('elem-ineqline')), findsOneWidget);
    }
  });
}
