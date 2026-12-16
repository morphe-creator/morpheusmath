import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/right_triangle_touch_panel.dart';

List<String> _optionsOf(String question) => RegExp(
  r'^\d+\. (.+)$',
  multiLine: true,
).allMatches(question).map((m) => m.group(1)!.trim()).toList();

int? _degree(String text) {
  final match = RegExp(r'(-?\d+)°').firstMatch(text);
  return match == null ? null : int.parse(match.group(1)!);
}

String _typeOf(GeometryDiagramExtras extras) {
  return extras.labels.lastWhere(
    (label) => RegExp(r'^t\d$').hasMatch(label),
    orElse: () => '',
  );
}

int _dualCount(List<String> pages) {
  var n = 0;
  for (final page in pages) {
    if (page.startsWith('__DIAGRAM:')) continue;
    n++;
  }
  return n;
}

void main() {
  group('M-GEO-15·18~21 개념서', () {
    test('각 레벨 개념서가 분리되고 예제·최종정리를 가진다', () {
      const ids = ['M-GEO-15', 'M-GEO-18', 'M-GEO-19', 'M-GEO-20', 'M-GEO-21'];
      for (final id in ids) {
        final pages = MiddleGeometryTheoryPages.pagesFor(id);
        expect(_dualCount(pages), greaterThanOrEqualTo(5), reason: id);
        final joined = pages.join('\n');
        expect(joined, contains('예제'));
        expect(joined, contains('최종정리'));
        expect(joined, contains('풀이'));
        for (final page in pages) {
          if (page.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(page), isNotNull, reason: '$id $page');
        }
      }

      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-18'),
        isNot(same(MiddleGeometryTheoryPages.pagesFor('M-GEO-19'))),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-15').join(),
        contains('위치가 아니라'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-19').join(),
        contains('BC와 AC'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-21').join(),
        contains('단정할 수 없다'),
      );
    });
  });

  group('M-GEO-15·18~21 문항 계약', () {
    test('300문항×여러 seed 시뮬레이션과 수학 불변식', () {
      const ids = ['M-GEO-15', 'M-GEO-18', 'M-GEO-19', 'M-GEO-20', 'M-GEO-21'];
      const seeds = [1, 2, 7];
      for (final id in ids) {
        for (final seed in seeds) {
          _assertLevel(
            id,
            MiddleGeometryProblemGenerator(random: Random(seed)),
          );
        }
      }
    });
  });

  group('도형 렌더', () {
    testWidgets('새 이등변·직각 모드가 예외 없이 렌더링된다', (tester) async {
      const diagrams = [
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.rightTriangleCongruence,
          labels: ['partsB'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['AB_AC', 't0'],
          markedSides: ['·1', '', '·1'],
          markedAngles: ['', '50°', '?'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['AB_AC_external', '110°', 't2'],
          markedSides: ['·1', '', '·1'],
          markedAngles: ['', '70°', '70°'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['AC_BC', 't1'],
          markedAngles: ['70°', '70°', '40°'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['AB_AC_bisector', 't3'],
          markedSides: ['·1', '', '·1'],
          markedAngles: ['80°', '', ''],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['unknown', 't0'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['scalene', 't1'],
          markedAngles: ['40°', '60°', '80°'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['equilateral', 't2'],
          markedSides: ['·1', '·1', '·1'],
          markedAngles: ['60°', '60°', '60°'],
        ),
      ];

      for (final extras in diagrams) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 420,
                height: 300,
                child: GeometryDiagramPanel(extras: extras, expand: true),
              ),
            ),
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: '${extras.kind}/${extras.labels}',
        );
      }

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: RightTriangleTouchPanel(
              enabled: true,
              selectedCode: null,
              correctCode: 7,
              answered: false,
              onSelected: _noop,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}

void _noop(int _) {}

void _assertLevel(String id, MiddleGeometryProblemGenerator generator) {
  final problems = generator.generate(id, 300);
  expect(problems, hasLength(300), reason: id);

  if (id == 'M-GEO-15') {
    _assertGeo15(problems);
    return;
  }

  final answerCounts = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
  final typeCounts = <String, int>{};
  final stems = <String>{};
  var trap7040 = 0;

  for (final problem in problems) {
    final extras = problem.geometryExtras;
    expect(extras, isNotNull, reason: '$id 도형 없음');
    expect(extras!.kind, GeometryDiagramKind.isoscelesTriangle);
    final options = _optionsOf(problem.question);
    expect(options, hasLength(5), reason: problem.question);
    expect(options.toSet(), hasLength(5), reason: '중복 선택지 ${problem.question}');
    final answer = int.parse(problem.answer);
    expect(answer, inInclusiveRange(1, 5), reason: id);
    answerCounts[answer] = answerCounts[answer]! + 1;
    final correctText = options[answer - 1];
    final type = _typeOf(extras);
    expect(type, isNotEmpty, reason: extras.labels.toString());
    typeCounts[type] = (typeCounts[type] ?? 0) + 1;
    stems.add(problem.question.split('\n').first);

    switch (id) {
      case 'M-GEO-18':
        _assertGeo18(problem, extras, correctText, type);
      case 'M-GEO-19':
        trap7040 += _assertGeo19(problem, extras, correctText, type) ? 1 : 0;
      case 'M-GEO-20':
        _assertGeo20(problem, extras, correctText, type);
      case 'M-GEO-21':
        _assertGeo21(problem, extras, correctText, type);
    }
  }

  expect(typeCounts.keys, containsAll(['t0', 't1', 't2', 't3']), reason: id);
  for (final entry in answerCounts.entries) {
    if (entry.key == 5 && entry.value == 0) continue;
    expect(
      entry.value,
      greaterThanOrEqualTo(30),
      reason: '$id 정답 ${entry.key} = ${entry.value}',
    );
  }
  if (id == 'M-GEO-19') {
    expect(trap7040, greaterThan(0), reason: '70°·70°·40° 문항이 없음');
  }
  expect(
    stems.length,
    greaterThanOrEqualTo(8),
    reason: '$id unique=${stems.length}',
  );
}

void _assertGeo15(List<MathProblem> problems) {
  final counts = <String, int>{'7': 0, '8': 0, '9': 0};
  final stems = <String>{};
  for (final problem in problems) {
    expect(problem.geometryExtras, isNull);
    expect(problem.question, contains('터치'));
    expect(problem.question, isNot(contains('각 A에 대한')));
    expect(counts.containsKey(problem.answer), isTrue, reason: problem.answer);
    counts[problem.answer] = counts[problem.answer]! + 1;
    stems.add(problem.question);
    switch (problem.answer) {
      case '7':
        expect(problem.explanation, contains('AC'));
        expect(
          problem.question,
          anyOf(contains('빗변'), contains('직각의 대변'), contains('맞은편')),
        );
      case '8':
        expect(problem.explanation, contains('AB'));
        expect(problem.question, anyOf(contains('밑변'), contains('밑으로')));
      case '9':
        expect(problem.explanation, contains('BC'));
        expect(problem.question, anyOf(contains('높이'), contains('수직')));
    }
  }
  expect(counts['7']!, greaterThan(0));
  expect(counts['8']!, greaterThan(0));
  expect(counts['9']!, greaterThan(0));
  expect(stems.length, greaterThanOrEqualTo(8));
}

void _assertGeo18(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  expect(extras.labels.first, anyOf('AB_AC', 'AB_AC_external'));
  expect(extras.markedSides, ['·1', '', '·1']);
  final q = problem.question;
  switch (type) {
    case 't0':
      final given = int.parse(RegExp(r'(\d+)°').firstMatch(q)!.group(1)!);
      expect(_degree(correctText), given);
      expect(extras.markedAngles[1], '$given°');
      expect(2 * given + (180 - 2 * given), 180);
    case 't1':
      final vertex = int.parse(RegExp(r'(\d+)°').firstMatch(q)!.group(1)!);
      expect(_degree(correctText), (180 - vertex) ~/ 2);
      expect(extras.markedAngles.first, '$vertex°');
      expect(vertex + 2 * ((180 - vertex) ~/ 2), 180);
    case 't2':
      expect(extras.labels.first, 'AB_AC_external');
      final base = int.parse(RegExp(r'(\d+)°').firstMatch(q)!.group(1)!);
      final exterior = 180 - base;
      expect(_degree(correctText), exterior);
      expect(extras.labels[1], '$exterior°');
      expect(extras.markedAngles[1], '$base°');
      expect(extras.markedAngles[2], '$base°');
    case 't3':
      final vertex = _degree(correctText)!;
      expect(vertex, inInclusiveRange(1, 179));
      expect(180 - 2 * ((180 - vertex) ~/ 2), vertex);
  }
}

bool _assertGeo19(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  final q = problem.question;
  var trap = false;
  switch (type) {
    case 't0':
      expect(extras.labels.first, 'AB_AC');
      expect(correctText, 'AB=AC');
      expect(extras.markedAngles[1], extras.markedAngles[2]);
    case 't1':
      expect(extras.labels.first, 'AC_BC');
      expect(correctText, 'BC=AC');
      expect(extras.markedAngles[0], extras.markedAngles[1]);
    case 't2':
      expect(correctText, '그 두 각의 대변 길이가 같다');
      expect(extras.labels.first, 'AB_AC');
    case 't3':
      expect(extras.labels.first, 'AC_BC');
      final a = _degree(extras.markedAngles[0])!;
      final b = _degree(extras.markedAngles[1])!;
      final c = _degree(extras.markedAngles[2])!;
      expect(a + b + c, 180);
      expect(a, b);
      if (a == 70 && b == 70 && c == 40) {
        trap = true;
        expect(correctText, 'BC와 AC');
        expect(correctText, isNot('AB'));
      } else if (a > c) {
        expect(correctText, 'BC와 AC');
      } else {
        expect(correctText, 'AB');
      }
      expect(q, contains('∠A=$a°'));
      expect(q, contains('∠B=$b°'));
      expect(q, contains('∠C=$c°'));
  }
  return trap;
}

void _assertGeo20(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  expect(extras.markedSides, ['·1', '', '·1']);
  final q = problem.question;
  final ans = _degree(correctText)!;
  switch (type) {
    case 't0':
      final vertex = int.parse(RegExp(r'(\d+)°').firstMatch(q)!.group(1)!);
      expect(ans, (180 - vertex) ~/ 2);
      expect(2 * ans + vertex, 180);
      expect(extras.markedAngles.first, '$vertex°');
    case 't1':
      final base = int.parse(RegExp(r'(\d+)°').firstMatch(q)!.group(1)!);
      expect(ans, 180 - 2 * base);
      expect(2 * base + ans, 180);
    case 't2':
      final ratio = int.parse(RegExp(r'(\d+)배').firstMatch(q)!.group(1)!);
      expect(2 * ans + ratio * ans, 180);
      expect(extras.markedAngles[0], '${ratio}x°');
    case 't3':
      expect(extras.labels.first, 'AB_AC_bisector');
      final vertex = int.parse(RegExp(r'(\d+)°').firstMatch(q)!.group(1)!);
      expect(ans, vertex ~/ 2);
      expect(ans * 2, vertex);
  }
}

void _assertGeo21(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  final q = problem.question;
  switch (type) {
    case 't0':
      expect(extras.labels.first, 'unknown');
      if (q.contains('단정할 수 없는') || q.contains('말할 수 없는')) {
        expect(
          correctText,
          anyOf(contains('외각'), contains('한 각이'), contains('넓이')),
        );
        expect(correctText, isNot(contains('두 내각')));
        expect(correctText, isNot(contains('두 변')));
      } else {
        expect(
          correctText,
          anyOf(
            contains('두 내각'),
            contains('두 변'),
            contains('∠B=∠C'),
            contains('밑각'),
          ),
        );
      }
    case 't1':
      expect(extras.labels.first, 'scalene');
      final a = _degree(extras.markedAngles[0])!;
      final b = _degree(extras.markedAngles[1])!;
      final c = _degree(extras.markedAngles[2])!;
      expect(a + b + c, 180);
      expect({a, b, c}, hasLength(3));
      expect(correctText, anyOf(contains('세 각이'), contains('이등변이 아니다')));
    case 't2':
      expect(extras.labels.first, 'equilateral');
      expect(correctText, contains('정삼각형은 이등변'));
      expect(extras.markedAngles, ['60°', '60°', '60°']);
    case 't3':
      expect(extras.labels.first, 'AB_AC');
      expect(extras.markedSides[0], extras.markedSides[2]);
      expect(extras.markedSides[0], isNot(extras.markedSides[1]));
      expect(correctText, '이등변이며 ∠B=∠C');
      expect(q, contains('AB=${extras.markedSides[0]}'));
      expect(q, contains('AC=${extras.markedSides[2]}'));
      expect(q, contains('BC=${extras.markedSides[1]}'));
  }
}
