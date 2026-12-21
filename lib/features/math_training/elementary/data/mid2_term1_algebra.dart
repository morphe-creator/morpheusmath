/// 중2 1학기 — 식의 계산, 일차부등식 (「중등 수학학습소」 중2 과정, grade 8, 이어서).
///
/// 개념 화면은 개념 원고(docs/elementary_concepts/m2-expr.md · m2-ineq.md)에서 읽고,
/// 연습 단계만 여기서 만든다. 유리수와 순환소수는 [mid2_term1.dart].
/// 지수는 화면 글에 `a^{3}`(중괄호로 끝을 닫아 `a^{2}b` 도 바르게 그린다)로 쓰고,
/// 단항식의 나눗셈은 `÷` 와 쌓은 분수 `{12a^{5}/4a^{2}}` 로 보여 준다.
/// 성취기준: 교육부 고시 제2022-33호 [별책 8] [9수02-08]~[9수02-12].
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid1_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

const _c = ElemStageKind.compute;

T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

/// 0 이 아닌 −[hi]~[hi] 정수 (|값| ≥ [lo]).
int _nz(Random r, int hi, {int lo = 1}) => rnd(r, lo, hi) * (r.nextBool() ? 1 : -1);

// ───────────────────────── 조사 (읽는 소리 기준) ─────────────────────────

/// 식을 소리 내어 읽었을 때 끝소리에 받침이 있는지(「에이의 제곱」→ 있음, 「3엑스」→ 없음).
/// 괄호로 끝나는 식은 교과서처럼 괄호 안 마지막 글자를 따른다(「(x − 2y)를」, 「(a + 3)을」).
bool _hb(String expr) {
  var sp = elemSpeechText(expr).trimRight();
  // 교과서식: 괄호로 끝나면 괄호 안 마지막 글자의 받침을 따른다(「(x − 2y)를」).
  if (sp.endsWith('괄호 닫고')) sp = sp.substring(0, sp.length - 5).trimRight();
  return hasBatchim(sp);
}
String _eul(String e) => _hb(e) ? '을' : '를';
String _wa(String e) => _hb(e) ? '과' : '와';
String _ga(String e) => _hb(e) ? '이' : '가';

/// 으로/로: 읽은 소리로 고른다(ㄹ 받침은 '로').
String _ro(String e) {
  final s = elemSpeechText(e);
  return euro(s).substring(s.length);
}

// ───────────────────────── 단항식 · 다항식 표기 ─────────────────────────

/// 단항식 하나: 계수와 문자별 지수(0 이면 그 문자는 없다).
typedef _Mo = (int, Map<String, int>);

/// `−6a^{3}b^{2}` (계수 1·−1 은 생략, 지수 1 은 쓰지 않는다).
String _mono(int c, Map<String, int> v) {
  final vars = v.keys.where((k) => v[k]! != 0).toList()..sort();
  final body = vars.map((k) => v[k] == 1 ? k : '$k^{${v[k]}}').join();
  if (body.isEmpty) return midMn(c);
  if (c == 1) return body;
  if (c == -1) return '−$body';
  return '${midMn(c)}$body';
}

String _m(_Mo t) => _mono(t.$1, t.$2);

/// 문자 부분만(`a^{2}b`). 지수가 모두 0 이면 빈 글.
String _vars(Map<String, int> v) {
  final ks = v.keys.where((k) => v[k]! != 0).toList()..sort();
  return ks.map((k) => v[k] == 1 ? k : '$k^{${v[k]}}').join();
}

/// 해설용 수: 음수만 괄호 (−3).
String _pa(int v) => v < 0 ? '(−${-v})' : '$v';

/// 곱하는 자리의 단항식: 음수면 괄호를 씌운다.
String _pm(_Mo t) => t.$1 < 0 ? '(${_m(t)})' : _m(t);

_Mo _mul(_Mo a, _Mo b) => (a.$1 * b.$1, {
      for (final k in {...a.$2.keys, ...b.$2.keys}) k: (a.$2[k] ?? 0) + (b.$2[k] ?? 0),
    });

_Mo _powM(_Mo a, int n) => (midPow(a.$1, n), {for (final k in a.$2.keys) k: a.$2[k]! * n});

/// 다항식: 항을 차례로 잇는다(계수 0 인 항은 뺀다).
String _poly(List<_Mo> ts) {
  final out = StringBuffer();
  for (final t in ts) {
    if (t.$1 == 0) continue;
    final s = _mono(t.$1.abs(), t.$2);
    if (out.isEmpty) {
      out.write(t.$1 < 0 ? '−$s' : s);
    } else {
      out.write(t.$1 < 0 ? ' − $s' : ' + $s');
    }
  }
  return out.isEmpty ? '0' : out.toString();
}

/// kx + c 꼴(문자 [l]). 계수 0 이면 상수만.
String _lin(int k, int c, [String l = 'x']) => _poly([(k, {l: 1}), (c, const {})]);

/// 두 문자 일차식 ax + by + c.
String _lin2(int a, int b, int c, String l1, String l2) => _poly([(a, {l1: 1}), (b, {l2: 1}), (c, const {})]);

/// 이차식 ax² + bx + c.
String _quad(int a, int b, int c, [String l = 'x']) => _poly([(a, {l: 2}), (b, {l: 1}), (c, const {})]);

const _pairs = [('a', 'b'), ('x', 'y')];

/// 계수 · 두 문자의 지수(각 0~[maxE], 둘 다 0 은 아님).
_Mo _rndMono(Random r, (String, String) p, {int maxC = 5, int minC = 2, int maxE = 3, bool allowOne = false}) {
  while (true) {
    final e1 = rnd(r, 0, maxE), e2 = rnd(r, 0, maxE);
    if (e1 + e2 == 0) continue;
    final c = _nz(r, maxC, lo: allowOne ? 1 : minC);
    return (c, {p.$1: e1, p.$2: e2});
  }
}

/// 서로 다른 보기 만들기: 정답과 같거나 겹치는 오답은 버린다. 둘이 안 되면 null.
List<String>? _wrongs(String ans, Iterable<String> cands, {int need = 4}) {
  final out = <String>[];
  for (final c in cands) {
    if (c != ans && !out.contains(c)) out.add(c);
  }
  if (out.isEmpty) return null;
  return out.take(need).toList();
}

// ═════════════════════════ 식의 계산 ═════════════════════════

const _letters = ['a', 'b', 'x', 'y'];

// ───────────────────────── 1. 지수법칙 ─────────────────────────

