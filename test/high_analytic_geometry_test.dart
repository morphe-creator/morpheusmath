import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_theory.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';

void main() {
  final gen = HighGeometryProblemGenerator();

  const distanceIds = [
    'H-GEO-22',
    'H-GEO-23',
    'H-GEO-24',
    'H-GEO-25',
    'H-GEO-26',
    'H-GEO-27',
  ];
  const sectionIds = [
    'H-GEO-66',
    'H-GEO-28',
    'H-GEO-29',
    'H-GEO-30',
    'H-GEO-31',
    'H-GEO-32',
    'H-GEO-33',
    'H-GEO-34',
    'H-GEO-35',
    'H-GEO-38',
    'H-GEO-71',
  ];
  const lineIds = [
    'H-GEO-55',
    'H-GEO-56',
    'H-GEO-57',
    'H-GEO-36',
    'H-GEO-37',
    'H-GEO-58',
    'H-GEO-59',
    'H-GEO-39',
  ];
  const circleIds = ['H-GEO-40', 'H-GEO-41', 'H-GEO-42', 'H-GEO-43'];
  const tangentIds = ['H-GEO-49'];
  const equationStemIds = [
    ...distanceIds,
    'H-GEO-32',
    'H-GEO-33',
    'H-GEO-66',
    'H-GEO-28',
    'H-GEO-29',
    'H-GEO-30',
    'H-GEO-31',
    'H-GEO-34',
    'H-GEO-35',
    'H-GEO-38',
    'H-GEO-71',
    ...lineIds,
    ...circleIds,
    'H-GEO-44',
    'H-GEO-45',
    'H-GEO-49',
    'H-GEO-72',
    'H-GEO-46',
    'H-GEO-47',
    'H-GEO-48',
    'H-GEO-73',
    'H-GEO-74',
    'H-GEO-50',
    'H-GEO-51',
    'H-GEO-60',
  ];

  test('in-scope units have upgraded dual theory (4+ pages)', () {
    for (final id in [
      ...distanceIds,
      ...sectionIds,
      ...lineIds,
      ...circleIds,
      ...tangentIds,
    ]) {
      expect(HighGeometryTheoryPages.hasTheory(id), isTrue, reason: id);
      final pages = HighGeometryTheoryPages.pagesFor(id);
      expect(pages.length, greaterThanOrEqualTo(4), reason: id);
      expect(
        pages.any((p) => DualPaneText.tryParse(p) != null),
        isTrue,
        reason: id,
      );
    }
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-28',
      ).any((p) => p.contains('hgeo28_internal')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-40',
      ).any((p) => p.contains('hgeo40_std')),
      isTrue,
    );
  });

  test('distance 22-27 generate varied clean-number problems', () {
    for (final id in distanceIds) {
      final ps = gen.generate(id, 16);
      expect(ps.length, 16, reason: id);
      final qs = ps.map((p) => p.question).toSet();
      expect(qs.length, greaterThanOrEqualTo(8), reason: id);
      for (final p in ps) {
        expect(p.answer.trim(), isNotEmpty, reason: id);
        expect(p.explanation.trim(), isNotEmpty, reason: id);
        expect(
          RegExp(r'\d+\.\d+').hasMatch(p.question + p.answer),
          isFalse,
          reason: 'dirty decimal? $id ${p.question} ${p.answer}',
        );
      }
    }
  });

  test('H-GEO-22 compute answers match formula', () {
    final ps = gen.generate('H-GEO-22', 24);
    final re = RegExp(r'좌표가 (-?\d+).*좌표가 (-?\d+)');
    final re2 = RegExp(r'좌표 (-?\d+)인 점 A와 좌표 (-?\d+)인 점 B');
    final re3 = RegExp(r'A의 좌표는 (-?\d+), B의 좌표는 (-?\d+)');
    var checked = 0;
    for (final p in ps) {
      final m =
          re.firstMatch(p.question) ??
          re2.firstMatch(p.question) ??
          re3.firstMatch(p.question);
      if (m == null) continue;
      if (int.tryParse(p.answer) == null) continue;
      final a = int.parse(m.group(1)!);
      final b = int.parse(m.group(2)!);
      expect(int.parse(p.answer), (b - a).abs(), reason: p.question);
      checked++;
    }
    expect(checked, greaterThanOrEqualTo(4));
  });

  test('section/line/circle still generate', () {
    for (final id in [...sectionIds, ...lineIds, ...circleIds]) {
      final ps = gen.generate(id, 8);
      expect(ps, isNotEmpty, reason: id);
      expect(ps.every((p) => p.answer.trim().isNotEmpty), isTrue, reason: id);
    }
  });

  test('H-GEO-40..43 no perfect-square radicals', () {
    final underRe = RegExp(r'√(\d+)');
    bool sq(int n) {
      for (var i = 0; i * i <= n; i++) {
        if (i * i == n) return true;
      }
      return false;
    }

    for (final id in circleIds) {
      for (final p in gen.generate(id, 24)) {
        for (final t in [p.question, p.answer, p.explanation]) {
          for (final m in underRe.allMatches(t)) {
            final u = int.parse(m.group(1)!);
            expect(sq(u), isFalse, reason: '√$u in $id\n$t');
          }
        }
      }
    }
  });

  test('Lv1-5 theory: 예제·역산·다음 DualPane, diagrams on right tab', () {
    for (final id in [
      'H-GEO-22',
      'H-GEO-23',
      'H-GEO-24',
      'H-GEO-25',
      'H-GEO-26',
    ]) {
      final pages = HighAnalyticGeometryTheory.pagesFor(id);
      expect(
        pages.any((p) => p.contains('【3. 예제】') || p.contains('【2. 예제】')),
        isTrue,
        reason: id,
      );
      expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
      expect(
        pages.any((p) => p.contains('【5. 예제 · 다른 유형】')),
        isTrue,
        reason: id,
      );
      expect(
        pages.any((p) => p.contains('【6. 다음】') || p.contains('【7. 다음】')),
        isTrue,
        reason: id,
      );
      expect(
        pages.where((p) => DualPaneText.tryParse(p) != null).length,
        greaterThanOrEqualTo(7),
        reason: id,
      );
    }
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-22',
      ).any((p) => p.contains('-6') && p.contains('12') && p.contains('예제')),
      isFalse,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-22',
      ).any((p) => p.contains('hgeo22_numberline')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-24',
      ).any((p) => p.trim() == '__DIAGRAM:hgeo24_locus__'),
      isFalse,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-24',
      ).any((p) => p.contains('hgeo24_locus') && p.contains('원의 정의')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo24_locus__'),
      isNotNull,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor(
        '__DIAGRAM:hgeo26_reflect__',
      )?.labels.first,
      'reflect',
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-26',
      ).any((p) => p.contains('hgeo26_reflect')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-34',
      ).any((p) => p.contains('hgeo34_median')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-24',
      ).any((p) => p.contains('hgeo24_vline')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-25',
      ).any((p) => p.contains('hgeo25_bisector')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-22',
      ).any((p) => p.contains('변위') && p.contains('다른 유형')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-23',
      ).any((p) => p.contains('√5') && p.contains('3, 4')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-24',
      ).any((p) => p.contains('x>1') && p.contains('(k−2)²=16')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-25',
      ).any((p) => p.contains('y축 위') && p.contains('수직이등분선')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-26',
      ).any((p) => p.contains('최솟값') && p.contains('직선∩x축')),
      isTrue,
    );
  });

  test('H-GEO-22 excludes v5 example pair and uses DualPane expl', () {
    bool hasStandalone(String q, int n) =>
        RegExp('(?<![0-9])${RegExp.escape('$n')}(?![0-9])').hasMatch(q);
    final ps = gen.generate('H-GEO-22', 32);
    for (final p in ps) {
      final q = p.question;
      final stem = q.split('\n').first;
      expect(
        hasStandalone(stem, -6) && hasStandalone(stem, 12),
        isFalse,
        reason: q,
      );
      // 현재 뱅크는 개념 예제와 같은 수를 재사용할 수 있다. 특정 숫자쌍을
      // 금지하지 않고, 풀이가 dual-pane 형식인지와 실제 구문만 검증한다.
      expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: q);
      expect(p.explanation.contains('【이 문제 풀이】'), isTrue, reason: q);
    }
  });

  test('H-GEO-23 has reverse, no unknown-x leak', () {
    final ps = gen.generate('H-GEO-23', 32);
    expect(
      ps.any(
        (p) => p.question.contains('같은 높이') || p.question.contains('같은 x좌표'),
      ),
      isTrue,
    );
    for (final p in ps) {
      expect(
        RegExp(r'B\(x,').hasMatch(p.question),
        isFalse,
        reason: p.question,
      );
      expect(
        DualPaneText.tryParse(p.explanation),
        isNotNull,
        reason: p.question,
      );
    }
  });

  test('H-GEO-24 unknown y uses k>0 uniquely', () {
    final ps = gen.generate('H-GEO-24', 32);
    expect(ps.any((p) => p.question.contains('k>0')), isTrue);
    final bad = RegExp(r'k\s*>\s*-?[1-9]');
    for (final p in ps) {
      expect(bad.hasMatch(p.question), isFalse, reason: p.question);
    }
  });

  test('H-GEO-25/26 include reverse operations', () {
    final p25 = gen.generate('H-GEO-25', 32);
    expect(
      p25.any((p) => p.question.contains('k>0') && p.question.contains('P(')),
      isTrue,
    );
    final p26 = gen.generate('H-GEO-26', 32);
    expect(p26.any((p) => p.question.contains('대칭')), isTrue);
  });

  test('Lv6-10 theory follows tree: 중점 then 내분, reverse, extra types', () {
    expect(highGeometryDisplayLevel('H-GEO-27'), 6);
    expect(highGeometryDisplayLevel('H-GEO-32'), 7);
    expect(highGeometryDisplayLevel('H-GEO-33'), 8);
    expect(highGeometryDisplayLevel('H-GEO-66'), 9);
    expect(highGeometryDisplayLevel('H-GEO-28'), 10);
    expect(findSkillLevel('H-GEO-32')!.titleKo, contains('Lv7'));
    expect(findSkillLevel('H-GEO-66')!.titleKo, contains('Lv9'));
    expect(HighGeometryTheoryPages.headerTitle('H-GEO-32'), contains('Lv7'));
    expect(HighGeometryTheoryPages.headerTitle('H-GEO-66'), contains('Lv9'));

    for (final id in [
      'H-GEO-27',
      'H-GEO-32',
      'H-GEO-33',
      'H-GEO-66',
      'H-GEO-28',
    ]) {
      final pages = HighAnalyticGeometryTheory.pagesFor(id);
      expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
      expect(
        pages.any((p) => p.contains('【5. 예제 · 다른 유형】')),
        isTrue,
        reason: id,
      );
      expect(pages.any((p) => p.contains('【7. 다음】')), isTrue, reason: id);
      expect(pages.any((p) => p.contains('「문제 시작」')), isFalse, reason: id);
    }

    final p27 = HighAnalyticGeometryTheory.pagesFor('H-GEO-27').join('\n');
    expect(p27.contains('중점'), isTrue);
    expect(p27.contains('미분'), isFalse);
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo27_sqsum__'),
      isNotNull,
    );

    final p32join = HighAnalyticGeometryTheory.pagesFor('H-GEO-32').first;
    expect(p32join.contains('내분 m:n'), isFalse);
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-32',
      ).any((p) => p.contains('hgeo32_mid')),
      isTrue,
    );

    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-33',
      ).any((p) => p.contains('수직선') && p.contains('내분')),
      isTrue,
    );

    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-66',
      ).any((p) => p.contains('hgeo66_numberline')),
      isTrue,
    );
    final p66q = gen.generate('H-GEO-66', 24);
    expect(p66q.any((p) => p.question.contains('앞의 수')), isTrue);
    expect(p66q.any((p) => p.question.contains('터치')), isTrue);
    expect(p66q.any((p) => p.question.contains('1:1')), isTrue);
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-28',
      ).any((p) => p.trim() == '__DIAGRAM:internal_division_example__'),
      isFalse,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-28',
      ).any((p) => p.contains('1:2') && p.contains('hgeo28_internal')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-66',
      ).any((p) => p.contains('【6. 계산 주의】') && p.contains('(1·2+2·8)/3=6')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-28',
      ).any((p) => p.contains('【6. 계산 주의】') && p.contains('P(4,6)')),
      isTrue,
    );
    final divExpl = gen
        .generate('H-GEO-66', 12)
        .map((p) => p.explanation)
        .join('\n');
    expect(divExpl.contains('※ 주의'), isTrue);
    expect(divExpl.contains('【주의사항&팁】'), isTrue);
  });

  test('H-GEO-33 has no line-equation leak', () {
    final ps = gen.generate('H-GEO-33', 24);
    for (final p in ps) {
      expect(p.question.contains('직선 y='), isFalse, reason: p.question);
    }
    expect(
      ps.any(
        (p) => p.question.contains('다른 끝점 B') || p.question.contains('2M'),
      ),
      isTrue,
    );
  });

  test(
    'Lv11-15 theory: reverse, extra types, next is centroid not midpoint',
    () {
      for (final id in [
        'H-GEO-29',
        'H-GEO-30',
        'H-GEO-31',
        'H-GEO-34',
        'H-GEO-35',
      ]) {
        final pages = HighAnalyticGeometryTheory.pagesFor(id);
        expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
        expect(
          pages.any((p) => p.contains('【5. 예제 · 다른 유형】')),
          isTrue,
          reason: id,
        );
        expect(pages.any((p) => p.contains('【7. 다음】')), isTrue, reason: id);
        expect(pages.any((p) => p.contains('「문제 시작」')), isFalse, reason: id);
      }
      expect(
        HighAnalyticGeometryTheory.pagesFor(
          'H-GEO-31',
        ).any((p) => p.contains('다음: 세 점의 평균')),
        isTrue,
      );
      expect(
        HighAnalyticGeometryTheory.pagesFor(
          'H-GEO-31',
        ).any((p) => p.contains('다음: 중점')),
        isFalse,
      );
      expect(
        HighAnalyticGeometryTheory.pagesFor(
          'H-GEO-30',
        ).any((p) => p.trim() == '__DIAGRAM:external_division_example__'),
        isFalse,
      );
      expect(
        HighAnalyticGeometryTheory.pagesFor(
          'H-GEO-30',
        ).any((p) => p.contains('hgeo30_external') && p.contains('P(10, 11)')),
        isTrue,
      );
      expect(
        HighAnalyticGeometryTheory.pagesFor(
          'H-GEO-30',
        ).any((p) => p.contains('【6. 계산 주의】') && p.contains('/4=23/4')),
        isTrue,
      );
      expect(
        HighAnalyticGeometryTheory.pagesFor(
          'H-GEO-31',
        ).any((p) => p.contains('【6. 계산 주의】') && p.contains('k=8')),
        isTrue,
      );
      expect(
        gen.generate('H-GEO-30', 8).any((p) => p.explanation.contains('※ 주의')),
        isTrue,
      );
      expect(
        HighAnalyticGeometryTheory.pagesFor(
          'H-GEO-34',
        ).any((p) => p.contains('4.5')),
        isFalse,
      );
    },
  );

  test('H-GEO-30/34 quizzes match concept types', () {
    final p30 = gen.generate('H-GEO-30', 24);
    expect(p30.length, 24);
    expect(p30.any((p) => p.question.contains('외분하는 점 P의')), isTrue);
    expect(p30.any((p) => p.question.contains('일 때 x는?')), isTrue);
    expect(
      p30.any(
        (p) =>
            p.question.contains('1:2 으로 외분') ||
            p.question.contains('1:3 으로 외분') ||
            p.question.contains('2:3 으로 외분'),
      ),
      isTrue,
    );
    expect(p30.any((p) => p.question.contains('1:1로 외분')), isTrue);
    for (final p in p30) {
      expect(
        DualPaneText.tryParse(p.explanation),
        isNotNull,
        reason: p.question,
      );
    }

    final p34 = gen.generate('H-GEO-34', 24);
    expect(p34.length, 24);
    expect(p34.any((p) => p.question.contains('무게중심 G의')), isTrue);
    expect(
      p34.every((p) => p.question.contains('A(') && p.question.contains('B(')),
      isTrue,
    );
    expect(p34.every((p) => p.question.contains('무게중심')), isTrue);
    for (final p in p34) {
      expect(
        DualPaneText.tryParse(p.explanation),
        isNotNull,
        reason: p.question,
      );
    }
  });

  test('H-GEO-31/35 no prior-level leaks', () {
    for (final p in gen.generate('H-GEO-31', 24)) {
      expect(
        p.question.contains('외분하는 점 P의 x좌표는?'),
        isFalse,
        reason: p.question,
      );
    }
    for (final p in gen.generate('H-GEO-35', 24)) {
      expect(
        p.question.contains('무게중심 G의 좌표는?') ||
            p.question.contains('무게중심 G의 좌표로'),
        isFalse,
        reason: p.question,
      );
    }
  });

  test('seed items still present', () {
    final p29 = gen.generate('H-GEO-29', 20);
    expect(
      p29.any(
        (p) => p.question.contains('A(2, k)') && p.question.contains('y좌표가 8'),
      ),
      isTrue,
    );
    final p31 = gen.generate('H-GEO-31', 20);
    expect(
      p31.any(
        (p) => p.question.contains('3:1') && p.question.contains('y좌표가 2'),
      ),
      isTrue,
    );
    final p33 = gen.generate('H-GEO-33', 12);
    expect(
      p33.any(
        (p) => p.question.contains('M(4, 5)') && p.question.contains('a+b'),
      ),
      isTrue,
    );
  });

  test('Lv16-20 theory: DualPane types, right-tab diagrams, no 문제 시작', () {
    expect(highGeometryDisplayLevel('H-GEO-38'), 16);
    expect(highGeometryDisplayLevel('H-GEO-71'), 17);
    expect(highGeometryDisplayLevel('H-GEO-55'), 18);
    expect(highGeometryDisplayLevel('H-GEO-56'), 19);
    expect(highGeometryDisplayLevel('H-GEO-57'), 20);
    expect(findSkillLevel('H-GEO-38')!.titleKo, contains('Lv16'));
    expect(findSkillLevel('H-GEO-71')!.titleKo, contains('Lv17'));
    expect(findSkillLevel('H-GEO-55')!.titleKo, contains('Lv18'));
    expect(HighGeometryTheoryPages.headerTitle('H-GEO-38'), contains('Lv16'));
    expect(HighGeometryTheoryPages.headerTitle('H-GEO-71'), contains('Lv17'));
    expect(HighGeometryTheoryPages.headerTitle('H-GEO-55'), contains('Lv18'));

    for (final id in [
      'H-GEO-38',
      'H-GEO-71',
      'H-GEO-55',
      'H-GEO-56',
      'H-GEO-57',
    ]) {
      final pages = HighAnalyticGeometryTheory.pagesFor(id);
      expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
      expect(
        pages.any((p) => p.contains('【5. 예제 · 다른 유형】')),
        isTrue,
        reason: id,
      );
      expect(pages.any((p) => p.contains('【7. 다음】')), isTrue, reason: id);
      expect(pages.any((p) => p.contains('「문제 시작」')), isFalse, reason: id);
      expect(
        pages.any((p) => p.trim().startsWith('__DIAGRAM:')),
        isFalse,
        reason: id,
      );
    }

    final p38 = HighAnalyticGeometryTheory.pagesFor('H-GEO-38').join('\n');
    expect(p38.contains('벡터 AM'), isFalse);
    expect(p38.contains('hgeo38_median'), isTrue);
    expect(p38.contains('hgeo38_right'), isTrue);
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo38_median__'),
      isNotNull,
    );

    final p71 = HighAnalyticGeometryTheory.pagesFor('H-GEO-71').join('\n');
    expect(p71.contains('행렬식'), isFalse);
    expect(p71.contains('외적'), isFalse);
    expect(p71.contains('네 점'), isFalse);
    expect(p71.contains('hgeo71_area'), isTrue);
    expect(p71.contains('hgeo71_zero'), isTrue);

    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-55',
      ).any((p) => p.contains('hgeo55_eq')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-56',
      ).any((p) => p.contains('hgeo56_two')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-57',
      ).any((p) => p.contains('hgeo57_same')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor('H-GEO-57').join('\n').contains('x절편'),
      isTrue,
    );
  });

  test('Lv16-20 quizzes: typed answers are not Hangul or full coordinates', () {
    final hangul = RegExp(r'[가-힣]');
    final coordPair = RegExp(r'\([^)]+,\s*[^)]+\)');
    for (final id in [
      'H-GEO-38',
      'H-GEO-71',
      'H-GEO-55',
      'H-GEO-56',
      'H-GEO-57',
    ]) {
      final ps = gen.generate(id, 24);
      expect(ps.length, 24, reason: id);
      for (final p in ps) {
        expect(hangul.hasMatch(p.answer), isFalse, reason: '$id ${p.answer}');
        final isMc =
            int.tryParse(p.answer) != null &&
            int.parse(p.answer) >= 1 &&
            int.parse(p.answer) <= 4;
        if (!isMc) {
          expect(
            coordPair.hasMatch(p.answer),
            isFalse,
            reason: '$id ${p.answer}',
          );
        }
      }
    }

    final p38 = gen.generate('H-GEO-38', 32);
    expect(
      p38.any(
        (p) => p.question.contains('중선 길이의 제곱이') && p.question.contains('a²'),
      ),
      isTrue,
    );
    expect(p38.map((p) => p.question).toSet().length, greaterThan(4));

    final p55 = gen.generate('H-GEO-55', 32);
    expect(
      p55.any(
        (p) => p.question.contains('기울기가 없는') || p.question.contains('수직인'),
      ),
      isTrue,
    );
    expect(p55.any((p) => p.question.contains('지날 때 k는')), isTrue);

    final p57 = gen.generate('H-GEO-57', 48);
    expect(
      p57.any((p) => p.question.contains('m=') && p.question.contains('b=')),
      isTrue,
    );
    expect(p57.any((p) => p.question.contains('기울기 2, y절편')), isFalse);
    expect(p57.any((p) => p.question.contains('x절편')), isTrue);
    expect(p57.any((p) => p.question.contains('같은 직선')), isTrue);
    expect(
      p57.any(
        (p) => p.question.contains('직선 x=') && p.question.contains('ax+by+c=0'),
      ),
      isTrue,
    );
    expect(
      p57.any(
        (p) =>
            p.question.contains('ax+by+c=0') &&
            RegExp(r'y=\([^)]+\)x').hasMatch(p.question),
      ),
      isTrue,
    );
    expect(p57.any((p) => p.question.contains('절편형')), isTrue);
    expect(
      HighAnalyticGeometryTheory.pagesFor('H-GEO-57').join('\n').contains('절편형'),
      isTrue,
    );

    final p71 = gen.generate('H-GEO-71', 16);
    expect(p71.any((p) => p.geometryExtras?.labels.first == 'area'), isTrue);
  });

  test('Lv21-25 theory: DualPane types, right-tab diagrams, no 문제 시작', () {
    expect(highGeometryDisplayLevel('H-GEO-36'), 21);
    expect(highGeometryDisplayLevel('H-GEO-37'), 22);
    expect(highGeometryDisplayLevel('H-GEO-58'), 23);
    expect(highGeometryDisplayLevel('H-GEO-59'), 24);
    expect(highGeometryDisplayLevel('H-GEO-39'), 25);
    expect(findSkillLevel('H-GEO-36')!.titleKo, contains('Lv21'));
    expect(findSkillLevel('H-GEO-39')!.titleKo, contains('Lv25'));
    expect(findSkillLevel('H-GEO-39')!.answerSymbols, ['/']);
    expect(HighGeometryTheoryPages.headerTitle('H-GEO-36'), contains('Lv21'));
    expect(HighGeometryTheoryPages.headerTitle('H-GEO-39'), contains('Lv25'));

    for (final id in [
      'H-GEO-36',
      'H-GEO-37',
      'H-GEO-58',
      'H-GEO-59',
      'H-GEO-39',
    ]) {
      final pages = HighAnalyticGeometryTheory.pagesFor(id);
      expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
      expect(
        pages.any((p) => p.contains('【5. 예제 · 다른 유형】')),
        isTrue,
        reason: id,
      );
      expect(pages.any((p) => p.contains('【7. 다음】')), isTrue, reason: id);
      expect(pages.any((p) => p.contains('「문제 시작」')), isFalse, reason: id);
      expect(
        pages.any((p) => p.trim().startsWith('__DIAGRAM:')),
        isFalse,
        reason: id,
      );
    }

    expect(
      HighAnalyticGeometryTheory.pagesFor('H-GEO-36').join('\n').contains('내적'),
      isFalse,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-36',
      ).any((p) => p.contains('hgeo36_perp')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-37',
      ).any((p) => p.contains('hgeo37_eq')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-58',
      ).any((p) => p.contains('hgeo58_cross')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-39',
      ).any((p) => p.contains('hgeo39_dist')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-39',
      ).join('\n').contains('법선 벡터'),
      isFalse,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo39_dist__'),
      isNotNull,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-39',
      ).join('\n').contains('k=8'),
      isTrue,
    );
  });

  test('Lv21-25 quizzes: no Hangul/full-coordinate typed answers', () {
    final hangul = RegExp(r'[가-힣]');
    final coordPair = RegExp(r'\([^)]+,\s*[^)]+\)');
    for (final id in [
      'H-GEO-36',
      'H-GEO-37',
      'H-GEO-58',
      'H-GEO-59',
      'H-GEO-39',
    ]) {
      final ps = gen.generate(id, 24);
      expect(ps.length, 24, reason: id);
      for (final p in ps) {
        expect(hangul.hasMatch(p.answer), isFalse, reason: '$id ${p.answer}');
        final parsed = int.tryParse(p.answer);
        final isMc = parsed != null && parsed >= 1 && parsed <= 4;
        if (!isMc) {
          expect(
            coordPair.hasMatch(p.answer),
            isFalse,
            reason: '$id ${p.answer}',
          );
        }
      }
    }

    final p36 = gen.generate('H-GEO-36', 32);
    expect(p36.any((p) => p.question.contains('원래 직선의 기울기')), isTrue);
    expect(
      p36.any((p) => p.question.contains('수평선') && p.question.contains('x=k')),
      isTrue,
    );
    expect(p36.any((p) => p.question.contains('수직일 조건')), isTrue);
    expect(
      p36.any((p) => p.question.contains('수직선 x=') && p.question.contains('y=k')),
      isTrue,
    );
    final p36Theory = HighAnalyticGeometryTheory.pagesFor(
      'H-GEO-36',
    ).join('\n');
    expect(p36Theory.contains('유형4'), isTrue);
    expect(p36Theory.contains('식에서 읽기'), isTrue);

    final p37 = gen.generate('H-GEO-37', 32);
    expect(p37.any((p) => p.question.contains('y절편')), isTrue);
    expect(
      p37.any((p) => p.question.contains('y=') && p.question.contains('x=')),
      isTrue,
    );

    final p58 = gen.generate('H-GEO-58', 32);
    expect(p58.any((p) => p.question.contains('x좌표')), isTrue);
    expect(p58.any((p) => p.question.contains('무한')), isTrue);

    final p39 = gen.generate('H-GEO-39', 48);
    expect(p39.any((p) => p.question.contains('거리는?')), isTrue);
    expect(p39.any((p) => p.question.contains('거리가 0')), isTrue);
    expect(
      p39.any((p) => RegExp(r'직선 x=-?\d+ 까지').hasMatch(p.question)),
      isTrue,
    );
    expect(
      p39.any(
        (p) =>
            p.question.contains('두 직선') && p.question.contains('사이의 거리'),
      ),
      isTrue,
    );
    expect(p39.any((p) => p.question.contains('수선의 발')), isTrue);
    final p39Theory = HighAnalyticGeometryTheory.pagesFor(
      'H-GEO-39',
    ).join('\n');
    expect(p39Theory.contains('수선의 발'), isTrue);
    expect(p39Theory.contains('두 평행선'), isTrue);
    expect(p39Theory.contains('√5/5'), isTrue);
    expect(
      p39.any(
        (p) =>
            p.question.contains('점 (0, 0)') &&
            RegExp(r'^\d+\.\s+', multiLine: true).hasMatch(p.question),
      ),
      isTrue,
    );

    final p59 = gen.generate('H-GEO-59', 32);
    expect(
      p59.any(
        (p) => p.question.contains('위치 관계') && p.question.contains('= 0'),
      ),
      isTrue,
    );
  });

  test('Lv26-30 theory: DualPane types, right-tab diagrams, no 문제 시작', () {
    expect(highGeometryDisplayLevel('H-GEO-40'), 26);
    expect(highGeometryDisplayLevel('H-GEO-41'), 27);
    expect(highGeometryDisplayLevel('H-GEO-42'), 28);
    expect(highGeometryDisplayLevel('H-GEO-43'), 29);
    expect(highGeometryDisplayLevel('H-GEO-44'), 30);
    expect(findSkillLevel('H-GEO-40')!.titleKo, contains('Lv26'));
    expect(findSkillLevel('H-GEO-44')!.titleKo, contains('Lv30'));
    expect(HighGeometryTheoryPages.headerTitle('H-GEO-40'), contains('Lv26'));

    for (final id in [
      'H-GEO-40',
      'H-GEO-41',
      'H-GEO-42',
      'H-GEO-43',
      'H-GEO-44',
    ]) {
      final pages = HighAnalyticGeometryTheory.pagesFor(id);
      expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
      expect(
        pages.any((p) => p.contains('【5. 예제 · 다른 유형】')),
        isTrue,
        reason: id,
      );
      expect(pages.any((p) => p.contains('【7. 다음】')), isTrue, reason: id);
      expect(pages.any((p) => p.contains('「문제 시작」')), isFalse, reason: id);
      expect(
        pages.any((p) => p.trim().startsWith('__DIAGRAM:')),
        isFalse,
        reason: id,
      );
    }
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-40',
      ).any((p) => p.contains('hgeo40_std')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-41',
      ).any((p) => p.contains('hgeo41_write')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-41',
      ).join('\n').contains('(x−1)²+(y+2)²=25'),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-44',
      ).any((p) => p.contains('hgeo44_touch')),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo44_touch__'),
      isNotNull,
    );
  });

  test('Lv26-30 quizzes: no Hangul/full-coordinate typed answers', () {
    final hangul = RegExp(r'[가-힣]');
    final coordPair = RegExp(r'\([^)]+,\s*[^)]+\)');
    for (final id in [
      'H-GEO-40',
      'H-GEO-41',
      'H-GEO-42',
      'H-GEO-43',
      'H-GEO-44',
    ]) {
      final ps = gen.generate(id, 24);
      expect(ps.length, 24, reason: id);
      for (final p in ps) {
        expect(hangul.hasMatch(p.answer), isFalse, reason: '$id ${p.answer}');
        final parsed = int.tryParse(p.answer);
        final isMc = parsed != null && parsed >= 1 && parsed <= 4;
        if (!isMc) {
          expect(
            coordPair.hasMatch(p.answer),
            isFalse,
            reason: '$id ${p.answer}',
          );
        }
      }
    }
    final p40 = gen.generate('H-GEO-40', 32);
    expect(p40.any((p) => p.question.contains('x좌표')), isTrue);
    final p41 = gen.generate('H-GEO-41', 24);
    expect(
      p41.any(
        (p) => p.question.contains('원점을 지나는') && p.question.contains('반지름'),
      ),
      isTrue,
    );
    final p43 = gen.generate('H-GEO-43', 24);
    expect(p43.any((p) => p.question.contains('k의 조건')), isTrue);
    expect(p43.any((p) => p.question.contains('넓이는?')), isTrue);
    final p44 = gen.generate('H-GEO-44', 24);
    expect(p44.any((p) => p.question.contains('교점 개수')), isTrue);
    expect(p44.any((p) => p.question.contains('|c|')), isTrue);
    expect(p44.any((p) => p.question.contains('접한다')), isFalse);
  });

  test('Lv31-35 theory: DualPane types, right-tab diagrams, no 문제 시작', () {
    expect(highGeometryDisplayLevel('H-GEO-45'), 31);
    expect(highGeometryDisplayLevel('H-GEO-49'), 32);
    expect(highGeometryDisplayLevel('H-GEO-72'), 33);
    expect(highGeometryDisplayLevel('H-GEO-46'), 34);
    expect(highGeometryDisplayLevel('H-GEO-47'), 35);
    expect(findSkillLevel('H-GEO-45')!.titleKo, contains('Lv31'));
    expect(findSkillLevel('H-GEO-47')!.titleKo, contains('Lv35'));

    for (final id in [
      'H-GEO-45',
      'H-GEO-49',
      'H-GEO-72',
      'H-GEO-46',
      'H-GEO-47',
    ]) {
      final pages = HighAnalyticGeometryTheory.pagesFor(id);
      expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
      expect(
        pages.any((p) => p.contains('【5. 예제 · 다른 유형】')),
        isTrue,
        reason: id,
      );
      expect(pages.any((p) => p.contains('【7. 다음】')), isTrue, reason: id);
      expect(pages.any((p) => p.contains('「문제 시작」')), isFalse, reason: id);
      expect(
        pages.any((p) => p.trim().startsWith('__DIAGRAM:')),
        isFalse,
        reason: id,
      );
    }
    expect(
      HighAnalyticGeometryTheory.pagesFor('H-GEO-49').join('\n').contains('내적'),
      isFalse,
    );
    final p49t = HighAnalyticGeometryTheory.pagesFor('H-GEO-49').join('\n');
    expect(p49t.contains('3x+4y=36'), isTrue);
    expect(p49t.contains('k²=8'), isTrue);
    expect(p49t.contains('y=x+4'), isTrue);
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo49_off__'),
      isNotNull,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo47_pts__'),
      isNotNull,
    );
  });

  test('Lv31-35 quizzes: no Hangul/full-coordinate typed answers', () {
    final hangul = RegExp(r'[가-힣]');
    final coordPair = RegExp(r'\([^)]+,\s*[^)]+\)');
    for (final id in [
      'H-GEO-45',
      'H-GEO-49',
      'H-GEO-72',
      'H-GEO-46',
      'H-GEO-47',
    ]) {
      final ps = gen.generate(id, 24);
      expect(ps.length, 24, reason: id);
      for (final p in ps) {
        expect(hangul.hasMatch(p.answer), isFalse, reason: '$id ${p.answer}');
        final parsed = int.tryParse(p.answer);
        final isMc = parsed != null && parsed >= 1 && parsed <= 4;
        if (!isMc) {
          expect(
            coordPair.hasMatch(p.answer),
            isFalse,
            reason: '$id ${p.answer}',
          );
        }
      }
    }
    expect(
      gen.generate('H-GEO-45', 24).any((p) => p.question.contains('양수')),
      isTrue,
    );
    expect(
      gen.generate('H-GEO-72', 24).any((p) => p.question.contains('접선의 길이')),
      isTrue,
    );
    expect(
      gen.generate('H-GEO-46', 24).any((p) => p.question.contains('δ=')),
      isTrue,
    );
    expect(
      gen
          .generate('H-GEO-47', 24)
          .any((p) => p.question.contains('x좌표') || p.question.contains('y좌표')),
      isTrue,
    );
  });

  test('Lv36-38 theory: DualPane types, right-tab diagrams, no 문제 시작', () {
    expect(highGeometryDisplayLevel('H-GEO-48'), 36);
    expect(highGeometryDisplayLevel('H-GEO-73'), 37);
    expect(highGeometryDisplayLevel('H-GEO-74'), 38);
    expect(findSkillLevel('H-GEO-48')!.titleKo, contains('Lv36'));
    expect(findSkillLevel('H-GEO-73')!.titleKo, contains('Lv37'));
    expect(findSkillLevel('H-GEO-74')!.titleKo, contains('Lv38'));

    for (final id in ['H-GEO-48', 'H-GEO-73', 'H-GEO-74']) {
      final pages = HighAnalyticGeometryTheory.pagesFor(id);
      expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
      expect(
        pages.any((p) => p.contains('【5. 예제 · 다른 유형】')),
        isTrue,
        reason: id,
      );
      expect(pages.any((p) => p.contains('【7. 다음】')), isTrue, reason: id);
      expect(pages.any((p) => p.contains('「문제 시작」')), isFalse, reason: id);
      expect(
        pages.any((p) => p.trim().startsWith('__DIAGRAM:')),
        isFalse,
        reason: id,
      );
    }
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-48',
      ).join('\n').contains('공통접선'),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo48_vert__'),
      isNotNull,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo73_sep__'),
      isNotNull,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo74_mid__'),
      isNotNull,
    );
  });

  test('Lv36-38 quizzes: no Hangul/full-coordinate typed answers', () {
    final hangul = RegExp(r'[가-힣]');
    final coordPair = RegExp(r'\([^)]+,\s*[^)]+\)');
    for (final id in ['H-GEO-48', 'H-GEO-73', 'H-GEO-74']) {
      final ps = gen.generate(id, 24);
      expect(ps.length, 24, reason: id);
      for (final p in ps) {
        expect(hangul.hasMatch(p.answer), isFalse, reason: '$id ${p.answer}');
        final parsed = int.tryParse(p.answer);
        final isMc = parsed != null && parsed >= 1 && parsed <= 4;
        if (!isMc) {
          expect(
            coordPair.hasMatch(p.answer),
            isFalse,
            reason: '$id ${p.answer}',
          );
        }
      }
    }
    expect(
      gen.generate('H-GEO-48', 24).any((p) => p.question.contains('공통현')),
      isTrue,
    );
    expect(
      gen.generate('H-GEO-73', 24).any((p) => p.question.contains('공통접선')),
      isTrue,
    );
    expect(
      gen.generate('H-GEO-74', 24).any((p) => p.question.contains('중점')),
      isTrue,
    );
  });

  test('Lv39-41 theory: DualPane types, right-tab diagrams, no 문제 시작', () {
    expect(highGeometryDisplayLevel('H-GEO-50'), 39);
    expect(highGeometryDisplayLevel('H-GEO-51'), 40);
    expect(highGeometryDisplayLevel('H-GEO-60'), 41);
    expect(findSkillLevel('H-GEO-50')!.titleKo, contains('Lv39'));
    expect(findSkillLevel('H-GEO-51')!.titleKo, contains('Lv40'));
    expect(findSkillLevel('H-GEO-60')!.titleKo, contains('Lv41'));

    for (final id in ['H-GEO-50', 'H-GEO-51', 'H-GEO-60']) {
      final pages = HighAnalyticGeometryTheory.pagesFor(id);
      expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
      expect(
        pages.any((p) => p.contains('【5. 예제 · 다른 유형】')),
        isTrue,
        reason: id,
      );
      expect(pages.any((p) => p.contains('【7. 다음】')), isTrue, reason: id);
      expect(pages.any((p) => p.contains('「문제 시작」')), isFalse, reason: id);
      expect(
        pages.any((p) => p.trim().startsWith('__DIAGRAM:')),
        isFalse,
        reason: id,
      );
    }
    expect(
      HighAnalyticGeometryTheory.pagesFor(
        'H-GEO-50',
      ).join('\n').contains('대칭이동'),
      isTrue,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo50_pt__'),
      isNotNull,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo51_x__'),
      isNotNull,
    );
    expect(
      HighAnalyticGeometryTheory.extrasFor('__DIAGRAM:hgeo60_circ__'),
      isNotNull,
    );
  });

  test('Lv39-41 quizzes: no Hangul/full-coordinate typed answers', () {
    final hangul = RegExp(r'[가-힣]');
    final coordPair = RegExp(r'\([^)]+,\s*[^)]+\)');
    for (final id in ['H-GEO-50', 'H-GEO-51', 'H-GEO-60']) {
      final ps = gen.generate(id, 24);
      expect(ps.length, 24, reason: id);
      for (final p in ps) {
        expect(hangul.hasMatch(p.answer), isFalse, reason: '$id ${p.answer}');
        final parsed = int.tryParse(p.answer);
        final isMc = parsed != null && parsed >= 1 && parsed <= 4;
        if (!isMc) {
          expect(
            coordPair.hasMatch(p.answer),
            isFalse,
            reason: '$id ${p.answer}',
          );
        }
      }
    }
    expect(
      gen.generate('H-GEO-50', 24).any((p) => p.question.contains('평행이동')),
      isTrue,
    );
    expect(
      gen.generate('H-GEO-51', 24).any((p) => p.question.contains('대칭')),
      isTrue,
    );
    expect(
      gen
          .generate('H-GEO-60', 24)
          .any(
            (p) =>
                p.question.contains('대칭한 뒤') || p.question.contains('평행이동한 뒤'),
          ),
      isTrue,
    );
  });

  test(
    'equation stem 41: DualPane template, 24 unique, no Hangul/coord typed answers',
    () {
      expect(equationStemIds.length, 41);
      expect(equationStemIds.toSet().length, 41);
      final hangul = RegExp(r'[가-힣]');
      final coordPair = RegExp(r'\([^)]+,\s*[^)]+\)');
      for (final id in equationStemIds) {
        expect(HighAnalyticGeometryTheory.hasTheory(id), isTrue, reason: id);
        final pages = HighAnalyticGeometryTheory.pagesFor(id);
        expect(pages.any((p) => p.contains('【4. 역산】')), isTrue, reason: id);
        expect(
          pages.any((p) => p.contains('【5. 예제 · 다른 유형】')),
          isTrue,
          reason: id,
        );
        expect(pages.any((p) => p.contains('유형1')), isTrue, reason: '$id 유형1');
        expect(pages.any((p) => p.contains('유형2')), isTrue, reason: '$id 유형2');
        expect(pages.any((p) => p.contains('유형3')), isTrue, reason: '$id 유형3');
        expect(pages.any((p) => p.contains('【7. 다음】')), isTrue, reason: id);
        expect(pages.any((p) => p.contains('「문제 시작」')), isFalse, reason: id);
        expect(
          pages.any((p) => p.trim().startsWith('__DIAGRAM:')),
          isFalse,
          reason: id,
        );
        final lv = highGeometryDisplayLevel(id);
        expect(lv, isNotNull, reason: id);
        expect(findSkillLevel(id)!.titleKo, contains('Lv$lv'), reason: id);
        final ps = gen.generate(id, 24);
        expect(ps.length, 24, reason: id);
        expect(ps.map((p) => p.question).toSet().length, 24, reason: id);
        for (final p in ps) {
          expect(hangul.hasMatch(p.answer), isFalse, reason: '$id ${p.answer}');
          final parsed = int.tryParse(p.answer);
          final isMc = parsed != null && parsed >= 1 && parsed <= 4;
          if (!isMc) {
            expect(
              coordPair.hasMatch(p.answer),
              isFalse,
              reason: '$id ${p.answer}',
            );
          }
        }
      }
    },
  );
}
