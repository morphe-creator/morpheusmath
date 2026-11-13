import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

List<String> _options(MathProblem problem) => [
      for (final line in problem.question.split('\n'))
        if (RegExp(r'^\d+\. ').hasMatch(line))
          line.replaceFirst(RegExp(r'^\d+\. '), ''),
    ];

String _selected(MathProblem problem) {
  final options = _options(problem);
  final index = int.parse(problem.answer) - 1;
  expect(index, inInclusiveRange(0, options.length - 1), reason: problem.question);
  return options[index];
}

int _div(int numerator, int denominator) {
  expect(denominator == 0, isFalse);
  expect(numerator % denominator, 0, reason: '$numerator / $denominator');
  return numerator ~/ denominator;
}

int _one(String question, RegExp pattern) {
  final match = pattern.firstMatch(question);
  expect(match, isNotNull, reason: question);
  return int.parse(match!.group(1)!);
}

/// 발문에서 유형을 가리고, 주어진 수만으로 정답 문자열을 다시 만든다.
({String type, String answer}) _recompute(String levelId, String question) {
  switch (levelId) {
    case 'M-GEO-22':
      if (question.contains('△OCM')) {
        return (type: 'D1b', answer: 'RHS');
      }
      if (question.contains('합동 조건')) {
        return (type: 'D1', answer: 'SAS');
      }
      if (question.contains('PA =')) {
        return (type: 'PA', answer: '${_one(question, RegExp(r'PA = (\d+)'))}');
      }
      if (question.contains('△ABD의 둘레')) {
        final ab = _one(question, RegExp(r'AB = (\d+)'));
        final bc = _one(question, RegExp(r'BC = (\d+)'));
        return (type: 'perimeter', answer: '${ab + bc}');
      }
      if (question.contains('세 직선의 교점')) {
        return (type: 'def', answer: '세 변의 수직이등분선');
      }
      if (question.contains('지나는 점')) {
        return (type: 'circle', answer: '세 꼭짓점 A, B, C');
      }
      if (question.contains('최소 수직이등분선')) {
        return (type: 'two', answer: '2개 (교점이 외심, 셋째는 검증)');
      }
      if (question.contains('외심만의 특징')) {
        return (type: 'only', answer: '꼭짓점까지의 거리가 같다');
      }
      break;
    case 'M-GEO-24':
      if (question.contains('둔각삼각형')) {
        final angle = _one(question, RegExp(r'∠A = (\d+)°'));
        return (type: 'A7', answer: '${2 * (180 - angle)}°');
      }
      if (question.contains('∠BOC =') && question.contains('∠A의 크기')) {
        final central = _one(question, RegExp(r'∠BOC = (\d+)°'));
        return (type: 'A2', answer: '${_div(central, 2)}°');
      }
      if (RegExp(r'∠A = (\d+)°일 때 ∠BOC').hasMatch(question)) {
        final angle = _one(question, RegExp(r'∠A = (\d+)°'));
        return (type: 'A1', answer: '${2 * angle}°');
      }
      if (RegExp(r'∠A=(\d+)°일 때 ∠OBC').hasMatch(question)) {
        final angle = _one(question, RegExp(r'∠A=(\d+)°'));
        return (type: 'obc', answer: '${90 - angle}°');
      }
      if (question.contains('∠OBA') && question.contains('∠OCB')) {
        final p = _one(question, RegExp(r'∠OBA = (\d+)°'));
        final q = _one(question, RegExp(r'∠OCB = (\d+)°'));
        return (type: 'A3', answer: '${90 - p - q}°');
      }
      if (question.contains('∠OAB') && question.contains('∠OAC')) {
        final x = _one(question, RegExp(r'∠OAB = (\d+)°'));
        final y = _one(question, RegExp(r'∠OAC = (\d+)°'));
        return (type: 'A4', answer: '${90 - x - y}°');
      }
      if (question.contains('항상 같은 길이')) {
        return (type: 'equal', answer: 'OA, OB, OC');
      }
      if (question.contains('반지름이 R')) {
        return (type: 'radius', answer: 'R');
      }
      if (question.contains('같지 않다면')) {
        return (type: 'not', answer: '외심이 아니다');
      }
      break;
    case 'M-GEO-25':
      if (question.contains('∠AMC')) {
        final angle = _one(question, RegExp(r'∠B = (\d+)°'));
        return (type: 'A5', answer: '${2 * angle}°');
      }
      if (question.contains('CM의 길이')) {
        final hypotenuse = _one(question, RegExp(r'빗변 AB=(\d+)'));
        return (type: 'cm', answer: '${_div(hypotenuse, 2)}');
      }
      if (question.contains('어디에')) {
        return (type: 'place', answer: '빗변의 중점');
      }
      if (question.contains('탈레스')) {
        return (type: 'thales', answer: '빗변을 제외한 꼭짓점의 각은 90°');
      }
      if (question.contains('외접원 반지름')) {
        final hypotenuse = _one(question, RegExp(r'빗변의 길이가 (\d+)'));
        return (type: 'radius', answer: '${_div(hypotenuse, 2)}');
      }
      if (question.contains('외접원의 넓이')) {
        final hypotenuse = _one(question, RegExp(r'빗변의 길이가 (\d+)'));
        final radius = _div(hypotenuse, 2);
        return (type: 'A6', answer: '${radius * radius}π');
      }
      break;
    case 'M-GEO-27':
      if (question.contains('합동 조건')) {
        return (type: 'D2', answer: 'RHA');
      }
      if (question.contains('세 직선의 교점') ||
          question.contains('만드는 직선') ||
          question.contains('내심의 정의')) {
        return (type: 'def', answer: '세 각의 이등분선');
      }
      if (question.contains('접하는 것은') ||
          question.contains('만나는 것은') ||
          question.contains('어디에 닿')) {
        return (type: 'touch', answer: '세 변');
      }
      if (question.contains('위치') || question.contains('있는 곳')) {
        return (type: 'inside', answer: '항상 삼각형 내부');
      }
      if (question.contains('이등분선')) {
        return (type: 'two', answer: '2개');
      }
      break;
    case 'M-GEO-28':
      if (question.contains('둘레가') && question.contains('넓이는')) {
        final radius = _one(question, RegExp(r'반지름이 (\d+)'));
        final perimeter = _one(question, RegExp(r'둘레가 (\d+)'));
        return (type: 'B1', answer: '${_div(radius * perimeter, 2)}');
      }
      final sides = RegExp(r'세 변이 (\d+), (\d+), (\d+)이고 넓이가 (\d+)').firstMatch(question);
      if (sides != null) {
        final perimeter = int.parse(sides.group(1)!) + int.parse(sides.group(2)!) + int.parse(sides.group(3)!);
        final area = int.parse(sides.group(4)!);
        return (type: 'B2', answer: '${_div(2 * area, perimeter)}');
      }
      if (question.contains('직각을 낀') && question.contains('빗변이')) {
        final a = _one(question, RegExp(r'두 변이 (\d+)'));
        final b = _one(question, RegExp(r', (\d+)이고'));
        final c = _one(question, RegExp(r'빗변이 (\d+)'));
        return (type: 'B3', answer: '${_div(a + b - c, 2)}');
      }
      if (question.contains('AB =') && question.contains('AD의 길이')) {
        final ab = _one(question, RegExp(r'AB = (\d+)'));
        final bc = _one(question, RegExp(r'BC = (\d+)'));
        final ca = _one(question, RegExp(r'CA = (\d+)'));
        return (type: 'B4', answer: '${_div(ab + bc + ca, 2) - bc}');
      }
      if (question.contains('AD =') && question.contains('둘레는')) {
        final x = _one(question, RegExp(r'AD = (\d+)'));
        final y = _one(question, RegExp(r'BE = (\d+)'));
        final z = _one(question, RegExp(r'CF = (\d+)'));
        return (type: 'B5', answer: '${2 * (x + y + z)}');
      }
      if (question.contains('변까지 거리는')) {
        return (type: 'r', answer: '${_one(question, RegExp(r'반지름이 (\d+)'))}');
      }
      if (question.contains('세 변까지의 거리') ||
          question.contains('수선의 길이의 관계') ||
          question.contains('세 접점까지')) {
        return (type: 'equal', answer: '서로 같다');
      }
      if (question.contains('만나는 점') || question.contains('발의 이름')) {
        return (type: 'foot', answer: '내접원의 접점');
      }
      if (question.contains('OA=OB=OC') ||
          question.contains('꼭짓점까지 거리가 같은') ||
          question.contains('꼭짓점 등거리')) {
        return (type: 'circum', answer: '외심');
      }
      if (question.contains('꼭짓점까지의 거리')) {
        return (type: 'vertex', answer: '항상 같지는 않다');
      }
      break;
    case 'M-GEO-29':
      if (question.contains('△ADE의 둘레')) {
        final ab = _one(question, RegExp(r'AB = (\d+)'));
        final ac = _one(question, RegExp(r'AC = (\d+)'));
        return (type: 'B6', answer: '${ab + ac}');
      }
      if (question.contains('DE의 길이')) {
        final db = _one(question, RegExp(r'DB = (\d+)'));
        final ec = _one(question, RegExp(r'EC = (\d+)'));
        return (type: 'B7', answer: '${db + ec}');
      }
      if (question.contains('∠IBC') && question.contains('∠ICB')) {
        final p = _one(question, RegExp(r'∠IBC = (\d+)°'));
        final q = _one(question, RegExp(r'∠ICB = (\d+)°'));
        return (type: 'B8', answer: '${180 - 2 * (p + q)}°');
      }
      if (question.contains('표준 식') || question.contains('나타낸 식') || question.contains('옳은 것은')) {
        return (type: 'formula', answer: '90° + ∠C/2');
      }
      if (question.contains('∠BIC')) {
        final angle = _one(question, RegExp(r'∠A=(\d+)°'));
        return (type: 'bic', answer: '${90 + _div(angle, 2)}°');
      }
      final reverse = RegExp(r'∠AIB\s*=\s*(\d+)°').firstMatch(question);
      if (reverse != null && question.contains('∠C')) {
        final aib = int.parse(reverse.group(1)!);
        return (type: 'reverse', answer: '${2 * (aib - 90)}°');
      }
      if (question.contains('∠AIB')) {
        final a = _one(question, RegExp(r'∠A=(\d+)°'));
        final b = _one(question, RegExp(r'∠B=(\d+)°'));
        return (type: 'aib', answer: '${90 + _div(180 - a - b, 2)}°');
      }
      break;
    case 'M-GEO-81':
      if (question.contains('∠OBI')) {
        final angle = _one(question, RegExp(r'∠A = (\d+)°'));
        final base = _div(180 - angle, 2);
        final ibc = _div(base, 2);
        final obc = 90 - angle;
        return (type: 'C1', answer: '${obc - ibc}°');
      }
      if (question.contains('∠BIC − ∠BOC')) {
        final angle = _one(question, RegExp(r'∠A = (\d+)°'));
        final gap = (90 + _div(angle, 2)) - 2 * angle;
        return (type: 'C2', answer: '$gap°');
      }
      if (question.contains('R과 내접원')) {
        final a = _one(question, RegExp(r'두 변이 (\d+)'));
        final b = _one(question, RegExp(r', (\d+)이고'));
        return (type: 'C3', answer: '${a + b}/2');
      }
      if (question.contains('빗변이') && question.contains('둘레는')) {
        final hypotenuse = _one(question, RegExp(r'빗변이 (\d+)'));
        final radius = _one(question, RegExp(r'반지름이 (\d+)'));
        return (type: 'C5', answer: '${2 * hypotenuse + 2 * radius}');
      }
      if (question.contains('넓이가') && question.contains('둘레는')) {
        final radius = _one(question, RegExp(r'반지름이 (\d+)'));
        final area = _one(question, RegExp(r'넓이가 (\d+)'));
        return (type: 'C4', answer: '${_div(2 * area, radius)}');
      }
      if (question.contains('∠OAB') && question.contains('∠OAC')) {
        final x = _one(question, RegExp(r'∠OAB = (\d+)°'));
        final y = _one(question, RegExp(r'∠OAC = (\d+)°'));
        return (type: 'A4', answer: '${90 - x - y}°');
      }
      if (question.contains('△ADE의 둘레')) {
        final ab = _one(question, RegExp(r'AB = (\d+)'));
        final ac = _one(question, RegExp(r'AC = (\d+)'));
        return (type: 'B6', answer: '${ab + ac}');
      }
      break;
  }
  fail('유형을 읽지 못함: $levelId\n$question');
}

