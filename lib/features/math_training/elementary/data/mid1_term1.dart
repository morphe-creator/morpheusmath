/// 중1 1학기 — 소인수분해, 정수와 유리수 (「중등 수학학습소」 중1 과정, grade 7).
///
/// 개념 화면은 개념 원고(docs/elementary_concepts/m1-*.md)에서 읽고,
/// 연습 단계만 여기서 만든다. 진행 기록은 `elem_course_v1` 에 `중1-…` ID로 쌓이므로
/// 초등 키와 겹치지 않고, 기존 중등 연산학습소의 M-* 레벨 기록과도 따로 간다.
/// 각 트리의 legacy 는 기존 연산학습소 레벨로 이어 주는 연결이다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

// ───────────────────────── 도구 ─────────────────────────

/// 화면용 수: 음수는 −(U+2212)를 쓴다. (중1 파일들이 같이 쓴다)
String midMn(int v) => v < 0 ? '−${-v}' : '$v';

/// 괄호 붙인 부호 수: (+3), (−2).
String midSg(int v) => v < 0 ? '(−${-v})' : '(+$v)';

/// 음수 답이 있는 문항(숫자판에 − 키가 나온다).
ElemProblem intQ(String prompt, int answer, String explanation,
        {ElemFigure? figure}) =>
    ElemProblem(
        prompt: prompt,
        answer: '$answer',
        explanation: explanation,
        figure: figure,
        signed: true);

bool _isPrime(int n) {
  if (n < 2) return false;
  for (var k = 2; k * k <= n; k++) {
    if (n % k == 0) return false;
  }
  return true;
}

int _nextPrime(int n) {
  var k = n + 1;
  while (!_isPrime(k)) {
    k++;
  }
  return k;
}

/// 소인수를 지수와 함께: [(2, 3), (3, 2)]
List<(int, int)> _factors(int n) {
  final out = <(int, int)>[];
  var m = n;
  for (var p = 2; p * p <= m; p++) {
    var e = 0;
    while (m % p == 0) {
      m ~/= p;
      e++;
    }
    if (e > 0) out.add((p, e));
  }
  if (m > 1) out.add((m, 1));
  return out;
}

String _pw(int p, int e) => e == 1 ? '$p' : '$p^$e';

/// 소인수분해 표기: `2^3 × 3^2` (거듭제곱은 화면에서 위첨자로 그려진다).
String _fac(int n) => [for (final (p, e) in _factors(n)) _pw(p, e)].join(' × ');

int midPow(int a, int n) {
  var v = 1;
  for (var k = 0; k < n; k++) {
    v *= a;
  }
  return v;
}

int midSign(Random r) => r.nextBool() ? 1 : -1;

/// 서로 다른 정수 4~5개를 배열하거나 n번째로 큰 수를 찾는 대소 비교 문항.
ElemProblem _integerOrderOrRank(Random r) {
  final values = <int>{};
  while (values.length < (r.nextBool() ? 4 : 5)) {
    values.add(rnd(r, -15, 15));
  }
  final listed = values.toList()..shuffle(r);
  final sorted = [...listed]..sort();
  if (r.nextBool()) {
    final ascending = r.nextBool();
    final ordered = ascending ? sorted : sorted.reversed.toList();
    final answer = ordered.map(midMn).join(' → ');
    final wrongs = <String>{};
    while (wrongs.length < 3) {
      final candidate = [...listed]..shuffle(r);
      final text = candidate.map(midMn).join(' → ');
      if (text != answer) wrongs.add(text);
    }
    final choices = [answer, ...wrongs]..shuffle(r);
    return ElemProblem(
      prompt: '다음 수를 ${ascending ? '작은' : '큰'} 수부터 차례대로 나열한 것은?\n${listed.map(midMn).join(', ')}',
      answer: answer,
      choices: choices,
      explanation: '수직선에서 오른쪽에 있을수록 커요. ${ordered.map(midMn).join(ascending ? ' < ' : ' > ')}',
    );
  }
  final descending = sorted.reversed.toList();
  final rank = r.nextBool() ? 2 : 3;
  final answer = midMn(descending[rank - 1]);
  final choices = listed.map(midMn).toList()..shuffle(r);
  return ElemProblem(
    prompt: '${listed.map(midMn).join(', ')} 중에서 $rank번째로 큰 수는?',
    answer: answer,
    choices: choices,
    explanation: '큰 수부터 ${descending.map(midMn).join(' > ')}이므로 $rank번째 수는 $answer입니다.',
  );
}