final ElemTree _m2Exp1 = manuscriptTree(
  id: '중2-식-01',
  title: '지수법칙',
  codes: const ['9수02-08'],
  summary: '밑이 같은 거듭제곱의 곱은 지수끼리 더하고, 거듭제곱의 거듭제곱은 지수끼리 곱해요. 같은 밑의 나눗셈은 밑이 0이 아닐 때 지수끼리 빼고, 곱의 거듭제곱은 각각 거듭제곱해요.',
  legacy: const ['M-EXP-02', 'M-EXP-03', 'M-EXP-04', 'M-EXP-05', 'M-EXP-07'],
  stages: [
    stage('중2-식-01', 'compute', _c, '거듭제곱의 곱 · 거듭제곱의 거듭제곱', 12, 'M2-EXP-01-C', (r, i) {
      final l = _pick(r, _letters);
      switch (i % 4) {
        case 0:
          final m = rnd(r, 2, 9), n = rnd(r, 2, 9);
          return numQ('지수법칙으로 한 거듭제곱으로 나타낼 때, $l^{$m} × $l^{$n} = $l^{□}에서 □에 알맞은 수는?', m + n,
              '밑이 같은 거듭제곱의 곱은 지수끼리 더해요. $m + $n = ${m + n}');
        case 1:
          final m = rnd(r, 2, 6), n = rnd(r, 2, 5);
          return numQ('지수법칙으로 한 거듭제곱으로 나타낼 때, ($l^{$m})^{$n} = $l^{□}에서 □에 알맞은 수는?', m * n,
              '$l^{$m}을 $n번 곱하니까 지수끼리 곱해요. $m × $n = ${m * n}');
        case 2:
          while (true) {
            final m = rnd(r, 2, 5), n = rnd(r, 2, 4), k = rnd(r, 2, 3);
            final ans = '$l^{${m + n * k}}';
            final w = _wrongs(ans, ['$l^{${m + n + k}}', '$l^{${m * n * k}}', '$l^{${(m + n) * k}}']);
            if (w == null) continue;
            final q = '$l^{$m} × ($l^{$n})^{$k}';
            return midChoiceQ(r, '$q${_eul(q)} 간단히 하면?', ans, w,
                '($l^{$n})^{$k} = $l^{${n * k}}, 그다음 $l^{$m} × $l^{${n * k}} = $l^{${m + n * k}}');
          }
        default:
          final (b, e) = _pick(r, const [(2, 2), (2, 3), (3, 2), (3, 3), (5, 2)]);
          final m = rnd(r, 2, 9);
          final v = midPow(b, e);
          return numQ('$b^{$m} × $v = $b^{□}에서 □에 알맞은 수는?', m + e,
              '$v = $b^{$e}이니까 $b^{$m} × $b^{$e} = $b^{${m + e}}');
      }
    }),
    stage('중2-식-01', 'compute2', _c, '거듭제곱의 나눗셈 · 곱의 거듭제곱', 14, 'M2-EXP-01-C2', (r, i) {
      final l = _pick(r, _letters);
      switch (i % 4) {
        case 0:
          final m = rnd(r, 5, 12), n = rnd(r, 2, m - 2);
          return numQ('$l ≠ 0일 때, 지수법칙으로 정리한 $l^{$m} ÷ $l^{$n} = $l^{□}에서 □에 알맞은 수는?', m - n,
              '$l ≠ 0이므로 공통인 밑을 약분해요. $m − $n = ${m - n}');
        case 1:
          var m = rnd(r, 2, 9), n = rnd(r, 2, 9);
          while ((m - n).abs() == 1) {
            m = rnd(r, 2, 9);
            n = rnd(r, 2, 9);
          }
          final d = (m - n).abs();
          final ans = m > n ? '$l^{$d}' : (m == n ? '1' : '{1/$l^{$d}}');
          final cands = m == n ? ['0', '$l^{${m + n}}', l] : ['$l^{$d}', '{1/$l^{$d}}', '$l^{${m + n}}'];
          final q = '$l^{$m} ÷ $l^{$n}';
          final why = m > n
              ? '지수끼리 빼요. $m − $n = $d'
              : m == n
                  ? '같은 밑이 0이 아니므로, 0이 아닌 같은 식을 나누면 1이에요.'
                  : '나누는 쪽의 지수가 더 커서 분모에 $l^{$d}이 남아요.';
          return midChoiceQ(r, '$l ≠ 0일 때 $q${_eul(q)} 지수법칙으로 간단히 하면?', ans, _wrongs(ans, cands)!, '$l ≠ 0이므로 {$l^{$m}/$l^{$n}}에서 $why');
        case 2:
          final (p1, p2) = _pick(r, _pairs);
          final p = rnd(r, 1, 4), q = rnd(r, 2, 4), n = rnd(r, 2, 4);
          final inner = _vars({p1: p, p2: q});
          return numQ('($inner)^{$n} = $p1^{□}${_vars({p2: q * n})}에서 □에 알맞은 수는?', p * n,
              '괄호 안의 문자마다 $n제곱해요. $p1의 지수는 $p × $n = ${p * n}');
        default:
          if (r.nextBool()) {
            final c = _pick<int>(r, const [2, 3, -2, -3]);
            final p = rnd(r, 2, 4), n = rnd(r, 2, 3);
            final base = (c, {l: p});
            final ans = _m(_powM(base, n));
            final w = _wrongs(ans, [
              _mono(c * n, {l: p * n}),
              _mono(midPow(c, n), {l: p + n}),
              _mono(-midPow(c, n), {l: p * n}),
              _mono(midPow(c, n), {l: p}),
            ])!;
            final q = '(${_m(base)})^{$n}';
            return midChoiceQ(r, '$q${_eul(q)} 간단히 하면?', ans, w,
                '계수도 $n제곱해요: ${eulReul(midMn(c))} $n번 곱하면 ${midMn(midPow(c, n))}, $l의 지수는 $p × $n = ${p * n}');
          }
          final (p1, p2) = _pick(r, _pairs);
          final p = rnd(r, 2, 4), q = rnd(r, 1, 3), n = rnd(r, 2, 4);
          final top = _vars({p1: p}), bot = _vars({p2: q});
          final ans = '{${_vars({p1: p * n})}/${_vars({p2: q * n})}}';
          final w = _wrongs(ans, [
            '{${_vars({p1: p + n})}/${_vars({p2: q + n})}}',
            '{${_vars({p1: p * n})}/$bot}',
            '{${_vars({p1: p * n})}/${_vars({p2: q + n})}}',
            '{$top/${_vars({p2: q * n})}}',
          ])!;
          final qq = '({$top/$bot})^{$n}';
          return midChoiceQ(r, '$p2 ≠ 0일 때 $qq${_eul(qq)} 지수법칙으로 간단히 하면?', ans, w, '분모의 밑 $p2가 0이 아니므로 분자와 분모를 각각 $n제곱해요.');
      }
    }),
  ],
);

// ───────────────────────── 2. 단항식의 곱셈과 나눗셈 ─────────────────────────

