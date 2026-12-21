/// 중3 1학기 — 다항식의 곱셈과 인수분해(곱셈 공식, 곱셈 공식의 활용, 인수분해 공식) (중3 과정 grade 9).
///
/// 개념 화면은 docs/elementary_concepts/m3-factor.md 에서 읽고 연습 단계만 여기서 만든다.
/// 2022 개정 [9수02-19]. 다루는 꼴은 성취기준 해설의 m(a + b), (a ± b)^{2}, (a + b)(a − b), (x + a)(x + b), (ax + b)(cx + d) 뿐이다
/// (세제곱 공식 · 근과 계수의 관계를 쓰는 M-POLY-20 은 잇지 않는다).
/// 응용에는 중3 근호 단원에서 미룬 「분모가 √{a} ± √{b} 꼴인 분모의 유리화(켤레 곱하기)」를 넣는다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_poly_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _c = ElemStageKind.compute;

/// 0이 아닌 정수(절댓값 lo~hi, 부호 임의).
int _nz(Random r, int lo, int hi) => (r.nextBool() ? 1 : -1) * rnd(r, lo, hi);

/// k(ax+b)(cx+d) 후보들 중 펼친 식이 정답과 다른 것만, 글이 겹치지 않게.
List<String> _facWrong(Random r, List<int> want, List<(int, (int, int), (int, int))> cands) {
  final out = <String>{};
  for (final (k, p, q) in cands) {
    if (p.$1 == 0 || q.$1 == 0) continue;
    final c = facCoef(k, p, q);
    if (c[0] == want[0] && c[1] == want[1] && c[2] == want[2]) continue;
    out.add(fac(k, p, q));
  }
  return out.toList()..shuffle(r);
}

/// 계수 후보 [a, b, c] 중 정답과 다른 이차식만.
List<String> _quadWrong(Random r, List<int> want, List<List<int>> cands, [String v = 'x']) {
  final out = <String>{};
  for (final c in cands) {
    if (c[0] == want[0] && c[1] == want[1] && c[2] == want[2]) continue;
    out.add(quadOf(c, v));
  }
  return out.toList()..shuffle(r);
}

// ───────────────────────── 01 곱셈 공식 ─────────────────────────