/// 기약분수 (분모는 양수).
(int, int) midSimp(int n, int d) {
  if (d == 0) throw ArgumentError('zero denominator');
  final g = gcdInt(n.abs(), d.abs());
  var nn = n ~/ g, dd = d ~/ g;
  if (dd < 0) {
    nn = -nn;
    dd = -dd;
  }
  return (nn, dd);
}

/// 화면용 분수: {2/3}, −{2/3}, −5.
String midFr(int n, int d) {
  final (a, b) = midSimp(n, d);
  if (b == 1) return midMn(a);
  return a < 0 ? '−{${-a}/$b}' : '{$a/$b}';
}

/// 곱·나누기에 쓰는 항: (+2), (−{2/3}).
String midFrF(int n, int d) {
  final (a, b) = midSimp(n, d);
  if (b == 1) return midSg(a);
  return a < 0 ? '(−{${-a}/$b})' : '{$a/$b}';
}

/// 정답 문자열(기약, ASCII -). 정수가 되면 분수 칸을 쓰지 않는다.
String midFrAns(int n, int d) {
  final (a, b) = midSimp(n, d);
  if (b == 1) return '$a';
  return a < 0 ? '-${-a}/$b' : '$a/$b';
}

ElemProblem frQ(String prompt, int n, int d, String explanation, {ElemFigure? figure}) =>
    ElemProblem(prompt: prompt, answer: midFrAns(n, d), explanation: explanation, figure: figure, signed: true);

/// 기약 분수. signed면 부호를 무작위로.
(int, int) midRndFr(Random r, {int max = 9, bool signed = true, bool allowInt = false}) {
  for (var t = 0; t < 40; t++) {
    var n = rnd(r, 1, max), d = rnd(r, 2, max + 2);
    if (!allowInt && n % d == 0) continue;
    if (signed && r.nextBool()) n = -n;
    final s = midSimp(n, d);
    if (allowInt || s.$2 != 1) return s;
  }
  return signed && r.nextBool() ? (-2, 3) : (2, 3);
}


String _compNote(int c) {
  final f = _factors(c).first.$1;
  return '$c = $f × ${c ~/ f}';
}

/// 서로소인 두 수 p < q (2~7 / 3~9).
(int, int) _coprime(Random r, {int lo = 2, int hi = 7}) {
  final p = rnd(r, lo, hi);
  var q = p + rnd(r, 1, 4);
  while (gcdInt(p, q) != 1) {
    q++;
  }
  return (p, q);
}

// ───────────────────────── 1. 소인수분해 ─────────────────────────

const _primesPool = [11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97];
const _compositesPool = [9, 15, 21, 25, 27, 33, 35, 39, 45, 49, 51, 55, 57, 63, 65, 69, 77, 85, 87, 91, 93, 95];

final ElemTree _m1Prime1 = manuscriptTree(
  id: '중1-소인-01',
  title: '소수와 합성수',
  codes: const ['9수01-01'],
  summary: '약수가 1과 자기 자신뿐인 수가 소수, 약수가 3개 이상인 수가 합성수예요. 1은 둘 다 아니에요.',
  legacy: const ['M-DIVM-01', 'M-DIVM-03', 'M-DIVM-04'],
  stages: [
    stage('중1-소인-01', 'compute', _c, '소수와 합성수 가리기', 10, 'M1-PRI-01-C', (r, i) {
      if (i % 5 == 3 || i % 5 == 4) return elemDivisibilityPractice(r, i, middle: true);
      if (i % 5 == 0) {
        final p = _primesPool[r.nextInt(_primesPool.length)];
        final a = _compositesPool[r.nextInt(_compositesPool.length)];
        var b = _compositesPool[r.nextInt(_compositesPool.length)];
        while (b == a) {
          b = _compositesPool[r.nextInt(_compositesPool.length)];
        }
        return midChoiceQ(r, '다음 중 소수인 것은?', '$p', ['$a', '$b'],
            '$p의 약수는 1과 $p뿐이에요. ${_compNote(a)}, ${_compNote(b)}처럼 다른 약수가 있으면 합성수예요.');
      }
      if (i % 5 == 1) {
        final lo = rnd(r, 2, 30), hi = lo + rnd(r, 10, 20);
        final ps = [for (var k = lo; k <= hi; k++) if (_isPrime(k)) k];
        return numQ('$lo부터 $hi까지의 수 중 소수는 모두 몇 개일까요?', ps.length, '소수: ${ps.join(', ')}');
      }
      final n = rnd(r, 10, 90);
      final p = _nextPrime(n);
      return numQ('$n보다 큰 수 중 가장 작은 소수는?', p, '$p의 약수는 1과 $p뿐이에요. $n보다 크고 $p보다 작은 수는 모두 합성수예요.');
    }),
  ],
);