final ElemTree _m2Exp2 = manuscriptTree(
  id: '중2-식-02',
  title: '단항식의 곱셈과 나눗셈',
  codes: const ['9수02-09'],
  summary: '단항식의 곱셈은 계수끼리, 문자끼리 곱해요. 나눗셈은 분수 꼴로 고치거나 나누는 식의 역수를 곱해요.',
  legacy: const ['M-MONO-02', 'M-MONO-03', 'M-MONO-04', 'M-MONO-05', 'M-MONO-06'],
  stages: [
    stage('중2-식-02', 'compute', _c, '단항식의 곱셈', 14, 'M2-EXP-02-C', (r, i) {
      final p = _pick(r, _pairs);
      switch (i % 4) {
        case 0:
          while (true) {
            final a = _rndMono(r, p, maxE: 3), b = _rndMono(r, p, maxE: 3);
            final ans = _m(_mul(a, b));
            final prodE = {for (final k in [p.$1, p.$2]) k: (a.$2[k]! * b.$2[k]! == 0 ? a.$2[k]! + b.$2[k]! : a.$2[k]! * b.$2[k]!)};
            final w = _wrongs(ans, [_mono(-a.$1 * b.$1, _mul(a, b).$2), _mono(a.$1 * b.$1, prodE), _mono(a.$1 + b.$1, _mul(a, b).$2)]);
            if (w == null) continue;
            final q = '${_m(a)} × ${_pm(b)}';
            return midChoiceQ(r, '$q${_eul(q)} 간단히 하면?', ans, w,
                '계수끼리: ${midMn(a.$1)} × ${_pa(b.$1)} = ${midMn(a.$1 * b.$1)}, 같은 문자끼리 지수를 더해요. → $ans');
          }
        case 1:
          final a = _rndMono(r, p, maxE: 2), b = _rndMono(r, p, maxC: 3, maxE: 2);
          final q = '${_m(a)} × (${_m(b)})^{2}';
          return intQ('$q${_eul(q)} 간단히 했을 때, 계수는?', a.$1 * b.$1 * b.$1,
              '(${_m(b)})^{2}의 계수는 ${midMn(b.$1)} × ${_pa(b.$1)} = ${b.$1 * b.$1}, 그래서 ${midMn(a.$1)} × ${b.$1 * b.$1} = ${midMn(a.$1 * b.$1 * b.$1)}');
        case 2:
          final c1 = _nz(r, 5, lo: 2), c2 = _nz(r, 5, lo: 2);
          final e1 = rnd(r, 1, 5), e2 = rnd(r, 2, 5), f1 = rnd(r, 1, 3), f2 = rnd(r, 0, 3);
          final rhs = _mono(c1 * c2, {p.$1: e1 + e2, p.$2: f1 + f2});
          final body = '${midMn(c2)}${p.$1}^{□}${_vars({p.$2: f2})}';
          final second = c2 < 0 ? '($body)' : body;
          return numQ('${_mono(c1, {p.$1: e1, p.$2: f1})} × $second = $rhs에서 □에 알맞은 수는?',
              e2, '${p.$1}의 지수끼리 더해서 ${e1 + e2}가 되어야 하니 □ = ${e1 + e2} − $e1 = $e2');
        default:
          while (true) {
            final c = _pick<int>(r, const [2, -2, 3, -3, -1]);
            final e1 = rnd(r, 1, 3), f1 = rnd(r, 0, 2), n = rnd(r, 2, 3);
            final base = (c, {p.$1: e1, p.$2: f1});
            final b = _rndMono(r, p, maxC: 4, maxE: 2, allowOne: false);
            final pw = _powM(base, n);
            final ans = _m(_mul(pw, b));
            final w = _wrongs(ans, [
              _m(_mul((-pw.$1, pw.$2), b)),
              _m(_mul((c * n, pw.$2), b)),
              _m(_mul((pw.$1, {p.$1: e1 + n, p.$2: f1 == 0 ? 0 : f1 + n}), b)),
            ]);
            if (w == null) continue;
            final q = '(${_m(base)})^{$n} × ${_pm(b)}';
            return midChoiceQ(r, '$q${_eul(q)} 간단히 하면?', ans, w,
                '먼저 거듭제곱: (${_m(base)})^{$n} = ${_m(pw)}, 그다음 계수끼리 · 문자끼리 곱해요. → $ans');
          }
      }
    }),
    stage('중2-식-02', 'compute2', _c, '단항식의 나눗셈 · 곱셈과 나눗셈의 혼합', 16, 'M2-EXP-02-C2', (r, i) {
      final p = _pick(r, _pairs);
      switch (i % 4) {
        case 0:
          while (true) {
            final q = _rndMono(r, p, maxC: 5, maxE: 3, allowOne: true);
            final b = _rndMono(r, p, maxC: 4, maxE: 2);
            final a = _mul(q, b);
            final ans = _m(q);
            final w = _wrongs(ans, [
              _mono(q.$1, _mul(a, b).$2),
              _mono(-q.$1, q.$2),
              _mono(a.$1 - b.$1, q.$2),
              _mono(2 * q.$1, q.$2),
              '0',
            ]);
            if (w == null) continue;
            final qq = '${_m(a)} ÷ ${_pm(b)}';
            return midChoiceQ(r, '$qq${_eul(qq)} 간단히 하면?', ans, w,
                b.$1 < 0
                    ? '분수로 고치고 분자와 분모의 부호를 함께 바꿔요: {${_m((-a.$1, a.$2))}/${_m((-b.$1, b.$2))}}. 계수끼리 나누고 같은 문자의 지수끼리 빼면 $ans'
                    : '분수로 고쳐요: {${_m(a)}/${_m(b)}}. 계수끼리 나누고 같은 문자의 지수끼리 빼면 $ans');
          }
        case 1:
          while (true) {
            final nu = _pick<int>(r, const [2, 3, 4, 5]), den = _pick<int>(r, const [2, 3, 4, 5]);
            if (nu == den || gcdInt(nu, den) != 1) continue;
            final dv = {p.$1: rnd(r, 1, 2), p.$2: rnd(r, 0, 1)};
            final qv = {p.$1: rnd(r, 0, 2), p.$2: rnd(r, 1, 2)};
            // A = Q × D, D = (num/den)·dv. Q 의 계수를 den 의 배수로 잡아 A 의 계수가 정수가 되게.
            final t = _nz(r, 3);
            final cqq = t * den, ca = t * nu;
            final av = {for (final k in [p.$1, p.$2]) k: dv[k]! + qv[k]!};
            final a = (ca, av);
            final ans = _mono(cqq, qv);
            final dText = '{$nu/$den}${_vars(dv)}';
            final wrongC = ca * nu % den == 0 ? ca * nu ~/ den : -cqq;
            final w = _wrongs(ans, [_mono(wrongC, qv), _mono(-cqq, qv), _mono(cqq, av), _mono(ca, qv), '0']);
            if (w == null) continue;
            final qq = '${_m(a)} ÷ $dText';
            return midChoiceQ(r, '$qq${_eul(qq)} 간단히 하면?', ans, w,
                '나누는 식의 역수를 곱해요: ${_m(a)} × {$den/$nu${_vars(dv)}} = $ans');
          }
        case 2:
          while (true) {
            final a = _rndMono(r, p, maxC: 4, maxE: 3, allowOne: true), b = _rndMono(r, p, maxC: 4, maxE: 2, allowOne: true);
            final ab = _mul(a, b);
            final cc = _pick<int>(r, [for (var d = 2; d <= 12; d++) if (ab.$1 % d == 0) d, 1]) * (r.nextBool() ? 1 : -1);
            final cv = {for (final k in [p.$1, p.$2]) k: rnd(r, 0, ab.$2[k]!)};
            if (cv.values.every((e) => e == 0) || cc.abs() == 1 && r.nextBool()) continue;
            final res = (ab.$1 ~/ cc, {for (final k in [p.$1, p.$2]) k: ab.$2[k]! - cv[k]!});
            if (res.$2.values.every((e) => e == 0)) continue;
            final ans = _m(res);
            final w = _wrongs(ans, [
              _mono(-res.$1, res.$2),
              _mono(res.$1, {for (final k in [p.$1, p.$2]) k: ab.$2[k]! + cv[k]!}),
              _mono(ab.$1 * cc, res.$2),
              _mono(2 * res.$1, res.$2),
              '0',
            ]);
            if (w == null) continue;
            final qq = '${_m(a)} × ${_pm(b)} ÷ ${_pm((cc, cv))}';
            return midChoiceQ(r, '$qq${_eul(qq)} 간단히 하면?', ans, w,
                '앞에서부터: ${_m(a)} × ${_pm(b)} = ${_m(ab)}, 이것을 ${_m((cc, cv))}${_ro(_m((cc, cv)))} 나누면 $ans');
          }
        default:
          while (true) {
            final q = _rndMono(r, p, maxC: 4, maxE: 2, allowOne: true);
            final b = _rndMono(r, p, maxC: 3, maxE: 2);
            final a = _mul(q, b);
            final u = _nz(r, 3), v = _nz(r, 3);
            final val = q.$1 * midPow(u, q.$2[p.$1]!) * midPow(v, q.$2[p.$2]!);
            if (val.abs() > 200) continue;
            return intQ('${p.$1} = ${midMn(u)}, ${p.$2} = ${midMn(v)}일 때, ${_m(a)} ÷ ${_pm(b)}의 값은?', val,
                '먼저 식을 간단히 해요: ${_m(a)} ÷ ${_pm(b)} = ${_m(q)}. 여기에 넣으면 ${midMn(val)}');
          }
      }
    }),
  ],
);

// ───────────────────────── 3. 다항식의 계산 ─────────────────────────

