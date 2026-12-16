/// 중3 1학기 — 이차방정식(뜻과 해, 인수분해 · 제곱근 · 완전제곱식 · 근의 공식을 이용한 풀이, 활용) (중3 과정 grade 9).
///
/// 개념 화면은 docs/elementary_concepts/m3-quadeq.md 에서 읽고 연습 단계만 여기서 만든다.
/// 2022 개정 [9수02-20]. 해가 실수인 경우만 다루고(해가 없는 경우는 개념에서 언급만), 근과 계수의 관계는 다루지 않는다.
/// 이차방정식의 해가 이차함수 그래프의 x절편과 같다는 것은 중3 이차함수 단원(m3-quadfn)의 심화에서 다룬다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_poly_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

int _nz(Random r, int lo, int hi) => (r.nextBool() ? 1 : -1) * rnd(r, lo, hi);

/// 근 x = a 의 화면 글.
String _x(int n, [int d = 1]) => 'x = ${ratS(n, d)}';

/// 정수 근 두 개 (a ≠ b) 와 그 해 글, 흔한 오답 해 글들.
List<String> _rootWrongs(int a, int b) => [intRootsS(-a, -b), intRootsS(a, -b), intRootsS(-a, b), intRootsS(a * b, a + b)];

/// 근의 공식: ax^{2} + bx + c = 0 (판별식 양수, 제곱수 아님)의 해 글.
String _formula(int a, int b, int c) {
  final d = b * b - 4 * a * c;
  final (k, s) = sqParts(d);
  final g = gcdInt(gcdInt(b.abs(), k), 2 * a);
  var p = -b ~/ g, q = k ~/ g, den = 2 * a ~/ g;
  return pmRootS(p, q, s, den);
}

// ───────────────────────── 01 이차방정식과 그 해 ─────────────────────────