final ElemTree _m1Prime2 = manuscriptTree(
  id: '중1-소인-02',
  title: '거듭제곱과 소인수분해',
  codes: const ['9수01-01'],
  summary: '자연수를 소수만의 곱으로 나타내는 것이 소인수분해예요. 같은 수는 거듭제곱으로 묶어요.',
  legacy: const ['M-DIVM-02', 'M-DIVM-05', 'M-DIVM-08'],
  stages: [
    stage('중1-소인-02', 'compute', _c, '거듭제곱 · 소인수분해', 12, 'M1-PRI-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          final a = rnd(r, 2, 5);
          final n = a == 2 ? rnd(r, 2, 6) : (a == 3 ? rnd(r, 2, 4) : rnd(r, 2, 3));
          final v = midPow(a, n);
          return numQ('$a^$n의 값은?', v, '$a를 $n번 곱해요: ${List.filled(n, a).join(' × ')} = $v');
        case 1:
          final a = rnd(r, 1, 4), b = rnd(r, 1, 3);
          final n = midPow(2, a) * midPow(3, b);
          return numQ('$n = 2^{□} × 3^$b에서 □에 알맞은 수는?', a, '$n = ${_fac(n)}');
        case 2:
          final ps = [2, 3, 5, 7]..shuffle(r);
          final k = rnd(r, 2, 3);
          var n = 1;
          for (final p in ps.take(k)) {
            n *= midPow(p, rnd(r, 1, 2));
          }
          return numQ('$n의 소인수는 모두 몇 개일까요?', k, '$n = ${_fac(n)}이라서 소인수는 서로 다른 소수 $k개예요.');
        default:
          final a = rnd(r, 1, 4), b = rnd(r, 1, 3);
          final n = midPow(2, a) * midPow(3, b);
          return midChoiceQ(r, '$n을 소인수분해한 것은?', _fac(n),
              ['${_pw(2, a + 1)} × ${_pw(3, b)}', '${_pw(2, a)} × ${_pw(3, b + 1)}'], '$n = ${_fac(n)}');
      }
    }),
  ],
);

