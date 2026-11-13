import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_theory.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

const leftoverIds = <String>[
  'H-GEO-13',
  'H-GEO-14',
  'H-GEO-15',
  'H-GEO-16',
  'H-GEO-17',
  'H-GEO-18',
  'H-GEO-19',
  'H-GEO-20',
  'H-GEO-21',
  'H-GEO-52',
  'H-GEO-53',
  'H-GEO-54',
  'H-GEO-67',
  'H-GEO-68',
  'H-GEO-69',
  'H-GEO-70',
];

List<String> dualPages(String id) => HighGeometryTheoryPages.pagesFor(id)
    .where((p) => !p.startsWith('__DIAGRAM:'))
    .toList();

void expectPairwiseDistinct(List<String> ids) {
  final lists = <String, List<String>>{
    for (final id in ids) id: HighGeometryTheoryPages.pagesFor(id),
  };
  for (var i = 0; i < ids.length; i++) {
    for (var j = i + 1; j < ids.length; j++) {
      expect(
        lists[ids[i]],
        isNot(equals(lists[ids[j]])),
        reason: '${ids[i]} == ${ids[j]}',
      );
    }
  }
}

void main() {
  test('13–21, 52–54, 67–70: 5+ dual, pairwise distinct, no ^2', () {
    final caret = RegExp(r'\^[0-9]');
    for (final id in leftoverIds) {
      expect(HighGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
      final pages = HighGeometryTheoryPages.pagesFor(id);
      expect(pages, isNotEmpty, reason: id);
      final dual = dualPages(id);
      expect(dual.length, greaterThanOrEqualTo(5), reason: id);
      for (final page in dual) {
        expect(DualPaneText.tryParse(page), isNotNull, reason: '$id page');
      }
      final blob = pages.join('\n');
      expect(caret.hasMatch(blob), isFalse, reason: id);
      expect(blob.contains('^2'), isFalse, reason: id);
    }

    expectPairwiseDistinct(const [
      'H-GEO-13',
      'H-GEO-14',
      'H-GEO-15',
      'H-GEO-16',
      'H-GEO-17',
    ]);
    expectPairwiseDistinct(const [
      'H-GEO-18',
      'H-GEO-19',
      'H-GEO-20',
      'H-GEO-21',
    ]);
    expectPairwiseDistinct(const [
      'H-GEO-52',
      'H-GEO-53',
      'H-GEO-54',
    ]);
    expectPairwiseDistinct(const [
      'H-GEO-67',
      'H-GEO-68',
      'H-GEO-69',
      'H-GEO-70',
    ]);
    expectPairwiseDistinct(leftoverIds);

    final b13 = HighGeometryTheoryPages.pagesFor('H-GEO-13').join('\n');
    final b14 = HighGeometryTheoryPages.pagesFor('H-GEO-14').join('\n');
    final b15 = HighGeometryTheoryPages.pagesFor('H-GEO-15').join('\n');
    final b16 = HighGeometryTheoryPages.pagesFor('H-GEO-16').join('\n');
    final b17 = HighGeometryTheoryPages.pagesFor('H-GEO-17').join('\n');
    expect(b13.contains('진폭'), isTrue);
    expect(b13.contains('a cos'), isTrue);
    expect(b14.contains('주기'), isTrue);
    expect(b14.contains('2π/|a|') || b14.contains('T = 2π/|a|'), isTrue);
    expect(b15.contains('꼭대기'), isTrue);
    expect(b15.contains('x−p') || b15.contains('x-p'), isTrue);
    expect(b16.contains('중심') || b16.contains('+ q'), isTrue);
    expect(b17.contains('종합') || b17.contains('b(x−p)'), isTrue);

    final b18 = HighGeometryTheoryPages.pagesFor('H-GEO-18').join('\n');
    final b19 = HighGeometryTheoryPages.pagesFor('H-GEO-19').join('\n');
    final b20 = HighGeometryTheoryPages.pagesFor('H-GEO-20').join('\n');
    final b21 = HighGeometryTheoryPages.pagesFor('H-GEO-21').join('\n');
    expect(b18.contains('점근선'), isTrue);
    expect(b18.contains('주기 π') || b18.contains('주기 π,'), isTrue);
    expect(b19.contains('가파름'), isTrue);
    expect(b20.contains('π/|b|'), isTrue);
    expect(b21.contains('점근선') || b21.contains('벽'), isTrue);

    final b52 = HighGeometryTheoryPages.pagesFor('H-GEO-52').join('\n');
    final b53 = HighGeometryTheoryPages.pagesFor('H-GEO-53').join('\n');
    final b54 = HighGeometryTheoryPages.pagesFor('H-GEO-54').join('\n');
    expect(b52.contains('f(x+T)') || b52.contains('기본주기'), isTrue);
    expect(b53.contains('sin²') || b53.contains('상호'), isTrue);
    expect(b54.contains('일반해'), isTrue);

    final b67 = HighGeometryTheoryPages.pagesFor('H-GEO-67').join('\n');
    final b68 = HighGeometryTheoryPages.pagesFor('H-GEO-68').join('\n');
    final b69 = HighGeometryTheoryPages.pagesFor('H-GEO-69').join('\n');
    final b70 = HighGeometryTheoryPages.pagesFor('H-GEO-70').join('\n');
    expect(b67.contains('거리') || b67.contains('회전'), isTrue);
    expect(b67.contains('현') || b67.contains('단위원'), isTrue);
    expect(b68.contains('배각') || b68.contains('2θ'), isTrue);
    expect(b68.contains('덧셈정리'), isTrue);
    expect(b69.contains('R') && (b69.contains('합성') || b69.contains('√')), isTrue);
    expect(b70.contains('부등식') || b70.contains('호'), isTrue);
  });

  test('01 and 06 still 5+ dual (no regression)', () {
    for (final id in ['H-GEO-01', 'H-GEO-06']) {
      expect(HighGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
      final dual = dualPages(id);
      expect(dual.length, greaterThanOrEqualTo(5), reason: id);
      for (final page in dual) {
        expect(DualPaneText.tryParse(page), isNotNull, reason: '$id page');
      }
    }
    final b01 = HighGeometryTheoryPages.pagesFor('H-GEO-01').join('\n');
    final b06 = HighGeometryTheoryPages.pagesFor('H-GEO-06').join('\n');
    expect(b01.contains('라디안') || b01.contains('호도'), isTrue);
    expect(b06.contains('단위원') || b06.contains('sin x'), isTrue);
  });

  test('44 still analytic (page count ≥4)', () {
    expect(HighAnalyticGeometryTheory.hasTheory('H-GEO-44'), isTrue);
    final p44 = HighGeometryTheoryPages.pagesFor('H-GEO-44');
    final a44 = HighAnalyticGeometryTheory.pagesFor('H-GEO-44');
    expect(p44, equals(a44));
    expect(dualPages('H-GEO-44').length, greaterThanOrEqualTo(4));
    expect(p44.length, greaterThanOrEqualTo(4));
    expect(p44, isNot(equals(HighGeometryTheoryPages.pagesFor('H-GEO-13'))));
  });
}
