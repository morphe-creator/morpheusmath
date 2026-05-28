// ignore_for_file: avoid_print
// 중등 수와식 비활성 레벨 md 생성
// 사용: dart run tool/generate_middle_number_md.dart

import 'dart:io';
import 'dart:math';

final _rng = Random(42);

void main() {
  final outDir = Directory('assets/questions/middle/md');
  outDir.createSync(recursive: true);

  final files = <String, _LevelSpec>{
    'M-ADD-05': _LevelSpec(
      title: '유리수 덧셈 2항',
      sTime: 5.0,
      problems: _genRationalBinary(20, _RationalOp.add),
    ),
    'M-ADD-06': _LevelSpec(
      title: '유리수 덧셈 3~4항',
      sTime: 7.0,
      problems: _genRationalChain(20, 3, 4, _RationalOp.add),
    ),
    'M-ADD-07': _LevelSpec(
      title: '무리수 덧셈·뺄셈 혼합',
      sTime: 8.0,
      problems: _irrationalAddProblems(),
    ),
    'M-SUB-05': _LevelSpec(
      title: '유리수 뺄셈 2항',
      sTime: 5.0,
      problems: _genRationalBinary(20, _RationalOp.sub),
    ),
    'M-SUB-06': _LevelSpec(
      title: '유리수 뺄셈 3~4항',
      sTime: 7.0,
      problems: _genRationalChain(20, 3, 4, _RationalOp.sub),
    ),
    'M-MUL-05': _LevelSpec(
      title: '유리수 곱셈 2항',
      sTime: 6.0,
      problems: _genRationalBinary(20, _RationalOp.mul),
    ),
    'M-MUL-06': _LevelSpec(
      title: '유리수 곱셈 3~4항',
      sTime: 8.0,
      problems: _genRationalChain(20, 3, 4, _RationalOp.mul),
    ),
    'M-MUL-07': _LevelSpec(
      title: '무리수 곱셈·나눗셈 혼합',
      sTime: 9.0,
      problems: _irrationalMulProblems(),
    ),
    'M-DIV-05': _LevelSpec(
      title: '유리수 나눗셈 2항',
      sTime: 6.5,
      problems: _genRationalBinary(20, _RationalOp.div),
    ),
    'M-DIV-06': _LevelSpec(
      title: '유리수 나눗셈 3~4항',
      sTime: 8.5,
      problems: _genRationalChain(20, 3, 4, _RationalOp.div),
    ),
    'M-EXP-01': _LevelSpec(
      title: '지수 합 (계수 없음)',
      sTime: 5.0,
      problems: _genExpSum(20, withCoeff: false, rationalCoeff: false),
    ),
    'M-EXP-02': _LevelSpec(
      title: '지수 합 (계수 있음)',
      sTime: 6.0,
      problems: _genExpSum(20, withCoeff: true, rationalCoeff: false),
    ),
    'M-EXP-03': _LevelSpec(
      title: '지수 합 (유리수 계수)',
      sTime: 7.0,
      problems: _genExpSum(20, withCoeff: true, rationalCoeff: true),
    ),
    'M-EXP-04': _LevelSpec(
      title: '지수 곱 (괄호)',
      sTime: 5.5,
      problems: _genExpProduct(20, withCoeff: false),
    ),
    'M-EXP-05': _LevelSpec(
      title: '지수 곱 (계수 있음)',
      sTime: 7.0,
      problems: _genExpProduct(20, withCoeff: true),
    ),
  };

  for (final entry in files.entries) {
    final path = '${outDir.path}/${entry.key}.md';
    File(path).writeAsStringSync(_renderMd(entry.key, entry.value));
    print('✓ ${entry.key}.md (${entry.value.problems.length}문항)');
  }
  print('\n완료: ${files.length}개 md 생성');
}

class _LevelSpec {
  _LevelSpec({required this.title, required this.sTime, required this.problems});
  final String title;
  final double sTime;
  final List<_Problem> problems;
}

class _Problem {
  _Problem(this.question, this.answer, this.explanation);
  final String question;
  final String answer;
  final String explanation;
}

enum _RationalOp { add, sub, mul, div }