final ElemTree _m1Prime3 = manuscriptTree(
  id: '중1-소인-03',
  title: '약수의 개수와 최대공약수·최소공배수',
  codes: const ['9수01-02'],
  summary: '소인수분해에서 약수의 개수는 (지수 + 1)의 곱, 최대공약수는 작은 지수, 최소공배수는 큰 지수로 구해요.',
  legacy: const ['M-DIVM-11', 'M-DIVM-12', 'M-DIVM-13', 'M-DIVM-14', 'M-DIVM-15', 'M-DIVM-06', 'M-DIVM-16', 'M-DIVM-17', 'M-DIVM-19', 'M-DIVM-20', 'M-DIVM-21', 'M-DIVM-22', 'M-DIVM-23', 'M-DIVM-24', 'M-DIVM-25', 'M-DIVM-26', 'M-DIVM-27', 'M-DIVM-29'],
  stages: [
    stage('중1-소인-03', 'compute', _c, '약수의 개수 · 최대공약수 · 최소공배수', 14, 'M1-PRI-03-C', (r, i) {
      if (i % 3 == 0) {
        final ps = [2, 3, 5, 7]..shuffle(r);
        final p = min(ps[0], ps[1]), q = max(ps[0], ps[1]);
        final a = rnd(r, 1, 3), b = rnd(r, 1, 2);
        return numQ('${_pw(p, a)} × ${_pw(q, b)}의 약수는 모두 몇 개일까요?', (a + 1) * (b + 1),
            '($a + 1) × ($b + 1) = ${(a + 1) * (b + 1)}');
      }
      int build(List<int> e) => midPow(2, e[0]) * midPow(3, e[1]) * midPow(5, e[2]);
      while (true) {
        final ea = [rnd(r, 0, 3), rnd(r, 0, 2), rnd(r, 0, 1)];
        final eb = [rnd(r, 0, 3), rnd(r, 0, 2), rnd(r, 0, 1)];
        final x = build(ea), y = build(eb);
        if (x < 12 || y < 12 || x == y || x > 360 || y > 360) continue;
        final g = gcdInt(x, y);
        if (i % 3 == 1) {
          if (g == 1 || g == x || g == y) continue;
          return numQ('${waGwa(x)} $y의 최대공약수는?', g,
              '$x = ${_fac(x)}, $y = ${_fac(y)}. 공통인 소인수를 작은 지수로 곱하면 ${_fac(g)} = $g');
        }
        final l = lcmInt(x, y);
        if (l == x || l == y || l > 720) continue;
        return numQ('${waGwa(x)} $y의 최소공배수는?', l,
            '$x = ${_fac(x)}, $y = ${_fac(y)}. 모든 소인수를 큰 지수로 곱하면 ${_fac(l)} = $l');
      }
    }),
    ...upperWordStages('중1-소인-03', 'M1-PRI-03', (r, i) {
      if (i % 2 == 0) {
        final g = rnd(r, 3, 9);
        final (p, q) = _coprime(r, lo: 2, hi: 6);
        final a = g * p, b = g * q;
        return WordSpec(
          prompt: '가로 $a cm, 세로 $b cm인 직사각형 종이를 크기가 같은 가장 큰 정사각형으로 남김없이 자르려고 해요. 정사각형의 한 변은 몇 cm일까요?',
          answer: '$g',
          explanation: '${waGwa(a)} $b의 최대공약수는 $g',
          expr: '${waGwa(a)} $b의 최대공약수',
          wrongExprs: ['${waGwa(a)} $b의 최소공배수', '$a + $b', '$b − $a'],
          hint: '두 길이를 모두 나누어떨어지게 하는 가장 큰 수예요.',
        );
      }
      final a = rnd(r, 4, 9), b = a + rnd(r, 1, 5);
      final l = lcmInt(a, b);
      return WordSpec(
        prompt: '버스 두 대가 오전 9시에 함께 출발했어요. 한 대는 $a분마다, 다른 한 대는 $b분마다 출발해요. 처음으로 다시 함께 출발하는 것은 몇 분 뒤일까요?',
        answer: '$l',
        explanation: '${waGwa(a)} $b의 최소공배수는 $l',
        expr: '${waGwa(a)} $b의 최소공배수',
        wrongExprs: ['${waGwa(a)} $b의 최대공약수', '$a + $b', '$b − $a'],
        hint: '두 수의 공배수 중 가장 작은 수예요.',
      );
    }),
  ],
);

final ElemTree _m1PrimeApplied = appliedTree(
  id: '중1-소인-응용',
  title: '소인수분해 응용·심화',
  codes: const ['9수01-01', '9수01-02'],
  summary: '소인수분해를 거꾸로 읽고, 최대공약수·최소공배수 사이의 관계로 빠진 수를 찾아요.',
  legacy: const ['M-DIVM-07', 'M-DIVM-09', 'M-DIVM-18', 'M-DIVM-28'],
  remember: '소인수분해는 소수만의 곱, 같은 수는 거듭제곱으로',
  core: '두 수의 곱 = 최대공약수 × 최소공배수',
  typePrefix: 'M1-PRIX',
  titles: const ['□ 안의 수', '거꾸로 읽기', '소수의 합', '최대공약수·최소공배수 관계', '시간 단축 도전'],
  blank: (r, i) {
    final m = const [5, 7, 11, 13, 17][r.nextInt(5)];
    final base = r.nextBool() ? 2 : 3;
    final a = rnd(r, 1, base == 2 ? 4 : 3);
    final n = midPow(base, a) * m;
    return numQ('$n = $base^$a × □에서 □에 알맞은 수는?', m, '$n ÷ ${midPow(base, a)} = $m');
  },
  reverse: (r, i) {
    while (true) {
      final ps = ([2, 3, 5, 7]..shuffle(r)).take(3).toList()..sort();
      final a = rnd(r, 1, 3), b = rnd(r, 1, 2), c = rnd(r, 1, 2);
      final n = midPow(ps[0], a) * midPow(ps[1], b) * midPow(ps[2], c);
      if (n > 999) continue;
      final form = '${_pw(ps[0], a)} × ${_pw(ps[1], b)} × ${_pw(ps[2], c)}';
      return numQ('소인수분해하면 $form인 수는?', n, '$form = $n');
    }
  },
  mix: (r, i) {
    if (i.isOdd) return elemDivisibilityPractice(r, i, middle: true);
    final n = rnd(r, 10, 40);
    final ps = [for (var k = 2; k <= n; k++) if (_isPrime(k)) k];
    return numQ('$n 이하의 소수를 모두 더하면 얼마일까요?', ps.fold(0, (s, v) => s + v), ps.join(' + '));
  },
  twoStep: (r, i) {
    final g = rnd(r, 2, 6);
    final (p, q) = _coprime(r);
    final a = g * p, b = g * q, l = g * p * q;
    return numQ('두 자연수의 최대공약수는 $g, 최소공배수는 $l이에요. 한 수가 $a일 때 다른 수는?', b,
        '두 수의 곱 = $g × $l, 다른 수 = $g × $l ÷ $a = $b');
  },
  speed: (r, i) {
    if (i.isOdd) {
      final n = rnd(r, 10, 50);
      final p = [for (var k = 2; k <= n; k++) if (_isPrime(k)) k].last;
      return numQ('$n 이하의 소수 중 가장 큰 수는?', p, '$p의 약수는 1과 $p뿐이고, $p보다 크고 $n 이하인 수는 모두 합성수예요.');
    }
    final base = const [2, 3, 4, 5, 6, 7, 10][r.nextInt(7)];
    final n = switch (base) { 2 => rnd(r, 2, 8), 3 => rnd(r, 2, 5), 4 || 5 => rnd(r, 2, 4), 10 => rnd(r, 2, 4), _ => rnd(r, 2, 3) };
    return numQ('$base^$n의 값은?', midPow(base, n), '$base를 $n번 곱해요.');
  },
  speedSeconds: 6,
);

