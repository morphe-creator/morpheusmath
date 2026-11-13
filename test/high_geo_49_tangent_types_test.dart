import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_theory.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

void main() {
  final gen = HighGeometryProblemGenerator(random: Random(42));

  bool has(Iterable<String> texts, Pattern p) =>
      texts.any((t) => t.contains(p));

  test('H-GEO-49 pool includes on-circle, external-point, off-origin, apps', () {
    final ps = gen.generate('H-GEO-49', 90);
    expect(ps.length, 90);
    final qs = ps.map((p) => p.question).toList();
    final all = [
      for (final p in ps) p.question,
      for (final p in ps) p.explanation,
    ];

    expect(has(qs, '【원 위】'), isTrue, reason: 'on-circle family missing');
    expect(has(qs, 'x₁x+y₁y=r²') || has(qs, 'x₁x+y₁y'), isTrue);
    expect(
      has(qs, '(x−a)(x₁−a)+(y−b)(y₁−b)=r²') ||
          has(qs, '(x-a)(x₁-a)+(y-b)(y₁-b)=r²') ||
          has(all, '(x−a)(x₁−a)'),
      isTrue,
      reason: 'off-origin on-circle formula missing',
    );

    expect(has(qs, '【원 밖】'), isTrue, reason: 'external-point family missing');
    expect(
      has(all, 'T²=SS₁') || has(all, 'T² = SS₁') || has(qs, '(x₁x+y₁y−r²)²'),
      isTrue,
      reason: 'pair-of-tangents form missing',
    );

    expect(
      has(qs, '【중심≠원점】') || has(qs, '중심≠원점'),
      isTrue,
      reason: 'off-origin examples missing',
    );

    expect(has(qs, '【응용1】'), isTrue);
    expect(has(qs, '【응용2】'), isTrue);
    expect(has(qs, '【응용3】'), isTrue);

    expect(
      has(qs, 'y=mx±r√(1+m²)') || has(qs, '기울기가 m'),
      isTrue,
      reason: 'slope-m family dropped',
    );
    expect(
      has(qs, 'y−β=m(x−α)±r√(1+m²)') || has(qs, 'y-β=m(x-α)±r√(1+m²)'),
      isTrue,
    );
  });

  test('H-GEO-49 notation: radical parens, a/b fractions, no caret ^2', () {
    final ps = gen.generate('H-GEO-49', 90);
    final badBare = RegExp(r'√1\+');
    final caret = RegExp(r'\^[0-9]');
    for (final p in ps) {
      for (final t in [p.question, p.explanation]) {
        expect(badBare.hasMatch(t), isFalse, reason: 'bare √1+ in\n$t');
        expect(caret.hasMatch(t), isFalse, reason: 'caret exponent in\n$t');
      }
    }
    expect(
      ps.any((p) =>
          p.question.contains('√(1+m²)') || p.explanation.contains('√(1+m²)')),
      isTrue,
    );
    expect(
      ps.any((p) =>
          p.question.contains('3/4') || p.question.contains('(3/4)')),
      isTrue,
    );
  });

  test('H-GEO-49 dual theory pages (정의+증명+대화식)', () {
    expect(HighAnalyticGeometryTheory.hasTheory('H-GEO-49'), isTrue);
    final pages = HighGeometryTheoryPages.pagesFor('H-GEO-49');
    expect(pages.length, greaterThanOrEqualTo(4));
    expect(pages.any((p) => DualPaneText.tryParse(p) != null), isTrue);
    final blob = pages.join('\n');
    expect(blob.contains('x₁x+y₁y=r²'), isTrue);
    expect(blob.contains('원 밖') || blob.contains('T²=SS₁'), isTrue);
    expect(blob.contains('응용1') && blob.contains('응용2') && blob.contains('응용3'),
        isTrue);
    expect(blob.contains('√(1+m²)'), isTrue);
    expect(blob.contains('√1+m'), isFalse);
  });

  test('H-GEO-72 keeps length and has equation items', () {
    final ps = gen.generate('H-GEO-72', 20);
    expect(ps, isNotEmpty);
    expect(
      ps.any((p) =>
          p.question.contains('접선의 길이') || p.explanation.contains('√(d²−r²)')),
      isTrue,
    );
    expect(
      ps.any((p) =>
          p.question.contains('x₁x+y₁y=r²') ||
          p.question.contains('T²=SS₁') ||
          p.question.contains('3x+4y=25')),
      isTrue,
      reason: 'equation items missing in 72',
    );
  });

  test('H-GEO-40..48 still generate (no break)', () {
    for (final id in [
      'H-GEO-40',
      'H-GEO-41',
      'H-GEO-42',
      'H-GEO-43',
      'H-GEO-44',
      'H-GEO-45',
      'H-GEO-46',
      'H-GEO-47',
      'H-GEO-48',
    ]) {
      final ps = gen.generate(id, 6);
      expect(ps, isNotEmpty, reason: id);
      expect(ps.every((p) => p.answer.trim().isNotEmpty), isTrue, reason: id);
    }
  });
}