final ElemTree _m3Fac1 = manuscriptTree(
  id: '중3-인수분해-01',
  title: '곱셈 공식',
  codes: const ['9수02-19'],
  summary: '(a + b)^{2} = a^{2} + 2ab + b^{2}, (a − b)^{2} = a^{2} − 2ab + b^{2}, (a + b)(a − b) = a^{2} − b^{2}이에요. '
      '(x + a)(x + b) = x^{2} + (a + b)x + ab, (ax + b)(cx + d) = acx^{2} + (ad + bc)x + bd예요. 모두 분배법칙으로 펼친 결과를 공식으로 정리한 거예요.',
  legacy: const ['M-POLY-12', 'M-POLY-18'],
  stages: [
    stage('중3-인수분해-01', 'compute', _c, '완전제곱 · 합차 공식', 18, 'M3-FAC-01-C', (r, i) {
      switch (i % 4) {
        case 0:
          final a = _nz(r, 1, 12);
          final e = sqL(1, a);
          return numQ('${eul(e)} 전개하여 x^{2} + □x + ${a * a}로 나타낼 때, □ 안에 알맞은 수는?', 2 * a,
              '(x + a)^{2} = x^{2} + 2ax + a^{2}에서 a = ${sgn(a)}이니까 □ = 2 × ${pn(a)} = ${sgn(2 * a)}');
        case 1:
          final a = rnd(r, 1, 6), b = rnd(r, 1, 12);
          final ans = quad(a * a, 0, -b * b);
          final e = '${pl(a, b)}${pl(a, -b)}';
          return midChoiceQ(r, '${eul(e)} 전개하면?', ans,
              _quadWrong(r, [a * a, 0, -b * b], [
                [a * a, 0, b * b],
                [a * a, -2 * a * b, -b * b],
                [a, 0, -b],
                [a * a, 2 * a * b, -b * b],
              ]),
              '(a + b)(a − b) = a^{2} − b^{2}이니까 ${a == 1 ? 'x' : '(${a}x)'}^{2} − $b^{2} = $ans');
        case 2:
          final a = rnd(r, 2, 5), b = _nz(r, 1, 9);
          final want = [a * a, 2 * a * b, b * b];
          final ans = quadOf(want);
          return midChoiceQ(r, '${eul(sqL(a, b))} 전개하면?', ans,
              _quadWrong(r, want, [
                [a * a, 0, b * b],
                [a * a, a * b, b * b],
                [a, 2 * a * b, b * b],
                [a * a, -2 * a * b, b * b],
              ]),
              '(${lin(a, 0)})^{2} + 2 × ${lin(a, 0)} × ${pn(b)} + ${pn(b)}^{2} = $ans');
        default:
          final a = rnd(r, 1, 5), b = rnd(r, 1, 5);
          final ans = terms([(a * a, 'x^{2}'), (-b * b, 'y^{2}')]);
          final e = '(${terms([(a, 'x'), (b, 'y')])})(${terms([(a, 'x'), (-b, 'y')])})';
          final ws = <String>{
            terms([(a * a, 'x^{2}'), (b * b, 'y^{2}')]),
            terms([(a * a, 'x^{2}'), (-2 * a * b, 'xy'), (-b * b, 'y^{2}')]),
            terms([(a, 'x^{2}'), (-b, 'y^{2}')]),
          }..remove(ans);
          return midChoiceQ(r, '${eul(e)} 전개하면?', ans, ws.toList()..shuffle(r),
              '(a + b)(a − b) = a^{2} − b^{2}이니까 ${a == 1 ? 'x' : '(${a}x)'}^{2} − ${b == 1 ? 'y' : '(${b}y)'}^{2} = $ans');
      }
    }),
    stage('중3-인수분해-01', 'compute2', _c, '일차식의 곱 전개', 20, 'M3-FAC-01-C2', (r, i) {
      switch (i % 4) {
        case 0:
          var a = _nz(r, 1, 9), b = _nz(r, 1, 9);
          if (a == -b) b = b > 0 ? b + 1 : b - 1;
          return numQ('${pl(1, a)}${pl(1, b)} = x^{2} + □x ${a * b < 0 ? '−' : '+'} ${(a * b).abs()}일 때, □ 안에 알맞은 수는?', a + b,
              '(x + a)(x + b) = x^{2} + (a + b)x + ab에서 □ = ${pn(a)} + ${pn(b)} = ${sgn(a + b)}');
        case 1:
          final a = _nz(r, 1, 9), b = _nz(r, 1, 9);
          final e = '${pl(1, a)}${pl(1, b)}';
          final want = [1, a + b, a * b];
          final ans = quadOf(want);
          return midChoiceQ(r, '${eul(e)} 전개하면?', ans,
              _quadWrong(r, want, [
                [1, a * b, a + b],
                [1, -(a + b), a * b],
                [1, a + b, -(a * b)],
                [1, 0, a * b],
              ]),
              'x^{2} + (${sgn(a)} + ${pn(b)})x + ${pn(a)} × ${pn(b)} = $ans');
        case 2:
          final a = rnd(r, 2, 5), b = _nz(r, 1, 7), c = rnd(r, 1, 4), d = _nz(r, 1, 7);
          final want = facCoef(1, (a, b), (c, d));
          final ans = quadOf(want);
          return midChoiceQ(r, '${eul('${pl(a, b)}${pl(c, d)}')} 전개하면?', ans,
              _quadWrong(r, want, [
                [a * c, a * b + c * d, b * d],
                [a * c, a * d + b * c, -b * d],
                [a * c, b + d, b * d],
                [a + c, a * d + b * c, b * d],
              ]),
              '(ax + b)(cx + d) = acx^{2} + (ad + bc)x + bd에서 x의 계수는 $a × ${pn(d)} + ${pn(b)} × $c = ${sgn(a * d + b * c)}이니까 $ans');
        default:
          final a = rnd(r, 2, 6), b = _nz(r, 1, 9), c = rnd(r, 1, 5), d = _nz(r, 1, 9);
          final want = facCoef(1, (a, b), (c, d));
          if (want[1] == 0) return numQ('${eul('${pl(a, b)}${pl(c, d)}')} 전개했을 때 상수항은?', b * d, '상수항은 ${pn(b)} × ${pn(d)} = ${sgn(b * d)}');
          return numQ('${eul('${pl(a, b)}${pl(c, d)}')} 전개했을 때 x의 계수는?', want[1],
              'x의 계수는 $a × ${pn(d)} + ${pn(b)} × $c = ${sgn(want[1])}');
      }
    }),
  ],
);

// ───────────────────────── 02 곱셈 공식의 활용 ─────────────────────────