final ElemUnit unitM1Prime = ElemUnit(
  id: 'm1-prime',
  grade: 7,
  term: 1,
  title: '소인수분해',
  achievementCodes: const ['9수01-01', '9수01-02'],
  trees: [_m1Prime1, _m1Prime2, _m1Prime3],
  applied: _m1PrimeApplied,
);

// ───────────────────────── 2. 정수와 유리수 ─────────────────────────

final ElemTree _m1Int1 = manuscriptTree(
  id: '중1-정유-01',
  title: '양수·음수와 수직선·절댓값',
  codes: const ['9수01-03', '9수01-04'],
  summary: '0을 기준으로 반대 방향의 수가 양수와 음수예요. 수직선에서는 오른쪽이 더 큰 수고, 절댓값은 0까지의 거리예요.',
  legacy: const ['M-INT-01', 'M-ABS-01'],
  stages: [
    stage('중1-정유-01', 'compute', _c, '절댓값 · 수의 크기', 10, 'M1-INT-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          final n = rnd(r, 1, 15) * midSign(r);
          return intQ('${midMn(n)}의 절댓값은?', n.abs(), '0과 ${midMn(n)} 사이의 거리는 ${n.abs()}칸이에요.');
        case 1:
          return _integerOrderOrRank(r);
        case 2:
          final a = rnd(r, -9, 9);
          var b = rnd(r, -9, 9);
          while (b == a) {
            b = rnd(r, -9, 9);
          }
          return intQ('수직선에서 ${midMn(a)}와 ${midMn(b)} 사이의 거리는?', (a - b).abs(), '${midMn(max(a, b))}에서 ${midMn(min(a, b))}까지 ${(a - b).abs()}칸이에요.');
        default:
          final n = rnd(r, 2, 6);
          return numQ('절댓값이 $n 이하인 정수는 모두 몇 개일까요?', 2 * n + 1, '−$n부터 $n까지 0을 포함해서 ${2 * n + 1}개예요.');
      }
    }),
  ],
);

