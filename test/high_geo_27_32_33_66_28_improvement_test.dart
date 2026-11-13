import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_banks.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_theory.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

List<String> _optionsOf(String question) => RegExp(
  r'^\d+\. (.+)$',
  multiLine: true,
).allMatches(question).map((m) => m.group(1)!.trim()).toList();

String _typeOf(List<String> labels) =>
    labels.lastWhere((l) => RegExp(r'^t\d$').hasMatch(l), orElse: () => '');

const _ids = ['H-GEO-27', 'H-GEO-32', 'H-GEO-33', 'H-GEO-66', 'H-GEO-28'];

void main() {
  test('도형의 방정식 줄기 다음 5개는 27, 32, 33, 66, 28', () {
    final ids = highGeometrySkillTreeSections.first.levelIds;
    expect(ids.skip(5).take(5).toList(), _ids);
    expect(highGeometryDisplayLevel('H-GEO-27'), 6);
    expect(highGeometryDisplayLevel('H-GEO-28'), 10);
  });

  test('H-GEO-27·32·33·66·28 개념서가 분리되고 예제·최종정리를 가진다', () {
    for (final id in _ids) {
      final pages = HighGeometryTheoryPages.pagesFor(id);
      final joined = pages.join('\n');
      expect(joined, contains('최종정리'), reason: id);
      expect(joined, contains('예제'), reason: id);
      expect(
        pages.where((p) => DualPaneText.tryParse(p) != null).length,
        greaterThanOrEqualTo(5),
        reason: id,
      );
    }
    expect(
      HighAnalyticGeometryTheory.pagesFor('H-GEO-27'),
      isNot(same(HighAnalyticGeometryTheory.pagesFor('H-GEO-32'))),
    );
  });

  test('300문항×seed 1,2,7 시뮬레이션', () {
    const seeds = [1, 2, 7];
    for (final id in _ids) {
      for (final seed in seeds) {
        _assertBanks(id, Random(seed));
        _assertPipeline(
          id,
          HighGeometryProblemGenerator(random: Random(seed)),
        );
      }
    }
  });
}

void _assertBanks(String id, Random rng) {
  final problems = HighAnalyticGeometryBanks.generate(id, 300, rng);
  _assertProblems(id, problems, requireExtras: true);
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
      expect(int.parse(p.answer), inInclusiveRange(1, 4));
    }
  }
}

void _assertProblems(
  String id,
  List<MathProblem> problems, {
  required bool requireExtras,
}) {
  expect(problems, hasLength(300), reason: id);
  final typeCounts = <String, int>{};
  final mcPos = <int, int>{1: 0, 2: 0, 3: 0, 4: 0};
  var mcCount = 0;
  final stems = <String>{};

  for (final p in problems) {
    expect(p.answer.trim(), isNotEmpty, reason: id);
    expect(p.explanation.trim(), isNotEmpty, reason: id);
    if (requireExtras) {
      expect(p.geometryExtras, isNotNull, reason: '$id ${p.question}');
    }
    if (p.geometryExtras == null) continue;
    final type = _typeOf(p.geometryExtras!.labels);
    expect(
      type,
      isNotEmpty,
      reason: '${p.geometryExtras!.labels} ${p.question}',
    );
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
    }

    if (id == 'H-GEO-27' && type == 't0') {
      _assert27AvgX(p);
    }
    if (id == 'H-GEO-32' && type == 't0') {
      _assert32Mid(p);
    }
    if (id == 'H-GEO-66') {
      _assert66Internal(p);
    }
    if (id == 'H-GEO-28' && type == 't0') {
      _assert28Px(p);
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

void _assert27AvgX(MathProblem p) {
  final m = RegExp(
    r'A\((-?\d+), (-?\d+)\), B\((-?\d+), (-?\d+)\)',
  ).firstMatch(p.question);
  if (m == null || int.tryParse(p.answer) == null) return;
  final ax = int.parse(m.group(1)!);
  final bx = int.parse(m.group(3)!);
  expect(int.parse(p.answer), (ax + bx) ~/ 2, reason: p.question);
}

void _assert32Mid(MathProblem p) {
  final m = RegExp(
    r'A\((-?\d+), (-?\d+)\), B\((-?\d+), (-?\d+)\)',
  ).firstMatch(p.question);
  if (m == null || int.tryParse(p.answer) == null) return;
  final ax = int.parse(m.group(1)!);
  final ay = int.parse(m.group(2)!);
  final bx = int.parse(m.group(3)!);
  final by = int.parse(m.group(4)!);
  if (p.question.contains('x좌표')) {
    expect(int.parse(p.answer), (ax + bx) ~/ 2, reason: p.question);
  } else if (p.question.contains('y좌표')) {
    expect(int.parse(p.answer), (ay + by) ~/ 2, reason: p.question);
  }
}

void _assert66Internal(MathProblem p) {
  final type = _typeOf(p.geometryExtras!.labels);
  final ans = int.parse(p.answer);
  if (type == 't1') {
    final m = RegExp(
      r'A\((-?\d+)\), B\((-?\d+)\), 내분점 P\((-?\d+)\)',
    ).firstMatch(p.question);
    if (m == null) return;
    final a = int.parse(m.group(1)!);
    final b = int.parse(m.group(2)!);
    final pCoord = int.parse(m.group(3)!);
    final ap = (pCoord - a).abs();
    final pb = (b - pCoord).abs();
    var g = ap;
    var r = pb;
    while (r != 0) {
      final t = g % r;
      g = r;
      r = t;
    }
    if (g == 0) g = 1;
    expect(ans, ap ~/ g, reason: p.question);
    return;
  }
  if (p.geometryExtras!.kind == GeometryDiagramKind.numberLineInternalDivision) {
    final s = p.geometryExtras!.markedSides;
    final a = int.parse(s[0]);
    final b = int.parse(s[1]);
    final mRatio = int.parse(s[2]);
    final nRatio = int.parse(s[3]);
    expect(ans, (nRatio * a + mRatio * b) ~/ (mRatio + nRatio), reason: p.question);
    expect(ans, isNot(a));
    expect(ans, isNot(b));
    return;
  }
  final m = RegExp(
    r'A\((-?\d+)\), B\((-?\d+)\)를 (\d+):(\d+)',
  ).firstMatch(p.question);
  if (m == null || int.tryParse(p.answer) == null) return;
  final a = int.parse(m.group(1)!);
  final b = int.parse(m.group(2)!);
  final ratioM = int.parse(m.group(3)!);
  final ratioN = int.parse(m.group(4)!);
  expect(ans, (ratioN * a + ratioM * b) ~/ (ratioM + ratioN), reason: p.question);
}

void _assert28Px(MathProblem p) {
  final m = RegExp(
    r'A\((-?\d+), (-?\d+)\), B\((-?\d+), (-?\d+)\)를 '
    r'(\d+):(\d+)로 내분',
  ).firstMatch(p.question);
  if (m == null || int.tryParse(p.answer) == null) return;
  final ax = int.parse(m.group(1)!);
  final bx = int.parse(m.group(3)!);
  final ratioM = int.parse(m.group(5)!);
  final ratioN = int.parse(m.group(6)!);
  expect(
    int.parse(p.answer),
    (ratioN * ax + ratioM * bx) ~/ (ratioM + ratioN),
    reason: p.question,
  );
}
