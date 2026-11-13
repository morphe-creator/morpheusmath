import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_theory.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

const scopedIds = <String>[
  'H-GEO-44',
  'H-GEO-45',
  'H-GEO-46',
  'H-GEO-47',
  'H-GEO-48',
  'H-GEO-50',
  'H-GEO-51',
  'H-GEO-60',
  'H-GEO-72',
  'H-GEO-73',
  'H-GEO-74',
];

List<String> dualPages(String id) => HighGeometryTheoryPages.pagesFor(id)
    .where((p) => !p.startsWith('__DIAGRAM:'))
    .toList();

void main() {
  test('scoped IDs have 4+ dual pages owned by analytic theory', () {
    for (final id in scopedIds) {
      expect(HighAnalyticGeometryTheory.hasTheory(id), isTrue, reason: id);
      expect(HighGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
      final pages = HighGeometryTheoryPages.pagesFor(id);
      final analytic = HighAnalyticGeometryTheory.pagesFor(id);
      expect(pages, equals(analytic), reason: id);
      final dual = dualPages(id);
      expect(dual.length, greaterThanOrEqualTo(4), reason: id);
      for (final p in dual) {
        expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
      }
    }
  });

  test('44 diverges from 45; 46, 47, 48 pairwise diverge', () {
    final p44 = HighGeometryTheoryPages.pagesFor('H-GEO-44');
    final p45 = HighGeometryTheoryPages.pagesFor('H-GEO-45');
    final p46 = HighGeometryTheoryPages.pagesFor('H-GEO-46');
    final p47 = HighGeometryTheoryPages.pagesFor('H-GEO-47');
    final p48 = HighGeometryTheoryPages.pagesFor('H-GEO-48');
    expect(p44, isNot(equals(p45)));
    expect(p46, isNot(equals(p47)));
    expect(p47, isNot(equals(p48)));
    expect(p46, isNot(equals(p48)));

    final b44 = p44.join('\n');
    final b45 = p45.join('\n');
    final b46 = p46.join('\n');
    final b47 = p47.join('\n');
    final b48 = p48.join('\n');
    expect(b44.contains('d와 r'), isTrue);
    expect(b45.contains('교점') && b45.contains('연립'), isTrue);
    expect(b46.contains('r₁+r₂') || b46.contains('|r₁−r₂|'), isTrue);
    expect(b47.contains('교점') && (b47.contains('대입') || b47.contains('좌표')), isTrue);
    expect(b48.contains('공통현'), isTrue);
    expect(b44.contains('공통현'), isFalse);
    expect(b46.contains('x₁x+y₁y'), isFalse);
  });

  test('no user-facing caret ^2 on scoped theory pages', () {
    final caret = RegExp(r'\^[0-9]');
    for (final id in scopedIds) {
      final blob = HighGeometryTheoryPages.pagesFor(id).join('\n');
      expect(caret.hasMatch(blob), isFalse, reason: id);
      expect(blob.contains('^2'), isFalse, reason: id);
    }
  });

  test('H-GEO-72 has theory pages (length recipe)', () {
    final pages = HighGeometryTheoryPages.pagesFor('H-GEO-72');
    expect(pages.length, greaterThanOrEqualTo(4));
    final blob = pages.join('\n');
    expect(blob.contains('√(d²−r²)') || blob.contains('√(d²-r²)'), isTrue);
    expect(blob.contains('접선'), isTrue);
  });

  test('generators still return problems for 44, 46, 48, 50, 72', () {
    final gen = HighGeometryProblemGenerator();
    for (final id in ['H-GEO-44', 'H-GEO-46', 'H-GEO-48', 'H-GEO-50', 'H-GEO-72']) {
      final ps = gen.generate(id, 6);
      expect(ps, isNotEmpty, reason: id);
      expect(ps.every((p) => p.answer.trim().isNotEmpty), isTrue, reason: id);
    }
  });
}