final ElemTree _m1Int2 = manuscriptTree(
  id: '중1-정유-02',
  title: '정수와 유리수의 덧셈과 뺄셈',
  codes: const ['9수01-05'],
  summary: '덧셈은 수직선에서의 이동이고, 뺄셈은 반대 수를 더하는 거예요.',
  legacy: const ['M-ADD-01', 'M-ADD-02', 'M-ADD-03', 'M-ADD-04', 'M-SUB-01', 'M-SUB-02', 'M-SUB-03', 'M-SUB-04'],
  stages: [
    stage('중1-정유-02', 'compute', _c, '정수의 덧셈과 뺄셈', 12, 'M1-INT-02-C', (r, i) {
      int nz() => rnd(r, 1, 12) * midSign(r);
      switch (i % 3) {
        case 0:
          final a = nz(), b = nz();
          return intQ('${midSg(a)} + ${midSg(b)} = ?', a + b,
              a.sign == b.sign ? '부호가 같으니 절댓값을 더해요. ${midMn(a + b)}' : '부호가 다르니 절댓값의 차에, 큰 쪽의 부호를 붙여요. ${midMn(a + b)}');
        case 1:
          final a = nz(), b = nz();
          return intQ('${midSg(a)} − ${midSg(b)} = ?', a - b, '${midSg(a)} − ${midSg(b)} = ${midSg(a)} + ${midSg(-b)} = ${midMn(a - b)}');
        default:
          final a = rnd(r, 1, 9) * midSign(r), b = rnd(r, 1, 9) * midSign(r), c = rnd(r, 1, 9) * midSign(r);
          return intQ('${midMn(a)} + ${midSg(b)} − ${midSg(c)} = ?', a + b - c, '${midMn(a)} + ${midSg(b)} + ${midSg(-c)} = ${midMn(a + b - c)}');
      }
    }),
    ...upperWordStages('중1-정유-02', 'M1-INT-02', (r, i) {
      if (i % 2 == 0) {
        final lo = rnd(r, 2, 9), hi = rnd(r, 2, 9);
        return WordSpec(
          prompt: '어느 날 최저 기온은 영하 $lo도, 최고 기온은 영상 $hi도였어요. 일교차는 몇 도일까요?',
          answer: '${hi + lo}',
          explanation: '$hi − (−$lo) = ${hi + lo}',
          expr: '$hi − (−$lo)',
          wrongExprs: ['$hi + (−$lo)', '$hi − $lo', '−$lo − $hi'],
          hint: '낮은 온도에서 높은 온도까지 몇 도를 올라가야 하는지 생각해요.',
        );
      }
      final h = rnd(r, 2, 9) * 100, d = rnd(r, 2, 9) * 100;
      return WordSpec(
        prompt: '해발 $h m인 산 정상과 해저 $d m 지점이 있어요(해저는 −$d m). 두 곳의 높이 차는 몇 m일까요?',
        answer: '${h + d}',
        explanation: '$h − (−$d) = ${h + d}',
        expr: '$h − (−$d)',
        wrongExprs: ['$h + (−$d)', '$h − $d', '−$d − $h'],
        hint: '바다 아래 −$d m에서 산꼭대기까지의 거리예요.',
      );
    }),
  ],
);

final ElemTree _m1Int3 = manuscriptTree(
  id: '중1-정유-03',
  title: '정수와 유리수의 곱셈과 나눗셈',
  codes: const ['9수01-05'],
  summary: '부호가 같으면 +, 다르면 −. 나눗셈은 곱셈을 거꾸로 생각하고, 0으로는 나눌 수 없어요.',
  legacy: const ['M-MUL-01', 'M-MUL-02', 'M-MUL-03', 'M-MUL-04', 'M-DIV-01', 'M-DIV-02', 'M-DIV-03', 'M-DIV-04', 'M-EXP-01'],
  stages: [
    stage('중1-정유-03', 'compute', _c, '정수의 곱셈 · 나눗셈 · 거듭제곱', 12, 'M1-INT-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          final a = rnd(r, 2, 9) * midSign(r), b = rnd(r, 2, 9) * midSign(r);
          return intQ('${midSg(a)} × ${midSg(b)} = ?', a * b, a.sign == b.sign ? '부호가 같으니 +예요.' : '부호가 다르니 −예요.');
        case 1:
          final x = rnd(r, 2, 9) * midSign(r), y = rnd(r, 2, 9) * midSign(r);
          return intQ('${midSg(x * y)} ÷ ${midSg(y)} = ?', x, '${midMn(x)} × ${midSg(y)} = ${midMn(x * y)}이므로 답은 ${midMn(x)}이에요.');
        case 2:
          final a = rnd(r, 2, 3), n = rnd(r, 2, 4);
          if (r.nextBool()) {
            final v = midPow(-a, n);
            return intQ('(−$a)^$n의 값은?', v, '(−$a)를 $n번 곱해요. 음수를 $n번 곱하니 ${n.isEven ? '+' : '−'}예요.');
          }
          return intQ('−$a^$n의 값은?', -midPow(a, n), '$a^$n = ${midPow(a, n)}에 마이너스를 붙여요.');
        default:
          final k = rnd(r, 1, 3);
          final abs = [1, 2, 3, 4]..shuffle(r);
          final signs = [for (var j = 0; j < 4; j++) j < k ? -1 : 1]..shuffle(r);
          final terms = [for (var j = 0; j < 4; j++) midSg(abs[j] * signs[j])].join(' × ');
          return choiceQ(r, '$terms의 값의 부호는?', k.isEven ? '양수' : '음수', [k.isEven ? '음수' : '양수'],
              '음수가 $k개라서 ${k.isEven ? '+' : '−'}예요.', count: 2);
      }
    }),
  ],
);

