import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_levels.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram_layout.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/geometry_diagram_panel.dart';

const ids = <String>[
  'H-POLY-01',
  'H-POLY-02',
  'H-POLY-03',
  'H-POLY-04',
  'H-POLY-05',
  'H-POLY-06',
  'H-POLY-07',
  'H-POLY-08',
  'H-POLY-09',
  'H-POLY-10',
  'H-POLY-11',
  'H-POLY-12',
  'H-POLY-13',
  'H-POLY-14',
  'H-POLY-15',
  'H-POLY-16',
  'H-POLY-17',
  'H-POLY-18',
  'H-POLY-19',
  'H-POLY-20',
  'H-POLY-21',
  'H-POLY-22',
  'H-POLY-23',
  'H-POLY-24',
  'H-POLY-25',
  'H-POLY-26',
  'H-POLY-27',
  'H-POLY-28',
  'H-POLY-29',
  'H-POLY-30',
  'H-POLY-31',
  'H-POLY-32',
];

void main() {
  group('H-POLY 개념 정리 dual', () {
    test('01~31 모든 저장 ID hasTheory · 4+ dual · 제목', () {
      for (final id in ids) {
        expect(HighPolynomialTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighPolynomialTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(4), reason: id);
        for (final p in pages) {
          if (p.startsWith('__DIAGRAM:')) continue;
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
          expect(
            p.contains('<<<LEFT>>>') || DualPaneText.tryParse(p) != null,
            isTrue,
          );
        }
        final title = HighPolynomialTheoryPages.headerTitle(id);
        expect(title.trim(), isNotEmpty, reason: id);
        expect(title, isNot(equals('다항식 — 개념 정리')), reason: id);
      }
      expect(HighPolynomialTheoryPages.hasTheory('H-POLY-33'), isFalse);
      expect(HighPolynomialTheoryPages.pagesFor('H-POLY-33'), isEmpty);
    });

    test('사용자 문구에 캐럿 ^2 없음', () {
      for (final id in ids) {
        final j = HighPolynomialTheoryPages.pagesFor(id).join('\n');
        expect(j.contains('^2'), isFalse, reason: id);
        expect(j.contains('^3'), isFalse, reason: id);
      }
    });

    test('H-POLY-01 대화·왜 톤 (공식 나열만 아님)', () {
      final j = HighPolynomialTheoryPages.pagesFor('H-POLY-01').join('\n');
      expect(j.contains('앞에서'), isTrue);
      expect(j.contains('대화'), isTrue);
      expect(j.contains('왜'), isTrue);
      expect(j.contains('반례') || j.contains('실수'), isTrue);
    });
  });

  test('새 유형의 풀이 첫 단계가 실제 개념 정리 양쪽에 나온다', () {
    const cases = {
      'H-POLY-02': ('어떤 문자로 정리할까?', '3y² + (2x − 1)y + x²'),
      'H-POLY-04': ('모르는 다항식을 어떻게 찾을까?', '3P = A − B'),
      'H-POLY-06': ('합이나 차로 제곱의 합 구하기', '제곱의 합은 29'),
      'H-POLY-07': ('조건에서 세제곱의 합 구하기', 'ab = 6'),
    };
    for (final entry in cases.entries) {
      final pages = MathTheoryPagesCatalog.pagesFor(entry.key);
      final card = DualPaneText.tryParse(pages[pages.length - 2])!;
      expect(card.left, contains(entry.value.$1));
      expect(card.right, contains('호롱이:'));
      expect(card.right, contains(entry.value.$2));
      expect(pages.last, contains('문제 시작'));
    }
    expect(MathTheoryPagesCatalog.pagesFor('H-POLY-05'), hasLength(6));
  });

  group('H-POLY 생성기 스모크', () {
    test('01 · 06 · 16 · 17 · 22 문제 생성', () {
      final gen = HighPolynomialProblemGenerator();
      for (final id in [
        'H-POLY-01',
        'H-POLY-06',
        'H-POLY-16',
        'H-POLY-17',
        'H-POLY-22',
        'H-POLY-32',
      ]) {
        final ps = gen.generate(id, 3);
        expect(ps, isNotEmpty, reason: id);
        for (final p in ps) {
          expect(p.question.trim(), isNotEmpty, reason: id);
          expect(p.answer.trim(), isNotEmpty, reason: id);
        }
      }
    });
  });

  group('직육면체 응용', () {
    test('공식역 4 다음, 나눗셈 앞이고 표시 번호가 1부터 이어진다', () {
      final levels = highPolynomialSkillLevels;
      final ids = levels.map((l) => l.id).toList();
      final i10 = ids.indexOf('H-POLY-10');
      expect(ids[i10 + 1], 'H-POLY-30');
      expect(ids[i10 + 2], 'H-POLY-31');
      expect(ids[i10 + 3], 'H-POLY-08');
      expect(levels[i10 + 1].titleKo, '직육면체응용1');
      expect(levels[i10 + 2].titleKo, '직육면체응용2');
      expect(levels[i10 + 1].levelNumber, 14);
      expect(levels[i10 + 2].levelNumber, 15);
      final numbers = levels.map((l) => l.levelNumber).toList()..sort();
      expect(numbers, List.generate(levels.length, (i) => i + 1));
    });

    test('개념은 6쪽이고 마지막에 연습이 있다', () {
      for (final id in ['H-POLY-30', 'H-POLY-31']) {
        final pages = HighPolynomialTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(6), reason: id);
        expect(pages.last.contains('문제 시작'), isTrue, reason: id);
        final joined = pages.join('\n');
        expect(joined.contains('^'), isFalse, reason: id);
        expect(DualPaneText.tryParse(pages.first), isNotNull, reason: id);
      }
      final one = HighPolynomialTheoryPages.pagesFor('H-POLY-30').join('\n');
      expect(one.contains('모서리 12개'), isTrue);
      expect(one.contains('겉넓이'), isTrue);
      expect(one.contains('반대쪽'), isTrue);
      expect(one.contains('(L÷4)² = d² + S'), isTrue);
      expect(one.contains('__DIAGRAM:hpoly_box_edges__'), isTrue);
      expect(one.contains('상자의 말'), isFalse);
      expect(one.contains('식을 상자의 말로'), isFalse);
      final two = HighPolynomialTheoryPages.pagesFor('H-POLY-31').join('\n');
      expect(two.contains('부피'), isTrue);
      expect(two.contains('정육면체'), isTrue);
      expect(two.contains('3abc'), isTrue);
      expect(two.contains('C = 3V + P·Q'), isTrue);
      expect(two.contains('__DIAGRAM:hpoly_box_cubes__'), isTrue);
      expect(two.contains('상자의 말'), isFalse);
    });

    test('40문항 중 30개 이상이고 고른 보기가 공식과 같다', () {
      final gen = HighPolynomialProblemGenerator();
      for (final id in ['H-POLY-30', 'H-POLY-31']) {
        final many = gen.generate(id, 40);
        expect(many.length, 40, reason: id);
        final stems = many.map((p) => p.question.split('\n1.').first).toSet();
        expect(
          stems.length,
          greaterThanOrEqualTo(30),
          reason: '$id ${stems.length}',
        );
        final session = gen.generate(id, 24);
        final sessionStems = session
            .map((p) => p.question.split('\n1.').first)
            .toSet();
        expect(sessionStems.length, greaterThanOrEqualTo(20), reason: id);
        for (final p in many) {
          _expectBoxFormula(id, p);
          _expectNotUniqueLongest(p);
          _expectBoxOnRight(id, p);
          expect(p.explanation.contains('상자의 말'), isFalse);
        }
      }
    });

    testWidgets('직육면체 그림이 예외 없이 그려진다', (tester) async {
      const figures = [
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          markedSides: ['a', 'b', 'c'],
          labels: ['spaceDiagonal'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          markedSides: ['a', 'b', 'c'],
          labels: ['boxVolume'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          markedSides: ['2cm', '3cm', '6cm'],
          labels: ['dims'],
        ),
        GeometryDiagramExtras(
          kind: GeometryDiagramKind.rectangularPrism,
          labels: ['face:ABCD', 'pair:AB'],
        ),
      ];
      for (final extras in figures) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 360,
                height: 280,
                child: GeometryDiagramPanel(extras: extras, expand: true),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });
}

void _expectBoxOnRight(String id, MathProblem p) {
  final extras = p.geometryExtras;
  expect(extras, isNotNull, reason: p.question);
  expect(extras!.kind, GeometryDiagramKind.rectangularPrism);
  expect(extras.markedSides, ['a', 'b', 'c'], reason: p.question);
  expect(
    extras.labels,
    contains(id == 'H-POLY-30' ? 'spaceDiagonal' : 'boxVolume'),
    reason: p.question,
  );
  expect(
    geometryDiagramShowsOnRightTab(p, levelId: id),
    isTrue,
    reason: p.question,
  );
  expect(
    geometryDiagramPrefersLeft(p, levelId: id),
    isFalse,
    reason: p.question,
  );
}

String _picked(MathProblem p) {
  final n = int.parse(p.answer.trim());
  final line = p.question.split('\n').firstWhere((l) => l.startsWith('$n. '));
  return line.substring('$n. '.length).trim();
}

void _expectNotUniqueLongest(MathProblem p) {
  final options = p.question
      .split('\n')
      .where((l) => RegExp(r'^[1-4]\. ').hasMatch(l))
      .map((l) => l.substring(3).trim())
      .toList();
  final correct = _picked(p);
  int len(String s) => s.replaceAll(' ', '').runes.length;
  final c = len(correct);
  final tied = options.where((o) => o != correct && len(o) >= c);
  expect(tied, isNotEmpty, reason: p.question);
}

String _boxRoot(int n) {
  var outside = 1;
  var inside = n;
  var p = 2;
  while (p * p <= inside) {
    final sq = p * p;
    while (inside % sq == 0) {
      outside *= p;
      inside ~/= sq;
    }
    p++;
  }
  if (inside == 1) return '$outside';
  if (outside == 1) return '√$inside';
  return '$outside√$inside';
}

int _squareOf(String label) {
  final two = RegExp(r'^(\d+)√(\d+)$').firstMatch(label);
  if (two != null) {
    final k = int.parse(two.group(1)!);
    return k * k * int.parse(two.group(2)!);
  }
  final one = RegExp(r'^√(\d+)$').firstMatch(label);
  if (one != null) return int.parse(one.group(1)!);
  final v = int.parse(label);
  return v * v;
}

int? _grab(String q, String pattern) {
  final m = RegExp(pattern).firstMatch(q);
  if (m == null) return null;
  return int.parse(m.group(1)!);
}

void _expectBoxFormula(String id, MathProblem p) {
  final q = p.question.split('\n1.').first;
  final picked = _picked(p);
  if (id == 'H-POLY-30') {
    final l = _grab(q, r'모서리 12개의 길이의 합이 (\d+)');
    final s = _grab(q, r'겉넓이가 (\d+)');
    final givenD = RegExp(r'반대쪽 꼭짓점까지의 길이가 ([0-9√]+)').firstMatch(q)?.group(1);
    if (q.contains('반대쪽 꼭짓점까지의 길이는?')) {
      expect(l, isNotNull, reason: q);
      expect(s, isNotNull, reason: q);
      final pSum = l! ~/ 4;
      expect(l, pSum * 4, reason: q);
      final d2 = pSum * pSum - s!;
      expect(picked, _boxRoot(d2), reason: q);
      return;
    }
    if (q.contains('겉넓이는?')) {
      expect(l, isNotNull, reason: q);
      expect(givenD, isNotNull, reason: q);
      final pSum = l! ~/ 4;
      expect(picked, '${pSum * pSum - _squareOf(givenD!)}', reason: q);
      return;
    }
    expect(q.contains('모서리 12개의 길이의 합은?'), isTrue, reason: q);
    expect(s, isNotNull, reason: q);
    expect(givenD, isNotNull, reason: q);
    final sumSq = _squareOf(givenD!) + s!;
    final root = _boxRoot(sumSq);
    expect(int.tryParse(root), isNotNull, reason: q);
    expect(picked, '${4 * int.parse(root)}', reason: q);
    return;
  }
  final pSum = _grab(q, r'한 꼭짓점에서 만나는 세 모서리의 합이 (\d+)');
  final volume = _grab(q, r'직육면체의 부피가 (\d+)');
  final cubes = _grab(q, r'세 모서리로 만든 정육면체 부피의 합이 (\d+)');
  final quad = _grab(q, r'a²\+b²\+c²−ab−bc−ca 가 (-?\d+)');
  if (q.contains('정육면체 부피의 합은?')) {
    expect(picked, '${3 * volume! + pSum! * quad!}', reason: q);
    return;
  }
  if (q.contains('직육면체의 부피는?')) {
    final gap = cubes! - pSum! * quad!;
    expect(gap % 3, 0, reason: q);
    expect(picked, '${gap ~/ 3}', reason: q);
    return;
  }
  if (q.contains('세 모서리의 합은?')) {
    final gap = cubes! - 3 * volume!;
    expect(quad, isNot(0), reason: q);
    expect(gap % quad!, 0, reason: q);
    expect(picked, '${gap ~/ quad}', reason: q);
    return;
  }
  expect(q.contains('의 값은?'), isTrue, reason: q);
  final gap = cubes! - 3 * volume!;
  expect(gap % pSum!, 0, reason: q);
  expect(picked, '${gap ~/ pSum}', reason: q);
}