final ElemTree _m3Qe1 = manuscriptTree(
  id: '중3-이차방정식-01',
  title: '이차방정식과 그 해',
  codes: const ['9수02-20'],
  summary: '모든 항을 좌변으로 옮겨 정리했을 때 (x에 대한 이차식) = 0 꼴이 되는 방정식을 x에 대한 이차방정식이라고 해요. '
      'ax^{2} + bx + c = 0 (a ≠ 0)이 일반형이에요. 이차방정식을 참이 되게 하는 x의 값을 해 또는 근이라고 하고, 해를 모두 구하는 것을 이차방정식을 푼다고 해요.',
  legacy: const ['M-QUAD-01', 'M-QUAD-26', 'M-QUAD-02'],
  stages: [
    stage('중3-이차방정식-01', 'compute', _c, '이차방정식 찾기 · 정리하기', 20, 'M3-QEQ-01-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = _nz(r, 1, 7), b = _nz(r, 1, 9), c = rnd(r, 2, 4), d = _nz(r, 1, 9);
            if (a == d) continue;
            final yes = 'x(x ${a < 0 ? '−' : '+'} ${a.abs()}) = ${lin(c, b)}';
            final ws = [
              'x^{2} ${a < 0 ? '−' : '+'} ${a.abs()}x = x^{2} ${d < 0 ? '−' : '+'} ${d.abs()}',
              '${lin(c, b)} = ${lin(1, d)}',
              quad(1, a, b),
              '${quad(c, a, 0)} = ${quad(c, d, b)}',
            ];
            return midChoiceQ(r, '다음 중 x에 대한 이차방정식인 것은?', yes, wrongOf(r, yes, ws),
                '${eul(yes)} 정리하면 ${quad(1, a - c, -b)} = 0이니까 이차방정식이에요. x^{2}항이 없어지거나 등호가 없는 것은 이차방정식이 아니에요');
          case 1:
            final k = rnd(r, 2, 7), b = _nz(r, 1, 9), c = _nz(r, 1, 9);
            final bx = '${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)}';
            return numQ('ax^{2} $bx = ${ig(quad(k, 0, c))} x에 대한 이차방정식이 되지 않는 a의 값은?', k,
                '정리하면 (a − $k)x^{2} $bx ${-c < 0 ? '−' : '+'} ${c.abs()} = 0이에요. a − $k = 0이면 x^{2}항이 없어지니까 a = $k');
          case 2:
            final p = _nz(r, 1, 6), q = _nz(r, 1, 6), m = _nz(r, 1, 5), n = _nz(r, 1, 9);
            final b = p + q - m, c = p * q - n;
            if (b == 0 || c == 0) continue;
            return numQ('이차방정식 ${pl(1, p)}${pl(1, q)} = ${eul(lin(m, n))} x^{2} + bx + c = 0 꼴로 나타낼 때, b의 값은?', b,
                '좌변을 전개하면 ${quad(1, p + q, p * q)}, 우변을 옮기면 ${quad(1, b, c)} = 0이니까 b = ${sgn(b)}');
          default:
            final p = _nz(r, 1, 6), q = _nz(r, 1, 6), m = _nz(r, 1, 5), n = _nz(r, 1, 9);
            final b = p + q - m, c = p * q - n;
            if (b == 0 || c == 0) continue;
            return numQ('이차방정식 ${pl(1, p)}${pl(1, q)} = ${eul(lin(m, n))} x^{2} + bx + c = 0 꼴로 나타낼 때, c의 값은?', c,
                '좌변을 전개하면 ${quad(1, p + q, p * q)}, 우변을 옮기면 ${quad(1, b, c)} = 0이니까 c = ${sgn(c)}');
        }
      }
    }),
    stage('중3-이차방정식-01', 'compute2', _c, '해의 뜻 · 대입하기', 20, 'M3-QEQ-01-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = rnd(r, -2, 3), b = rnd(r, -2, 3);
            if (a >= b) continue;
            final e = '${quad(1, -(a + b), a * b)} = 0';
            final ans = intRootsS(a, b);
            final ws = [intRootsS(-a, -b), _x(a), _x(b), intRootsS(a, b + 1), intRootsS(a - 1, b)];
            return midChoiceQ(r, 'x의 값이 −2, −1, 0, 1, 2, 3일 때, 이차방정식 $e의 해를 모두 고르면?', ans, wrongOf(r, ans, ws),
                '하나씩 넣어 보면 x = ${sgn(a)}, x = ${sgn(b)}일 때 좌변이 0이 되어 참이에요');
          case 1:
            final p = _nz(r, 1, 6), b = _nz(r, 1, 9);
            final c = -(p * p + b * p);
            if (c == 0) continue;
            return numQ('${ig('x = ${sgn(p)}')} 이차방정식 x^{2} ${b < 0 ? '−' : '+'} ${b.abs()}x + □ = 0의 해일 때, □ 안에 알맞은 수는?', c,
                '${eul('x = ${sgn(p)}')} 넣으면 ${pn(p)}^{2} + ${pn(b)} × ${pn(p)} + □ = 0, ${sgn(p * p + b * p)} + □ = 0이니까 □ = ${sgn(c)}');
          case 2:
            final p = _nz(r, 1, 5), q = _nz(r, 1, 5);
            final yes = '${quad(1, -(p + q), p * q)} = 0';
            final ws = ['${quad(1, p + q, p * q)} = 0', '${quad(1, -(p + q), -p * q)} = 0', '${quad(1, -p, q)} = 0', '${quad(1, p, -q)} = 0'];
            return midChoiceQ(r, '다음 중 ${eul('x = ${sgn(p)}')} 해로 갖는 이차방정식은?', yes, _notRoot(r, p, yes, ws),
                '${eul('x = ${sgn(p)}')} 넣으면 $yes의 좌변이 ${pn(p)}^{2} ${-(p + q) < 0 ? '−' : '+'} ${(p + q).abs()} × ${pn(p)} ${p * q < 0 ? '−' : '+'} ${(p * q).abs()} = 0이 되어 참이에요');
          default:
            final a = rnd(r, -1, 4), b = rnd(r, -1, 4);
            final e = '${quad(1, -(a + b), a * b)} = 0';
            final n = a == b ? 1 : 2;
            return numQ('x의 값이 −1, 0, 1, 2, 3, 4일 때, 이차방정식 $e의 해는 모두 몇 개일까요?', n,
                a == b ? 'x = ${sgn(a)}일 때만 참이니까 1개' : 'x = ${sgn(min(a, b))}, x = ${sgn(max(a, b))}일 때 참이니까 2개');
        }
      }
    }),
  ],
);

/// x = p 가 해가 아닌 오답 방정식만(계수 글 'x^{2} … = 0' 을 직접 계산).
List<String> _notRoot(Random r, int p, String yes, List<String> ws) {
  final out = <String>[];
  for (final w in ws) {
    if (w == yes || out.contains(w)) continue;
    final cs = _coefOf(w);
    if (cs == null) continue;
    if (cs[0] * p * p + cs[1] * p + cs[2] == 0) continue;
    out.add(w);
  }
  return out..shuffle(r);
}

/// 'x^{2} + bx + c = 0' 글의 계수(이 파일이 만든 글만).
List<int>? _coefOf(String e) {
  final m = RegExp(r'^(−?\d*)x\^\{2\}(?: ([+−]) (\d*)x)?(?: ([+−]) (\d+))? = 0$').firstMatch(e);
  if (m == null) return null;
  int c(String? s, String? n) {
    if (n == null) return 0;
    final v = n.isEmpty ? 1 : int.parse(n);
    return s == '−' ? -v : v;
  }
  final a0 = m[1]!;
  final a = a0 == '' ? 1 : (a0 == '−' ? -1 : int.parse(a0.replaceAll('−', '-')));
  return [a, c(m[2], m[3]), c(m[4], m[5])];
}

// ───────────────────────── 02 인수분해를 이용한 풀이 ─────────────────────────