final ElemTree _m1IntApplied = appliedTree(
  id: '중1-정유-응용',
  title: '정수와 유리수 응용·심화',
  codes: const ['9수01-05'],
  summary: '유리수의 곱셈·나눗셈 빈칸을 거꾸로 찾고, 분수와 소수가 섞인 식을 차례로 계산해요.',
  legacy: const ['M-MUL-04', 'M-ADD-04', 'M-MUL-06', 'M-DIV-06'],
  remember: '나눗셈은 역수를 곱한다. 곱셈을 덧셈보다 먼저 한다',
  core: '분모가 다르면 통분하고, 부호는 정수와 같은 규칙으로',
  typePrefix: 'M1-INTX',
  titles: const ['□ 안의 수', '거꾸로 생각하기', '곱하고 더하기', '혼합 계산', '시간 단축 도전'],
  blank: (r, i) {
    final (a, b) = midRndFr(r, max: 6);
    final (x, y) = midRndFr(r, max: 6);
    return frQ('${midFrF(a, b)} × □ = ${midFr(a * x, b * y)}에서 □에 알맞은 수는? (기약분수)', x, y,
        '${midFr(a * x, b * y)} ÷ ${midFr(a, b)} = ${midFr(x, y)}');
  },
  reverse: (r, i) {
    final (q, d) = midRndFr(r, max: 6);
    final (b, e) = midRndFr(r, max: 6);
    return frQ('□ ÷ ${midFrF(b, e)} = ${midFr(q, d)}에서 □에 알맞은 수는? (기약분수)', q * b, d * e,
        '${midFr(q, d)} × ${midFr(b, e)} = ${midFr(q * b, d * e)}');
  },
  mix: (r, i) {
    if (i.isEven) {
      final (a, b) = midRndFr(r, max: 5);
      final (c, d) = midRndFr(r, max: 5);
      final (e, f) = midRndFr(r, max: 5);
      return frQ('${midFrF(a, b)} × ${midFrF(c, d)} + ${midFrF(e, f)} = ? (기약분수)', a * c * f + e * b * d, b * d * f,
          '곱셈을 먼저: ${midFr(a * c, b * d)} + ${midFr(e, f)} = ${midFr(a * c * f + e * b * d, b * d * f)}');
    }
    final at = [2, 4, 5, 8, 10][r.nextInt(5)] * midSign(r);
    final bt = [2, 4, 5, 10][r.nextInt(4)] * midSign(r);
    final ct = [2, 5, 10, 15][r.nextInt(4)] * midSign(r);
    String dec(int t) => (t / 10).toString();
    final prod = at * bt;
    final sum = prod + ct * 10;
    return ElemProblem(
        prompt: '${dec(at)} × ${dec(bt)} + ${dec(ct)} = ?',
        answer: elemDec(sum / 100),
        explanation: '곱셈을 먼저: ${elemDec(prod / 100)} + ${dec(ct)} = ${elemDec(sum / 100)}',
        signed: true);
  },
  twoStep: (r, i) {
    final (p, d1) = midRndFr(r, max: 6);
    final (q, d2) = midRndFr(r, max: 6, signed: false);
    final (s, d3) = midRndFr(r, max: 6);
    final mulN = q * s, mulD = d2 * d3;
    final add = r.nextBool();
    final nn = add ? p * mulD + mulN * d1 : p * mulD - mulN * d1;
    final dd = d1 * mulD;
    final op = add ? '+' : '−';
    return frQ('${midFr(p, d1)} $op ${midFr(q, d2)} × ${midFrF(s, d3)} = ? (기약분수)', nn, dd,
        '곱셈을 먼저: ${midFr(mulN, mulD)}, 그다음 ${midFr(p, d1)} $op ${midFr(mulN, mulD)} = ${midFr(nn, dd)}');
  },
  speed: (r, i) {
    final (a, b) = midRndFr(r, max: 6);
    final (c, d) = midRndFr(r, max: 6);
    return frQ('${midFrF(a, b)} × ${midFrF(c, d)} = ? (기약분수)', a * c, b * d,
        '${midFr(a, b)} × ${midFr(c, d)} = ${midFr(a * c, b * d)}');
  },
  speedSeconds: 6,
);


