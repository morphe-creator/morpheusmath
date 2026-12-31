import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 2026-12-30: 해설 · 개념정리 · 풀이 학습에 넣은 조립제법 표의 값을 다시 계산해 검증한다.
const _prefix = '조립제법표:';

num _num(String s) {
  final t = s.replaceAll('−', '-').trim();
  if (t.contains('/')) {
    final p = t.split('/');
    return num.parse(p[0]) / num.parse(p[1]);
  }
  return num.parse(t);
}

List<String> _cells(String part) => part.trim().isEmpty
    ? <String>[]
    : part.split(',').map((c) => c.trim()).toList();

/// 표 한 줄을 검사하고 (왼쪽 수, 계수, 합)을 돌려준다.
(num, List<num>, List<num>) _checkTable(String spec, String where) {
  final parts = spec.substring(spec.indexOf(_prefix) + _prefix.length).split('|');
  expect(parts.length, 4, reason: '$where: $spec');
  final left = _num(parts[0]);
  final coef = _cells(parts[1]).map(_num).toList();
  final prod = _cells(parts[2]);
  final sum = _cells(parts[3]).map(_num).toList();
  expect(sum.length, coef.length, reason: '$where: 합의 줄 칸 수 → $spec');
  expect(prod.length, coef.length, reason: '$where: 곱한 수 줄 칸 수 → $spec');
  expect(prod.first, '', reason: '$where: 곱한 수 줄 첫 칸은 비어요');
  expect(sum[0], coef[0], reason: '$where: 첫 계수는 그대로 내려요');
  for (var k = 1; k < coef.length; k++) {
    expect(_num(prod[k]), closeTo(left * sum[k - 1], 1e-9),
        reason: '$where: 곱한 수 ${k + 1}번째 칸 → $spec');
    expect(sum[k], closeTo(coef[k] + _num(prod[k]), 1e-9),
        reason: '$where: 합 ${k + 1}번째 칸 → $spec');
  }
  return (left, coef, sum);
}

List<String> _tables(String src) => [
  for (final line in src.replaceAll(r'\n', '\n').split('\n'))
    if (line.contains(_prefix)) line.substring(line.indexOf(_prefix)),
];

void main() {
  const files = [
    'lib/features/math_training/elementary/data/high1_polynomial.dart',
    'lib/features/math_training/elementary/data/high1_equation.dart',
    'docs/elementary_concepts/h1-polynomial.md',
    'docs/elementary_concepts/h1-equation.md',
    'docs/elementary_concepts/h1-polynomial.guide.txt',
    'docs/elementary_concepts/h1-equation.guide.txt',
  ];

  test('조립제법 표의 모든 칸은 내리고 · 곱하고 · 더한 값과 같다', () {
    var total = 0;
    for (final f in files) {
      final tables = _tables(File(f).readAsStringSync());
      for (final t in tables) {
        // 아직 채우지 않은 단계 표(계수 줄이 비었거나 합이 덜 찬 것)는 완성된 표만 검사한다.
        final parts = t.substring(_prefix.length).split('|');
        if (parts.length != 4) continue;
        final coef = _cells(parts[1]);
        final sum = _cells(parts[3]);
        if (coef.isEmpty || sum.length != coef.length || sum.any((c) => c.isEmpty)) {
          continue;
        }
        _checkTable(t, f);
        total++;
      }
    }
    expect(total, greaterThanOrEqualTo(25), reason: '검사한 완성 표 수');
  });

  test('다항식 나눗셈 해설의 표에서 읽은 몫과 나머지가 정답과 같다', () {
    final src = File(files[0]).readAsStringSync().split('\n');
    // (줄 번호, 나누는 식의 x 계수 a, 정답에 들어 있어야 할 몫·나머지 조각)
    const cases = [
      (66, 1, ['x² + 3x − 2', '−1']),
      (67, 1, ['2x² − 4x + 5', '−6']),
      (68, 1, ['x² − x − 2', '0']),
      (69, 1, ['x² + 2x + 9', '16']),
      (73, 2, ['x² + x + 3', '2']),
      (74, 3, ['x² − 2x + 1', '−4']),
      (75, 2, ['x − 1', '5']),
      (76, 3, ['x² + 1', '1']),
    ];
    for (final (line, a, expectParts) in cases) {
      final row = src[line - 1];
      final tables = _tables(row);
      expect(tables, hasLength(1), reason: '$line행');
      final (_, _, sum) = _checkTable(tables.single, '$line행');
      final quotient = [for (var i = 0; i < sum.length - 1; i++) sum[i] / a];
      final remainder = sum.last;
      final answer = RegExp(r"^\s*\('[^']*', '([^']*)'").firstMatch(row)!.group(1)!;
      for (final p in expectParts) {
        expect(answer.contains(p), isTrue, reason: '$line행 정답 $answer');
      }
      // 몫의 계수를 식으로 읽어 정답 문자열과 맞춰 본다.
      String term(num c, int deg) {
        final v = c == c.roundToDouble() ? c.round().toString() : c.toString();
        final mag = v.replaceAll('-', '');
        final body = deg == 0
            ? mag
            : (mag == '1' ? '' : mag) + (deg == 1 ? 'x' : 'x${deg == 2 ? '²' : '³'}');
        return (c < 0 ? '−' : '') + body;
      }
      final deg = quotient.length - 1;
      final buf = StringBuffer();
      for (var i = 0; i < quotient.length; i++) {
        final c = quotient[i];
        if (c == 0) continue;
        final t = term(c, deg - i);
        if (buf.isEmpty) {
          buf.write(t);
        } else {
          buf.write(t.startsWith('−') ? ' − ${t.substring(1)}' : ' + $t');
        }
      }
      expect(answer.contains('몫 ${buf.toString()}'), isTrue,
          reason: '$line행: 표에서 읽은 몫 $buf, 정답 $answer');
      final remText = remainder == remainder.roundToDouble()
          ? remainder.round().toString().replaceAll('-', '−')
          : remainder.toString();
      expect(answer.endsWith('나머지 $remText'), isTrue,
          reason: '$line행: 표에서 읽은 나머지 $remText, 정답 $answer');
    }
  });

  test('조립제법 해설에는 화살표로 줄인 과정이 남아 있지 않다', () {
    final src = File(files[0]).readAsStringSync().split('\n');
    for (final line in [66, 67, 68, 69, 73, 74, 75, 76, 126, 127, 129, 187, 188, 189, 190]) {
      final row = src[line - 1];
      expect(row.contains(_prefix), isTrue, reason: '$line행: 조립제법 표가 없어요');
      expect(row.contains('→'), isFalse, reason: '$line행: 화살표 약식 과정');
    }
    for (final f in [files[2], files[3]]) {
      for (final line in File(f).readAsStringSync().split('\n')) {
        if (line.startsWith('중간식:') && line.contains('→') && RegExp(r'\|').hasMatch(line)) {
          fail('$f: $line');
        }
      }
    }
  });
}
