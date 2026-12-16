import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_placement.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

List<String> _options(MathProblem problem) => [
  for (final line in problem.question.split('\n'))
    if (RegExp(r'^\d+\. ').hasMatch(line)) line.replaceFirst(RegExp(r'^\d+\. '), ''),
];

String _selectedOption(MathProblem problem) {
  final options = _options(problem);
  final index = int.parse(problem.answer) - 1;
  expect(index, inInclusiveRange(0, options.length - 1));
  return options[index];
}

/// 기약분수 계수(가로 빗금 U+2044). 나누어떨어지면 정수 문자열.
String _exactCoeff(int numerator, int denominator) {
  final g = numerator.gcd(denominator);
  final n = numerator ~/ g;
  final d = denominator ~/ g;
  if (d == 1) return '$n';
  return '$n⁄$d';
}

/// 정수로 나누어떨어지는 계수만 받을 때.
String _exactInteger(num numerator, num denominator) {
  final n = numerator.round();
  final d = denominator.round();
  expect(n % d, 0, reason: '$numerator/$denominator');
  return _exactCoeff(n, d);
}

void main() {
  test('M-GEO-64 부채꼴 넓이·둘레는 독립 계산과 선택 답이 일치한다', () {
    final problems = MiddleGeometryProblemGenerator(random: Random(20261026)).generate('M-GEO-64', 100);
    var areaCount = 0;
    var perimeterCount = 0;
    for (final problem in problems) {
      final areaMatch = RegExp(r'반지름이 (\d+)cm, 중심각이 (\d+)°인 부채꼴의 넓이는\?').firstMatch(problem.question);
      if (areaMatch != null) {
        areaCount++;
        final r = int.parse(areaMatch.group(1)!);
        final theta = int.parse(areaMatch.group(2)!);
        final coefficient = _exactInteger(r * r * theta, 360);
        expect(_selectedOption(problem), '$coefficientπcm²');
      }
      final perimeterMatch = RegExp(r'반지름이 (\d+)cm, 중심각이 (\d+)°인 부채꼴의 둘레는\?').firstMatch(problem.question);
      if (perimeterMatch != null) {
        perimeterCount++;
        final r = int.parse(perimeterMatch.group(1)!);
        final theta = int.parse(perimeterMatch.group(2)!);
        final arc = _exactInteger(2 * r * theta, 360);
        final arcTerm = arc == '1' ? 'π' : '${arc}π';
        expect(_selectedOption(problem), '(${2 * r}+$arcTerm)cm');
        expect(problem.question, isNot(contains('1π')));
      }
    }
    expect(areaCount, greaterThan(0));
    expect(perimeterCount, greaterThan(0));
  });

  test('원뿔·구 부피는 몇 π 형식으로 계산 답이 맞다', () {
    final cone = MiddleGeometryProblemGenerator(random: Random(11)).generate('M-GEO-54', 60);
    var coneCount = 0;
    for (final problem in cone) {
      final match = RegExp(r'밑면 반지름 (\d+), 높이 (\d+)인 원뿔의 부피는 몇 π일까').firstMatch(problem.question);
      if (match == null) continue;
      coneCount++;
      final r = int.parse(match.group(1)!);
      final h = int.parse(match.group(2)!);
      expect(_selectedOption(problem), _exactInteger(r * r * h, 3));
      expect(problem.question, isNot(contains('(□/3)π')));
    }
    expect(coneCount, greaterThan(0));

    final sphere = MiddleGeometryProblemGenerator(random: Random(12)).generate('M-GEO-56', 60);
    var sphereCount = 0;
    for (final problem in sphere) {
      final match = RegExp(r'반지름 (\d+)인 구의 부피는 몇 π일까').firstMatch(problem.question);
      if (match == null) continue;
      sphereCount++;
      final r = int.parse(match.group(1)!);
      expect(_selectedOption(problem), '${_exactCoeff(4 * r * r * r, 3)}π');
    }
    expect(sphereCount, greaterThan(0));
  });

  test('신규 부채꼴·원뿔대·반구 유형은 계수를 버리지 않는다', () {
    final sector = MiddleGeometryProblemGenerator(random: Random(20261027)).generate('M-GEO-69', 200);
    var sectorCalculationCount = 0;
    for (final problem in sector) {
      final area = RegExp(r'반지름 (\d+)cm, 중심각 (\d+)°인 부채꼴의 넓이는\?').firstMatch(problem.question);
      if (area != null) {
        sectorCalculationCount++;
        final r = int.parse(area.group(1)!);
        final theta = int.parse(area.group(2)!);
        final numerator = r * r * theta;
        expect(numerator % 360, 0);
        expect(_selectedOption(problem), '${_exactInteger(numerator, 360)}πcm²');
      }
      final arc = RegExp(r'반지름 (\d+)인 부채꼴의 호의 길이가 (\d+)πcm').firstMatch(problem.question);
      if (arc != null) {
        sectorCalculationCount++;
        final r = int.parse(arc.group(1)!);
        final coefficient = int.parse(arc.group(2)!);
        final theta = int.parse(_exactInteger(coefficient * 180, r));
        expect(coefficient * 180 % r, 0);
        expect(_selectedOption(problem), '$theta°');
      }
    }
    expect(sectorCalculationCount, greaterThan(0));

    final frustum = MiddleGeometryProblemGenerator(random: Random(20261028)).generate('M-GEO-71', 200);
    var frustumCount = 0;
    for (final problem in frustum) {
      final match = RegExp(r'밑면 반지름이 (\d+)cm인 원과 (\d+)cm인 원으로 이루어지고 높이가 (\d+)cm인 원뿔대의 부피는 몇 π일까').firstMatch(problem.question);
      if (match == null) continue;
      frustumCount++;
      final big = int.parse(match.group(1)!);
      final small = int.parse(match.group(2)!);
      final height = int.parse(match.group(3)!);
      final numerator = (big * big + big * small + small * small) * height;
      expect(numerator % 3, 0);
      expect(_selectedOption(problem), _exactInteger(numerator, 3));
    }
    expect(frustumCount, greaterThan(0));

    final hemisphere = MiddleGeometryProblemGenerator(random: Random(20261029)).generate('M-GEO-72', 200);
    var hemisphereCount = 0;
    for (final problem in hemisphere) {
      final match = RegExp(r'반지름 (\d+)cm인 반구의 부피는 몇 π일까').firstMatch(problem.question);
      if (match == null) continue;
      hemisphereCount++;
      final r = int.parse(match.group(1)!);
      expect(2 * r * r * r % 3, 0);
      expect(_selectedOption(problem), _exactInteger(2 * r * r * r, 3));
    }
    expect(hemisphereCount, greaterThan(0));
  });

  test('정다면체·회전체와 새 레벨은 10문항을 중복 없이 만든다', () {
    for (final id in ['M-GEO-62', 'M-GEO-63', 'M-GEO-68', 'M-GEO-69', 'M-GEO-70', 'M-GEO-71', 'M-GEO-72']) {
      final problems = MiddleGeometryProblemGenerator(random: Random(id.hashCode)).generate(id, 10);
      expect(problems, hasLength(10), reason: id);
      expect(problems.map((p) => p.question).toSet(), hasLength(10), reason: id);
      expect(problems.map((p) => p.answer).toSet().length, greaterThan(1), reason: '$id 보기 위치가 고정됨');
    }
  });

  test('새 레벨의 개념정리는 6페이지 이상이고 유형별 예제로 끝난다', () {
    for (final id in ['M-GEO-68', 'M-GEO-69', 'M-GEO-70', 'M-GEO-71', 'M-GEO-72']) {
      expect(MiddleGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
      final pages = MiddleGeometryTheoryPages.pagesFor(id);
      expect(pages.length, greaterThanOrEqualTo(6), reason: id);
      expect(pages.last, contains('【유형별 예제】'), reason: id);
      final text = pages.join('\n');
      expect(text, isNot(contains('입니다')));
      expect(text, isNot(contains('합니다')));
      expect(text, isNot(contains('해요')));
    }
  });

  test('중1 도형 학년·트리 배치가 내용과 일치한다', () {
    for (final id in ['M-GEO-41', 'M-GEO-64', 'M-GEO-65', 'M-GEO-69', 'M-GEO-70']) {
      final placement = curriculumPlacementFor(id)!;
      expect(placement.course, '중1 수학', reason: id);
      expect(placement.unit, '평면도형의 성질', reason: id);
    }
    final circlePartPlacement = curriculumPlacementFor('M-GEO-66')!;
    expect(circlePartPlacement.course, '중1 수학', reason: 'M-GEO-66');
    expect(circlePartPlacement.unit, '원', reason: 'M-GEO-66');
    for (final id in ['M-GEO-52', 'M-GEO-57', 'M-GEO-62', 'M-GEO-63', 'M-GEO-68', 'M-GEO-71', 'M-GEO-72']) {
      final placement = curriculumPlacementFor(id)!;
      expect(placement.course, '중1 수학', reason: id);
      expect(placement.unit, '입체도형의 성질', reason: id);
    }
    final lanes = CurriculumProgressTree.lanesFor(CurriculumProgressTab.middle1Term2);
    final allIds = [for (final lane in lanes) ...lane.levelIds];
    expect(allIds.where((id) => id == 'M-GEO-41'), hasLength(1));
    expect(allIds.where((id) => id == 'M-GEO-65'), hasLength(1));
    expect(allIds.where((id) => id == 'M-GEO-68'), hasLength(1));
    expect(allIds.where((id) => id == 'M-GEO-72'), hasLength(1));
  });
}