final ElemTree _m1Int4 = manuscriptTree(
  id: '중1-정유-04',
  title: '역수와 유리수의 사칙계산',
  codes: const ['9수01-05'],
  summary: '역수를 곱하면 1, 나눗셈은 역수를 곱하는 것과 같아요. 분모가 다르면 통분하고, 혼합 계산은 곱셈·나눗셈을 먼저 해요.',
  legacy: const ['M-ADD-05', 'M-ADD-06', 'M-SUB-05', 'M-SUB-06', 'M-MUL-05', 'M-MUL-06', 'M-DIV-05', 'M-DIV-06'],
  stages: [
    stage('중1-정유-04', 'compute', _c, '역수 · 유리수 사칙 · 혼합계산', 14, 'M1-INT-04-C', (r, i) {
      switch (i % 5) {
        case 0:
          // 역수
          if (r.nextBool()) {
            final a = rnd(r, 2, 12) * midSign(r);
            return frQ('$a의 역수는? (기약분수)', 1, a, '$a × ${midFr(1, a)} = 1');
          }
          final (n, d) = midRndFr(r);
          return frQ('${midFr(n, d)}의 역수는? (기약분수)', d, n, '${midFr(n, d)} × ${midFr(d, n)} = 1');
        case 1:
          // 덧셈·뺄셈
          final (a, b) = midRndFr(r);
          final (c, e) = midRndFr(r);
          final add = r.nextBool();
          final nn = add ? a * e + c * b : a * e - c * b;
          final dd = b * e;
          final op = add ? '+' : '−';
          return frQ('${midFr(a, b)} $op ${midFrF(c, e)} = ? (기약분수)', nn, dd,
              '통분하면 분모는 $dd. ${midFr(a, b)} $op ${midFr(c, e)} = ${midFr(nn, dd)}');
        case 2:
          // 곱셈
          final (a, b) = midRndFr(r);
          final (c, e) = midRndFr(r);
          return frQ('${midFrF(a, b)} × ${midFrF(c, e)} = ? (기약분수)', a * c, b * e,
              '${midFr(a, b)} × ${midFr(c, e)} = ${midFr(a * c, b * e)}');
        case 3:
          // 나눗셈
          final (a, b) = midRndFr(r);
          final (c, e) = midRndFr(r);
          return frQ('${midFrF(a, b)} ÷ ${midFrF(c, e)} = ? (기약분수)', a * e, b * c,
              '나누는 수의 역수를 곱해요. ${midFr(a, b)} × ${midFr(e, c)} = ${midFr(a * e, b * c)}');
        default:
          // 혼합: p + q × s  또는  p − q × s
          final (p, d1) = midRndFr(r, max: 6);
          final (q, d2) = midRndFr(r, max: 6, signed: false);
          final (s, d3) = midRndFr(r, max: 6);
          final mulN = q * s, mulD = d2 * d3;
          final add = r.nextBool();
          final nn = add ? p * mulD + mulN * d1 : p * mulD - mulN * d1;
          final dd = d1 * mulD;
          final op = add ? '+' : '−';
          return frQ('${midFr(p, d1)} $op ${midFr(q, d2)} × ${midFrF(s, d3)} = ? (기약분수)', nn, dd,
              '곱셈을 먼저: ${midFr(q, d2)} × ${midFr(s, d3)} = ${midFr(mulN, mulD)}, 그다음 ${midFr(p, d1)} $op ${midFr(mulN, mulD)} = ${midFr(nn, dd)}');
      }
    }),
  ],
);
final ElemUnit unitM1Integer = ElemUnit(
  id: 'm1-integer',
  grade: 7,
  term: 1,
  title: '정수와 유리수',
  achievementCodes: const ['9수01-03', '9수01-04', '9수01-05'],
  trees: [_m1Int1, _m1Int2, _m1Int3, _m1Int4],
  applied: _m1IntApplied,
);
