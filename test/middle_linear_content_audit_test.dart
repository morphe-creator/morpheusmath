import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';

void main() {
  final gen = FunctionProblemGenerator();

  List<String> optionsOf(String question) => question
      .split('\n')
      .where((line) => RegExp(r'^\d+\. ').hasMatch(line.trim()))
      .map((line) => line.replaceFirst(RegExp(r'^\s*\d+\. '), ''))
      .toList();

  test('M-FN-03은 정비례·반비례 개념이지 기울기 그래프 문항이 아니다', () {
    final ps = gen.generate('M-FN-03', 24);
    expect(ps, isNotEmpty);
    expect(
      ps.any((p) => p.question.contains('정비례 그래프(원점 지남)의 기울기')),
      isFalse,
    );
  });

  test('M-FN-33 처음값·변화량 문항의 정답이 해설과 일치한다', () {
    final ps = gen.generate('M-FN-33', 40);
    final meaning = ps.where(
      (p) => p.question.contains('처음') && p.question.contains('변하나요'),
    );
    expect(meaning, isNotEmpty);
    for (final p in meaning) {
      final opts = optionsOf(p.question);
      final ans = int.parse(p.answer.trim());
      final chosen = opts[ans - 1];
      expect(
        chosen.contains('처음') && chosen.contains('매'),
        isTrue,
        reason: p.question,
      );
      expect(
        p.explanation.contains(chosen.split(',')[0].trim()) ||
            p.explanation.contains('처음'),
        isTrue,
      );
    }
  });

  test('M-FN-33 음수 기울기에 증가한다 지문이 없다', () {
    final ps = gen.generate('M-FN-33', 40);
    for (final p in ps) {
      if (p.question.contains('씩 증가') || p.question.contains('씩 늘어')) {
        expect(p.question.contains('씩 -'), isFalse, reason: p.question);
      }
    }
  });

  test('M-FN-10 해설에 좌하향이 없다', () {
    final ps = gen.generate('M-FN-10', 12);
    expect(ps.any((p) => p.explanation.contains('좌하향')), isFalse);
  });

  test('M-FN-36 기울기 비교 해설이 부호 있는 크기와 맞다', () {
    final ps = gen.generate('M-FN-36', 50);
    final cmp = ps.where((p) => p.question.contains('기울기가 더 큰 것은'));
    expect(cmp, isNotEmpty);
    for (final p in cmp) {
      expect(p.explanation.contains('|m| 가 클수록'), isFalse, reason: p.question);
      expect(p.explanation.contains('부호를 포함한'), isTrue, reason: p.explanation);
    }
  });

  test('M-FN-37 종합 문항이 비어 있지 않다', () {
    final ps = gen.generate('M-FN-37', 16);
    expect(ps.length, 16);
  });

  test('일차함수 트리 전 레벨이 문항을 만든다', () {
    for (final id in middleLinearFunctionLevelIds) {
      final ps = gen.generate(id, 8);
      expect(ps, isNotEmpty, reason: id);
    }
  });
}