String _renderMd(String id, _LevelSpec spec) {
  final buf = StringBuffer()
    ..writeln('## $id ${spec.title}')
    ..writeln()
    ..writeln('- grade: middle')
    ..writeln('- s_time: ${spec.sTime}')
    ..writeln('- step: 0.5')
    ..writeln('- count: 20')
    ..writeln('- symbols: []')
    ..writeln('- answer_prefix: none')
    ..writeln();

  for (var i = 0; i < spec.problems.length; i++) {
    final p = spec.problems[i];
    buf
      ..writeln('### 문제 ${i + 1}')
      ..writeln(p.question)
      ..writeln()
      ..writeln('### 해설 ${i + 1}')
      ..writeln(p.explanation)
      ..writeln();
  }
  return buf.toString();
}

int _gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    final t = b;
    b = a % b;
    a = t;
  }
  return a;
}

String _frac(int n, int d) {
  if (d == 0) return '0';
  if (n == 0) return '0';
  final g = _gcd(n, d);
  n ~/= g;
  d ~/= g;
  if (d < 0) {
    n = -n;
    d = -d;
  }
  if (d == 1) return '$n';
  return '$n/$d';
}

(int, int) _pickFraction() {
  const denoms = [2, 3, 4, 5, 6, 8, 10, 12];
  final d = denoms[_rng.nextInt(denoms.length)];
  var n = _rng.nextInt(d - 1) + 1;
  if (_rng.nextBool()) n = -n;
  return (n, d);
}

String _formatTerm((int, int) f) {
  final (n, d) = f;
  if (d == 1) return '$n';
  if (n < 0) return '-${_frac(-n, d)}';
  return _frac(n, d);
}

(int, int) _addF((int, int) a, (int, int) b) =>
    (a.$1 * b.$2 + b.$1 * a.$2, a.$2 * b.$2);
(int, int) _subF((int, int) a, (int, int) b) =>
    (a.$1 * b.$2 - b.$1 * a.$2, a.$2 * b.$2);
(int, int) _mulF((int, int) a, (int, int) b) => (a.$1 * b.$1, a.$2 * b.$2);
(int, int) _divF((int, int) a, (int, int) b) => (a.$1 * b.$2, a.$2 * b.$1);

String _opSymbol(_RationalOp op) => switch (op) {
      _RationalOp.add => '+',
      _RationalOp.sub => '−',
      _RationalOp.mul => '×',
      _RationalOp.div => '÷',
    };

(int, int) _combine((int, int) acc, (int, int) next, _RationalOp op) =>
    switch (op) {
      _RationalOp.add => _addF(acc, next),
      _RationalOp.sub => _subF(acc, next),
      _RationalOp.mul => _mulF(acc, next),
      _RationalOp.div => _divF(acc, next),
    };

List<_Problem> _genRationalBinary(int count, _RationalOp op) {
  final seen = <String>{};
  final out = <_Problem>[];
  while (out.length < count) {
    final a = _pickFraction();
    var b = _pickFraction();
    if (op == _RationalOp.div && b.$1 == 0) continue;
    final result = _combine(a, b, op);
    final q = '${_formatTerm(a)} ${_opSymbol(op)} ${_formatTerm(b)} =';
    if (seen.contains(q)) continue;
    seen.add(q);
    final ans = _frac(result.$1, result.$2);
    out.add(_Problem(q, ans, '${_formatTerm(a)} ${_opSymbol(op)} ${_formatTerm(b)} → $ans'));
  }
  return out;
}

List<_Problem> _genRationalChain(int count, int minTerms, int maxTerms, _RationalOp op) {
  final seen = <String>{};
  final out = <_Problem>[];
  while (out.length < count) {
    final termCount = minTerms + _rng.nextInt(maxTerms - minTerms + 1);
    final terms = List.generate(termCount, (_) => _pickFraction());
    if (op == _RationalOp.div && terms.skip(1).any((t) => t.$1 == 0)) continue;

    var acc = terms.first;
    final parts = <String>[_formatTerm(terms.first)];
    for (var i = 1; i < terms.length; i++) {
      acc = _combine(acc, terms[i], op);
      parts.add('${_opSymbol(op)} ${_formatTerm(terms[i])}');
    }
    final q = '${parts.join(' ')} =';
    if (seen.contains(q)) continue;
    seen.add(q);
    final ans = _frac(acc.$1, acc.$2);
    out.add(_Problem(q, ans, '${parts.join(' ')} → $ans'));
  }
  return out;
}