final ElemTree _m3Fac2 = manuscriptTree(
  id: '중3-인수분해-02',
  title: '곱셈 공식의 활용',
  codes: const ['9수02-19'],
  summary: '곱셈 공식을 쓰면 102^{2} = (100 + 2)^{2}, 99 × 101 = (100 − 1)(100 + 1)처럼 수의 계산을 쉽게 할 수 있어요. '
      '또 x + y와 xy의 값을 알면 x^{2} + y^{2} = (x + y)^{2} − 2xy처럼 공식을 바꾸어 식의 값을 구할 수 있어요.',
  legacy: const ['M-POLY-13', 'M-POLY-19', 'M-POLY-23'],
  stages: [
    stage('중3-인수분해-02', 'compute', _c, '수의 계산 · 식 간단히', 20, 'M3-FAC-02-C', (r, i) {
      switch (i % 4) {
        case 0:
          final base = pick3(r, const [50, 100]);
          final d = _nz(r, 1, base == 50 ? 4 : 3);
          final n = base + d;
          return numQ('곱셈 공식을 이용하여 $n^{2}의 값을 구하면?', n * n,
              '$n^{2} = ($base ${d < 0 ? '−' : '+'} ${d.abs()})^{2} = ${base * base} ${d < 0 ? '−' : '+'} ${(2 * base * d).abs()} + ${d * d} = ${n * n}');
        case 1:
          final base = pick3(r, const [50, 60, 70, 80, 90, 100]);
          final d = rnd(r, 1, base == 100 ? 3 : 4);
          return numQ('곱셈 공식을 이용하여 ${base + d} × ${base - d}의 값을 구하면?', (base + d) * (base - d),
              '($base + $d)($base − $d) = $base^{2} − $d^{2} = ${base * base} − ${d * d} = ${(base + d) * (base - d)}');
        case 2:
          final a = rnd(r, 1, 8), b = rnd(r, 1, 8);
          // (x + a)^2 − (x + b)(x − b) = 2ax + a^2 + b^2
          final ans = lin(2 * a, a * a + b * b);
          final e = '${sqL(1, a)} − ${pl(1, b)}${pl(1, -b)}';
          return midChoiceQ(r, '${eul(e)} 간단히 하면?', ans,
              wrongOf(r, ans, [lin(2 * a, a * a - b * b), lin(a, a * a + b * b), lin(2 * a, a * a), quad(2, 2 * a, a * a + b * b)]),
              '${sqL(1, a)} = ${quad(1, 2 * a, a * a)}, ${pl(1, b)}${pl(1, -b)} = ${quad(1, 0, -b * b)}이니까 빼면 $ans');
        default:
          final a = rnd(r, 1, 6);
          var b = rnd(r, 1, 6);
          if (a == b) b = a == 6 ? 1 : a + 1;
          // (x + a)(x − b) − (x − a)(x + b) = 2(a − b)x
          final k = 2 * (a - b);
          return numQ('${eul('${pl(1, a)}${pl(1, -b)} − ${pl(1, -a)}${pl(1, b)}')} 간단히 했을 때 x의 계수는?', k,
              '앞의 식은 ${quad(1, a - b, -a * b)}, 뒤의 식은 ${quad(1, b - a, -a * b)}이니까 빼면 ${lin(k, 0)}');
      }
    }),
    stage('중3-인수분해-02', 'compute2', _c, '곱셈 공식의 변형', 22, 'M3-FAC-02-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final s = rnd(r, 3, 10), p = rnd(r, 1, 12);
            if (s * s <= 4 * p) continue;
            return numQ('x + y = $s, xy = $p일 때, x^{2} + y^{2}의 값은?', s * s - 2 * p,
                'x^{2} + y^{2} = (x + y)^{2} − 2xy = $s^{2} − 2 × $p = ${s * s - 2 * p}');
          case 1:
            final d = rnd(r, 1, 8), p = rnd(r, 1, 12);
            return numQ('x − y = $d, xy = $p일 때, x^{2} + y^{2}의 값은?', d * d + 2 * p,
                'x^{2} + y^{2} = (x − y)^{2} + 2xy = $d^{2} + 2 × $p = ${d * d + 2 * p}');
          case 2:
            final s = rnd(r, 3, 9);
            return numQ('x + {1/x} = $s일 때, x^{2} + {1/x^{2}}의 값은?', s * s - 2,
                'x^{2} + {1/x^{2}} = (x + {1/x})^{2} − 2 × x × {1/x} = $s^{2} − 2 = ${s * s - 2}');
          default:
            final s = rnd(r, 3, 12), p = rnd(r, 1, 20);
            if (s * s <= 4 * p) continue;
            return numQ('x + y = $s, xy = $p일 때, (x − y)^{2}의 값은?', s * s - 4 * p,
                '(x − y)^{2} = (x + y)^{2} − 4xy = $s^{2} − 4 × $p = ${s * s - 4 * p}');
        }
      }
    }),
  ],
);

// ───────────────────────── 03 인수분해 (1) ─────────────────────────

