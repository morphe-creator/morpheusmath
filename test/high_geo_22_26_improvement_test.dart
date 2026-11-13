import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_banks.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_theory.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

List<String> _optionsOf(String question) => RegExp(
  r'^\d+\. (.+)$',
  multiLine: true,
).allMatches(question).map((m) => m.group(1)!.trim()).toList();

String _typeOf(List<String> labels) =>
    labels.lastWhere((l) => RegExp(r'^t\d$').hasMatch(l), orElse: () => '');

void main() {
  test('도형의 방정식 줄기 표시 순서 첫 5개는 H-GEO-22~26', () {
    final ids = highGeometrySkillTreeSections.first.levelIds;
    expect(ids.take(5).toList(), [
      'H-GEO-22',
      'H-GEO-23',
      'H-GEO-24',
      'H-GEO-25',
      'H-GEO-26',
    ]);
    expect(highGeometryDisplayLevel('H-GEO-22'), 1);
    expect(highGeometryDisplayLevel('H-GEO-26'), 5);
  });

  test('H-GEO-22~26 개념서가 레벨별로 분리되고 예제·최종정리를 가진다', () {
    const ids = ['H-GEO-22', 'H-GEO-23', 'H-GEO-24', 'H-GEO-25', 'H-GEO-26'];
    for (final id in ids) {
      final pages = HighGeometryTheoryPages.pagesFor(id);
      final joined = pages.join('\n');
      expect(joined, contains('최종정리'));
      expect(joined, contains('예제'));
      expect(
        pages.where((p) => DualPaneText.tryParse(p) != null).length,
        greaterThanOrEqualTo(5),
        reason: id,
      );
    }
    expect(
      HighAnalyticGeometryTheory.pagesFor('H-GEO-22'),
      isNot(same(HighAnalyticGeometryTheory.pagesFor('H-GEO-23'))),
    );
  });

  test('300문항×seed 1,2,7 시뮬레이션', () {
    const ids = ['H-GEO-22', 'H-GEO-23', 'H-GEO-24', 'H-GEO-25', 'H-GEO-26'];
    const seeds = [1, 2, 7];
    for (final id in ids) {
      for (final seed in seeds) {
        _assertBanks(id, Random(seed));
        _assertPipeline(id, HighGeometryProblemGenerator(random: Random(seed)));
      }
    }
  });
}

void _assertBanks(String id, Random rng) {
  final problems = HighAnalyticGeometryBanks.generate(id, 300, rng);
  expect(problems, hasLength(300), reason: id);

  final typeCounts = <String, int>{};
  final mcPos = <int, int>{1: 0, 2: 0, 3: 0, 4: 0};
  var mcCount = 0;
  final stems = <String>{};

  for (final p in problems) {
    expect(p.answer.trim(), isNotEmpty, reason: id);
    expect(p.explanation.trim(), isNotEmpty, reason: id);
    expect(p.geometryExtras, isNotNull, reason: '$id 도형 없음 ${p.question}');
    final extras = p.geometryExtras!;
    final type = _typeOf(extras.labels);
    expect(type, isNotEmpty, reason: '${extras.labels} ${p.question}');
    typeCounts[type] = (typeCounts[type] ?? 0) + 1;
    stems.add(p.question.split('\n').first);

    final opts = _optionsOf(p.question);
    if (opts.isNotEmpty) {
      expect(opts, hasLength(4), reason: p.question);
      expect(opts.toSet(), hasLength(4), reason: p.question);
      final ans = int.parse(p.answer);
      expect(ans, inInclusiveRange(1, 4));
      mcPos[ans] = mcPos[ans]! + 1;
      mcCount++;
      final chosen = opts[ans - 1];
      if (chosen.length > 4) {
        expect(
          extras.labels.contains(chosen),
          isFalse,
          reason: '보기 정답이 도형 라벨에 노출 ${p.question}',
        );
      }
    } else if (type == 't1' && id == 'H-GEO-22') {
      expect(
        extras.labels.contains(p.answer),
        isFalse,
        reason: '역산 정답이 수직선 라벨에 노출 ${p.question}',
      );
    }

    if (id == 'H-GEO-22' && type == 't0') {
      _assert22Compute(p);
    }
    if (id == 'H-GEO-23' && type == 't0') {
      _assert23Compute(p);
    }
    if (id == 'H-GEO-26' && type == 't2') {
      _assert26Image(p);
    }
  }

  expect(typeCounts.keys, containsAll(['t0', 't1', 't2', 't3']), reason: id);
  for (final e in typeCounts.entries) {
    expect(e.value, greaterThanOrEqualTo(8), reason: '$id ${e.key}=${e.value}');
  }
  expect(stems.length, greaterThanOrEqualTo(8), reason: id);
  if (mcCount >= 40) {
    for (final e in mcPos.entries) {
      expect(e.value, greaterThanOrEqualTo(3), reason: '$id pos ${e.key}');
    }
  }
}

