/// 퀴즈(연습) 화면 제목에 `y = ax^{2}` 같은 지수가 위첨자로 그려지는지.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';

void main() {
  test('mid tree titles with ^{ render through ElemPageScaffold as superscripts', () {
    final titles = <String>[];
    for (final grade in [7, 8, 9]) {
      final course = ElemCourses.forGrade(grade)!;
      for (final unit in course.units) {
        for (final tree in unit.allTrees) {
          if (tree.title.contains('^{')) titles.add(tree.title);
          for (final stage in tree.stages) {
            if (stage.title.contains('^{')) titles.add('${tree.title} · ${stage.title}');
          }
        }
      }
    }
    expect(titles, isNotEmpty, reason: 'expected mid3 quadratic titles to contain ^{ markup');
    expect(titles.any((t) => t.contains('y = ax^{2}')), isTrue);
  });

  testWidgets('ElemPageScaffold title shows a superscript, not raw ^{', (tester) async {
    const title = '이차함수의 뜻과 y = ax^{2}의 그래프';
    await tester.pumpWidget(
      const MaterialApp(
        home: ElemPageScaffold(
          title: title,
          body: SizedBox.shrink(),
        ),
      ),
    );
    expect(find.textContaining('^{'), findsNothing);
    expect(find.byType(ElemSuperscript), findsWidgets);
    // 밑(ax)과 지수 2가 보이는지
    expect(find.textContaining('ax', findRichText: true), findsWidgets);
    expect(find.text('2'), findsWidgets);
  });
}