final ElemTree _m3Fac3 = manuscriptTree(
  id: '중3-인수분해-03',
  title: '인수분해의 뜻과 공식 (1)',
  codes: const ['9수02-19'],
  summary: '하나의 다항식을 두 개 이상의 다항식의 곱으로 나타내는 것을 인수분해라고 해요. 먼저 공통인수를 묶어 내고, '
      'a^{2} + 2ab + b^{2} = (a + b)^{2}, a^{2} − 2ab + b^{2} = (a − b)^{2}, a^{2} − b^{2} = (a + b)(a − b)를 써요. 곱셈 공식을 거꾸로 쓴 거예요.',
  legacy: const ['M-POLY-14', 'M-POLY-16', 'M-POLY-15'],
  stages: [
    stage('중3-인수분해-03', 'compute', _c, '공통인수 · 완전제곱식 · 합차', 18, 'M3-FAC-03-C', (r, i) {
      switch (i % 4) {
        case 0:
          // m x (a x + b), m ≥ 2, gcd(a, b) = 1
          while (true) {
            final m = rnd(r, 2, 6), a = rnd(r, 1, 5), b = _nz(r, 1, 9);
            if (gcdInt(a, b.abs()) != 1 || (a == 1 && b.abs() == 1)) continue;
            final poly = terms([(m * a, 'x^{2}'), (m * b, 'x')]);
            final ans = '${m}x${pl(a, b)}';
            return midChoiceQ(r, '${eul(poly)} 인수분해하면?', ans,
                wrongOf(r, ans, ['${m}x${pl(a, -b)}', '$m${pl(a * 1, b)}', 'x${pl(m * a, b)}', '${m}x${pl(a, m * b)}'].where((w) => w != ans)),
                '두 항에 공통으로 들어 있는 ${m}x를 묶어 내면 $ans');
          }
        case 1:
          final a = _nz(r, 1, 11);
          final want = [1, 2 * a, a * a];
          final ans = sqL(1, a);
          return midChoiceQ(r, '${eul(quadOf(want))} 인수분해하면?', ans,
              _facWrong(r, want, [(1, (1, -a), (1, -a)), (1, (1, a), (1, -a)), (1, (1, 2 * a), (1, 2 * a)), (1, (1, a * a), (1, 1))]),
              '${a * a} = ${pn(a)}^{2}이고 ${sgn(2 * a)} = 2 × ${pn(a)}이니까 완전제곱식 $ans');
        case 2:
          final a = rnd(r, 1, 5), b = rnd(r, 1, 11);
          if (gcdInt(a, b) != 1) {
            final want = [1, 0, -b * b];
            return midChoiceQ(r, '${eul(quadOf(want))} 인수분해하면?', fac(1, (1, b), (1, -b)),
                _facWrong(r, want, [(1, (1, -b), (1, -b)), (1, (1, b), (1, b)), (1, (1, b * b), (1, -1))]),
                'x^{2} − $b^{2} = ${fac(1, (1, b), (1, -b))}');
          }
          final want = [a * a, 0, -b * b];
          final ans = fac(1, (a, b), (a, -b));
          return midChoiceQ(r, '${eul(quadOf(want))} 인수분해하면?', ans,
              _facWrong(r, want, [(1, (a, -b), (a, -b)), (1, (a, b), (a, b)), (1, (a * a, b), (1, -b))]),
              '${a == 1 ? 'x' : '(${a}x)'}^{2} − $b^{2}이니까 a^{2} − b^{2} = (a + b)(a − b)를 써서 $ans');
        default:
          final m = rnd(r, 2, 5), b = rnd(r, 1, 6);
          final want = [m, 0, -m * b * b];
          final ans = fac(m, (1, b), (1, -b));
          return midChoiceQ(r, '${eul(quadOf(want))} 인수분해하면?', ans,
              _facWrong(r, want, [(m, (1, b), (1, b)), (1, (m, b), (1, -b)), (m, (1, m * b), (1, -b)), (m, (1, -b), (1, -b))]),
              '공통인수 ${eul('$m')} 먼저 묶으면 $m(x^{2} − ${b * b})이고, 괄호 안을 합차로 인수분해하면 $ans');
      }
    }),
    stage('중3-인수분해-03', 'compute2', _c, '완전제곱식 만들기 · 수의 계산', 20, 'M3-FAC-03-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final a = rnd(r, 1, 12);
          return numQ('${ig('x^{2} + □x + ${a * a}')} 완전제곱식이 되도록 하는 양수 □의 값은?', 2 * a,
              '${a * a} = $a^{2}이니까 (x + $a)^{2} = x^{2} + ${2 * a}x + ${a * a}, □ = ${2 * a}');
        case 1:
          final a = _nz(r, 1, 10);
          return numQ('${ig('${quad(1, 2 * a, 0)} + □')} 완전제곱식이 되도록 하는 수 □의 값은?', a * a,
              'x의 계수 ${sgn(2 * a)}의 절반 ${eul(sgn(a))} 제곱하면 □ = ${a * a}');
        case 2:
          final a = rnd(r, 2, 6), b = rnd(r, 1, 9);
          return numQ('${quad(a * a, -2 * a * b, b * b)} = (ax − b)^{2}일 때, a + b의 값은? (단, a, b는 자연수)', a + b,
              '${a * a}x^{2} = (${a}x)^{2}, ${b * b} = $b^{2}이고 2 × ${a}x × $b = ${2 * a * b}x이니까 (${a}x − $b)^{2}, a + b = ${a + b}');
        default:
          final m = pick3(r, const [50, 60, 70, 80, 100]);
          final d = rnd(r, 1, 9);
          final x = m + d, y = m - d;
          return numQ('인수분해 공식을 이용하여 $x^{2} − $y^{2}의 값을 구하면?', x * x - y * y,
              '$x^{2} − $y^{2} = ($x + $y)($x − $y) = ${x + y} × ${x - y} = ${x * x - y * y}');
      }
    }),
  ],
);