final ElemTree _m3Qe2 = manuscriptTree(
  id: '중3-이차방정식-02',
  title: '인수분해를 이용한 풀이',
  codes: const ['9수02-20'],
  summary: 'AB = 0이면 A = 0 또는 B = 0이에요. 그래서 ax^{2} + bx + c = 0의 좌변을 인수분해하여 (x − p)(x − q) = 0이 되면 해는 x = p 또는 x = q예요. '
      '좌변이 (x − p)^{2}처럼 완전제곱식이 되면 두 해가 같아지는데, 이 해를 중근이라고 해요.',
  legacy: const ['M-QUAD-03', 'M-QUAD-27', 'M-QUAD-04', 'M-QUAD-05', 'M-QUAD-06'],
  stages: [
    stage('중3-이차방정식-02', 'compute', _c, '인수분해로 풀기', 20, 'M3-QEQ-02-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = _nz(r, 1, 9), b = _nz(r, 1, 9);
            if (a == b) continue;
            final ans = intRootsS(-a, -b);
            return midChoiceQ(r, '이차방정식 ${pl(1, a)}${pl(1, b)} = 0의 해는?', ans, wrongOf(r, ans, _rootWrongs(-a, -b)),
                '${lin(1, a)} = 0 또는 ${lin(1, b)} = 0이니까 $ans');
          case 1:
            final a = _nz(r, 1, 9), b = _nz(r, 1, 9);
            if (a == b || a == -b) continue;
            final ans = intRootsS(-a, -b);
            return midChoiceQ(r, '이차방정식 ${quad(1, a + b, a * b)} = 0의 해는?', ans, wrongOf(r, ans, _rootWrongs(-a, -b)),
                '좌변을 인수분해하면 ${fac(1, (1, a), (1, b))} = 0이니까 $ans');
          case 2:
            final m = rnd(r, 1, 4), k = _nz(r, 1, 9);
            final ans = intRootsS(0, k);
            return midChoiceQ(r, '이차방정식 ${quad(m, -m * k, 0)} = 0의 해는?', ans,
                wrongOf(r, ans, [_x(k), _x(-k), intRootsS(0, -k), intRootsS(m, k)]),
                '공통인수로 묶으면 ${m == 1 ? '' : m}x${pl(1, -k)} = 0이니까 $ans. 양변을 x로 나누면 x = 0인 해를 잃어버려요');
          default:
            final a = rnd(r, 2, 5), b = _nz(r, 1, 7), d = _nz(r, 1, 7);
            if (gcdInt(a, b.abs()) != 1) continue;
            final cf = facCoef(1, (a, b), (1, d));
            if (cf[1] == 0) continue;
            final ans = rootsS([(-b, a), (-d, 1)]);
            return midChoiceQ(r, '이차방정식 ${quadOf(cf)} = 0의 해는?', ans,
                wrongOf(r, ans, [rootsS([(b, a), (d, 1)]), rootsS([(-b, 1), (-d, 1)]), rootsS([(-a, b), (-d, 1)]), rootsS([(-b, a), (d, 1)])]),
                '좌변을 인수분해하면 ${fac(1, (a, b), (1, d))} = 0이니까 $ans');
        }
      }
    }),
    stage('중3-이차방정식-02', 'compute2', _c, '중근 · 정리한 뒤 풀기', 22, 'M3-QEQ-02-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = _nz(r, 1, 9);
            final ans = '${_x(a)} (중근)';
            return midChoiceQ(r, '이차방정식 ${quad(1, -2 * a, a * a)} = 0의 해는?', ans,
                wrongOf(r, ans, ['${_x(-a)} (중근)', intRootsS(a, -a), intRootsS(0, a)]),
                '좌변이 완전제곱식 ${sqL(1, -a)}이니까 해는 $ans');
          case 1:
            final a = rnd(r, 1, 9);
            return numQ('이차방정식 x^{2} + kx + ${a * a} = 0이 중근을 가질 때, 양수 k의 값은?', 2 * a,
                '좌변이 완전제곱식 (x + $a)^{2}이 되어야 하니까 k = 2 × $a = ${2 * a}');
          case 2:
            final a = _nz(r, 1, 8), b = _nz(r, 1, 8), m = _nz(r, 1, 4), n = _nz(r, 1, 9);
            if (a == b) continue;
            // x^2 + (a+b)x + ab = 0 이 되도록 좌변 x^2 + (a+b+m)x + (ab+n) = mx + n.
            final l = quad(1, a + b + m, a * b + n);
            final big = max(-a, -b);
            return numQ('이차방정식 $l = ${lin(m, n)}의 두 근 중 큰 근은?', big,
                '우변을 옮겨 정리하면 ${quad(1, a + b, a * b)} = 0, ${fac(1, (1, a), (1, b))} = 0이니까 ${intRootsS(-a, -b)}. 큰 근은 ${sgn(big)}');
          default:
            final a = rnd(r, 2, 4), b = _nz(r, 1, 7), d = _nz(r, 1, 7);
            if (gcdInt(a, b.abs()) != 1 || b % a == 0) continue;
            final cf = facCoef(1, (a, b), (1, d));
            if (cf[1] == 0) continue;
            // 작은 근(분수일 수 있음)
            final r1 = -b / a, r2 = -d.toDouble();
            final small = r1 < r2 ? ratTyped(-b, a) : ratTyped(-d, 1);
            return strQ('이차방정식 ${quadOf(cf)} = 0의 두 근 중 작은 근은?', small,
                '${fac(1, (a, b), (1, d))} = 0이니까 ${rootsS([(-b, a), (-d, 1)])}. 작은 근은 ${r1 < r2 ? ratS(-b, a) : sgn(-d)}');
        }
      }
    }),
  ],
);