final ElemTree _m2Exp3 = manuscriptTree(
  id: '중2-식-03',
  title: '다항식의 계산',
  codes: const ['9수02-10'],
  summary: '다항식의 덧셈과 뺄셈은 괄호를 풀고 동류항끼리 모아요. 단항식과 다항식의 곱셈은 분배법칙으로, 다항식을 단항식으로 나눌 때는 각 항을 나눠요.',
  legacy: const ['M-POLY-07', 'M-POLY-08', 'M-POLY-09', 'M-POLY-11'],
  stages: [
    stage('중2-식-03', 'compute', _c, '다항식의 덧셈과 뺄셈 · 이차식', 14, 'M2-EXP-03-C', (r, i) {
      final p = _pick(r, _pairs);
      switch (i % 4) {
        case 0:
          final a1 = _nz(r, 9), b1 = _nz(r, 9), c1 = _nz(r, 9), a2 = _nz(r, 9), b2 = _nz(r, 9), c2 = _nz(r, 9);
          final minus = r.nextBool();
          final which = (i ~/ 4) % 3;
          final s = minus ? -1 : 1;
          final ans = [a1 + s * a2, b1 + s * b2, c1 + s * c2][which];
          final name = [p.$1, p.$2, ''][which];
          final q = '(${_lin2(a1, b1, c1, p.$1, p.$2)}) ${minus ? '−' : '+'} (${_lin2(a2, b2, c2, p.$1, p.$2)})';
          return intQ('$q${_eul(q)} 간단히 했을 때, ${which == 2 ? '상수항은' : '$name의 계수는'}?', ans,
              '${minus ? '뒤 괄호 앞이 −라서 괄호 안 모든 부호가 바뀌어요. ' : ''}${which == 2 ? '상수항' : name}끼리: ${midMn([a1, b1, c1][which])} ${minus ? '−' : '+'} ${_pa([a2, b2, c2][which])} = ${midMn(ans)}');
        case 1:
          while (true) {
            final a1 = _nz(r, 7), b1 = _nz(r, 7), a2 = _nz(r, 7), b2 = _nz(r, 7);
            final ans = _lin2(a1 - a2, b1 - b2, 0, p.$1, p.$2);
            if (a1 == a2 || b1 == b2) continue;
            final w = _wrongs(ans, [_lin2(a1 - a2, b1 + b2, 0, p.$1, p.$2), _lin2(a1 + a2, b1 - b2, 0, p.$1, p.$2), _lin2(a1 + a2, b1 + b2, 0, p.$1, p.$2)]);
            if (w == null) continue;
            final q = '(${_lin2(a1, b1, 0, p.$1, p.$2)}) − (${_lin2(a2, b2, 0, p.$1, p.$2)})';
            return midChoiceQ(r, '$q${_eul(q)} 간단히 하면?', ans, w, '괄호 앞 −는 괄호 안 두 항의 부호를 모두 바꿔요. 동류항끼리 모으면 $ans');
          }
        case 2:
          final a = _nz(r, 6), b = _nz(r, 9), c = _nz(r, 9), d = _nz(r, 6), e = _nz(r, 9), f = _nz(r, 9);
          final minus = r.nextBool();
          final s = minus ? -1 : 1;
          final which = (i ~/ 4) % 3;
          final ans = [a + s * d, b + s * e, c + s * f][which];
          final l = p.$1;
          final q = '(${_quad(a, b, c, l)}) ${minus ? '−' : '+'} (${_quad(d, e, f, l)})';
          final name = ['$l^{2}의 계수는', '$l의 계수는', '상수항은'][which];
          return intQ('$q${_eul(q)} 간단히 했을 때, $name?', ans,
              '${['$l^{2}', l, '상수항'][which]}끼리 모아요: ${midMn([a, b, c][which])} ${minus ? '−' : '+'} ${_pa([d, e, f][which])} = ${midMn(ans)}');
        default:
          final l = p.$1;
          final a = rnd(r, 2, 6), b = _nz(r, 9), c = _nz(r, 9);
          final ans = r.nextBool() ? _quad(a, b, c, l) : '$a$l^{2} − $l($l ${b < 0 ? '−' : '+'} ${b.abs()})';
          final k = rnd(r, 2, 6), m = _nz(r, 9);
          final w = [
            '$k$l^{2} ${m < 0 ? '−' : '+'} ${_mono(m.abs(), {l: 1})} − $k$l^{2}',
            '{1/$l^{2}} ${m < 0 ? '−' : '+'} ${m.abs()}',
            _lin(k, m, l),
          ]..shuffle(r);
          return midChoiceQ(r, '다음 중 $l에 대한 이차식인 것은?', ans, w.take(4),
              '식을 정리했을 때 차수가 가장 큰 항이 $l^{2}이면 이차식이에요. 분모에 문자가 있으면 다항식이 아니에요.');
      }
    }),
    stage('중2-식-03', 'compute2', _c, '(단항식) × (다항식) · (다항식) ÷ (단항식)', 16, 'M2-EXP-03-C2', (r, i) {
      final p = _pick(r, _pairs);
      final (l1, l2) = p;
      switch (i % 4) {
        case 0:
          while (true) {
            final k = _nz(r, 5, lo: 2), c1 = _nz(r, 6), c2 = _nz(r, 6);
            final ans = _poly([(k * c1, {l1: 2}), (k * c2, {l1: 1, l2: 1})]);
            final w = _wrongs(ans, [
              _poly([(k * c1, {l1: 2}), (c2, {l2: 1})]),
              _poly([(k * c1, {l1: 2}), (-k * c2, {l1: 1, l2: 1})]),
              _poly([(k * c1, {l1: 1}), (k * c2, {l1: 1, l2: 1})]),
            ]);
            if (w == null) continue;
            final q = '${_mono(k, {l1: 1})}(${_lin2(c1, c2, 0, l1, l2)})';
            return midChoiceQ(r, '$q${_eul(q)} 전개하면?', ans, w,
                '${_mono(k, {l1: 1})}를 괄호 안의 두 항에 모두 곱해요: $ans');
          }
        case 1:
          final k = _nz(r, 5, lo: 2), a = _nz(r, 5), b = _nz(r, 9), c = _nz(r, 9);
          final x2 = (i ~/ 4).isEven;
          final q = '${_mono(k, {l1: 1})}(${_quad(a, b, c, l1)})';
          return intQ('$q${_eul(q)} 전개했을 때, ${x2 ? '$l1^{2}' : '$l1^{3}'}의 계수는?', x2 ? k * b : k * a,
              '${_mono(k, {l1: 1})} × ${x2 ? _pm((b, {l1: 1})) : _pm((a, {l1: 2}))}에서 ${x2 ? '$l1^{2}' : '$l1^{3}'}의 계수는 ${midMn(k)} × ${_pa(x2 ? b : a)} = ${midMn(x2 ? k * b : k * a)}');
        case 2:
          while (true) {
            final q1 = _nz(r, 6), q2 = _nz(r, 6);
            final m = (_nz(r, 4, lo: 2), r.nextBool() ? {l1: 1, l2: 1} : {l1: 1});
            final t1 = _mul((q1, {l1: 1}), m), t2 = _mul((q2, {l2: 1}), m);
            final ans = _poly([(q1, {l1: 1}), (q2, {l2: 1})]);
            final w = _wrongs(ans, [_poly([(q1, {l1: 1}), (-q2, {l2: 1})]), _poly([(-q1, {l1: 1}), (-q2, {l2: 1})]), _poly([(q1, {l1: 1}), (t2.$1, t2.$2)])]);
            if (w == null) continue;
            final qq = '(${_poly([t1, t2])}) ÷ ${_pm(m)}';
            return midChoiceQ(r, '$qq${_eul(qq)} 간단히 하면?', ans, w,
                '각 항을 ${_m(m)}${_ro(_m(m))} 나눠요: ${_m(t1)} ÷ ${_pm(m)} = ${_m((q1, {l1: 1}))}, ${_m(t2)} ÷ ${_pm(m)} = ${_m((q2, {l2: 1}))}. 그래서 $ans');
          }
        default:
          while (true) {
            final a = _nz(r, 5), b = _nz(r, 9);
            final c = _nz(r, 4, lo: 2);
            final u = _nz(r, 4);
            final nume = _quad(a * c, b * c, 0, l1);
            final val = a * u + b;
            if (val.abs() > 60) continue;
            return intQ('$l1 = ${midMn(u)}일 때, ($nume) ÷ ${_pm((c, {l1: 1}))}의 값은?', val,
                '먼저 나눠요: ($nume) ÷ ${_pm((c, {l1: 1}))} = ${_lin(a, b, l1)}. 여기에 넣으면 ${midMn(val)}');
          }
      }
    }),
  ],
);