void _assertPipeline(String id, HighGeometryProblemGenerator gen) {
  final problems = gen.generate(id, 300);
  expect(problems, hasLength(300), reason: id);
  for (final p in problems) {
    expect(p.answer.trim(), isNotEmpty, reason: id);
    expect(p.explanation.trim(), isNotEmpty, reason: id);
    final opts = _optionsOf(p.question);
    if (opts.isNotEmpty) {
      expect(opts, hasLength(4), reason: p.question);
      expect(opts.toSet(), hasLength(4), reason: p.question);
      final ans = int.parse(p.answer);
      expect(ans, inInclusiveRange(1, 4));
    }
  }
  final withDiag = problems
      .take(HighGeometryProblemGenerator.scaffoldDiagramProblemCount)
      .where((p) => p.geometryExtras != null);
  expect(withDiag, isNotEmpty, reason: id);
}

void _assert22Compute(MathProblem p) {
  final re = RegExp(r'좌표가 (-?\d+).*좌표가 (-?\d+)');
  final re2 = RegExp(r'좌표 (-?\d+)인 점 A와 좌표 (-?\d+)인 점 B');
  final re3 = RegExp(r'A의 좌표는 (-?\d+), B의 좌표는 (-?\d+)');
  final m =
      re.firstMatch(p.question) ??
      re2.firstMatch(p.question) ??
      re3.firstMatch(p.question);
  if (m == null) return;
  if (int.tryParse(p.answer) == null) return;
  final a = int.parse(m.group(1)!);
  final b = int.parse(m.group(2)!);
  expect(int.parse(p.answer), (b - a).abs(), reason: p.question);
}

void _assert23Compute(MathProblem p) {
  final m = RegExp(
    r'A\((-?\d+), (-?\d+)\), B\((-?\d+), (-?\d+)\)',
  ).firstMatch(p.question);
  if (m == null) return;
  if (int.tryParse(p.answer) == null) return;
  final ax = int.parse(m.group(1)!);
  final ay = int.parse(m.group(2)!);
  final bx = int.parse(m.group(3)!);
  final by = int.parse(m.group(4)!);
  final d2 = (bx - ax) * (bx - ax) + (by - ay) * (by - ay);
  final d = int.parse(p.answer);
  expect(d * d, d2, reason: p.question);
}

void _assert26Image(MathProblem p) {
  final m = RegExp(r'B\((-?\d+), (-?\d+)\)').firstMatch(p.question);
  if (m == null) return;
  if (int.tryParse(p.answer) == null) return;
  final bx = int.parse(m.group(1)!);
  final by = int.parse(m.group(2)!);
  if (p.question.contains('y좌표')) {
    expect(int.parse(p.answer), -by, reason: p.question);
  } else if (p.question.contains('x좌표')) {
    expect(int.parse(p.answer), bx, reason: p.question);
  }
}