void main() {
  test('외심·내심 응용은 시드 30개에서 다시 계산되고 한 유형이 30%를 넘지 않는다', () {
    const ids = [
      'M-GEO-22',
      'M-GEO-24',
      'M-GEO-25',
      'M-GEO-27',
      'M-GEO-28',
      'M-GEO-29',
      'M-GEO-81',
    ];
    final saw = <String, bool>{'D1': false, 'D2': false};
    for (final id in ids) {
      for (var seed = 0; seed < 30; seed++) {
        final problems = MiddleGeometryProblemGenerator(random: Random(seed)).generate(id, 10);
        expect(problems, hasLength(10), reason: '$id seed $seed');
        final counts = <String, int>{};
        var radiusAsIs = 0;
        for (final problem in problems) {
          expect(problem.question, isNot(contains('심화')), reason: problem.question);
          expect(problem.question, isNot(contains('연습')), reason: problem.question);
          expect(problem.explanation, isNot(contains('심화')), reason: problem.question);
          expect(problem.explanation, isNot(contains('연습')), reason: problem.question);
          final options = _options(problem);
          expect(options, hasLength(4), reason: problem.question);
          expect(options.toSet(), hasLength(4), reason: problem.question);
          final found = _recompute(id, problem.question);
          expect(options.where((option) => option == found.answer), hasLength(1), reason: problem.question);
          expect(_selected(problem), found.answer, reason: problem.question);
          counts[found.type] = (counts[found.type] ?? 0) + 1;
          if (found.type == 'r') radiusAsIs++;
          if (found.type == 'D1' || found.type == 'D2') saw[found.type] = true;
          if (id == 'M-GEO-24') {
            expect(problem.question, isNot(contains('빗변의 길이가')));
            expect(problem.question, isNot(contains('직각삼각형')));
          }
          if (id == 'M-GEO-25') {
            expect(problem.question, contains('직각삼각형'));
            expect(problem.question, isNot(contains('직각변이')));
            expect(problem.explanation, isNot(contains('피타고라스')));
            expect(problem.geometryExtras!.labels, contains('right'));
          }
          if (found.type == 'B4' || found.type == 'B5') {
            expect(problem.geometryExtras!.labels, contains('tangents'));
          }
          if (found.type == 'B6' || found.type == 'B7') {
            expect(problem.geometryExtras!.labels, contains('parallel'));
          }
          if (found.type == 'C1') {
            expect(problem.geometryExtras!.labels, contains('bothCenters'));
          }
          if (found.type == 'C3' || found.type == 'C5') {
            expect(problem.geometryExtras!.labels, contains('pyth'));
          }
        }
        for (final entry in counts.entries) {
          expect(entry.value, lessThanOrEqualTo(3), reason: '$id seed $seed ${entry.key}=${entry.value}');
        }
        if (id == 'M-GEO-28') {
          expect(radiusAsIs, lessThanOrEqualTo(1), reason: 'seed $seed');
        }
      }
    }
    expect(saw['D1'], isTrue);
    expect(saw['D2'], isTrue);
  });

  test('10문항 뒤에 나오는 숫자 줄도 발문만으로 다시 계산한 답과 같다', () {
    for (final id in ['M-GEO-24', 'M-GEO-25', 'M-GEO-28', 'M-GEO-29']) {
      final problems = MiddleGeometryProblemGenerator(random: Random(1)).generate(id, 80);
      expect(problems, hasLength(80), reason: id);
      for (final problem in problems) {
        final options = _options(problem);
        expect(options, hasLength(4), reason: problem.question);
        expect(options.toSet(), hasLength(4), reason: problem.question);
        final found = _recompute(id, problem.question);
        expect(options.where((option) => option == found.answer), hasLength(1), reason: problem.question);
        expect(_selected(problem), found.answer, reason: problem.question);
      }
    }

    // 숫자는 seed마다 무작위로 고르니까 여러 seed를 모아 특정 줄이 나오는지 본다.
    final together = [
      for (var seed = 1; seed <= 10; seed++)
        ...MiddleGeometryProblemGenerator(random: Random(seed)).generate('M-GEO-81', 80),
    ];
    expect(together.length, greaterThanOrEqualTo(40));
    var sawRightRadius = false;
    for (final problem in together) {
      final options = _options(problem);
      expect(options, hasLength(4), reason: problem.question);
      expect(options.toSet(), hasLength(4), reason: problem.question);
      final found = _recompute('M-GEO-81', problem.question);
      expect(_selected(problem), found.answer, reason: problem.question);
      if (problem.question.contains('두 변이 7, 24이고 빗변이 25')) {
        sawRightRadius = true;
        expect(_selected(problem), '31/2');
      }
      if (problem.question.contains('빗변이 25이고 내접원 반지름이 3')) {
        sawRightRadius = true;
        expect(_selected(problem), '56');
      }
    }
    expect(sawRightRadius, isTrue);

    final inradius = [
      for (var seed = 1; seed <= 10; seed++)
        ...MiddleGeometryProblemGenerator(random: Random(seed)).generate('M-GEO-28', 80),
    ];
    final leg = inradius.where((problem) => problem.question.contains('두 변이 7, 24이고 빗변이 25'));
    expect(leg, isNotEmpty);
    for (final problem in leg) {
      expect(_selected(problem), '3');
    }
  });
}
