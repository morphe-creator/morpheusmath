import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_probability_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/counting_diagram_layout.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/path_finding_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

MathProblem problem(String question, String answer) =>
    MathProblem(question: question, answer: answer, explanation: '풀이');

void main() {
  test('합의 법칙 고르기: 보기 속 경로는 그림이 되지 않고 두 갈래가 오른쪽', () {
    const question = '''
다음 중 합의 법칙으로 세는 상황은?
1. 상의 3벌과 하의 4벌을 하나씩
2. A→B 3가지, B→C 4가지로 A→C
3. 국어 5권 또는 영어 6권 중 한 권
4. 동전과 주사위를 함께 던짐
''';
    final item = problem(question, '3');
    expect(parsePathFindingQuestion(question), isNotNull);
    expect(pathFindingForPractice(question), isNull);
    expect(productRuleChoicePath(question), isNull);
    final sum = parseSumCountingDiagram(question);
    expect(sum, isNotNull);
    expect(sum!.groups.map((g) => g.label), ['국어', '영어']);
    expect(sum.groups.map((g) => g.count), [5, 6]);
    expect(sum.groups.map((g) => g.unit), ['권', '권']);
    expect(multipleChoiceOptionCount(item), 4);
    expect(countingDiagramPrefersLeft(item), isFalse);
    expect(countingDiagramShowsOnRight(item), isTrue);
  });

  test('곱의 법칙 고르기: 이어진 경로는 오른쪽, 발문 밖 보기로만 그린다', () {
    const question = '''
다음 중 곱의 법칙으로 세는 것은?
(답: 번호 1~4)
1. 버스 2노선 또는 지하철 3노선 중 하나
2. A→B 2가지 후 B→C 3가지
3. 남 2명 또는 여 3명 중 한 명만 고름
4. 메뉴 2가지 중 하나만
''';
    final item = problem(question, '2');
    expect(pathFindingForPractice(question), isNull);
    expect(parseSumCountingDiagram(question), isNull);
    final path = productRuleChoicePath(question);
    expect(path, isNotNull);
    expect(path!.segments.map((s) => s.straight), [2, 3]);
    expect(countingDiagramShowsOnRight(item), isTrue);
  });

  test('곱의 법칙 고르기: 상의·하의는 표 모형', () {
    const question = '''
다음 중 곱의 법칙으로 세는 상황은?
1. 빨간 공 3개 또는 파란 공 4개 중 하나
2. 상의 3벌과 하의 5벌을 하나씩 입기
3. 버스 3노선 또는 지하철 4노선 중 하나
4. A반 3명 또는 B반 4명 중 1명
''';
    final clothes = productRuleClothesCounts(question);
    expect(clothes, isNotNull);
    expect(clothes!.tops, 3);
    expect(clothes.bottoms, 5);
    expect(productRuleChoicePath(question), isNull);
    expect(parseSumCountingDiagram(question), isNull);
    expect(countingDiagramShowsOnRight(problem(question, '2')), isTrue);
  });

  test('주관식 한 줄 경로는 문제 아래', () {
    const question = 'A→B 3가지, B→C 4가지일 때 A→C 경우의 수는?';
    final path = pathFindingForPractice(question);
    expect(path, isNotNull);
    expect(path!.segments.map((s) => s.straight), [3, 4]);
    expect(countingDiagramPrefersLeft(problem(question, '12')), isTrue);
  });

  test('직선·곡선 두 구간도 주관식 경로로 남는다', () {
    const question = 'A→B 직선2·곡선1, B→C 직선1·곡선2일 때 A→C 경우의 수는?';
    final path = pathFindingForPractice(question);
    expect(path, isNotNull);
    expect(path!.segments[0].total, 3);
    expect(path.segments[1].total, 3);
    expect(countingDiagramPrefersLeft(problem(question, '9')), isTrue);
  });

  test('두 갈래 길은 한 줄 경로가 아니다', () {
    const question =
        'A에서 C로 가는 방법: '
        'A→B 2가지·B→C 3가지, 또는 '
        'A→D 4가지·D→C 2가지. 전체 경우의 수는?';
    expect(parsePathFindingQuestion(question), isNotNull);
    expect(pathFindingForPractice(question), isNull);
    final routes = parseAlternativeRoutes(question);
    expect(routes, isNotNull);
    expect(routes!.routes.length, 2);
    expect(routes.routes[0].via, 'B');
    expect(routes.routes[0].first, 2);
    expect(routes.routes[0].second, 3);
    expect(routes.routes[1].via, 'D');
    expect(routes.routes[1].dest, 'C');
    expect(countingDiagramPrefersLeft(problem(question, '14')), isTrue);
  });

  test('중등 경우의 수·확률 생성기 도형 배치', () {
    var sumItems = 0;
    var productItems = 0;
    var forkItems = 0;
    var chainItems = 0;
    for (var seed = 0; seed < 6; seed++) {
      final gen = MiddleProbabilityProblemGenerator(random: Random(seed));
      for (var n = 1; n <= 17; n++) {
        final id = 'M-PR-${n.toString().padLeft(2, '0')}';
        for (final item in gen.generate(id, 24)) {
          final mc = multipleChoiceOptionCount(item) != null;
          expect(countingDiagramPrefersLeft(item), !mc, reason: item.question);
          if (item.question.contains('합의 법칙으로 세')) {
            sumItems++;
            expect(pathFindingForPractice(item.question), isNull);
            expect(parseSumCountingDiagram(item.question), isNotNull);
            expect(countingDiagramShowsOnRight(item), isTrue);
          }
          if (item.question.contains('곱의 법칙으로 세')) {
            productItems++;
            expect(pathFindingForPractice(item.question), isNull);
            expect(parseSumCountingDiagram(item.question), isNull);
            final clothes = productRuleClothesCounts(item.question);
            final path = productRuleChoicePath(item.question);
            expect(
              clothes != null || path != null,
              isTrue,
              reason: item.question,
            );
            expect(countingDiagramShowsOnRight(item), isTrue);
          }
          if (parseAlternativeRoutes(item.question) != null) {
            forkItems++;
            expect(pathFindingForPractice(item.question), isNull);
            expect(countingDiagramPrefersLeft(item), isTrue);
          }
          final chain = pathFindingForPractice(item.question);
          if (chain != null) {
            chainItems++;
            expect(
              countingDiagramPrefersLeft(item),
              isTrue,
              reason: item.question,
            );
          }
        }
      }
    }
    expect(sumItems, greaterThan(0));
    expect(productItems, greaterThan(0));
    expect(forkItems, greaterThan(0));
    expect(chainItems, greaterThan(0));
  });

  test('고등 경우의 수 객관식 경로는 발문에 있을 때만 한 줄 그림', () {
    final gen = HighCountingProblemGenerator();
    var productIdentify = 0;
    var subjectivePaths = 0;
    for (var n = 1; n <= 11; n++) {
      final id = 'H-PR-${n.toString().padLeft(2, '0')}';
      for (final item in gen.generate(id, 20)) {
        final mc = multipleChoiceOptionCount(item) != null;
        expect(countingDiagramPrefersLeft(item), !mc, reason: item.question);
        if (item.question.contains('곱의 법칙으로 세')) {
          productIdentify++;
          expect(pathFindingForPractice(item.question), isNull);
          expect(productRuleChoicePath(item.question), isNotNull);
          expect(countingDiagramShowsOnRight(item), isTrue);
        }
        if (!mc && pathFindingForPractice(item.question) != null) {
          subjectivePaths++;
        }
        if (mc) {
          expect(
            pathFindingForPractice(item.question),
            isNull,
            reason: item.question,
          );
        }
      }
    }
    expect(productIdentify, greaterThan(0));
    expect(subjectivePaths, greaterThan(0));
  });
}