// ───────────────────────── 03 제곱근 · 완전제곱식을 이용한 풀이 ─────────────────────────

final ElemTree _m3Qe3 = manuscriptTree(
  id: '중3-이차방정식-03',
  title: '제곱근과 완전제곱식을 이용한 풀이',
  codes: const ['9수02-20'],
  summary: 'x^{2} = k (k ≥ 0)이면 x = ±√{k}, (x − p)^{2} = k이면 x − p = ±√{k}이니까 x = p ± √{k}예요. '
      '인수분해가 되지 않을 때는 x^{2}의 계수를 1로 만들고, 양변에 (x의 계수의 절반)^{2}을 더해 (x − p)^{2} = k 꼴로 바꾸어 풀어요.',
  legacy: const ['M-QUAD-07', 'M-QUAD-08', 'M-QUAD-09'],
  stages: [
    stage('중3-이차방정식-03', 'compute', _c, '제곱근을 이용한 풀이', 20, 'M3-QEQ-03-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final k = pick3(r, sqFreeUpTo(30));
            final m = rnd(r, 1, 3);
            final ans = 'x = ±√{$k}';
            final eq = m == 1 ? 'x^{2} = $k' : '${m}x^{2} − ${m * k} = 0';
            return midChoiceQ(r, '이차방정식 $eq의 해는?', ans, wrongOf(r, ans, ['x = √{$k}', 'x = ±$k', 'x = ±√{${k * m}}', 'x = ±${k * k}']),
                '${m == 1 ? '' : 'x^{2} = ${ro('$k')} 정리하면 '}x는 제곱해서 $k인 수, 곧 $k의 제곱근이니까 $ans');
          case 1:
            final k = pick3(r, sqFreeUpTo(30)), m = rnd(r, 1, 4);
            if (m == 1) continue;
            final s = rad(m, k);
            return strQ('이차방정식 (${m}x)^{2} = ${m * m * k}의 두 근 중 양수인 근은?', '√{$k}',
                '${m}x = ±√{${m * m * k}} = ±$s이니까 x = ±√{$k}. 양수인 근은 √{$k}');
          case 2:
            final p = _nz(r, 1, 9), k = pick3(r, sqFreeUpTo(20));
            final ans = pmRootS(p, 1, k, 1);
            return midChoiceQ(r, '이차방정식 ${sqL(1, -p)} = $k의 해는?', ans,
                wrongOf(r, ans, [pmRootS(-p, 1, k, 1), pmRootS(p, 1, k * k, 1).replaceAll('√{${k * k}}', '$k'), 'x = ${sgn(p)} + √{$k}', pmRootS(p, 2, k, 1)]),
                'x ${p < 0 ? '+' : '−'} ${p.abs()} = ±√{$k}이니까 $ans');
          default:
            final p = _nz(r, 1, 9), m = rnd(r, 1, 9);
            final big = p + m;
            return numQ('이차방정식 ${sqL(1, -p)} = ${m * m}의 두 근 중 큰 근은?', big,
                'x ${p < 0 ? '+' : '−'} ${p.abs()} = ±$m이니까 x = ${sgn(p + m)} 또는 x = ${sgn(p - m)}. 큰 근은 ${sgn(big)}');
        }
      }
    }),
    stage('중3-이차방정식-03', 'compute2', _c, '완전제곱식을 이용한 풀이', 24, 'M3-QEQ-03-C2', (r, i) {
      while (true) {
        // x^2 + 2p x + c = 0 → (x + p)^2 = p^2 − c = q (q > 0, 제곱수 아님)
        final p = _nz(r, 1, 6), c = _nz(r, 1, 12);
        final q = p * p - c;
        if (q <= 0 || isSq(q) || !isSqFree(q)) continue;
        switch (i % 4) {
          case 0:
            return numQ('이차방정식 ${quad(1, 2 * p, c)} = 0을 (x + p)^{2} = q 꼴로 나타낼 때, q의 값은?', q,
                '상수항을 옮기면 ${quad(1, 2 * p, 0)} = ${sgn(-c)}, 양변에 (${sgn(2 * p)} ÷ 2)^{2} = ${eul('${p * p}')} 더하면 ${sqL(1, p)} = $q');
          case 1:
            return numQ('이차방정식 ${quad(1, 2 * p, c)} = 0을 (x + p)^{2} = q 꼴로 나타낼 때, p + q의 값은?', p + q,
                '${sqL(1, p)} = $q이니까 p = ${sgn(p)}, q = $q, p + q = ${sgn(p + q)}');
          case 2:
            final ans = pmRootS(-p, 1, q, 1);
            return midChoiceQ(r, '이차방정식 ${quad(1, 2 * p, c)} = 0의 해는?', ans,
                wrongOf(r, ans, [pmRootS(p, 1, q, 1), pmRootS(-p, 1, p * p + c > 0 && isSqFree(p * p + c) ? p * p + c : q + 1, 1), pmRootS(-2 * p, 1, q, 1)]),
                '${sqL(1, p)} = ${ro('$q')} 바꾸면 x ${p < 0 ? '−' : '+'} ${p.abs()} = ±√{$q}이니까 $ans');
          default:
            final m = rnd(r, 2, 3);
            return numQ('이차방정식 ${quad(m, 2 * m * p, m * c)} = 0을 (x + p)^{2} = q 꼴로 나타낼 때, q의 값은?', q,
                '양변을 ${ro('$m')} 나누면 ${quad(1, 2 * p, c)} = 0, 완전제곱식으로 바꾸면 ${sqL(1, p)} = $q');
        }
      }
    }),
  ],
);

