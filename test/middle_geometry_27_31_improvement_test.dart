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
  test('M-GEO-26 다음 실제 표시 5개는 27~31이다', () {
    final idx = middleTriangleLevelIds.indexOf('M-GEO-26');
    expect(idx, isNonNegative);
    expect(middleTriangleLevelIds.skip(idx + 1).take(5).toList(), [
      'M-GEO-27',
      'M-GEO-28',
      'M-GEO-29',
      'M-GEO-30',
      'M-GEO-31',
    ]);
    expect(middleGeometryDisplayLevel('M-GEO-26'), 14);
    expect(middleGeometryDisplayLevel('M-GEO-27'), 15);
    expect(middleGeometryDisplayLevel('M-GEO-31'), 19);
  });

  group('M-GEO-27~31 개념서', () {
    test('각 레벨 개념서가 분리되고 예제·최종정리를 가진다', () {
      const ids = ['M-GEO-27', 'M-GEO-28', 'M-GEO-29', 'M-GEO-30', 'M-GEO-31'];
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
        MiddleGeometryTheoryPages.pagesFor('M-GEO-27'),
        isNot(same(MiddleGeometryTheoryPages.pagesFor('M-GEO-28'))),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-28'),
        isNot(same(MiddleGeometryTheoryPages.pagesFor('M-GEO-29'))),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-27').join(),
        contains('이미 배운'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-29').join(),
        contains('90° + ∠C/2'),
      );
      expect(
        MiddleGeometryTheoryPages.pagesFor('M-GEO-31').join(),
        contains('중선이 아니야'),
      );
    });
  });

  group('M-GEO-27~31 문항 계약', () {
    test('300문항×여러 seed 시뮬레이션과 수학 불변식', () {
      const ids = ['M-GEO-27', 'M-GEO-28', 'M-GEO-29', 'M-GEO-30', 'M-GEO-31'];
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
    testWidgets('내심·무게중심·중점연결 모드가 예외 없이 렌더링된다', (tester) async {
      const diagrams = [
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.incenter,
          labels: ['bisectors', 't0'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.incenter,
          labels: ['incircle', 't1'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.incenter,
          labels: ['distance', 't0'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.incenter,
          labels: ['angle', 't0'],
          markedAngles: ['50°', '60°', '', ''],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidMedian,
          labels: ['A', 't0'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidMedian,
          labels: ['A', 't3'],
          markedSides: ['10', '?'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidMidsegmentAreas,
          labels: ['midseg', 't0'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidMidsegmentAreas,
          labels: ['midseg', 't2'],
          markedSides: ['?', '10'],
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
      case 'M-GEO-27':
        _assertGeo27(problem, extras, correctText, type);
      case 'M-GEO-28':
        _assertGeo28(problem, extras, correctText, type);
      case 'M-GEO-29':
        _assertGeo29(problem, extras, correctText, type);
      case 'M-GEO-30':
        _assertGeo30(problem, extras, correctText, type);
      case 'M-GEO-31':
        _assertGeo31(problem, extras, correctText, type);
    }
  }

  expect(typeCounts.keys, containsAll(['t0', 't1', 't2', 't3']), reason: id);
  // 27은 합동 증명 빈칸(t4), 28은 넓이·접선 응용(t4~t9), 29는 평행선·∠A 역산(t4~t6)이 더해졌다.
  const typeTotals = {'M-GEO-27': 5, 'M-GEO-28': 10, 'M-GEO-29': 7};
  final typeTotal = typeTotals[id] ?? 4;
  expect(typeCounts.length, typeTotal, reason: '$id types=${typeCounts.keys}');
  for (final entry in typeCounts.entries) {
    expect(
      entry.value,
      greaterThanOrEqualTo(300 * 4 ~/ (typeTotal * 5)),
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

void _assertGeo27(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  expect(extras.kind, GeometryDiagramKind.incenter);
  switch (type) {
    case 't0':
      expect(correctText, '세 각의 이등분선');
      expect(extras.labels.first, 'bisectors');
    case 't1':
      expect(correctText, '세 변');
      expect(extras.labels.first, 'incircle');
    case 't2':
      expect(correctText, '항상 삼각형 내부');
    case 't3':
      expect(correctText, '2개');
      expect(extras.labels.first, 'bisectors');
    case 't4':
      expect(correctText, 'RHA');
  }
}

void _assertGeo28(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  expect(extras.kind, GeometryDiagramKind.incenter);
  expect(extras.labels.first, anyOf('distance', 'tangents'));
  switch (type) {
    case 't0':
      expect(correctText, '서로 같다');
    case 't1':
      expect(correctText, '내접원의 접점');
    case 't2':
      expect(correctText, '외심');
    case 't3':
      expect(correctText, '항상 같지는 않다');
    case 't9':
      final r = int.parse(
        RegExp(r'(\d+)').firstMatch(problem.question)!.group(1)!,
      );
      expect(int.parse(correctText), r);
  }
}

void _assertGeo29(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  expect(extras.kind, GeometryDiagramKind.incenter);
  expect(extras.labels.first, anyOf('angle', 'parallel'));
  switch (type) {
    case 't0':
      final a = int.parse(
        RegExp(r'∠A=(\d+)').firstMatch(problem.question)!.group(1)!,
      );
      final b = int.parse(
        RegExp(r'∠B=(\d+)').firstMatch(problem.question)!.group(1)!,
      );
      final c = 180 - a - b;
      expect(c, greaterThan(0));
      expect(_degree(correctText), 90 + c ~/ 2);
      expect(extras.markedAngles[0], '$a°');
      expect(extras.markedAngles[1], '$b°');
      expect(extras.markedAngles[3], isEmpty);
    case 't1':
      final a = int.parse(
        RegExp(r'∠A=(\d+)').firstMatch(problem.question)!.group(1)!,
      );
      expect(_degree(correctText), 90 + a ~/ 2);
    case 't2':
      final aib = int.parse(
        RegExp(r'∠AIB\s*=\s*(\d+)').firstMatch(problem.question)!.group(1)!,
      );
      final c = _degree(correctText)!;
      expect(2 * (aib - 90), c);
      expect(90 + c ~/ 2, aib);
      expect(extras.markedAngles[3], '$aib°');
      expect(extras.markedAngles[3], isNot('$c°'));
    case 't3':
      expect(correctText, '90° + ∠C/2');
  }
}

void _assertGeo30(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  expect(extras.kind, GeometryDiagramKind.centroidMedian);
  expect(extras.labels.contains('legend'), isFalse);
  final q = problem.question;
  switch (type) {
    case 't0':
      final full = int.parse(RegExp(r'(\d+)').firstMatch(q)!.group(1)!);
      expect(full % 3, 0);
      expect(int.parse(correctText), full * 2 ~/ 3);
      expect(int.parse(correctText) + full ~/ 3, full);
    case 't1':
      final mid = int.parse(RegExp(r'(\d+)').firstMatch(q)!.group(1)!);
      expect(int.parse(correctText), 3 * mid);
    case 't2':
      expect(correctText, contains('세 중선의 교점'));
      expect(correctText, contains('2:1'));
    case 't3':
      final vertex = int.parse(RegExp(r'(\d+)').firstMatch(q)!.group(1)!);
      expect(vertex.isEven, isTrue);
      expect(int.parse(correctText), vertex ~/ 2);
      expect(2 * int.parse(correctText), vertex);
  }
}

void _assertGeo31(
  MathProblem problem,
  GeometryDiagramExtras extras,
  String correctText,
  String type,
) {
  expect(extras.kind, GeometryDiagramKind.centroidMidsegmentAreas);
  expect(extras.labels.first, 'midseg');
  expect(extras.labels.contains('1'), isFalse);
  final q = problem.question;
  switch (type) {
    case 't0':
      expect(correctText, contains('DE ∥ BC'));
      expect(correctText, contains('BC/2'));
    case 't1':
      final mid = int.parse(RegExp(r'(\d+)').firstMatch(q)!.group(1)!);
      expect(int.parse(correctText), 2 * mid);
    case 't2':
      final base = int.parse(RegExp(r'(\d+)').firstMatch(q)!.group(1)!);
      expect(base.isEven, isTrue);
      expect(int.parse(correctText), base ~/ 2);
    case 't3':
      expect(correctText, contains('중선이 아니고'));
  }
}