// ───────────────────────── 04 인수분해 (2) ─────────────────────────

final ElemTree _m3Fac4 = manuscriptTree(
  id: '중3-인수분해-04',
  title: '인수분해 공식 (2)',
  codes: const ['9수02-19'],
  summary: 'x^{2} + (a + b)x + ab = (x + a)(x + b)예요. 곱해서 상수항, 더해서 x의 계수가 되는 두 수 a, b를 찾아요. '
      'acx^{2} + (ad + bc)x + bd = (ax + b)(cx + d)는 x^{2}의 계수와 상수항을 쪼개어 엇갈려 곱한 합이 x의 계수가 되게 맞춰요.',
  legacy: const ['M-POLY-17', 'M-POLY-21'],
  stages: [
    stage('중3-인수분해-04', 'compute', _c, '합과 곱 · 엇갈려 곱하기', 22, 'M3-FAC-04-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = _nz(r, 1, 9), b = _nz(r, 1, 9);
            if (a == b || a == -b) continue;
            final want = [1, a + b, a * b];
            final ans = fac(1, (1, a), (1, b));
            return midChoiceQ(r, '${eul(quadOf(want))} 인수분해하면?', ans,
                _facWrong(r, want, [(1, (1, -a), (1, -b)), (1, (1, a), (1, -b)), (1, (1, -a), (1, b)), (1, (1, a + b), (1, 1))]),
                '곱해서 ${sgn(a * b)}, 더해서 ${sgn(a + b)}인 두 수는 ${gwa(sgn(a))} ${sgn(b)}이니까 $ans');
          case 1:
            final a = _nz(r, 1, 9), b = _nz(r, 1, 9);
            if (a == b || a == -b) continue;
            return numQ('${quad(1, a + b, a * b)} = ${pl(1, a)}(x + □)일 때, □ 안에 알맞은 수는?', b,
                '곱해서 ${ig(sgn(a * b))} 되려면 ${sgn(a)} × □ = ${sgn(a * b)}이니까 □ = ${sgn(b)}. 더하면 ${sgn(a)} + ${pn(b)} = ${ig(sgn(a + b))} 되어 맞아요');
          case 2:
            final a = rnd(r, 2, 5), b = _nz(r, 1, 7), d = _nz(r, 1, 7);
            if (gcdInt(a, b.abs()) != 1) continue;
            final want = facCoef(1, (a, b), (1, d));
            if (want[1] == 0) continue;
            final ans = fac(1, (a, b), (1, d));
            return midChoiceQ(r, '${eul(quadOf(want))} 인수분해하면?', ans,
                _facWrong(r, want, [(1, (a, d), (1, b)), (1, (a, -b), (1, -d)), (1, (a, b), (1, -d)), (1, (a, -d), (1, -b))]),
                '${a}x^{2} = ${a}x × x, ${sgn(b * d)} = ${pn(b)} × ${ro(pn(d))} 쪼개면 엇갈려 곱한 합이 ${a}x × ${pn(d)} + ${pn(b)} × x = ${lin(want[1], 0)}이니까 $ans');
          default:
            final a = rnd(r, 2, 3), b = _nz(r, 1, 5), c = rnd(r, 2, 3), d = _nz(r, 1, 5);
            if (gcdInt(a, b.abs()) != 1 || gcdInt(c, d.abs()) != 1) continue;
            final want = facCoef(1, (a, b), (c, d));
            if (want[1] == 0) continue;
            final ans = fac(1, (a, b), (c, d));
            return midChoiceQ(r, '${eul(quadOf(want))} 인수분해하면?', ans,
                _facWrong(r, want, [(1, (a, d), (c, b)), (1, (a, -b), (c, -d)), (1, (a, b), (c, -d)), (1, (a * c, b), (1, d))]),
                '${a * c}x^{2} = ${a}x × ${c}x, ${sgn(b * d)} = ${pn(b)} × ${ro(pn(d))} 쪼개면 ${a}x × ${pn(d)} + ${pn(b)} × ${c}x = ${lin(want[1], 0)}이니까 $ans');
        }
      }
    }),
    stage('중3-인수분해-04', 'compute2', _c, '여러 가지 인수분해', 22, 'M3-FAC-04-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final m = rnd(r, 2, 4), a = _nz(r, 1, 6), b = _nz(r, 1, 6);
            if (a == b || a == -b) continue;
            final want = facCoef(m, (1, a), (1, b));
            final ans = fac(m, (1, a), (1, b));
            return midChoiceQ(r, '${eul(quadOf(want))} 인수분해하면?', ans,
                _facWrong(r, want, [(1, (1, a), (1, b)), (1, (m, a), (1, b)), (m, (1, -a), (1, -b)), (m, (1, m * a), (1, b))]),
                '공통인수 ${eul('$m')} 묶으면 $m(${quad(1, a + b, a * b)})이고, 괄호 안을 인수분해하면 $ans');
          case 1:
            final n = pick3(r, const [6, 8, 10, 12, 16, 18, 20, 24, 30, 36]);
            final pairs = [for (var a = 1; a * a <= n; a++) if (n % a == 0) a + n ~/ a];
            pairs.sort();
            if (i % 8 < 4) {
              return numQ('${ig('x^{2} + kx + $n')} (x + a)(x + b)로 인수분해될 때, k의 값 중 가장 큰 수는? (단, a, b는 자연수)', pairs.last,
                  '곱해서 $n인 두 자연수 중 합이 가장 큰 것은 1과 $n이니까 k = ${pairs.last}');
            }
            return numQ('${ig('x^{2} + kx + $n')} (x + a)(x + b)로 인수분해될 때, k의 값 중 가장 작은 수는? (단, a, b는 자연수)', pairs.first,
                '곱해서 $n인 두 자연수의 합은 ${pairs.reversed.join(', ')}이고 그중 가장 작은 수는 ${pairs.first}');
          case 2:
            final a = rnd(r, 2, 5), b = _nz(r, 1, 7), d = _nz(r, 1, 7);
            if (gcdInt(a, b.abs()) != 1) continue;
            final want = facCoef(1, (a, b), (1, d));
            if (want[1] == 0) continue;
            return numQ('${quadOf(want)} = (${a}x + □)${pl(1, d)}일 때, □ 안에 알맞은 수는?', b,
                '상수항 ${sgn(want[2])} = □ × ${pn(d)}이니까 □ = ${sgn(b)}. x의 계수 $a × ${pn(d)} + ${pn(b)} = ${ig(sgn(want[1]))} 되어 맞아요');
          default:
            final a = rnd(r, 1, 9), b = _nz(r, 1, 9);
            if (b == a || b == -a) continue;
            final p1 = quad(1, 0, -a * a), p2 = quad(1, a + b, a * b);
            final ans = lin(1, a);
            return midChoiceQ(r, '${gwa(p1)} $p2의 공통인 인수는?', ans, wrongOf(r, ans, [lin(1, -a), lin(1, b), lin(1, -b)]),
                '$p1 = ${fac(1, (1, a), (1, -a))}, $p2 = ${fac(1, (1, a), (1, b))}이니까 공통인 인수는 $ans');
        }
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