List<_Problem> _irrationalAddProblems() {
  const data = [
    ('√2 + √8 =', '3√2', '√8 = 2√2 → 3√2'),
    ('√12 + √3 =', '3√3', '√12 = 2√3 → 3√3'),
    ('√18 − √2 =', '2√2', '√18 = 3√2 → 2√2'),
    ('√50 + √32 =', '9√2', '√50 = 5√2, √32 = 4√2 → 9√2'),
    ('√27 + √12 =', '5√3', '√27 = 3√3, √12 = 2√3 → 5√3'),
    ('√45 − √20 =', '√5', '√45 = 3√5, √20 = 2√5 → √5'),
    ('√8 + √2 =', '3√2', '√8 = 2√2 → 3√2'),
    ('√32 − √8 =', '2√2', '√32 = 4√2, √8 = 2√2 → 2√2'),
    ('√75 + √27 =', '8√3', '√75 = 5√3, √27 = 3√3 → 8√3'),
    ('√48 − √12 =', '2√3', '√48 = 4√3, √12 = 2√3 → 2√3'),
    ('√20 + √5 =', '3√5', '√20 = 2√5 → 3√5'),
    ('√63 − √28 =', '√7', '√63 = 3√7, √28 = 2√7 → √7'),
    ('√72 + √8 =', '10√2', '√72 = 6√2, √8 = 2√2 → 10√2'),
    ('√54 − √24 =', '√6', '√54 = 3√6, √24 = 2√6 → √6'),
    ('√98 + √32 =', '11√2', '√98 = 7√2, √32 = 4√2 → 11√2'),
    ('√80 − √20 =', '2√5', '√80 = 4√5, √20 = 2√5 → 2√5'),
    ('√24 + √6 =', '3√6', '√24 = 2√6 → 3√6'),
    ('√125 − √20 =', '3√5', '√125 = 5√5, √20 = 2√5 → 3√5'),
    ('√18 + √50 =', '8√2', '√18 = 3√2, √50 = 5√2 → 8√2'),
    ('√12 − √27 =', '−√3', '√12 = 2√3, √27 = 3√3 → −√3'),
  ];
  return data.map((d) => _Problem(d.$1, d.$2, d.$3)).toList();
}

List<_Problem> _irrationalMulProblems() {
  const data = [
    ('√2 × √8 =', '4', '√2 × √8 = √16 → 4'),
    ('√3 × √12 =', '6', '√3 × √12 = √36 → 6'),
    ('√5 × √20 =', '10', '√5 × √20 = √100 → 10'),
    ('√6 × √24 =', '12', '√6 × √24 = √144 → 12'),
    ('√2 × √18 =', '6', '√2 × √18 = √36 → 6'),
    ('√10 ÷ √2 =', '√5', '√10 ÷ √2 = √5'),
    ('√12 ÷ √3 =', '2', '√12 ÷ √3 = √4 → 2'),
    ('√50 ÷ √2 =', '5', '√50 ÷ √2 = √25 → 5'),
    ('√27 ÷ √3 =', '3', '√27 ÷ √3 = √9 → 3'),
    ('√8 × √2 =', '4', '√8 × √2 = √16 → 4'),
    ('√45 ÷ √5 =', '3', '√45 ÷ √5 = √9 → 3'),
    ('√72 ÷ √8 =', '3', '√72 ÷ √8 = √9 → 3'),
    ('√18 × √2 =', '6', '√18 × √2 = √36 → 6'),
    ('√32 ÷ √8 =', '2', '√32 ÷ √8 = √4 → 2'),
    ('√75 ÷ √3 =', '5', '√75 ÷ √3 = √25 → 5'),
    ('√54 ÷ √6 =', '3', '√54 ÷ √6 = √9 → 3'),
    ('√20 × √5 =', '10', '√20 × √5 = √100 → 10'),
    ('√48 ÷ √3 =', '4', '√48 ÷ √3 = √16 → 4'),
    ('√98 ÷ √2 =', '7', '√98 ÷ √2 = √49 → 7'),
    ('√63 ÷ √7 =', '3', '√63 ÷ √7 = √9 → 3'),
  ];
  return data.map((d) => _Problem(d.$1, d.$2, d.$3)).toList();
}

