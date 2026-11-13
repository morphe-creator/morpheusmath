import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_theory.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

const foundationIds = <String>[
  'H-GEO-01',
  'H-GEO-02',
  'H-GEO-03',
  'H-GEO-04',
  'H-GEO-05',
];

List<String> dualPages(String id) => HighGeometryTheoryPages.pagesFor(id)
    .where((p) => !p.startsWith('__DIAGRAM:'))
    .toList();

void main() {
  test('01–05 hasTheory · pagesFor · 5+ dual', () {
    for (final id in foundationIds) {
      expect(HighGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
      final pages = HighGeometryTheoryPages.pagesFor(id);
      expect(pages, isNotEmpty, reason: id);
      final dual = dualPages(id);
      expect(dual.length, greaterThanOrEqualTo(5), reason: id);
      for (final p in dual) {
        expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
      }
    }
  });

  test('01≠02≠03≠04≠05 and each keeps its own keywords', () {
    final blobs = <String, String>{
      for (final id in foundationIds)
        id: HighGeometryTheoryPages.pagesFor(id).join('\n'),
    };
    final lists = <String, List<String>>{
      for (final id in foundationIds) id: HighGeometryTheoryPages.pagesFor(id),
    };

    expect(lists['H-GEO-01'], isNot(equals(lists['H-GEO-02'])));
    expect(lists['H-GEO-02'], isNot(equals(lists['H-GEO-03'])));
    expect(lists['H-GEO-03'], isNot(equals(lists['H-GEO-04'])));
    expect(lists['H-GEO-04'], isNot(equals(lists['H-GEO-05'])));
    expect(lists['H-GEO-01'], isNot(equals(lists['H-GEO-03'])));
    expect(lists['H-GEO-01'], isNot(equals(lists['H-GEO-04'])));
    expect(lists['H-GEO-01'], isNot(equals(lists['H-GEO-05'])));
    expect(lists['H-GEO-02'], isNot(equals(lists['H-GEO-04'])));
    expect(lists['H-GEO-02'], isNot(equals(lists['H-GEO-05'])));
    expect(lists['H-GEO-03'], isNot(equals(lists['H-GEO-05'])));

    final b01 = blobs['H-GEO-01']!;
    final b02 = blobs['H-GEO-02']!;
    final b03 = blobs['H-GEO-03']!;
    final b04 = blobs['H-GEO-04']!;
    final b05 = blobs['H-GEO-05']!;

    expect(b01.contains('라디안') || b01.contains('호도'), isTrue);
    expect(b02.contains('호 길이') || b02.contains('호 길이'), isTrue);
    expect(b02.contains('l = rθ') || b02.contains('l=rθ'), isTrue);
    expect(b03.contains('넓이'), isTrue);
    expect(b03.contains('sin'), isTrue);
    expect(b04.contains('사인법칙') || b04.contains('2R'), isTrue);
    expect(b05.contains('코사인') || b05.contains('피타고라스'), isTrue);
  });

  test('no user-facing caret ^2 on 01–05', () {
    final caret = RegExp(r'\^[0-9]');
    for (final id in foundationIds) {
      final blob = HighGeometryTheoryPages.pagesFor(id).join('\n');
      expect(caret.hasMatch(blob), isFalse, reason: id);
      expect(blob.contains('^2'), isFalse, reason: id);
    }
  });

  test('H-GEO-02 DualPane has sector diagram on right tab', () {
    final pages = HighGeometryTheoryPages.pagesFor('H-GEO-02');
    expect(pages.any((p) => p.contains('htrig02_arc')), isTrue);
    expect(pages.any((p) => p.trim().startsWith('__DIAGRAM:')), isFalse);
    expect(pages.any((p) => p.contains('【4. 역산】')), isTrue);
  });

  test('44/49 still resolve via analytic, not geo01', () {
    expect(HighAnalyticGeometryTheory.hasTheory('H-GEO-44'), isTrue);
    expect(HighAnalyticGeometryTheory.hasTheory('H-GEO-49'), isTrue);
    final p44 = HighGeometryTheoryPages.pagesFor('H-GEO-44');
    final a44 = HighAnalyticGeometryTheory.pagesFor('H-GEO-44');
    expect(p44, equals(a44));
    expect(dualPages('H-GEO-44').length, greaterThanOrEqualTo(4));
    expect(p44, isNot(equals(HighGeometryTheoryPages.pagesFor('H-GEO-01'))));

    final p49 = HighGeometryTheoryPages.pagesFor('H-GEO-49');
    final a49 = HighAnalyticGeometryTheory.pagesFor('H-GEO-49');
    expect(p49, equals(a49));
    expect(p49, isNot(equals(HighGeometryTheoryPages.pagesFor('H-GEO-01'))));
  });

  test('06–12 split: 5+ dual, distinct, own keywords', () {
    const ids = <String>[
      'H-GEO-06',
      'H-GEO-07',
      'H-GEO-08',
      'H-GEO-09',
      'H-GEO-10',
      'H-GEO-11',
      'H-GEO-12',
    ];
    final lists = <String, List<String>>{
      for (final id in ids) id: HighGeometryTheoryPages.pagesFor(id),
    };
    for (final id in ids) {
      expect(HighGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
      final dual = dualPages(id);
      expect(dual.length, greaterThanOrEqualTo(5), reason: id);
      for (final page in dual) {
        expect(DualPaneText.tryParse(page), isNotNull, reason: '$id page');
      }
      final blob = lists[id]!.join('\n');
      expect(RegExp(r'\^[0-9]').hasMatch(blob), isFalse, reason: id);
    }
    expect(lists['H-GEO-06'], isNot(equals(lists['H-GEO-07'])));
    expect(lists['H-GEO-07'], isNot(equals(lists['H-GEO-08'])));
    expect(lists['H-GEO-08'], isNot(equals(lists['H-GEO-09'])));
    expect(lists['H-GEO-09'], isNot(equals(lists['H-GEO-10'])));
    expect(lists['H-GEO-10'], isNot(equals(lists['H-GEO-11'])));
    expect(lists['H-GEO-11'], isNot(equals(lists['H-GEO-12'])));
    expect(lists['H-GEO-06'], isNot(equals(lists['H-GEO-12'])));

    final b06 = lists['H-GEO-06']!.join('\n');
    final b07 = lists['H-GEO-07']!.join('\n');
    final b08 = lists['H-GEO-08']!.join('\n');
    final b12 = lists['H-GEO-12']!.join('\n');
    expect(b06.contains('단위원') || b06.contains('sin x'), isTrue);
    expect(b07.contains('진폭'), isTrue);
    expect(b08.contains('주기'), isTrue);
    expect(b12.contains('cos'), isTrue);
  });
}