/// 켤레를 곱해 분모를 유리화: k / (√{a} ± √{b}) 꼴(a > b, b = 1 이면 1). 결과 = {k/a − b}(√{a} ∓ √{b}).
/// 돌려주는 값: (문제 식, 정답, 오답들) — 오답은 부호를 안 바꾼 것 · (a − b)로 안 나눈 것 · a + b 로 나눈 것.
(String, String, List<String>) _conj(Random r) {
  while (true) {
    final a = rnd(r, 2, 11), b = rnd(r, 1, 10);
    if (a <= b || !isSqFree(a) || !(b == 1 || isSqFree(b))) continue;
    final s = r.nextBool() ? 1 : -1;
    final den = a - b;
    final kk = rnd(r, 1, 2);
    final k = den * kk;
    String two(int c, String op) => '${rad(c, a)} $op ${rad(c, b)}';
    final bb = b == 1 ? '1' : '√{$b}';
    final q = '{$k/√{$a} ${s > 0 ? '+' : '−'} $bb}';
    final op = s > 0 ? '−' : '+', flip = s > 0 ? '+' : '−';
    final ans = two(kk, op);
    return (
      q,
      ans,
      [two(kk, flip), den > 1 ? two(k, op) : two(2 * kk, op), '{${two(kk, op)}/${a + b}}'],
    );
  }
}