final ElemTree _m2ExpApplied = appliedTree(
  id: '중2-식-응용',
  title: '식의 계산 응용·심화',
  codes: const ['9수02-08', '9수02-09', '9수02-10'],
  summary: '지수법칙을 거꾸로 쓰고, 넓이·부피에서 모르는 길이를 단항식의 나눗셈으로 구해요.',
  legacy: const ['M-MONO-08'],
  remember: '같은 밑의 곱은 지수의 합, 밑이 0이 아닌 경우의 나눗셈은 지수의 차',
  core: '모르는 식은 곱셈과 나눗셈의 관계로 구한다',
  typePrefix: 'M2-EXPX',
  titles: const ['□ 안의 지수', '어떤 식 구하기', '분배법칙 두 번', '넓이 · 부피와 길이', '시간 단축 도전'],
  blank: (r, i) {
    final (l1, l2) = _pick(r, _pairs);
    if (i.isEven) {
      final c = _pick<int>(r, const [2, 3, -2]), p = rnd(r, 2, 5), q = rnd(r, 1, 3), n = rnd(r, 2, 3);
      final base = c < 0 ? '(${midMn(c)}$l1^{□}${_vars({l2: q})})' : '($c$l1^{□}${_vars({l2: q})})';
      return numQ('$base^{$n} = ${_mono(midPow(c, n), {l1: p * n, l2: q * n})}에서 □에 알맞은 수는?', p,
          '$l1의 지수: □ × $n = ${p * n}이니까 □ = $p');
    }
    final m = rnd(r, 2, 6), n = rnd(r, 2, 5);
    final k = rnd(r, max(2, n - m + 2), 12);
    final res = k + m - n;
    return numQ('$l1 ≠ 0일 때, 지수법칙으로 정리한 $l1^{□} ÷ $l1^{$m} × $l1^{$n} = $l1^{$k}에서 □에 알맞은 수는?', res,
        '□ − $m + $n = $k이니까 □ = $k + $m − $n = $res');
  },
  reverse: (r, i) {
    final (l1, l2) = _pick(r, _pairs);
    while (true) {
      final m = (_nz(r, 4, lo: 2), {l1: rnd(r, 1, 2), l2: rnd(r, 0, 1)});
      final q1 = (_nz(r, 5), {l1: 1}), q2 = (_nz(r, 6), {l2: 1});
      final t1 = _mul(q1, m), t2 = _mul(q2, m);
      if (i.isEven) {
        final ans = _poly([q1, q2]);
        final w = _wrongs(ans, [_poly([q1, (-q2.$1, q2.$2)]), _poly([t1, t2]), _poly([(-q1.$1, q1.$2), q2]), _poly([(-q1.$1, q1.$2), (-q2.$1, q2.$2)]), '0']);
        if (w == null) continue;
        return midChoiceQ(r, '□ × ${_pm(m)} = ${_poly([t1, t2])}일 때, □에 알맞은 식은?', ans, w,
            '□ = (${_poly([t1, t2])}) ÷ ${_pm(m)} = $ans');
      }
      final ans = _poly([t1, t2]);
      final w = _wrongs(ans, [_poly([t1, (-t2.$1, t2.$2)]), _poly([q1, q2]), _poly([(-t1.$1, t1.$2), t2]), _poly([(-t1.$1, t1.$2), (-t2.$1, t2.$2)]), '0']);
      if (w == null) continue;
      return midChoiceQ(r, '□ ÷ ${_pm(m)} = ${_poly([q1, q2])}일 때, □에 알맞은 식은?', ans, w,
          '□ = (${_poly([q1, q2])}) × ${_pm(m)} = $ans');
    }
  },
  mix: (r, i) {
    final l = _pick(r, const ['a', 'x']);
    final k1 = _nz(r, 4), k2 = _nz(r, 4), a1 = _nz(r, 3), b1 = _nz(r, 6), a2 = _nz(r, 3), b2 = _nz(r, 6);
    final x2 = i.isEven;
    final ans = x2 ? k1 * a1 + k2 * a2 : k1 * b1 + k2 * b2;
    final second = '${_mono(k2.abs(), {l: 1})}(${_lin(a2, b2, l)})';
    final q = '${_mono(k1, {l: 1})}(${_lin(a1, b1, l)}) ${k2 < 0 ? '−' : '+'} $second';
    return intQ('$q${_eul(q)} 간단히 했을 때, ${x2 ? '$l^{2}' : l}의 계수는?', ans,
        '두 괄호를 각각 전개해 ${x2 ? '$l^{2}' : l}의 항만 모아요: ${midMn(x2 ? k1 * a1 : k1 * b1)} + ${_pa(x2 ? k2 * a2 : k2 * b2)} = ${midMn(ans)}');
  },
  twoStep: (r, i) {
    final (l1, l2) = _pick(r, _pairs);
    while (true) {
      switch (i % 3) {
        case 0:
          // 직사각형: 넓이 ÷ 가로 = 세로
          final wv = (rnd(r, 2, 5), {l1: rnd(r, 1, 2), l2: rnd(r, 0, 2)});
          final h = (rnd(r, 2, 6), {l1: rnd(r, 0, 2), l2: rnd(r, 1, 2)});
          final s = _mul(wv, h);
          final ans = _m(h);
          final w = _wrongs(ans, [_mono(h.$1, _mul(s, wv).$2), _mono(s.$1 - wv.$1, h.$2), _m(s), _mono(2 * h.$1, h.$2), '0']);
          if (w == null) continue;
          return midChoiceQ(r, '넓이가 ${_m(s)}인 직사각형의 가로의 길이가 ${_m(wv)}일 때, 세로의 길이는?', ans, w,
              '세로 = 넓이 ÷ 가로 = ${_m(s)} ÷ ${_m(wv)} = $ans');
        case 1:
          // 삼각형: 높이 = 넓이 × 2 ÷ 밑변
          final b = (2 * rnd(r, 1, 3), {l1: rnd(r, 1, 2), l2: rnd(r, 0, 1)});
          final h = (2 * rnd(r, 1, 3), {l1: rnd(r, 0, 2), l2: rnd(r, 1, 2)});
          final prod = _mul(b, h);
          final s = (prod.$1 ~/ 2, prod.$2);
          final ans = _m(h);
          final w = _wrongs(ans, [_mono(h.$1 ~/ 2, h.$2), _mono(h.$1 * 2, h.$2), _mono(h.$1, _mul(s, b).$2), _m(s), '0']);
          if (w == null) continue;
          return midChoiceQ(r, '밑변의 길이가 ${_m(b)}이고 넓이가 ${_m(s)}인 삼각형의 높이는?', ans, w,
              '넓이 = {1/2} × 밑변 × 높이이니까 높이 = ${_m(s)} × 2 ÷ ${_m(b)} = $ans');
        default:
          // 직육면체: 높이 = 부피 ÷ (가로 × 세로)
          final a = (rnd(r, 2, 4), {l1: 1, l2: 0});
          final b = (rnd(r, 2, 4), {l1: 0, l2: 1});
          final h = (rnd(r, 2, 5), {l1: rnd(r, 0, 2), l2: rnd(r, 1, 2)});
          final v = _mul(_mul(a, b), h);
          final ans = _m(h);
          final w = _wrongs(ans, [_mono(h.$1, _mul(v, a).$2), _m(_mul(a, h)), _mono(v.$1 ~/ a.$1, _mul(b, h).$2), _mono(2 * h.$1, h.$2), '0']);
          if (w == null) continue;
          return midChoiceQ(r, '밑면의 가로의 길이가 ${_m(a)}, 세로의 길이가 ${_m(b)}이고 부피가 ${_m(v)}인 직육면체의 높이는?', ans, w,
              '높이 = 부피 ÷ (가로 × 세로) = ${_m(v)} ÷ ${_m(_mul(a, b))} = $ans');
      }
    }
  },
  speed: (r, i) {
    final l = _pick(r, _letters);
    final m = rnd(r, 2, 9), n = rnd(r, 2, 9);
    switch (i % 3) {
      case 0:
        return numQ('지수법칙으로 한 거듭제곱으로 나타낼 때, $l^{$m} × $l^{$n} = $l^{□}에서 □에 알맞은 수는?', m + n, '지수끼리 더해요: ${m + n}');
      case 1:
        return numQ('지수법칙으로 한 거듭제곱으로 나타낼 때, ($l^{$m})^{$n} = $l^{□}에서 □에 알맞은 수는?', m * n, '지수끼리 곱해요: ${m * n}');
      default:
        final big = m + n;
        return numQ('$l ≠ 0일 때, 지수법칙으로 정리한 $l^{$big} ÷ $l^{$n} = $l^{□}에서 □에 알맞은 수는?', m, '$l ≠ 0이므로 지수끼리 빼요: $big − $n = $m');
    }
  },
  speedSeconds: 7,
);

final ElemUnit unitM2Expr = ElemUnit(
  id: 'm2-expr',
  grade: 8,
  term: 1,
  title: '식의 계산',
  achievementCodes: const ['9수02-08', '9수02-09', '9수02-10'],
  trees: [_m2Exp1, _m2Exp2, _m2Exp3],
  applied: _m2ExpApplied,
);

// ═════════════════════════ 일차부등식 ═════════════════════════

const _ops = ['<', '>', '≤', '≥'];
const _flip = {'<': '>', '>': '<', '≤': '≥', '≥': '≤'};
bool _holds(num l, String op, num r) => switch (op) { '<' => l < r, '>' => l > r, '≤' => l <= r, _ => l >= r };

/// ax op b 를 풀었을 때의 부등호(음수로 나누면 방향이 바뀐다).
String _solvedOp(int a, String op) => a > 0 ? op : _flip[op]!;

/// x op k 꼴 해 표기.
String _sol(String op, num k) => 'x $op ${k is int ? midMn(k) : elemDec(k)}';

/// `x ≥ k` 꼴 해를 나타낸 수직선(눈금 k − 4 ~ k + 4).
ElemIneqLineFigure _ineqFigure(String sol, [int? fallbackK]) {
  final parts = sol.split(' ');
  final op = parts[1];
  final parsed = int.tryParse(parts.last.replaceAll('−', '-').replaceAll(' ', ''));
  final k = parsed ?? fallbackK!;
  final right = op == '>' || op == '≥';
  final closed = op == '≥' || op == '≤';
  return ElemIneqLineFigure(
    min: k - 4,
    max: k + 4,
    from: right ? k : null,
    to: right ? null : k,
    fromClosed: right && closed,
    toClosed: !right && closed,
  );
}

/// 해 고르기 보기: 정답 하나와 방향·경계를 틀린 것.
List<String> _solWrongs(String op, int k, {int? alt}) {
  final c = <String>[_sol(_flip[op]!, k), _sol(op, alt ?? -k), _sol(op.length == 1 && (op == '<' || op == '>') ? (op == '<' ? '≤' : '≥') : (op == '≤' ? '<' : '>'), k), _sol(op, k + 1), _sol(_flip[op]!, alt ?? (k == 0 ? 1 : -k))];
  return _wrongs(_sol(op, k), c)!;
}

String _whySolve(int a, String op) =>
    a > 0 ? '양변을 양수 ${euro(a)} 나누면 부등호 방향은 그대로예요.' : '양변을 음수 ${midMn(a)}${_ro(midMn(a))} 나누면 부등호 방향이 바뀌어요.';

/// 소수 계수 표기: 0.3x, −x, 1.2 …
String _dec(int tenths) => elemDec(tenths / 10);
String _decLin(int a, int b) {
  final ax = a == 10 ? 'x' : (a == -10 ? '−x' : '${_dec(a)}x');
  if (b == 0) return ax;
  return b > 0 ? '$ax + ${_dec(b)}' : '$ax − ${_dec(-b)}';
}

// ───────────────────────── 1. 부등식과 그 성질 ─────────────────────────