// ───────────────────────── 04 근의 공식 ─────────────────────────

final ElemTree _m3Qe4 = manuscriptTree(
  id: '중3-이차방정식-04',
  title: '근의 공식',
  codes: const ['9수02-20'],
  summary: 'ax^{2} + bx + c = 0 (a ≠ 0)의 해는 x = {−b ± √{b^{2} − 4ac}/2a}예요 (b^{2} − 4ac ≥ 0). '
      '완전제곱식을 이용한 풀이를 문자로 한 번에 정리한 공식이에요. 계수가 분수나 소수이면 먼저 양변에 수를 곱해 계수를 정수로 만들어요.',
  legacy: const ['M-QUAD-10', 'M-QUAD-28'],
  stages: [
    stage('중3-이차방정식-04', 'compute', _c, '근의 공식으로 풀기', 26, 'M3-QEQ-04-C', (r, i) {
      while (true) {
        final a = rnd(r, 1, 3), b = _nz(r, 1, 9), c = _nz(r, 1, 6);
        final d = b * b - 4 * a * c;
        if (d <= 0 || isSq(d)) continue;
        switch (i % 3) {
          case 0:
          case 1:
            final ans = _formula(a, b, c);
            final d2 = b * b + 4 * a * c;
            final full = 'x = {${sgn(-b)} ± √{$d}/${2 * a}}';
            return midChoiceQ(r, '이차방정식 ${quad(a, b, c)} = 0의 해는?', ans,
                wrongOf(r, ans, [_formula(a, -b, c), pmRootS(-b, 1, d, a == 1 ? 1 : a), if (d2 > 0 && !isSq(d2)) _formula(a, b, -c)]),
                'a = $a, b = ${sgn(b)}, c = ${eul(sgn(c))} 근의 공식에 넣으면 $full${full == ans ? '' : '이고, 간단히 하면 $ans'}');
          default:
            if (a != 1 || b.isEven) continue;
            return numQ('이차방정식 ${quad(1, b, c)} = 0의 해를 근의 공식으로 구하면 x = {${sgn(-b)} ± √{A}/2}일 때, A의 값은?', d,
                'A = b^{2} − 4ac = ${pn(b)}^{2} − 4 × 1 × ${pn(c)} = $d');
        }
      }
    }),
    stage('중3-이차방정식-04', 'compute2', _c, '계수 정리 · 종합', 26, 'M3-QEQ-04-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            // 계수가 분수: {1/m}x^2 + {b/n}x + c' ... → 정수 계수 A x^2 + B x + C = 0
            final m = pick3(r, const [2, 3]), n = m == 2 ? 3 : 2;
            final a2 = rnd(r, 1, 2), b2 = _nz(r, 1, 3), c2 = -rnd(r, 1, 2);
            // 원래 식: (a2/m)x^2 + (b2/n)x + c2 = 0, 양변 × mn → a2·n x^2 + b2·m x + c2·mn
            final A = a2 * n, B = b2 * m, C = c2 * m * n;
            final g = gcdInt(gcdInt(A, B.abs()), C.abs());
            if (g != 1) continue;
            final d = B * B - 4 * A * C;
            if (d <= 0 || isSq(d)) continue;
            final lhs = '{${a2 == 1 ? '' : a2}x^{2}/$m} ${b2 < 0 ? '−' : '+'} {${b2.abs() == 1 ? '' : b2.abs()}x/$n} − ${-c2}';
            final ans = _formula(A, B, C);
            return midChoiceQ(r, '이차방정식 $lhs = 0의 해는?', ans, wrongOf(r, ans, [_formula(A, -B, C), pmRootS(-B, 1, d, A), if (B * B + 4 * A * C > 0 && !isSq(B * B + 4 * A * C)) _formula(A, B, -C)]),
                '양변에 ${eul('${m * n}')} 곱하면 ${quad(A, B, C)} = 0, 근의 공식으로 $ans');
          case 1:
            // 소수 계수 0.a x^2 + 0.b x − 0.c = 0 → 정수 계수, 인수분해되는 꼴
            final p = rnd(r, 2, 3), q = _nz(r, 1, 5), s = _nz(r, 1, 5);
            if (gcdInt(p, q.abs()) != 1) continue;
            final cf = facCoef(1, (p, q), (1, s));
            if (cf[1] == 0 || cf.any((v) => v.abs() > 9)) continue;
            String dec(int v) => '0.${v.abs()}';
            final lhs = '${dec(cf[0])}x^{2} ${cf[1] < 0 ? '−' : '+'} ${cf[1].abs() == 1 ? '0.1' : dec(cf[1])}x ${cf[2] < 0 ? '−' : '+'} ${dec(cf[2])}';
            final ans = rootsS([(-q, p), (-s, 1)]);
            return midChoiceQ(r, '이차방정식 $lhs = 0의 해는?', ans,
                wrongOf(r, ans, [rootsS([(q, p), (s, 1)]), rootsS([(-q, 1), (-s, 1)]), rootsS([(-q, p), (s, 1)])]),
                '양변에 10을 곱하면 ${quadOf(cf)} = 0, ${fac(1, (p, q), (1, s))} = 0이니까 $ans');
          case 2:
            // (x + p)(x + q) = m x + n 을 정리 → x^2 + Bx + C = 0, 근의 공식
            final p = _nz(r, 1, 5), q = _nz(r, 1, 5), m = _nz(r, 1, 4), n = _nz(r, 1, 6);
            final B = p + q - m, C = p * q - n;
            final d = B * B - 4 * C;
            if (d <= 0 || isSq(d)) continue;
            final ans = _formula(1, B, C);
            return midChoiceQ(r, '이차방정식 ${pl(1, p)}${pl(1, q)} = ${lin(m, n)}의 해는?', ans,
                wrongOf(r, ans, [_formula(1, -B, C), pmRootS(-B, 1, d, 1), if (B * B + 4 * C > 0 && !isSq(B * B + 4 * C)) _formula(1, B, -C)]),
                '정리하면 ${quad(1, B, C)} = 0, 근의 공식으로 $ans');
          default:
            final a = rnd(r, 1, 6), b = pick3(r, sqFreeUpTo(15));
            if (a * a <= b) continue;
            // x^2 − 2a x + (a^2 − b) = 0 의 양수인 근(큰 근) a + √b
            return numQ('이차방정식 ${quad(1, -2 * a, a * a - b)} = 0의 큰 근이 x = a + √{b}일 때, a + b의 값은? (단, a, b는 자연수, b는 가장 작은 자연수)', a + b,
                '근의 공식으로 풀면 x = $a ± √{$b}이니까 큰 근은 $a + √{$b}, a + b = ${a + b}');
        }
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

/// 직사각형 그림(가로 w, 세로 h 는 그림 모양, 라벨은 따로).
ElemGeoFigure _rect(double w, double h, String bot, String left) =>
    geoFig({'A': (0, h), 'B': (0, 0), 'C': (w, 0), 'D': (w, h)}, poly: 'ABCD', right: const ['ABC'], side: [('BC', bot), ('AB', left)]);

final ElemTree _m3QeApplied = appliedTree(
  id: '중3-이차방정식-응용',
  title: '이차방정식 응용·심화',
  codes: const ['9수02-20'],
  summary: '한 근이 주어지면 그 값을 대입해 상수를 구하고, 두 근이 p, q이면 (x − p)(x − q) = 0으로 방정식을 만들어요. '
      '활용 문제는 구할 것을 x로 놓고 이차방정식을 세워 푼 다음, 길이 · 개수 · 시간처럼 문제의 조건에 맞는 해만 답으로 골라요.',
  legacy: const ['M-QUAD-12', 'M-QUAD-14', 'M-QUAD-15', 'M-QUAD-16', 'M-QUAD-17', 'M-QUAD-18', 'M-QUAD-19', 'M-QUAD-20', 'M-QUAD-22', 'M-QUAD-25'],
  remember: 'AB = 0이면 A = 0 또는 B = 0 · x = {−b ± √{b^{2} − 4ac}/2a} · 활용은 조건에 맞는 해만',
  core: '방정식을 세운 뒤에는 구한 해가 문제의 조건(양수 · 자연수 · 길이)에 맞는지 꼭 확인한다',
  typePrefix: 'M3-QEQX',
  titles: const ['한 근이 주어질 때', '두 근으로 방정식 만들기', '수 · 개수 활용', '넓이 · 운동 활용', '시간 단축 도전'],
  blank: (r, i) {
    while (true) {
      final p = _nz(r, 1, 6), q = _nz(r, 1, 6);
      if (p == q) continue;
      final b = -(p + q), c = p * q;
      if (b == 0) continue;
      if (i.isEven) {
        return numQ('이차방정식 x^{2} + ax ${c < 0 ? '−' : '+'} ${c.abs()} = 0의 한 근이 x = ${sgn(p)}일 때, 상수 a의 값은?', b,
            '${eul('x = ${sgn(p)}')} 넣으면 ${p * p} + ${pn(p)} × a ${c < 0 ? '−' : '+'} ${c.abs()} = 0이니까 a = ${sgn(b)}');
      }
      return numQ('이차방정식 x^{2} + ax ${c < 0 ? '−' : '+'} ${c.abs()} = 0의 한 근이 x = ${sgn(p)}일 때, 다른 한 근은?', q,
          '${eul('x = ${sgn(p)}')} 넣으면 a = ${sgn(b)}, ${quad(1, b, c)} = 0을 풀면 ${fac(1, (1, -p), (1, -q))} = 0이니까 다른 한 근은 ${sgn(q)}');
    }
  },
  reverse: (r, i) {
    while (true) {
      final p = _nz(r, 1, 7), q = _nz(r, 1, 7);
      final k = i % 3 == 2 ? rnd(r, 2, 3) : 1;
      final b = -k * (p + q), c = k * p * q;
      if (b == 0) continue;
      if (k == 1) {
        if (p == q) continue;
        return numQ('두 근이 ${sgn(min(p, q))}, ${sgn(max(p, q))}이고 x^{2}의 계수가 1인 이차방정식을 x^{2} + bx + c = 0 꼴로 나타낼 때, b + c의 값은?', b + c,
            '${fac(1, (1, -p), (1, -q))} = 0을 전개하면 ${quad(1, b, c)} = 0이니까 b + c = ${sgn(b + c)}');
      }
      if (p == q) {
        return numQ('중근 ${eul('x = ${sgn(p)}')} 갖고 x^{2}의 계수가 $k인 이차방정식을 ${k}x^{2} + bx + c = 0 꼴로 나타낼 때, b + c의 값은?', b + c,
            '$k${sqL(1, -p)} = 0을 전개하면 ${quad(k, b, c)} = 0이니까 b + c = ${sgn(b + c)}');
      }
      return numQ('두 근이 ${sgn(min(p, q))}, ${sgn(max(p, q))}이고 x^{2}의 계수가 $k인 이차방정식을 ${k}x^{2} + bx + c = 0 꼴로 나타낼 때, b + c의 값은?', b + c,
          '$k${fac(1, (1, -p), (1, -q))} = 0을 전개하면 ${quad(k, b, c)} = 0이니까 b + c = ${sgn(b + c)}');
    }
  },
  mix: (r, i) {
    switch (i % 4) {
      case 0:
        final n = rnd(r, 3, 20);
        return numQ('연속하는 두 자연수의 곱이 ${n * (n + 1)}일 때, 두 수 중 작은 수는?', n,
            '작은 수를 x라 하면 x(x + 1) = ${n * (n + 1)}, ${quad(1, 1, -n * (n + 1))} = 0, ${fac(1, (1, n + 1), (1, -n))} = 0이에요. x는 자연수이니까 x = $n');
      case 1:
        final n = rnd(r, 2, 12);
        final s = n * n + (n + 1) * (n + 1);
        return numQ('연속하는 두 자연수의 제곱의 합이 $s일 때, 두 수 중 큰 수는?', n + 1,
            '작은 수를 x라 하면 x^{2} + (x + 1)^{2} = $s, ${quad(1, 1, -n * (n + 1))} = 0, ${fac(1, (1, n + 1), (1, -n))} = 0이에요. x = $n이니까 큰 수는 ${n + 1}');
      case 2:
        final n = rnd(r, 5, 20);
        final d = n * (n - 3) ~/ 2;
        return numQ('대각선의 개수가 $d개인 다각형은 몇 각형일까요? (n각형의 대각선의 개수는 {n(n − 3)/2}개)', n,
            '{n(n − 3)/2} = $d에서 n(n − 3) = ${2 * d}, ${quad(1, -3, -2 * d, 'n')} = 0, ${fac(1, (1, -n), (1, n - 3), 'n')} = 0이에요. n은 3보다 큰 자연수이니까 n = $n');
      default:
        final k = rnd(r, 1, 6), n = rnd(r, k + 1, 15);
        return numQ('어떤 자연수를 제곱한 것은 그 수의 $k배보다 ${n * n - k * n}만큼 클 때, 그 자연수는?', n,
            '어떤 자연수를 x라 하면 x^{2} = ${k}x + ${n * n - k * n}, ${quad(1, -k, -(n * n - k * n))} = 0, ${fac(1, (1, -n), (1, n - k))} = 0이에요. x는 자연수이니까 x = $n');
    }
  },
  twoStep: (r, i) {
    while (true) {
      switch (i % 4) {
        case 0:
          final h = rnd(r, 3, 12), k = rnd(r, 1, 6);
          final w = h + k;
          return numQ('가로의 길이가 세로의 길이보다 $k cm 긴 직사각형의 넓이가 ${w * h} cm²일 때, 세로의 길이는 몇 cm일까요?', h,
              '세로를 x cm라 하면 x(x + $k) = ${w * h}, ${quad(1, k, -w * h)} = 0, ${fac(1, (1, k + h), (1, -h))} = 0이에요. 길이는 양수이니까 x = $h',
              figure: _rect(w.toDouble(), h.toDouble(), '(x + $k) cm', 'x cm'));
        case 1:
          // 가로 a, 세로 b 인 땅에 폭 x 인 길(가로 · 세로 하나씩), 남은 넓이 S.
          final x = rnd(r, 1, 4), a = rnd(r, 8, 20), b = rnd(r, 6, 15);
          if (b >= a) continue;
          final s = (a - x) * (b - x);
          return numQ('가로 $a m, 세로 $b m인 직사각형 모양의 땅에 폭이 일정한 길을 가로, 세로로 하나씩 내었더니 길을 뺀 땅의 넓이가 $s m²가 되었어요. 길의 폭은 몇 m일까요?', x,
              '길의 폭을 x m라 하면 ($a − x)($b − x) = $s, ${quad(1, -(a + b), a * b - s)} = 0이에요. 풀면 x = $x 또는 x = ${a + b - x}인데 폭은 $b보다 작아야 하니까 x = $x',
              figure: geoFig({
                'A': (0, b.toDouble()), 'B': (0, 0), 'C': (a.toDouble(), 0), 'D': (a.toDouble(), b.toDouble()),
                'P': ((a - x) / 2, 0), 'Q': ((a - x) / 2, b.toDouble()), 'R': (0, (b - x) / 2), 'S': (a.toDouble(), (b - x) / 2),
              }, poly: 'ABCD', right: const ['ABC'], dash: const ['PQ', 'RS'], side: [('BC', '$a m'), ('AB', '$b m')]));
        case 2:
          // 높이 h = v t − 5 t^2 이 H 가 되는 처음 시각(정수).
          final t1 = rnd(r, 1, 3), t2 = rnd(r, 4, 6);
          final v = 5 * (t1 + t2), hh = 5 * t1 * t2;
          return numQ('지면에서 초속 $v m로 쏘아 올린 공의 x초 후의 높이(m)는 ${yo('${v}x − 5x^{2}')}. 공의 높이가 처음으로 $hh m가 되는 것은 몇 초 후일까요?', t1,
              '${v}x − 5x^{2} = $hh에서 x^{2} − ${t1 + t2}x + ${t1 * t2} = 0, (x − $t1)(x − $t2) = 0이에요. 올라가면서 $t1초 후, 내려오면서 $t2초 후에 $hh m이니까 처음은 $t1초 후');
        default:
          final t = rnd(r, 2, 8);
          final v = 5 * t;
          return numQ('지면에서 초속 $v m로 쏘아 올린 공의 x초 후의 높이(m)는 ${yo('${v}x − 5x^{2}')}. 공이 다시 지면에 떨어지는 것은 몇 초 후일까요?', t,
              '지면에서 높이는 0이니까 ${v}x − 5x^{2} = 0, 5x($t − x) = 0이에요. x = 0은 쏘아 올린 순간이니까 $t초 후');
      }
    }
  },
  speed: (r, i) {
    while (true) {
      final a = _nz(r, 1, 9), b = _nz(r, 1, 9);
      if (a == b) continue;
      if (i.isEven) {
        return numQ('이차방정식 ${pl(1, -a)}${pl(1, -b)} = 0의 두 근 중 큰 근은?', max(a, b), 'x = ${sgn(a)} 또는 x = ${sgn(b)}이니까 큰 근은 ${sgn(max(a, b))}');
      }
      return numQ('이차방정식 ${quad(1, -(a + b), a * b)} = 0의 두 근 중 작은 근은?', min(a, b),
          '${fac(1, (1, -a), (1, -b))} = 0이니까 작은 근은 ${sgn(min(a, b))}');
    }
  },
);

final ElemUnit unitM3Quadeq = ElemUnit(
  id: 'm3-quadeq',
  grade: 9,
  term: 1,
  title: '이차방정식',
  achievementCodes: const ['9수02-20'],
  trees: [_m3Qe1, _m3Qe2, _m3Qe3, _m3Qe4],
  applied: _m3QeApplied,
);