final ElemTree _m3FacApplied = appliedTree(
  id: '중3-인수분해-응용',
  title: '다항식의 곱셈과 인수분해 응용·심화',
  codes: const ['9수02-19'],
  summary: '곱셈 공식과 인수분해로 □ 안의 수를 찾고, 펼친 결과에서 처음 식의 수를 거꾸로 구해요. '
      '분모가 √{a} + √{b}처럼 두 항이면 (√{a} + √{b})(√{a} − √{b}) = a − b를 써서 분모를 유리화하고, 인수분해로 식의 값을 쉽게 구해요.',
  legacy: const ['M-POLY-22'],
  remember: '(a + b)(a − b) = a^{2} − b^{2} · x^{2} + (a + b)x + ab = (x + a)(x + b) · {1/√{a} + √{b}} = {√{a} − √{b}/a − b}',
  core: '식을 바로 계산하기 전에, 곱셈 공식이나 인수분해 공식 꼴이 보이는지 먼저 살핀다',
  typePrefix: 'M3-FACX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '켤레로 유리화 · 식의 값', '인수분해로 식의 값 · 넓이', '시간 단축 도전'],
  blank: (r, i) {
    while (true) {
      final a = _nz(r, 1, 9), b = _nz(r, 1, 9);
      if (a == b || a == -b) continue;
      switch (i % 3) {
        case 0:
          return numQ('${quad(1, a + b, a * b)} = (x + □)${pl(1, b)}일 때, □ 안에 알맞은 수는?', a,
              '곱해서 ${sgn(a * b)}, 더해서 ${sgn(a + b)}인 두 수는 ${gwa(sgn(a))} ${sgn(b)}이니까 □ = ${sgn(a)}');
        case 1:
          final m = rnd(r, 2, 5), n = rnd(r, 1, 9);
          if (gcdInt(m, n) != 1) continue;
          return numQ('${quad(m * m, 0, 0)} − □ = ${pl(m, n)}${pl(m, -n)}일 때, □ 안에 알맞은 수는?', n * n,
              '(${m}x + $n)(${m}x − $n) = ${m * m}x^{2} − $n^{2}이니까 □ = ${n * n}');
        default:
          final m = rnd(r, 2, 5), n = _nz(r, 1, 9);
          if (gcdInt(m, n.abs()) != 1) continue;
          return numQ('${quad(m * m, 2 * m * n, n * n)} = (□x ${n < 0 ? '−' : '+'} ${n.abs()})^{2}일 때, □ 안에 알맞은 자연수는?', m,
              '${m * m}x^{2} = (${m}x)^{2}이고 2 × ${m}x × ${pn(n)} = ${ro(lin(2 * m * n, 0))} 맞으니까 □ = $m');
      }
    }
  },
  reverse: (r, i) {
    while (true) {
      final a = _nz(r, 1, 9), c = _nz(r, 1, 9);
      if (a == -c) continue;
      if (i.isEven) {
        // (x + a)(x + c) = x^2 + bx + ac  → a + b 를 묻는다(c 는 주어짐).
        final b = a + c;
        return numQ('(x + a)${pl(1, c)} = x^{2} + bx ${a * c < 0 ? '−' : '+'} ${(a * c).abs()}일 때, a + b의 값은?', a + b,
            '상수항에서 a × ${pn(c)} = ${sgn(a * c)}이니까 a = ${sgn(a)}, x의 계수는 b = ${sgn(a)} + ${pn(c)} = ${sgn(b)}. a + b = ${sgn(a + b)}');
      }
      final k = rnd(r, 2, 4);
      final want = facCoef(1, (k, a), (1, c));
      if (want[1] == 0 || gcdInt(k, a.abs()) != 1) continue;
      return numQ('(${k}x + a)${pl(1, c)} = ${k}x^{2} + bx ${want[2] < 0 ? '−' : '+'} ${want[2].abs()}일 때, a + b의 값은?', a + want[1],
          '상수항에서 a × ${pn(c)} = ${sgn(want[2])}이니까 a = ${sgn(a)}, x의 계수는 b = $k × ${pn(c)} + ${pn(a)} = ${sgn(want[1])}. a + b = ${sgn(a + want[1])}');
    }
  },
  mix: (r, i) {
    while (true) {
      switch (i % 3) {
        case 0:
          final (q, ans, ws) = _conj(r);
          return midChoiceQ(r, '$q의 분모를 유리화하면?', ans, wrongOf(r, ans, ws),
              '분모의 두 항 사이 부호를 바꾼 식을 분모와 분자에 곱하면 분모가 (√{a} + √{b})(√{a} − √{b}) = a − b 꼴의 유리수가 돼요. 그래서 $ans');
        case 1:
          final a = rnd(r, 1, 6), s = pick3(r, const [2, 3, 5, 6, 7]);
          // x = a + √s 일 때 x^2 − 2ax + a^2 = s
          return numQ('x = $a + √{$s}일 때, ${quad(1, -2 * a, a * a)}의 값은?', s,
              '${quad(1, -2 * a, a * a)} = ${sqL(1, -a)}이고 x − $a = √{$s}이니까 (√{$s})^{2} = $s');
        default:
          final a = rnd(r, 1, 6), s = pick3(r, const [2, 3, 5, 6, 7]);
          if (a * a == s) continue;
          // x = a + √s, y = a − √s → xy = a^2 − s
          return numQ('x = $a + √{$s}, y = $a − √{$s}일 때, xy의 값은?', a * a - s,
              'xy = ($a + √{$s})($a − √{$s}) = $a^{2} − (√{$s})^{2} = ${a * a} − $s = ${sgn(a * a - s)}');
      }
    }
  },
  twoStep: (r, i) {
    while (true) {
      switch (i % 3) {
        case 0:
          final a = rnd(r, 1, 6), s = pick3(r, const [2, 3, 5, 6, 7]);
          // x = a+√s, y = a−√s : x^2 − y^2 = (x+y)(x−y) = 2a × 2√s = 4a√s
          return strQ('x = $a + √{$s}, y = $a − √{$s}일 때, x^{2} − y^{2}의 값은?', rad(4 * a, s),
              'x^{2} − y^{2} = (x + y)(x − y)이고 x + y = ${2 * a}, x − y = 2√{$s}이니까 ${2 * a} × 2√{$s} = ${rad(4 * a, s)}');
        case 1:
          final a = rnd(r, 1, 6), s = pick3(r, const [2, 3, 5, 6, 7]);
          return numQ('x = $a + √{$s}, y = $a − √{$s}일 때, x^{2} + 2xy + y^{2}의 값은?', 4 * a * a,
              'x^{2} + 2xy + y^{2} = (x + y)^{2}이고 x + y = ${2 * a}이니까 ${2 * a}^{2} = ${4 * a * a}');
        default:
          final a = rnd(r, 1, 6), b = rnd(r, 1, 8);
          if (a == b) continue;
          final want = [1, a + b, a * b];
          final ans = lin(1, b);
          // 가로 x + a, 세로 x + b 인 직사각형(그림은 x = 4 로 그린다).
          const xv = 4.0;
          final w = xv + a, h = xv + b;
          final fig = geoFig({'A': (0, h), 'B': (0, 0), 'C': (w, 0), 'D': (w, h)}, poly: 'ABCD', right: const ['ABC'], side: [('BC', lin(1, a)), ('AB', '?')]);
          return midChoiceQ(r, '넓이가 ${quadOf(want)}인 직사각형의 가로의 길이가 ${lin(1, a)}일 때, 세로의 길이는?', ans,
              wrongOf(r, ans, [lin(1, a + b), lin(1, a * b), lin(1, -b), lin(1, b + 1)].where((w) => w != lin(1, a))),
              '${quadOf(want)} = ${fac(1, (1, a), (1, b))}이니까 세로의 길이는 $ans',
              figure: fig);
      }
    }
  },
  speed: (r, i) {
    while (true) {
      switch (i % 4) {
        case 0:
          final a = _nz(r, 1, 12);
          return numQ('${sqL(1, a)} = x^{2} + □x + ${a * a}일 때, □ 안에 알맞은 수는?', 2 * a, '2 × ${pn(a)} = ${sgn(2 * a)}');
        case 1:
          final m = pick3(r, const [50, 60, 70, 80, 90, 100]), d = rnd(r, 1, 9);
          return numQ('${m + d}^{2} − ${m - d}^{2}의 값은?', 4 * m * d,
              '(${m + d} + ${m - d})(${m + d} − ${m - d}) = ${2 * m} × ${2 * d} = ${4 * m * d}');
        case 2:
          final a = rnd(r, 1, 15);
          return numQ('${pl(1, a)}${pl(1, -a)} = x^{2} − □일 때, □ 안에 알맞은 수는?', a * a, '$a^{2} = ${a * a}');
        default:
          final a = _nz(r, 1, 9), b = _nz(r, 1, 9);
          if (a + b == 0) continue;
          return numQ('${quad(1, a + b, a * b)} = ${pl(1, a)}(x + □)일 때, □ 안에 알맞은 수는?', b,
              '곱해서 ${sgn(a * b)}, 더해서 ${ig(sgn(a + b))} 되는 짝은 ${gwa(sgn(a))} ${sgn(b)}');
      }
    }
  },
);

final ElemUnit unitM3Factor = ElemUnit(
  id: 'm3-factor',
  grade: 9,
  term: 1,
  title: '다항식의 곱셈과 인수분해',
  achievementCodes: const ['9수02-19'],
  trees: [_m3Fac1, _m3Fac2, _m3Fac3, _m3Fac4],
  applied: _m3FacApplied,
);