final ElemTree _m2Ineq1 = manuscriptTree(
  id: '중2-부등식-01',
  title: '부등식과 그 성질',
  codes: const ['9수02-11'],
  summary: '부등호로 두 양의 크기를 나타낸 식이 부등식이에요. 양변에 같은 수를 더하거나 빼도, 양수를 곱하거나 나눠도 방향은 그대로지만, 음수를 곱하거나 나누면 방향이 바뀌어요.',
  legacy: const ['M-INEQ-01', 'M-INEQ-03', 'M-INEQ-04', 'M-INEQ-05'],
  stages: [
    stage('중2-부등식-01', 'compute', _c, '부등식으로 나타내기 · 부등식의 해', 14, 'M2-INQ-01-C', (r, i) {
      switch (i % 3) {
        case 0:
          final n = rnd(r, 2, 20), k = rnd(r, 2, 9), c = rnd(r, 1, 9);
          switch ((i ~/ 3) % 5) {
            case 0:
              return midChoiceQ(r, '「x는 $n보다 크지 않다」를 부등식으로 나타내면?', 'x ≤ $n', ['x < $n', 'x ≥ $n'],
                  '크지 않다 = 작거나 같다. 그래서 x ≤ $n');
            case 1:
              return midChoiceQ(r, '「x의 $k배는 $n 이상이다」를 부등식으로 나타내면?', '${k}x ≥ $n', ['${k}x > $n', '${k}x ≤ $n'],
                  '이상은 같은 것도 포함해요. ${k}x ≥ $n');
            case 2:
              return midChoiceQ(r, '「x에 ${eulReul(c)} 더한 수는 $n 미만이다」를 부등식으로 나타내면?', 'x + $c < $n', ['x + $c ≤ $n', 'x + $c > $n'],
                  '미만은 같은 것을 포함하지 않아요. x + $c < $n');
            case 3:
              return midChoiceQ(r, '「x에서 ${eulReul(c)} 뺀 수는 $n 초과이다」를 부등식으로 나타내면?', 'x − $c > $n', ['x − $c ≥ $n', 'x − $c < $n'],
                  '초과는 같은 것을 포함하지 않아요. x − $c > $n');
            default:
              return midChoiceQ(r, '「x의 $k배에서 ${eulReul(c)} 뺀 수는 $n보다 작지 않다」를 부등식으로 나타내면?', '${k}x − $c ≥ $n',
                  ['${k}x − $c > $n', '${k}x − $c ≤ $n'], '작지 않다 = 크거나 같다. ${k}x − $c ≥ $n');
          }
        case 1:
          while (true) {
            final v = rnd(r, -3, 5);
            final made = <String>[];
            String ineq(bool truth) {
              while (true) {
                final a = _nz(r, 5), b = rnd(r, -9, 9), op = _pick(r, _ops);
                final l = a * v + b;
                final c = switch ((op, truth)) {
                  ('<', true) || ('≤', true) => l + rnd(r, op == '≤' ? 0 : 1, 5),
                  ('>', true) || ('≥', true) => l - rnd(r, op == '≥' ? 0 : 1, 5),
                  ('<', false) || ('≤', false) => l - rnd(r, op == '<' ? 0 : 1, 5),
                  _ => l + rnd(r, op == '>' ? 0 : 1, 5),
                };
                final s = '${_lin(a, b)} $op ${midMn(c)}';
                if (_holds(l, op, c) == truth && !made.contains(s)) {
                  made.add(s);
                  return s;
                }
              }
            }
            final ans = ineq(true);
            // All four distractors must fail at the proposed solution.
            final w = [for (var j = 0; j < 4; j++) ineq(false)];
            final vs = midMn(v);
            return midChoiceQ(r, '다음 중 x = $vs${_ga(vs)} 해인 부등식은?', ans, w,
                'x에 $vs${_eul(vs)} 넣어 참이 되는 것을 찾아요. $ans에서 좌변은 ${midMn(_evalLin(ans, v))}');
          }
        default:
          while (true) {
            final s0 = rnd(r, -2, 1);
            final xs = [for (var x = s0; x < s0 + 5; x++) x];
            final a = _nz(r, 4), b = rnd(r, -6, 6), op = _pick(r, _ops), c = rnd(r, -8, 8);
            final cnt = xs.where((x) => _holds(a * x + b, op, c)).length;
            if (cnt == 0 || cnt == 5) continue;
            return numQ('x의 값이 ${xs.map(midMn).join(', ')}일 때, 부등식 ${_lin(a, b)} $op ${midMn(c)}의 해는 모두 몇 개일까요?', cnt,
                '하나씩 넣어 참이 되는 값: ${xs.where((x) => _holds(a * x + b, op, c)).map(midMn).join(', ')} → $cnt개');
          }
      }
    }),
    stage('중2-부등식-01', 'compute2', _c, '부등식의 성질', 14, 'M2-INQ-01-C2', (r, i) {
      switch (i % 3) {
        case 0:
          final k = _nz(r, 5, lo: 1), c = rnd(r, -9, 9);
          final less = r.nextBool();
          final ea = _lin(k, c, 'a'), eb = _lin(k, c, 'b');
          final bBig = (k > 0) == less;
          return choiceQ(r, 'a ${less ? '<' : '>'} b일 때, $ea${_wa(ea)} $eb 중 더 큰 것은?', bBig ? eb : ea, [bBig ? ea : eb],
              '${k > 0 ? '양수 ${eulReul(midMn(k))} 곱하면 부등호 방향이 그대로' : '음수 ${eulReul(midMn(k))} 곱하면 부등호 방향이 바뀌고'}, ${c == 0 ? '' : '${eulReul(c.abs())} ${c > 0 ? '더해도' : '빼도'} 그대로예요. '}그래서 ${bBig ? eb : ea}${_ga(bBig ? eb : ea)} 더 커요.',
              count: 2);
        case 1:
          while (true) {
            final made = <String>[];
            String stmt(bool truth) {
              while (true) {
                final k = _nz(r, 5), c = rnd(r, -6, 6);
                final frac = k > 0 && r.nextInt(4) == 0;
                final ea = frac ? '{a/$k}' : _lin(k, c, 'a'), eb = frac ? '{b/$k}' : _lin(k, c, 'b');
                final right = frac || k > 0 ? '<' : '>';
                final op = truth ? right : _flip[right]!;
                final s = '$ea $op $eb';
                if (!made.contains(s)) {
                  made.add(s);
                  return s;
                }
              }
            }
            final ans = stmt(true);
            final wr = <String>[];
            var guard = 0;
            while (wr.length < 4 && guard++ < 60) {
              final s = stmt(false);
              if (s != ans && !wr.contains(s)) wr.add(s);
            }
            if (wr.length < 4) continue;
            return midChoiceQ(r, 'a < b일 때, 다음 중 옳은 것은?', ans, wr,
                '양변에 음수를 곱할 때만 부등호 방향이 바뀌어요. 옳은 것은 $ans');
          }
        default:
          while (true) {
            final op = _pick(r, _ops), v = rnd(r, -5, 5), k = _nz(r, 5, lo: 2), c = _nz(r, 9);
            final e = _lin(k, c);
            final ev = k * v + c;
            final op2 = _solvedOp(k, op);
            final ans = '$e $op2 ${midMn(ev)}';
            final w = _wrongs(ans, ['$e ${_flip[op2]} ${midMn(ev)}', '$e $op2 ${midMn(k * v)}', '$e $op2 ${midMn(v + c)}']);
            if (w == null) continue;
            return midChoiceQ(r, 'x $op ${midMn(v)}일 때, $e의 값의 범위는?', ans, w,
                '양변에 ${eulReul(midMn(k))} 곱하고 ${eulReul(midMn(c))} 더해요. ${k > 0 ? '양수를 곱하면 부등호 방향은 그대로예요.' : '음수를 곱하면 부등호 방향이 바뀌어요.'} → $ans');
          }
      }
    }),
  ],
);

/// `ax + b op c` 의 좌변을 x = v 로 계산(보기 해설용).
int _evalLin(String ineq, int v) {
  final m = RegExp(r'^(−?\d*)x(?: ([+−]) (\d+))?').firstMatch(ineq)!;
  final a = switch (m[1]!) { '' => 1, '−' => -1, final s => int.parse(s.replaceAll('−', '-')) };
  final b = m[2] == null ? 0 : (m[2] == '+' ? 1 : -1) * int.parse(m[3]!);
  return a * v + b;
}

// ───────────────────────── 2. 일차부등식의 풀이 ─────────────────────────