String _powExpr(int base, int exp) => '$base^$exp';

String _evalPow(int base, int exp) {
  var r = 1;
  for (var i = 0; i < exp; i++) {
    r *= base;
  }
  return '$r';
}

List<_Problem> _genExpSum(int count, {required bool withCoeff, required bool rationalCoeff}) {
  final seen = <String>{};
  final out = <_Problem>[];
  const bases = [2, 3, 5];

  while (out.length < count) {
    final base = bases[_rng.nextInt(bases.length)];
    final termCount = 2 + _rng.nextInt(withCoeff ? 2 : 3);
    final exps = List.generate(termCount, (_) => 1 + _rng.nextInt(8));

    if (!withCoeff) {
      final parts = exps.map((e) => _powExpr(base, e)).toList();
      final sumExp = exps.reduce((a, b) => a + b);
      final q = '${parts.join(' × ')} =';
      if (seen.contains(q)) continue;
      seen.add(q);
      final ans = _powExpr(base, sumExp);
      final expl = '${parts.join(' × ')} → $ans';
      out.add(_Problem(q, ans, expl));
      continue;
    }

    if (rationalCoeff) {
      final num = _rng.nextInt(3) + 1;
      final den = _rng.nextInt(3) + 2;
      final e1 = 1 + _rng.nextInt(4);
      final e2 = 1 + _rng.nextInt(4);
      final q = '($num/$den)^$e1 × ($num/$den)^$e2 =';
      if (seen.contains(q)) continue;
      seen.add(q);
      final sumExp = e1 + e2;
      final ansNum = pow(num, sumExp).toInt();
      final ansDen = pow(den, sumExp).toInt();
      final ans = _frac(ansNum, ansDen);
      out.add(_Problem(q, ans, '밑이 같으므로 지수 합 → $ans'));
      continue;
    }

    final coeff = _rng.nextInt(4) + 2;
    final e1 = 1 + _rng.nextInt(5);
    final e2 = 1 + _rng.nextInt(5);
    final sameBase = _rng.nextBool();
    if (sameBase) {
      final q = '$coeff × ${_powExpr(base, e1)} × ${_powExpr(base, e2)} =';
      if (seen.contains(q)) continue;
      seen.add(q);
      final sumExp = e1 + e2;
      final ans = '${coeff * pow(base, sumExp).toInt()}';
      out.add(_Problem(q, ans, '$coeff × ${_powExpr(base, sumExp)} → $ans'));
    } else {
      final b2 = bases.where((b) => b != base).elementAt(_rng.nextInt(2));
      final q = '$coeff × ${_powExpr(base, e1)} × ${_powExpr(b2, e2)} =';
      if (seen.contains(q)) continue;
      seen.add(q);
      final ans = '${coeff * pow(base, e1).toInt() * pow(b2, e2).toInt()}';
      out.add(_Problem(q, ans, '각 거듭제곱 계산 → $ans'));
    }
  }
  return out;
}

List<_Problem> _genExpProduct(int count, {required bool withCoeff}) {
  final seen = <String>{};
  final out = <_Problem>[];
  const bases = [2, 3, 5];

  while (out.length < count) {
    final base = bases[_rng.nextInt(bases.length)];
    final inner = 2 + _rng.nextInt(4);
    final outer = 2 + _rng.nextInt(3);

    if (!withCoeff) {
      final q = '(${_powExpr(base, inner)})^$outer =';
      if (seen.contains(q)) continue;
      seen.add(q);
      final prodExp = inner * outer;
      final ans = _evalPow(base, prodExp);
      out.add(_Problem(q, ans, '지수 곱 $inner × $outer = $prodExp → $ans'));
      continue;
    }

    final coeff = _rng.nextInt(3) + 2;
    final q = '$coeff × (${_powExpr(base, inner)})^$outer =';
    if (seen.contains(q)) continue;
    seen.add(q);
    final prodExp = inner * outer;
    final val = coeff * pow(base, prodExp).toInt();
    out.add(_Problem(q, '$val', '$coeff × ${_powExpr(base, prodExp)} → $val'));
  }
  return out;
}
