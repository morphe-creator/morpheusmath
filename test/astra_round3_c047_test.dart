import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_term1_algebra.dart';

final _rx = RegExp(r'^([+-]?\d*)x(?:([+-]\d+))?(<=|>=|<|>|≤|≥)([+-]?\d+)$');

bool _holds(String expression, int x) {
  final m = _rx.firstMatch(
    expression.replaceAll('−', '-').replaceAll(RegExp(r'\s+'), ''),
  );
  if (m == null) throw FormatException('not a linear inequality', expression);
  final a = switch (m[1]!) {
    '' || '+' => 1,
    '-' => -1,
    final s => int.parse(s),
  };
  final left = a * x + int.parse(m[2] ?? '0');
  final right = int.parse(m[4]!);
  return switch (m[3]) {
    '<' => left < right,
    '>' => left > right,
    '<=' || '≤' => left <= right,
    '>=' || '≥' => left >= right,
    _ => throw StateError('operator'),
  };
}

void main() {
  test('C047 frozen audit reproduces 3 true choices, suggested replacements preserve the exact key', () {
    final old = [
      '−3x − 1 ≤ −2',
      '−4x + 3 ≤ −2',
      '−x + 3 ≥ 2',
      '−x + 2 ≥ 2',
      'x + 2 ≥ 2',
    ];
    expect(
      [
        for (var i = 0; i < old.length; i++)
          if (_holds(old[i], 0)) i + 1,
      ],
      [3, 4, 5],
    );
    final corrected = [...old]
      ..[2] = '−x + 1 ≥ 2'
      ..[4] = 'x + 1 ≥ 2';
    expect(
      [
        for (var i = 0; i < corrected.length; i++)
          if (_holds(corrected[i], 0)) i + 1,
      ],
      [4],
    );
  });
  test('M2-INQ-01-C x-is-solution cases make five unique choices and a mathematically unique key', () {
    final stage = unitM2Ineq.allTrees
        .expand((t) => t.stages)
        .singleWhere((s) => s.typeId == 'M2-INQ-01-C');
    final values = <int>{};
    for (var offset = 0; offset <= 10; offset++) {
      final seed = offset == 10 ? 20340440 : offset;
      for (var variant = 1; variant <= 7; variant += 3) {
        final p = stage.gen(Random(seed), variant);
        final x = int.parse(
          RegExp(r'x = ([−-]?\d+)')
              .firstMatch(p.prompt)![1]!
              .replaceAll('−', '-'),
        );
        values.add(x);
        expect(p.choices!.toSet(), hasLength(5), reason: '$seed/$variant');
        expect(p.choices!.where((c) => _holds(c, x)).toList(), [
          p.answer,
        ], reason: '$seed/$variant');
      }
    }
    for (var seed = 0; seed < 10000; seed++) {
      final p = stage.gen(Random(seed), 1);
      final x = int.parse(
        RegExp(r'x = ([−-]?\d+)')
            .firstMatch(p.prompt)![1]!
            .replaceAll('−', '-'),
      );
      values.add(x);
      expect(p.choices!.toSet(), hasLength(5), reason: '$seed');
      expect(p.choices!.where((c) => _holds(c, x)).toList(), [
        p.answer,
      ], reason: '$seed');
    }
    expect(values, {-3, -2, -1, 0, 1, 2, 3, 4, 5});
  });
}