final ElemTree _m2Ineq2 = manuscriptTree(
  id: '중2-부등식-02',
  title: '일차부등식의 풀이',
  codes: const ['9수02-12'],
  summary: '일차방정식처럼 이항해서 ax > b 꼴로 만든 뒤 x의 계수로 나눠요. 음수로 나누면 부등호 방향을 바꿔요. 괄호는 풀고, 분수·소수는 양변에 같은 수를 곱해 정수로 고쳐요.',
  legacy: const ['M-INEQ-02', 'M-INEQ-06', 'M-INEQ-07', 'M-INEQ-08', 'M-INEQ-09', 'M-INEQ-10', 'M-INEQ-11', 'M-INEQ-12', 'M-INEQ-13'],
  stages: [
    stage('중2-부등식-02', 'compute', _c, '일차부등식 풀기 · 수직선', 14, 'M2-INQ-02-C', (r, i) {
      switch (i % 3) {
        case 0:
          final a = _nz(r, 6), b = rnd(r, -9, 9), k = rnd(r, -6, 6), op = _pick(r, _ops);
          final c = a * k + b;
          final so = _solvedOp(a, op);
          return midChoiceQ(r, '부등식 ${_lin(a, b)} $op ${midMn(c)}의 해는?', _sol(so, k), _solWrongs(so, k, alt: k == 0 ? 1 : null),
              '${b == 0 ? '' : '${midMn(b)}${_eul(midMn(b))} 이항하면 ${_lin(a, 0)} $op ${midMn(c - b)}. '}${_whySolve(a, op)} → ${_sol(so, k)}');
        case 1:
          while (true) {
            final a = _nz(r, 7), cc = _nz(r, 7), b = rnd(r, -9, 9), k = rnd(r, -5, 5), op = _pick(r, _ops);
            if (a == cc) continue;
            final d = b + (a - cc) * k;
            if (d.abs() > 30) continue;
            final so = _solvedOp(a - cc, op);
            return midChoiceQ(r, '부등식 ${_lin(a, b)} $op ${_lin(cc, d)}의 해는?', _sol(so, k), _solWrongs(so, k, alt: k == 0 ? -1 : null),
                'x항은 왼쪽, 수는 오른쪽으로 이항: ${_lin(a - cc, 0)} $op ${midMn(d - b)}. ${_whySolve(a - cc, op)} → ${_sol(so, k)}');
          }
        default:
          final a = _nz(r, 5), b = rnd(r, -9, 9), k = rnd(r, -4, 4), op = _pick(r, _ops);
          final c = a * k + b;
          final so = _solvedOp(a, op);
          final why = '경계 ${midMn(k)}${_eul(midMn(k))} 포함하면(작거나 같다, 크거나 같다) 속이 찬 점, 포함하지 않으면 속이 빈 점이에요.';
          if ((i ~/ 3).isEven) {
            // 해를 보고 맞는 그림 고르기(그림 객관식).
            final ans = _sol(so, k);
            final shifted = _sol(so, k == 0 ? 1 : -k);
            final w = [for (final o in _ops) _sol(o, k), shifted]..remove(ans);
            w.shuffle(r);
            return midFigureChoiceQ(r, '부등식 ${_lin(a, b)} $op ${midMn(c)}의 해를 수직선 위에 바르게 나타낸 것은?', ans, w.take(4),
                (t) => _ineqFigure(t, k), '해는 $ans. $why');
          }
          // 그림을 보고 해 고르기: 수직선이 나타내는 해를 갖는 부등식을 고른다.
          final ans = '${_lin(a, b)} $op ${midMn(c)}';
          final w = [for (final o in _ops) if (o != op) '${_lin(a, b)} $o ${midMn(c)}', '${_lin(a, b)} $op ${midMn(c + (c == 0 ? 1 : -c))}']..shuffle(r);
          return midChoiceQ(r, '다음 중 해를 수직선 위에 나타낸 것이 그림과 같은 부등식은?', ans, w,
              '그림의 해는 ${_sol(so, k)}. ${a < 0 ? 'x의 계수가 음수라서 ${midMn(a)}${_ro(midMn(a))} 나누면 부등호 방향이 바뀌어요. ' : ''}$why',
              figure: _ineqFigure(_sol(so, k), k));
      }
    }),
    stage('중2-부등식-02', 'compute2', _c, '괄호 · 분수 · 소수가 있는 부등식, 정수인 해', 16, 'M2-INQ-02-C2', (r, i) {
      switch (i % 3) {
        case 0:
          while (true) {
            final m = _nz(r, 4, lo: 2), a = _nz(r, 2), b = _nz(r, 6), cc = rnd(r, -4, 4), k = rnd(r, -5, 5), op = _pick(r, _ops);
            final coef = m * a - cc;
            if (coef == 0) continue;
            final d = m * a * k + m * b - cc * k;
            if (d.abs() > 40) continue;
            final so = _solvedOp(coef, op);
            final rhs = cc == 0 ? midMn(d) : _lin(cc, d);
            return midChoiceQ(r, '부등식 ${midMn(m)}(${_lin(a, b)}) $op $rhs의 해는?', _sol(so, k), _solWrongs(so, k, alt: k == 0 ? 2 : null),
                '괄호를 풀면 ${_lin(m * a, m * b)} $op $rhs. 정리하면 ${_lin(coef, 0)} $op ${midMn(d - m * b)}. ${_whySolve(coef, op)} → ${_sol(so, k)}');
          }
        case 1:
          while (true) {
            final op = _pick(r, _ops);
            if ((i ~/ 3).isEven) {
              // {x/p} + b op {x/q} + d
              final (p, q) = _pick(r, const [(2, 3), (3, 2), (2, 4), (4, 2), (3, 4), (4, 3), (2, 6), (6, 3), (3, 6), (6, 2)]);
              final l = p * q ~/ gcdInt(p, q);
              final co = l ~/ p - l ~/ q;
              final t = _nz(r, 2);
              final k = l * t;
              final b = rnd(r, -5, 5);
              final d = b + t * co;
              final so = _solvedOp(co, op);
              String side(int den, int cst) => cst == 0 ? '{x/$den}' : '{x/$den} ${cst < 0 ? '−' : '+'} ${cst.abs()}';
              return midChoiceQ(r, '부등식 ${side(p, b)} $op ${side(q, d)}의 해는?', _sol(so, k), _solWrongs(so, k),
                  '양변에 $l을 곱하면 ${_lin(l ~/ p, l * b)} $op ${_lin(l ~/ q, l * d)}. 정리하면 ${_lin(co, 0)} $op ${midMn(l * (d - b))} → ${_sol(so, k)}');
            }
            // 소수 계수: (A x + B)/10 op (C x + D)/10
            final aa = _nz(r, 9), cc = _nz(r, 9), bb = rnd(r, -20, 20), k = rnd(r, -6, 6);
            if (aa == cc || aa.abs() == 10 || cc.abs() == 10) continue;
            final dd = bb + (aa - cc) * k;
            if (dd.abs() > 40) continue;
            final so = _solvedOp(aa - cc, op);
            return midChoiceQ(r, '부등식 ${_decLin(aa, bb)} $op ${_decLin(cc, dd)}의 해는?', _sol(so, k), _solWrongs(so, k, alt: k == 0 ? 3 : null),
                '양변에 10을 곱하면 ${_lin(aa, bb)} $op ${_lin(cc, dd)}. 정리하면 ${_lin(aa - cc, 0)} $op ${midMn(dd - bb)} → ${_sol(so, k)}');
          }
        default:
          while (true) {
            final a = _nz(r, 5, lo: 2), b = rnd(r, -9, 9), c = rnd(r, -15, 15), op = _pick(r, _ops);
            if ((c - b) % a == 0) continue; // 경계가 정수가 아닌 것만(찾는 재미)
            final so = _solvedOp(a, op);
            final bound = (c - b) / a;
            final upper = so == '<' || so == '≤';
            final natural = upper && bound > 1 && (i ~/ 3).isOdd;
            final q = '부등식 ${_lin(a, b)} $op ${midMn(c)}';
            if (natural) {
              final cnt = bound.floor();
              return numQ('$q${_eul(q)} 만족하는 자연수 x의 개수는?', cnt,
                  '해는 x $so ${midFr(c - b, a)}, 즉 x는 ${elemDec(bound, digits: 2)}보다 ${so == '<' ? '작아요' : '작거나 같아요'}. 자연수는 1부터 $cnt까지 $cnt개');
            }
            final ans = upper ? bound.floor() : bound.ceil();
            return intQ('$q${_eul(q)} 만족하는 ${upper ? '가장 큰' : '가장 작은'} 정수 x는?', ans,
                '${_whySolve(a, op)} 해는 x $so ${midFr(c - b, a)}. ${midFr(c - b, a)}${_wa(midFr(c - b, a))} 가장 가까운 ${upper ? '작은' : '큰'} 정수는 ${midMn(ans)}');
          }
      }
    }),
  ],
);

// ───────────────────────── 3. 일차부등식의 활용 ─────────────────────────

