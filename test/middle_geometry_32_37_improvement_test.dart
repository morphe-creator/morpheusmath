import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

List<String> _optionsOf(String question) => RegExp(
  r'^\d+\. (.+)$',
  multiLine: true,
).allMatches(question).map((m) => m.group(1)!.trim()).toList();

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
  test('M-GEO-31 다음 실제 표시 5개는 32, 34~37이다', () {
    final idx = middleTriangleLevelIds.indexOf('M-GEO-31');
    expect(idx, isNonNegative);
    expect(middleTriangleLevelIds.skip(idx + 1).take(5).toList(), [
      'M-GEO-32',
      'M-GEO-34',
      'M-GEO-35',
      'M-GEO-67',
      'M-GEO-36',
    ]);
    expect(middleGeometryDisplayLevel('M-GEO-32'), 20);
    expect(middleGeometryDisplayLevel('M-GEO-67'), 23);
    expect(middleGeometryDisplayLevel('M-GEO-37'), 25);
    expect(middleTriangleLevelIds.contains('M-GEO-33'), isFalse);
  });

  group('M-GEO-32·34~37 개념서', () {
    test('각 레벨 개념서가 분리되고 예제·최종정리를 가진다', () {
      const ids = ['M-GEO-32', 'M-GEO-34', 'M-GEO-35', 'M-GEO-36', 'M-GEO-37'];
      for (final id in ids) {
        final pages = MiddleGeometryTheoryPages.pagesFor(id);
        expect(_dualCount(pages), greaterThanOrEqualTo(5), reason: id);
        final joined = pages.join('\n');
        expect(joined, contains('예제'));
        expect(joined, contains('최종정리'));
        expect(joined, contains('풀이'));
        expect(joined.contains('^'), isFalse, reason: id);
        expect(
          pages.any((p) => p.startsWith('__DIAGRAM:')),
          isTrue,
          reason: id,
        );
        for (final page in pages) {
          if (page.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(page), isNotNull, reason: '$id $page');
        }
      }
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-34'),
        isNot(same(MiddleGeometryTheoryPages.pagesFor('M-GEO-35'))),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-35'),
        isNot(same(MiddleGeometryTheoryPages.pagesFor('M-GEO-36'))),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-32').join(),
        contains('이미 배운'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-35').join(),
        contains('가장 긴 변'),
      );
      final pyth35 = MiddleGeometryTheoryPages.pagesFor('M-GEO-35').join();
      expect(pyth35, contains('일차식의 변'));
      expect(pyth35, contains('x²항'));
    });
  });

  group('M-GEO-32·34~37 문항 계약', () {
    test('300문항×여러 seed 시뮬레이션과 수학 불변식', () {
      const ids = ['M-GEO-32', 'M-GEO-34', 'M-GEO-35', 'M-GEO-36', 'M-GEO-37'];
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
    testWidgets('넓이·피타고라스·특수각·삼각비 모드가 예외 없이 렌더링된다', (tester) async {
      const diagrams = [
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryTriangleArea,
          labels: ['area', 't0'],
          markedSides: ['8', '5'],
          showHeightLine: true,
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: ['pyth', 't0'],
          markedSides: ['3', '4', ''],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.isoscelesTriangle,
          labels: ['scalene', 't0'],
          markedSides: ['3', '5', '4'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: ['special45', 't0'],
          markedSides: ['5', '5', ''],
          markedAngles: ['45°', '45°'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: ['special30', 't1'],
          markedSides: ['4', '', ''],
          markedAngles: ['60°', '30°'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.elementaryRightTriangle,
          labels: ['trig', 't0'],
          markedAngles: ['A', ''],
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
    });
  });
}

void _assertLevel(String id, MiddleGeometryProblemGenerator generator) {
  final problems = generator.generate(id, 300);
  expect(problems, hasLength(300), reason: id);

  final answerCounts = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
  final typeCounts = <String, int>{};
  final stems = <String>{};

  for (final problem in problems) {
    final extras = problem.geometryExtras;
    expect(extras, isNotNull, reason: '$id 도형 없음');
    final options = _optionsOf(problem.question);
    expect(options, hasLength(5), reason: problem.question);
    expect(options.toSet(), hasLength(5), reason: '중복 선택지 ${problem.question}');
    final answer = int.parse(problem.answer);
    expect(answer, inInclusiveRange(1, 5), reason: id);
    answerCounts[answer] = answerCounts[answer]! + 1;
    final correctText = options[answer - 1];
    expect(problem.explanation, isNotEmpty);
    expect(
      extras!.labels.contains(correctText),
      isFalse,
      reason: '정답 단서 라벨 $id $correctText in ${extras.labels}',
    );
    final type = _typeOf(extras);
    expect(type, isNotEmpty, reason: extras.labels.toString());
    typeCounts[type] = (typeCounts[type] ?? 0) + 1;
    stems.add(problem.question.split('\n').first);

    switch (id) {
      case 'M-GEO-32':
        _assertGeo32(problem, extras, correctText, type);
      case 'M-GEO-34':
        _assertGeo34(problem, extras, correctText, type);
      case 'M-GEO-35':
        _assertGeo35(problem, extras, correctText, type);
      case 'M-GEO-36':
        _assertGeo36(problem, extras, correctText, type);
      case 'M-GEO-37':
        _assertGeo37(problem, extras, correctText, type);
    }
  }

  expect(
    typeCounts.keys,
    containsAll(
      id == 'M-GEO-34'
          ? ['t0', 't1', 't2', 't3', 't4', 't5']
          : id == 'M-GEO-35'
              ? ['t0', 't1', 't2', 't3', 't4']
              : ['t0', 't1', 't2', 't3'],
    ),
    reason: id,
  );
  // 피타고라스1은 외접원 반지름 t4와 외접원 넓이 t5가 더 있다.
  expect(
    typeCounts.length,
    id == 'M-GEO-34' ? 6 : (id == 'M-GEO-35' ? 5 : 4),
    reason: '$id types=${typeCounts.keys}',
  );
  for (final entry in typeCounts.entries) {
    expect(
      entry.value,
      greaterThanOrEqualTo(40),
      reason: '$id ${entry.key}=${entry.value}',
    );
  }
  for (final entry in answerCounts.entries) {
    if (entry.key == 5 && entry.value == 0) continue;
    expect(
      entry.value,
      greaterThanOrEqualTo(30),
      reason: '$id 정답 ${entry.key} = ${entry.value}',
    );
  }
  expect(
    stems.length,
    greaterThanOrEqualTo(8),
    reason: '$id unique=${stems.length}',
  );
}

void _assertGeo32(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  final q = problem.question;
  switch (type) {
    case 't0':
      expect(extras.kind, GeometryDiagramKind.elementaryTriangleArea);
      expect(extras.showHeightLine, isTrue);
      final nums = RegExp(
        r'\d+',
      ).allMatches(q).map((m) => int.parse(m.group(0)!)).toList();
      expect(nums.length, greaterThanOrEqualTo(2));
      expect(int.parse(correctText) * 2, nums[0] * nums[1]);
    case 't1':
      expect(extras.kind, GeometryDiagramKind.elementaryRightTriangle);
      final nums = RegExp(
        r'\d+',
      ).allMatches(q).map((m) => int.parse(m.group(0)!)).toList();
      expect(int.parse(correctText) * 2, nums[0] * nums[1]);
    case 't2':
      expect(extras.kind, GeometryDiagramKind.elementaryTriangleArea);
      final nums = RegExp(
        r'\d+',
      ).allMatches(q).map((m) => int.parse(m.group(0)!)).toList();
      expect(nums[0] * 2, int.parse(correctText) * nums[1]);
    case 't3':
      expect(correctText, '(밑변×높이)÷2');
  }
}

void _assertGeo34(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  expect(extras.kind, GeometryDiagramKind.elementaryRightTriangle);
  final q = problem.question;
  switch (type) {
    case 't0':
      final nums = RegExp(
        r'\d+',
      ).allMatches(q).map((m) => int.parse(m.group(0)!)).toList();
      final a = nums[0];
      final b = nums[1];
      final c = int.parse(correctText);
      expect(a * a + b * b, c * c);
    case 't1':
      final nums = RegExp(
        r'\d+',
      ).allMatches(q).map((m) => int.parse(m.group(0)!)).toList();
      final c = nums[0];
      final a = nums[1];
      final b = int.parse(correctText);
      expect(a * a + b * b, c * c);
    case 't2':
      expect(correctText, 'a²+b²=c²');
    case 't3':
      expect(correctText, contains('직각의 맞은편'));
    case 't4':
      expect(
        q.contains('외접원 반지름') || q.contains('외심까지 꼭짓점 거리'),
        isTrue,
        reason: q,
      );
      final legs = RegExp(r'\d+').allMatches(q).map((m) => int.parse(m.group(0)!)).toList();
      final hyp = sqrt(legs[0] * legs[0] + legs[1] * legs[1]).round();
      expect(hyp * hyp, legs[0] * legs[0] + legs[1] * legs[1]);
      expect(correctText, hyp.isEven ? '${hyp ~/ 2}' : '$hyp/2');
    case 't5':
      expect(q, contains('외접원 넓이'));
      final legs = RegExp(r'\d+').allMatches(q).map((m) => int.parse(m.group(0)!)).toList();
      final hyp = sqrt(legs[0] * legs[0] + legs[1] * legs[1]).round();
      expect(hyp * hyp, legs[0] * legs[0] + legs[1] * legs[1]);
      expect(hyp.isEven, isTrue);
      final radius = hyp ~/ 2;
      expect(correctText, '${radius * radius}π');
  }
}

void _assertGeo35(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  if (type == 't4') {
    expect(extras.kind, GeometryDiagramKind.elementaryRightTriangle);
    expect(extras.labels.first, 'pythLinear');
    expect(extras.markedSides.length, 3);
    expect(
      extras.markedSides.where((side) => side.contains('x')).length,
      greaterThanOrEqualTo(2),
    );
    expect(problem.question, contains('x의 값을'));
    expect(correctText, isNotEmpty);
    return;
  }
  expect(extras.kind, GeometryDiagramKind.isoscelesTriangle);
  expect(extras.labels.first, 'scalene');
  switch (type) {
    case 't0':
      expect(correctText, '예');
      final sides = extras.markedSides.map(int.parse).toList();
      sides.sort();
      expect(sides[0] * sides[0] + sides[1] * sides[1], sides[2] * sides[2]);
    case 't1':
      expect(correctText, '아니오');
      final sides = extras.markedSides.map(int.parse).toList();
      sides.sort();
      expect(
        sides[0] * sides[0] + sides[1] * sides[1],
        isNot(sides[2] * sides[2]),
      );
    case 't2':
      expect(correctText, contains('c의 대각이 직각'));
    case 't3':
      expect(correctText, '가장 긴 변의 대각');
  }
}

void _assertGeo36(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  expect(extras.kind, GeometryDiagramKind.elementaryRightTriangle);
  switch (type) {
    case 't0':
      expect(extras.labels.first, 'special45');
      expect(correctText, '${extras.markedSides.first}√2');
    case 't1':
      expect(extras.labels.first, 'special30');
      expect(int.parse(correctText), int.parse(extras.markedSides.first) * 2);
    case 't2':
      expect(extras.labels.first, 'special30');
      expect(correctText, '${extras.markedSides.first}√3');
    case 't3':
      expect(correctText, '1 : √3 : 2');
  }
}

void _assertGeo37(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  expect(extras.kind, GeometryDiagramKind.elementaryRightTriangle);
  expect(extras.labels.first, 'trig');
  switch (type) {
    case 't0':
      expect(correctText, '대변/빗변');
    case 't1':
      expect(correctText, '인접변/빗변');
    case 't2':
      expect(correctText, '대변/인접변');
    case 't3':
      final m = RegExp(r'(\d+)/(\d+)').firstMatch(problem.question)!;
      final opp = int.parse(m.group(1)!);
      final hyp = int.parse(m.group(2)!);
      final frac = RegExp(r'(\d+)/(\d+)').firstMatch(correctText)!;
      final adj = int.parse(frac.group(1)!);
      expect(int.parse(frac.group(2)!), hyp);
      expect(opp * opp + adj * adj, hyp * hyp);
  }
}
