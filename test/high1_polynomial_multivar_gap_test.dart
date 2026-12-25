import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_polynomial.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_polynomial_multivar_gap.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';

int evalPoly(String source, int x, int y) {
  final s = source.replaceAll('−', '-').replaceAll(' ', '');
  var sum = 0;
  for (final match in RegExp(r'[+-]?\d*(?:x²|xy|x|y)?').allMatches(s)) {
    final term = match.group(0)!;
    if (term.isEmpty) continue;
    final m = RegExp(r'^([+-]?)(\d*)(x²|xy|x|y)?$').firstMatch(term)!;
    final base = m.group(2)!.isEmpty ? 1 : int.parse(m.group(2)!);
    final n = m.group(1) == '-' ? -base : base;
    sum += n * (switch (m.group(3)) { 'x²' => x*x, 'xy' => x*y, 'x' => x, 'y' => y, _ => 1 });
  }
  return sum;
}

int evalFactor(String source, int x, int y) {
  final factors = RegExp(r'\(([^()]+)\)').allMatches(source).toList();
  expect(factors.length, 2);
  return factors.fold(1, (n, f) => n * evalPoly(f.group(1)!, x, y));
}

void main() {
  test('10 original items: one mathematically valid option each', () {
    final items = high1MultivarItems;
    expect(items, hasLength(10));
    expect(items.map((i) => i.id).toSet(), hasLength(10));
    final correctPositions = <int, int>{};
    for (final item in items) {
      final p = item.problem;
      final poly = p.prompt.split('? ').last;
      final choices = p.choices!;
      expect(choices.toSet(), hasLength(5));
      final correct = choices.where((choice) => [-3,-2,-1,0,1,2,3].every((x) =>
        [-3,-2,-1,0,1,2,3].every((y) => evalPoly(poly, x, y) == evalFactor(choice, x, y)))).toList();
      expect(correct, [p.answer], reason: item.id);
      correctPositions.update(choices.indexOf(p.answer), (v) => v+1, ifAbsent: () => 1);
      expect(p.twoPass!.workedExample!.prompt, isNot(contains(poly)));
      expect(p.twoPass!.hasMoreWays, isTrue);
    }
    expect(correctPositions.values, everyElement(2));
  });
  test('finite bank caps 10/20/30 and excludes disabled IDs', () {
    final ids = high1MultivarItems.map((i) => i.id).toSet();
    for (final disabled in <Set<String>>[{}, {ids.first}, ids.take(9).toSet()]) {
      final stage = high1MultivarStage(disabledIds: disabled)!;
      final expected = high1MultivarActiveItems(disabledIds: disabled).map((i) => i.problem.prompt).toSet();
      expect(stage.questionCount, expected.length);
      expect(stage.id, '고1-다항식-05/compute6');
      for (final count in [10, 20, 30]) {
        final prompts = stage.buildSet(Random(8), count: count).map((p) => p.prompt).toList();
        expect(prompts, hasLength(expected.length));
        expect(prompts.toSet(), expected);
      }
    }
    expect(high1MultivarStage(disabledIds: ids), isNull);
    expect(high1MultivarStage()!.buildSet(Random(8)), hasLength(10));
  });
  test('type is connected and existing final assessment includes it', () {
    final tree = unitH1Polynomial.trees.singleWhere((t) => t.id == '고1-다항식-05');
    final stage = tree.stages.singleWhere((s) => s.typeId == 'H1-POLY-05-F');
    expect(stage.questionCount, 10);
    final r = Random(8);
    expect(List.generate(10, (i) => stage.gen(r, i).prompt).toSet(), hasLength(10));
    expect(high1MultivarActiveItems(disabledIds: {high1MultivarItems.first.id}), hasLength(9));
    final assessment = ElemFinalAssessment.treeFor(tree).stages.single;
    expect(assessment.questionCount, greaterThanOrEqualTo(10));
    expect(List.generate(assessment.questionCount, (i) => assessment.gen(r, i).prompt),
      contains(stage.gen(r, 0).prompt));
  });
}