final ElemTree _m2Ineq3 = manuscriptTree(
  id: '중2-부등식-03',
  title: '일차부등식의 활용',
  codes: const ['9수02-12'],
  summary: '구하려는 것을 x로 놓고, 「이하·이상·넘지 않게」 같은 말을 부등호로 바꿔 부등식을 세워요. 해 가운데 문제에 맞는 수(자연수, 정수)를 골라요.',
  legacy: const ['M-INEQ-16', 'M-INEQ-17'],
  stages: [
    stage('중2-부등식-03', 'compute', _c, '개수와 금액', 18, 'M2-INQ-03-C', (r, i) {
      switch (i % 3) {
        case 0:
          final p = _pick<int>(r, const [300, 400, 500, 600, 700, 800, 900, 1200]);
          final b = _pick<int>(r, const [1000, 1500, 2000, 2500]);
          final mx = rnd(r, 4, 15);
          final m = b + p * mx + rnd(r, 0, p - 100) ~/ 100 * 100;
          return numQ('한 개에 $p원인 과자를 몇 개 사서 $b원짜리 바구니에 담으려고 해요. 전체 금액이 $m원 이하가 되게 하려면 과자는 최대 몇 개까지 살 수 있을까요?',
              (m - b) ~/ p, '과자를 x개라 하면 ${p}x + $b ≤ $m, ${p}x ≤ ${m - b}, x ≤ ${midFr(m - b, p)}. 가장 큰 자연수는 ${(m - b) ~/ p}');
        case 1:
          while (true) {
            final pp = _pick<int>(r, const [1000, 1200, 1500, 2000, 2500]);
            final q = pp - _pick<int>(r, const [200, 300, 400, 500]);
            final t = _pick<int>(r, const [1800, 2000, 2400, 3000, 3500, 4000]);
            final diff = pp - q;
            final ans = t ~/ diff + 1;
            if (ans > 30) continue;
            return numQ('공책이 동네 문구점에서는 한 권에 $pp원, 할인 매장에서는 한 권에 $q원이에요. 할인 매장에 다녀오려면 교통비가 $t원 들어요. 할인 매장에서 사는 것이 더 싸려면 공책을 최소 몇 권 사야 할까요?',
                ans, 'x권이라 하면 ${q}x + $t < ${pp}x, ${diff}x > $t, x > ${midFr(t, diff)}. 가장 작은 자연수는 $ans');
          }
        default:
          final s = rnd(r, 20, 90);
          final n = (s - 1) ~/ 3; // 3n < s 인 가장 큰 n
          return numQ('연속하는 세 자연수의 합이 $s보다 작아요. 세 수 중 가장 큰 수가 될 수 있는 가장 큰 값은?', n + 1,
              '가운데 수를 x라 하면 (x − 1) + x + (x + 1) < $s, 3x < $s, x < ${midFr(s, 3)}. x는 최대 $n, 가장 큰 수는 ${n + 1}');
      }
    }),
    stage('중2-부등식-03', 'compute2', _c, '거리와 속력 · 평균 · 부등식 세우기', 18, 'M2-INQ-03-C2', (r, i) {
      switch (i % 3) {
        case 0:
          final (a, b, h) = _pick(r, const [(3, 6, 2), (6, 3, 2), (4, 4, 2), (4, 12, 3), (12, 4, 3), (6, 6, 3), (5, 20, 4), (20, 5, 4), (8, 8, 4), (6, 12, 4), (12, 6, 4), (10, 10, 5)]);
          final t = rnd(r, 1, 4);
          return numQ('같은 길을 갈 때는 시속 $a km, 올 때는 시속 $b km로 걸어서 다녀오려고 해요. 전체 걸리는 시간이 $t시간 이내가 되게 하려면 최대 몇 km 떨어진 곳까지 갈 수 있을까요?',
              h * t, '갈 때 {x/$a}시간, 올 때 {x/$b}시간이 걸리니 {x/$a} + {x/$b} ≤ $t. 정리하면 {x/$h} ≤ $t, x ≤ ${h * t}');
        case 1:
          while (true) {
            final m = rnd(r, 75, 92), a = rnd(r, 60, 100), b = rnd(r, 60, 100);
            final need = 3 * m - a - b;
            if (need < 50 || need > 100) continue;
            return numQ('두 번의 수학 시험에서 $a점, $b점을 받았어요. 세 번의 평균이 $m점 이상이 되려면 세 번째 시험에서 최소 몇 점을 받아야 할까요?', need,
                '세 번째 점수를 x점이라 하면 {$a + $b + x/3} ≥ $m, $a + $b + x ≥ ${3 * m}, x ≥ $need');
          }
        default:
          final p = _pick<int>(r, const [300, 500, 700, 800, 1200]);
          final b = _pick<int>(r, const [1000, 1500, 2000]);
          final m = b + p * rnd(r, 3, 10);
          final kind = (i ~/ 3) % 3;
          final (word, op) = [('이하', '≤'), ('미만', '<'), ('이상', '≥')][kind];
          final ans = '${p}x + $b $op $m';
          final w = [for (final o in _ops) if (o != op) '${p}x + $b $o $m', '$m $op ${p}x + $b']..shuffle(r);
          return midChoiceQ(r, '한 개에 $p원인 사탕 x개와 $b원짜리 상자 하나의 값이 $m원 $word예요. 이것을 부등식으로 나타내면?', ans, w,
              '${word == '이하' ? '이하는' : '$word은'} ${{'≤': '「작거나 같다」', '<': '「작다」', '≥': '「크거나 같다」'}[op]}로 나타내요. 사탕 값 ${p}x에 상자 값 $b을 더해요.');
      }
    }),
  ],
);

final ElemTree _m2IneqApplied = appliedTree(
  id: '중2-부등식-응용',
  title: '일차부등식 응용·심화',
  codes: const ['9수02-11', '9수02-12'],
  summary: '해가 주어진 부등식에서 모르는 수를 거꾸로 찾고, 해의 개수를 세요.',
  legacy: const ['M-INEQ-14', 'M-INEQ-15'],
  remember: '음수로 나누면 부등호 방향이 바뀐다',
  core: '해가 같으면 경계의 수와 방향이 같다',
  typePrefix: 'M2-INQX',
  titles: const ['□ 안의 계수', '상수 구하기', '소수 계수와 자연수 해', '해가 같은 두 부등식', '시간 단축 도전'],
  blank: (r, i) {
    final a = rnd(r, 2, 9), k = rnd(r, 1, 9), b = rnd(r, 1, 9);
    final op = _pick(r, _ops);
    final c = a * k - b;
    return numQ('부등식 □x − $b $op ${midMn(c)}의 해가 ${_sol(op, k)}일 때, □에 알맞은 자연수는?', a,
        '□x $op ${c + b}에서 해가 ${_sol(op, k)}${_ga('$k')} 되려면 ${c + b} ÷ □ = $k, □ = $a');
  },
  reverse: (r, i) {
    while (true) {
      final p = _nz(r, 5), q = _nz(r, 5), d = rnd(r, -9, 9), k = rnd(r, -6, 6), op = _pick(r, _ops);
      if (p == q) continue;
      final a = d - (p - q) * k;
      final so = _solvedOp(p - q, op);
      return intQ('부등식 ${_lin(p, 0)} + a $op ${_lin(q, d)}의 해가 ${_sol(so, k)}일 때, 상수 a의 값은?', a,
          '정리하면 ${_lin(p - q, 0)} $op ${midMn(d)} − a. ${_whySolve(p - q, op)} 경계가 $k이려면 ${midMn(d)} − a = ${midMn((p - q) * k)}, a = ${midMn(a)}');
    }
  },
  mix: (r, i) {
    while (true) {
      final aa = rnd(r, 1, 9), cc = rnd(r, 1, 9), bb = rnd(r, -20, 20);
      if (aa == cc) continue;
      final k = rnd(r, 2, 9);
      // aa x + bb op cc x + dd, 해가 x ≤ k 또는 x < k 가 되게
      final upperOp = r.nextBool() ? '≤' : '<';
      final op = aa > cc ? upperOp : _flip[upperOp]!;
      final dd = bb + (aa - cc) * k;
      if (dd.abs() > 40) continue;
      final cnt = upperOp == '≤' ? k : k - 1;
      final q = '부등식 ${_decLin(aa, bb)} $op ${_decLin(cc, dd)}';
      return numQ('$q${_eul(q)} 만족하는 자연수 x의 개수는?', cnt,
          '양변에 10을 곱하면 ${_lin(aa, bb)} $op ${_lin(cc, dd)}, 해는 ${_sol(upperOp, k)}. 자연수는 $cnt개');
    }
  },
  twoStep: (r, i) {
    while (true) {
      final a1 = _nz(r, 5), c1 = _nz(r, 5), b1 = rnd(r, -9, 9), k = rnd(r, -5, 5), op1 = _pick(r, _ops);
      if (a1 == c1) continue;
      final d1 = b1 + (a1 - c1) * k;
      if (d1.abs() > 30) continue;
      final so = _solvedOp(a1 - c1, op1);
      final p = _nz(r, 5), q = _nz(r, 5);
      if (p == q) continue;
      // p x op2 q x + a → (p − q) x op2 a → 해의 방향이 so 와 같게
      final op2 = (p - q) > 0 ? so : _flip[so]!;
      final a = (p - q) * k;
      return intQ('두 부등식 ${_lin(a1, b1)} $op1 ${_lin(c1, d1)}, ${_lin(p, 0)} $op2 ${_lin(q, 0)} + a의 해가 서로 같을 때, 상수 a의 값은?', a,
          '첫째 부등식의 해는 ${_sol(so, k)}. 둘째를 정리하면 ${_lin(p - q, 0)} $op2 a, 양변을 ${midMn(p - q)}${_ro(midMn(p - q))} 나눈 경계가 ${midMn(k)}이어야 하니 a = ${_pa(p - q)} × ${_pa(k)} = ${midMn(a)}');
    }
  },
  speed: (r, i) {
    final a = _nz(r, 6, lo: 2), k = rnd(r, -6, 6), op = _pick(r, _ops);
    final so = _solvedOp(a, op);
    return midChoiceQ(r, '부등식 ${_lin(a, 0)} $op ${midMn(a * k)}의 해는?', _sol(so, k), [_sol(_flip[so]!, k), _sol(so, -k == k ? k + 1 : -k)],
        _whySolve(a, op));
  },
  speedSeconds: 8,
);

final ElemUnit unitM2Ineq = ElemUnit(
  id: 'm2-ineq',
  grade: 8,
  term: 1,
  title: '일차부등식',
  achievementCodes: const ['9수02-11', '9수02-12'],
  trees: [_m2Ineq1, _m2Ineq2, _m2Ineq3],
  applied: _m2IneqApplied,
);
