/// 중3 1학기 — 근호를 포함한 식의 계산(곱셈 · 나눗셈, 분모의 유리화, 덧셈 · 뺄셈, 혼합 계산) (중3 과정 grade 9).
///
/// 개념 화면은 docs/elementary_concepts/m3-radical.md 에서 읽고 연습 단계만 여기서 만든다.
/// 2022 개정 [9수01-10]. 분모의 유리화는 분모가 a√{b} 꼴일 때만 다룬다(분모가 √{a} + √{b} 꼴은 곱셈 공식 뒤, 인수분해 단원 응용).
/// 숫자판으로 치는 답은 `±a√{b}` 꼴(또는 정수)만, 근호가 든 분수 · `p + q√{r}` 꼴 답은 고르기로 낸다.
/// 응용의 도형 문제는 기존 M-GEO-67(피타고라스 정리와 제곱근)을 잇고, 잠긴 M-GEO-82(피타고라스 심화)는 연결하지 않은 채
/// 원뿔의 높이 · 직육면체 겉면의 가장 짧은 거리 유형만 옮겨 왔다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _c = ElemStageKind.compute;

/// 근호 안에 자주 쓰는 제곱인수 없는 수.
const List<int> _small = [2, 3, 5, 6, 7];
final List<int> _sf15 = sqFreeUpTo(15);

/// 기약분수 꼴 근호 표기: (k√{s}) / d. d = 1 이면 k√{s}.
String radFrac(int k, int s, int d) {
  final g = gcdInt(k.abs(), d);
  final kk = k ~/ g, dd = d ~/ g;
  if (dd == 1) return rad(kk, s);
  final top = s == 1 ? '${kk.abs()}' : (kk.abs() == 1 ? '√{$s}' : '${kk.abs()}√{$s}');
  return '${kk < 0 ? '−' : ''}{$top/$dd}';
}

/// x√{s} ± y√{t} 표기(x, y 는 0 이 아닌 정수).
String twoRad(int x, int s, int y, int t) => '${rad(x, s)} ${y < 0 ? '−' : '+'} ${rad(y.abs(), t)}';

/// p ± q√{s} 표기(정수 먼저).
String intRad(int p, int q, int s) => '${sgn(p)} ${q < 0 ? '−' : '+'} ${rad(q.abs(), s)}';

/// 서로 다른 오답만 남긴다.
List<String> _wrong(String ans, Iterable<String> ws) => [for (final w in {...ws}) if (w != ans) w];

// ───────────────────────── 01 곱셈과 나눗셈 ─────────────────────────

final ElemTree _m3Rad1 = manuscriptTree(
  id: '중3-근호계산-01',
  title: '근호를 포함한 식의 곱셈과 나눗셈',
  codes: const ['9수01-10'],
  summary: 'a > 0, b > 0일 때 √{a} × √{b} = √{ab}, √{a} ÷ √{b} = √{{a/b}}예요. 근호 안에 제곱인 인수가 있으면 √{a^{2}b} = a√{b}처럼 근호 밖으로 꺼내고, 거꾸로 a√{b} = √{a^{2}b}로 넣을 수도 있어요.',
  legacy: const ['M-IRR-05', 'M-IRR-03'],
  stages: [
    stage('중3-근호계산-01', 'compute', _c, '근호끼리 곱하고 나누기', 16, 'M3-RAD-01-C', (r, i) {
      (int, int) pair() {
        while (true) {
          final a = pick3(r, _sf15), b = pick3(r, _sf15);
          if (a != b && isSqFree(a * b) && a * b <= 105) return (a, b);
        }
      }

      switch (i % 4) {
        case 0:
          final (a, b) = pair();
          return strQ('${eul('√{$a} × √{$b}')} 계산하면?', '√{${a * b}}', '√{$a} × √{$b} = √{$a × $b} = √{${a * b}}');
        case 1:
          final (a, b) = pair();
          final k = rnd(r, 2, 5), m = rnd(r, 2, 5);
          final e = '$k√{$a} × $m√{$b}';
          return strQ('${eul(e)} 계산하면?', rad(k * m, a * b), '근호 밖의 수끼리, 근호 안의 수끼리 곱해요. $k × $m = ${k * m}, √{$a × $b} = √{${a * b}}');
        case 2:
          final c = pick3(r, _sf15), b = rnd(r, 2, 10);
          final e = '√{${b * c}} ÷ √{$b}';
          return strQ('${eul(e)} 계산하면?', '√{$c}', '$e = √{{${b * c}/$b}} = √{$c}');
        default:
          while (true) {
            final s = pick3(r, _small), u = rnd(r, 1, 4), v = rnd(r, 1, 4);
            if (u == v) continue;
            final a = s * u * u, b = s * v * v;
            return numQ('√{$a} × √{$b}의 값은?', s * u * v, '√{$a} × √{$b} = √{${a * b}} = √{${s * u * v}^{2}} = ${s * u * v}');
          }
      }
    }),
    stage('중3-근호계산-01', 'compute2', _c, '근호 밖으로 꺼내기, 안으로 넣기', 18, 'M3-RAD-01-C2', (r, i) {
      while (true) {
        final k = rnd(r, 2, 6), s = pick3(r, _sf15);
        final n = k * k * s;
        if (n > 200) continue;
        switch (i % 4) {
          case 0:
            return strQ('${eul('√{$n}')} a√{b} 꼴로 나타내면? (a, b는 자연수이고, 그중 b가 가장 작도록)', rad(k, s),
                '√{$n} = √{$k^{2} × $s} = $k√{$s}');
          case 1:
            return numQ('$k√{$s} = √{□}일 때, □ 안에 알맞은 수는?', n, '$k√{$s} = √{$k^{2} × $s} = √{$n}');
          case 2:
            final ans = '{√{$s}/$k}';
            return midChoiceQ(r, '${eul('√{{$s/${k * k}}}')} 간단히 하면?', ans,
                _wrong(ans, ['{√{$s}/${k * k}}', '$k√{$s}', '{$s/$k}']),
                '√{{$s/${k * k}}} = {√{$s}/√{${k * k}}} = {√{$s}/$k}');
          default:
            final forms = <(String, int)>{};
            while (forms.length < 3) {
              final kk = rnd(r, 1, 5), ss = pick3(r, _small);
              final v = kk * kk * ss;
              if (forms.any((f) => f.$2 == v)) continue;
              forms.add((rad(kk, ss), v));
            }
            final list = forms.toList();
            final best = list.reduce((a, b) => a.$2 > b.$2 ? a : b);
            return midChoiceQ(r, '${list.map((f) => f.$1).join(', ')} 중에서 가장 큰 수는?', best.$1, [for (final f in list) if (f != best) f.$1],
                '모두 근호 안으로 넣으면 ${list.map((f) => '√{${f.$2}}').join(', ')}이라서 가장 큰 수는 ${yo(best.$1)}');
        }
      }
    }),
  ],
);

// ───────────────────────── 02 분모의 유리화 ─────────────────────────

final ElemTree _m3Rad2 = manuscriptTree(
  id: '중3-근호계산-02',
  title: '분모의 유리화',
  codes: const ['9수01-10'],
  summary: '분모에 근호가 있으면 분모와 분자에 같은 근호를 곱해 분모를 유리수로 바꿔요. {a/√{b}} = {a × √{b}/√{b} × √{b}} = {a√{b}/b}예요. 값은 그대로이고 모양만 바뀌어요.',
  legacy: const ['M-IRR-07'],
  stages: [
    stage('중3-근호계산-02', 'compute', _c, '분모를 유리수로', 18, 'M3-RAD-02-C', (r, i) {
      final b = pick3(r, _sf15);
      switch (i % 4) {
        case 0:
          final m = rnd(r, 1, 6), a = b * m;
          return strQ('{$a/√{$b}}의 분모를 유리화하면?', rad(m, b), '{$a × √{$b}/√{$b} × √{$b}} = {$a√{$b}/$b} = ${rad(m, b)}');
        case 1:
          while (true) {
            final a = rnd(r, 1, 12);
            if (a % b == 0) continue;
            final ans = radFrac(a, b, b);
            return midChoiceQ(r, '{$a/√{$b}}의 분모를 유리화하면?', ans, _wrong(ans, [rad(a, b), '{$a/$b}', '{√{$b}/$a}', '{${rad(a, b)}/${b * b}}']),
                '분모와 분자에 ${eul('√{$b}')} 곱하면 {${rad(a, b)}/$b}${ans == '{${rad(a, b)}/$b}' ? '' : ' = $ans'}');
          }
        case 2:
          final a = rnd(r, 1, 12), k = rnd(r, 2, 5);
          final ans = radFrac(a, b, k * b);
          return midChoiceQ(r, '{$a/$k√{$b}}의 분모를 유리화하면?', ans,
              _wrong(ans, [radFrac(a, b, k), radFrac(a, b, k * b * b), radFrac(a * k, b, b)]),
              '분모와 분자에 √{$b}만 곱하면 분모는 $k × $b = ${yo('${k * b}')}. 답은 ${yo(ans)}');
        default:
          while (true) {
            final a = pick3(r, _sf15);
            if (a == b || gcdInt(a, b) != 1) continue;
            final (u, v) = sqParts(a * b);
            final ans = radFrac(u, v, b);
            return midChoiceQ(r, '{√{$a}/√{$b}}의 분모를 유리화하면?', ans, _wrong(ans, ['{√{$a}/$b}', '√{${a * b}}', radFrac(u, v, a)]),
                '{√{$a} × √{$b}/√{$b} × √{$b}} = $ans');
          }
      }
    }),
    stage('중3-근호계산-02', 'compute2', _c, '유리화하고 간단히', 18, 'M3-RAD-02-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final b = pick3(r, _sf15), m = rnd(r, 2, 7), a = b * m;
          return numQ('{$a/√{$b}} = k√{$b}일 때, k의 값은?', m, '{$a/√{$b}} = {$a√{$b}/$b} = $m√{$b}');
        case 1:
          while (true) {
            final a = rnd(r, 1, 12), b = pick3(r, _sf15);
            if (gcdInt(a, b) != 1 || a == b) continue;
            final (u, v) = sqParts(a * b);
            final ans = radFrac(u, v, b);
            return midChoiceQ(r, '√{{$a/$b}}의 분모를 유리화하면?', ans, _wrong(ans, ['{√{$a}/$b}', '{√{$b}/$a}', '{√{${a * b}}/${b * b}}']),
                '√{{$a/$b}} = {√{$a}/√{$b}} = {√{${a * b}}/$b}${ans == '{√{${a * b}}/$b}' ? '' : ' = $ans'}');
          }
        case 2:
          while (true) {
            final b = pick3(r, _small), k = rnd(r, 2, 3), m = rnd(r, 1, 5);
            final a = k * b * m, n = k * k * b;
            if (n > 75) continue;
            return strQ('{$a/√{$n}}의 분모를 유리화하면?', rad(m, b),
                '√{$n} = $k√{$b}이므로 {$a/$k√{$b}} = {$a√{$b}/${k * b}} = ${rad(m, b)}');
          }
        default:
          final b = pick3(r, _small), k = rnd(r, 1, 6) * b;
          return strQ('${eul('$k ÷ √{$b}')} 계산하고 분모를 유리화하면?', rad(k ~/ b, b), '$k ÷ √{$b} = {$k/√{$b}} = {$k√{$b}/$b} = ${rad(k ~/ b, b)}');
      }
    }),
  ],
);

// ───────────────────────── 03 덧셈과 뺄셈 ─────────────────────────

final ElemTree _m3Rad3 = manuscriptTree(
  id: '중3-근호계산-03',
  title: '근호를 포함한 식의 덧셈과 뺄셈',
  codes: const ['9수01-10'],
  summary: '근호 안의 수가 같은 것끼리 동류항처럼 계수를 더하고 빼요. 2√{3} + 4√{3} = 6√{3}이에요. 근호 안의 수가 다르면 먼저 a√{b} 꼴로 간단히 해 보고, 그래도 다르면 그대로 둬요. √{2} + √{3}은 √{5}가 아니에요.',
  legacy: const ['M-IRR-04'],
  stages: [
    stage('중3-근호계산-03', 'compute', _c, '같은 근호끼리 더하고 빼기', 16, 'M3-RAD-03-C', (r, i) {
      final s = pick3(r, _sf15);
      switch (i % 4) {
        case 0:
          final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
          final e = '${rad(a, s)} + ${rad(b, s)}';
          return strQ('${eul(e)} 계산하면?', rad(a + b, s), '($a + $b)√{$s} = ${rad(a + b, s)}');
        case 1:
          while (true) {
            final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
            if (a == b) continue;
            final e = '${rad(a, s)} − ${rad(b, s)}';
            return strQ('${eul(e)} 계산하면?', rad(a - b, s), '($a − $b)√{$s} = ${rad(a - b, s)}');
          }
        case 2:
          while (true) {
            final p = rnd(r, 1, 5), q = rnd(r, 1, 5);
            if (p * p * s > 200 || q * q * s > 200 || p == q && p == 1) continue;
            final e = '√{${p * p * s}} + √{${q * q * s}}';
            return strQ('${eul(e)} 계산하면?', rad(p + q, s), '√{${p * p * s}} = ${rad(p, s)}, √{${q * q * s}} = ${rad(q, s)}이므로 ${rad(p + q, s)}');
          }
        default:
          while (true) {
            final a = rnd(r, 1, 9), b = rnd(r, 1, 9), c = rnd(r, 1, 9);
            if (a + b == c) continue;
            final e = '${rad(a, s)} + ${rad(b, s)} − ${rad(c, s)}';
            return strQ('${eul(e)} 계산하면?', rad(a + b - c, s), '($a + $b − $c)√{$s} = ${rad(a + b - c, s)}');
          }
      }
    }),
    stage('중3-근호계산-03', 'compute2', _c, '간단히 한 뒤 더하고 빼기', 20, 'M3-RAD-03-C2', (r, i) {
      final s = pick3(r, _small);
      switch (i % 4) {
        case 0:
          while (true) {
            final s = pick3(r, _small), t = pick3(r, _small);
            if (t <= s) continue;
            final a = rnd(r, 1, 9), b = rnd(r, 1, 9), c = rnd(r, 1, 9), d = rnd(r, 1, 9);
            final x = a - c, y = b + d;
            if (x == 0) continue;
            final e = '${rad(a, s)} + ${rad(b, t)} − ${rad(c, s)} + ${rad(d, t)}';
            final ans = twoRad(x, s, y, t);
            return midChoiceQ(r, '${eul(e)} 계산하면?', ans,
                _wrong(ans, [twoRad(y, s, x, t), rad(x + y, s + t), twoRad(a + c, s, y, t), twoRad(x, s, b - d == 0 ? y + 1 : b - d, t)]),
                '√{$s}끼리 $a − $c = ${sgn(x)}, √{$t}끼리 $b + $d = $y이므로 ${yo(ans)}');
          }
        case 1:
          while (true) {
            final p = rnd(r, 1, 6), q = rnd(r, 1, 6);
            if (p == q || p * p * s > 200 || q * q * s > 200) continue;
            final e = '√{${p * p * s}} − √{${q * q * s}}';
            return strQ('${eul(e)} 계산하면?', rad(p - q, s), '${rad(p, s)} − ${rad(q, s)} = ${rad(p - q, s)}');
          }
        case 2:
          while (true) {
            final p = rnd(r, 1, 6), q = rnd(r, 1, 6), u = rnd(r, 1, 6);
            if (p + q == u || [p, q, u].any((x) => x * x * s > 200)) continue;
            final e = '√{${p * p * s}} + √{${q * q * s}} − √{${u * u * s}}';
            return strQ('${eul(e)} 계산하면?', rad(p + q - u, s), '${rad(p, s)} + ${rad(q, s)} − ${rad(u, s)} = ${rad(p + q - u, s)}');
          }
        default:
          final k = rnd(r, 1, 6), m = rnd(r, 1, 5), a = s * m;
          final e = '${rad(k, s)} + {$a/√{$s}}';
          return strQ('${eul(e)} 계산하면?', rad(k + m, s), '{$a/√{$s}} = {$a√{$s}/$s} = ${rad(m, s)}이므로 ${rad(k, s)} + ${rad(m, s)} = ${rad(k + m, s)}');
      }
    }),
  ],
);

// ───────────────────────── 04 혼합 계산 ─────────────────────────

final ElemTree _m3Rad4 = manuscriptTree(
  id: '중3-근호계산-04',
  title: '근호를 포함한 식의 혼합 계산',
  codes: const ['9수01-10'],
  summary: '괄호는 분배법칙으로 풀고, 곱셈 · 나눗셈을 먼저 한 뒤 덧셈 · 뺄셈을 해요. 근호 밖의 정수는 근호 밖의 수(계수)에만 곱해요. a, b가 유리수일 때 a + b√{2}가 유리수가 되려면 b = 0이어야 해요.',
  legacy: const ['M-IRR-06'],
  stages: [
    stage('중3-근호계산-04', 'compute', _c, '분배법칙과 계산 순서', 20, 'M3-RAD-04-C', (r, i) {
      switch (i % 4) {
        case 0:
          while (true) {
            final a = pick3(r, _small), b = pick3(r, _small);
            if (a == b || !isSqFree(a * b)) continue;
            final ans = intRad(a, 1, a * b);
            final e = '√{$a}(√{$b} + √{$a})';
            return midChoiceQ(r, '${eul(e)} 계산하면?', ans, _wrong(ans, ['$a + √{$b}', '√{${a * b + a}}', intRad(2 * a, 1, a * b), '${a * a} + √{${a * b}}']),
                '√{$a} × √{$b} + √{$a} × √{$a} = √{${a * b}} + $a');
          }
        case 1:
          final k = rnd(r, 2, 6), m = rnd(r, 1, 9), s = pick3(r, _sf15);
          final ans = intRad(k * m, k, s);
          final e = '$k($m + √{$s})';
          return midChoiceQ(r, '${eul(e)} 계산하면?', ans, _wrong(ans, [intRad(k * m, 1, s), rad(k * m, s), intRad(m, k, s), intRad(k * m, k, k * s)]),
              '$k × $m + $k × √{$s} = $ans');
        case 2:
          while (true) {
            final a = rnd(r, 2, 15), b = rnd(r, 2, 15), c = rnd(r, 2, 10);
            if ((a * b) % c != 0 || a == c || b == c || isSq(a) || isSq(b) || isSq(c)) continue;
            final (k, s) = sqParts(a * b ~/ c);
            if (s == 1 && k == 1) continue;
            final e = '√{$a} × √{$b} ÷ √{$c}';
            return strQ('${eul(e)} 계산하면?', rad(k, s), '√{{$a × $b/$c}} = √{${a * b ~/ c}} = ${rad(k, s)}');
          }
        default:
          while (true) {
            final s = pick3(r, _small), u = rnd(r, 2, 4), c = rnd(r, 1, 6);
            final n = u * u * s;
            final pairs = [for (var x = 2; x * x <= n; x++) if (n % x == 0 && n ~/ x >= 2 && x != n ~/ x) (x, n ~/ x)];
            if (pairs.isEmpty) continue;
            final (x, y) = pick3(r, pairs);
            final e = '√{$x} × √{$y} + ${rad(c, s)}';
            return strQ('${eul(e)} 계산하면?', rad(u + c, s), '√{$x} × √{$y} = √{$n} = ${rad(u, s)}이므로 ${rad(u, s)} + ${rad(c, s)} = ${rad(u + c, s)}');
          }
      }
    }),
    stage('중3-근호계산-04', 'compute2', _c, '유리수가 되는 조건과 여러 계산', 20, 'M3-RAD-04-C2', (r, i) {
      switch (i % 4) {
        case 0:
          final s = pick3(r, _small), p = rnd(r, 1, 9), q = rnd(r, 1, 9), m = rnd(r, 1, 9);
          final e = '($p + a√{$s}) − ($q − ${rad(m, s)})';
          return numQ('${ig(e)} 유리수가 되도록 하는 유리수 a의 값은?', -m,
              '정리하면 ${p - q == 0 ? '' : '${sgn(p - q)} + '}${yo('(a + $m)√{$s}')}. 유리수가 되려면 a + $m = 0이어야 하니까 a = −$m');
        case 1:
          final s = pick3(r, _sf15), a = rnd(r, 2, 6);
          if (i % 8 < 4) {
            return numQ('(${rad(a, s)})^{2}의 값은?', a * a * s, '$a^{2} × (√{$s})^{2} = ${a * a} × $s = ${a * a * s}');
          }
          final b = rnd(r, 2, 6);
          return numQ('${rad(a, s)} × ${rad(b, s)}의 값은?', a * b * s, '$a × $b × (√{$s})^{2} = ${a * b} × $s = ${a * b * s}');
        case 2:
          while (true) {
            final s = pick3(r, _small), t = pick3(r, _small), u = rnd(r, 1, 3), v = rnd(r, 1, 5);
            if (s == t || !isSqFree(s * t) || u * u * s * t > 200) continue;
            final ans = intRad(v, u, t);
            final e = '(√{${u * u * s * t}} + √{${v * v * s}}) ÷ √{$s}';
            return midChoiceQ(r, '${eul(e)} 계산하면?', ans, _wrong(ans, [intRad(v, u, s * t), intRad(v * v, u, t), rad(u + v, t), intRad(u, v, t)]),
                '√{${u * u * s * t}} ÷ √{$s} = √{${u * u * t}} = ${rad(u, t)}, √{${v * v * s}} ÷ √{$s} = √{${v * v}} = $v이므로 $ans');
          }
        default:
          final s = pick3(r, _small), k = rnd(r, 1, 3), m = rnd(r, 1, 4), n = rnd(r, 1, 9);
          final ans = intRad(k * m * s, -k * n, s);
          final e = '${rad(k, s)}(${rad(m, s)} − $n)';
          return midChoiceQ(r, '${eul(e)} 계산하면?', ans, _wrong(ans, [intRad(k * m * s, -n, s), intRad(k * m, -k * n, s), intRad(k * m * s, k * n, s), rad(k * m * s - k * n, s)]),
              '${rad(k, s)} × ${rad(m, s)} = ${k * m * s}, ${rad(k, s)} × $n = ${rad(k * n, s)}이므로 $ans');
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

/// ∠C = 90° 인 직각삼각형 ABC (C 원점, BC 가로 [a], AC 세로 [b]).
Map<String, GeoPt> _abc(num a, num b) => {'A': (0, b.toDouble()), 'B': (a.toDouble(), 0), 'C': (0, 0)};

/// 직육면체 겨냥도(가로 [a], 세로(깊이) [b], 높이 [c]).
Map<String, GeoPt> _box(num a, num b, num c) {
  final d = gPolar(b, 35);
  final base = <String, GeoPt>{'A': (0, 0), 'B': (a.toDouble(), 0)};
  base['C'] = gAdd(base['B']!, d);
  base['D'] = gAdd(base['A']!, d);
  for (final (lo, hi) in const [('A', 'E'), ('B', 'F'), ('C', 'G'), ('D', 'H')]) {
    base[hi] = gAdd(base[lo]!, (0, c.toDouble()));
  }
  return base;
}

const _boxSeg = ['AB', 'BC', 'BF', 'CG', 'EF', 'FG', 'GH', 'HE', 'AE'];
const _boxHidden = ['AD', 'DC', 'DH'];

final ElemTree _m3RadApplied = appliedTree(
  id: '중3-근호계산-응용',
  title: '근호를 포함한 식의 계산 응용·심화',
  codes: const ['9수01-10', '9수03-15'],
  summary: '근호를 포함한 식을 간단히 하고, 피타고라스 정리로 구한 길이를 a√{b} 꼴로 나타내요. 정사각형의 대각선, 정삼각형의 높이와 넓이, 직육면체의 대각선, 원뿔의 높이, 겉면을 따라가는 가장 짧은 거리를 구해요.',
  legacy: const ['M-GEO-67'],
  remember: '√{a^{2}b} = a√{b} · {a/√{b}} = {a√{b}/b} · 한 변 a인 정사각형의 대각선 a√{2} · 한 변 a인 정삼각형의 높이 {√{3}/2}a',
  core: '피타고라스 정리로 길이의 제곱을 구한 뒤, 근호 안을 가장 작은 자연수로 간단히 한다',
  typePrefix: 'M3-RADX',
  titles: const ['□ 안의 수', '간단히 해서 비교하기', '피타고라스 정리와 무리수', '입체도형의 길이', '시간 단축 도전'],
  blank: (r, i) {
    while (true) {
      final k = rnd(r, 2, 6), s = pick3(r, _sf15);
      if (k * k * s > 200) continue;
      if (i.isEven) return numQ('√{□} = $k√{$s}일 때, □ 안에 알맞은 수는?', k * k * s, '$k√{$s} = √{$k^{2} × $s} = √{${k * k * s}}');
      return numQ('{□/√{$s}} = $k√{$s}일 때, □ 안에 알맞은 수는?', k * s, '{□/√{$s}} = {□ × √{$s}/$s}이므로 □ = $k × $s = ${k * s}');
    }
  },
  reverse: (r, i) {
    while (true) {
      final a = rnd(r, 2, 6), s = pick3(r, _small), b = rnd(r, 2, 6), t = pick3(r, _small);
      final n1 = a * a * s, n2 = b * b * t;
      if (n1 > 150 || n2 > 150 || n1 == n2) continue;
      if (i.isEven) {
        return numQ('√{$n1} = a√{$s}, √{$n2} = b√{$t}일 때, a + b의 값은?', a + b, '√{$n1} = $a√{$s}, √{$n2} = $b√{$t}이므로 $a + $b = ${a + b}');
      }
      return numQ('√{$n1} = a√{$s}, √{$n2} = b√{$t}일 때, ab의 값은?', a * b, '√{$n1} = $a√{$s}, √{$n2} = $b√{$t}이므로 $a × $b = ${a * b}');
    }
  },
  mix: (r, i) {
    switch (i % 4) {
      case 0:
        while (true) {
          final a = rnd(r, 1, 9), b = rnd(r, 1, 9);
          final h = a * a + b * b;
          if (isSq(h)) continue;
          final (k, s) = sqParts(h);
          return strQ('∠C = 90°인 직각삼각형 ABC에서 BC = $a cm, AC = $b cm일 때, AB의 길이는 몇 cm일까요?', rad(k, s),
              'AB^{2} = $a^{2} + $b^{2} = $h이므로 AB = √{$h}${k == 1 ? '' : ' = ${rad(k, s)}'} (cm)',
              figure: geoFig(_abc(a, b), poly: 'ABC', right: const ['ACB'], side: [('BC', '$a cm'), ('AC', '$b cm'), ('AB', '?')]));
        }
      case 1:
        while (true) {
          final c = rnd(r, 3, 12), a = rnd(r, 1, c - 1);
          final l = c * c - a * a;
          if (isSq(l)) continue;
          final (k, s) = sqParts(l);
          return strQ('∠C = 90°인 직각삼각형 ABC에서 AB = $c cm, BC = $a cm일 때, AC의 길이는 몇 cm일까요?', rad(k, s),
              'AC^{2} = $c^{2} − $a^{2} = $l이므로 AC = √{$l}${k == 1 ? '' : ' = ${rad(k, s)}'} (cm)',
              figure: geoFig(_abc(a, sqrt(l)), poly: 'ABC', right: const ['ACB'], side: [('AB', '$c cm'), ('BC', '$a cm'), ('AC', '?')]));
        }
      case 2:
        final a = rnd(r, 2, 12);
        final pts = <String, GeoPt>{'A': (0, a.toDouble()), 'B': (0, 0), 'C': (a.toDouble(), 0), 'D': (a.toDouble(), a.toDouble())};
        return strQ('한 변의 길이가 $a cm인 정사각형 ABCD의 대각선 AC의 길이는 몇 cm일까요?', rad(a, 2),
            'AC^{2} = $a^{2} + $a^{2} = ${2 * a * a}이므로 AC = √{${2 * a * a}} = $a√{2} (cm)',
            figure: geoFig(pts, poly: 'ABCD', seg: const ['AC'], right: const ['ABC'], side: [('BC', '$a cm'), ('AB', '$a cm')]));
      default:
        final k = rnd(r, 1, 6), side = 2 * k;
        final pts = <String, GeoPt>{'A': (k.toDouble(), k * sqrt(3)), 'B': (0, 0), 'C': (side.toDouble(), 0), 'H': (k.toDouble(), 0)};
        final fig = geoFig(pts, poly: 'ABC', dash: const ['AH'], right: const ['AHB'], tick: const [('AB', 1), ('BC', 1), ('CA', 1)], side: [('BC', '$side cm')]);
        if (i % 8 < 4) {
          // 높이 AH 는 글에 있다: 높이 선은 ?로 두고, BH = HC 표시만 해설로.
          return strQ('한 변의 길이가 $side cm인 정삼각형 ABC의 높이 AH는 몇 cm일까요?', rad(k, 3),
              'BH = $k cm이므로 AH^{2} = $side^{2} − $k^{2} = ${3 * k * k}, AH = √{${3 * k * k}} = ${rad(k, 3)} (cm)',
              figure: geoFig(pts, poly: 'ABC', dash: const ['AH'], right: const ['AHB'], tick: const [('AB', 1), ('BC', 1), ('CA', 1)], side: [('BC', '$side cm'), ('AH', '?')]))
              .withSolution(geoFig(pts, poly: 'ABC', dash: const ['AH'], right: const ['AHB'], tick: const [('BH', 2), ('HC', 2)], side: [('AB', '$side cm'), ('BH', '$k cm')]));
        }
        return strQ('한 변의 길이가 $side cm인 정삼각형 ABC의 넓이는 몇 cm²일까요?', rad(k * k, 3),
            '높이 AH = ${rad(k, 3)} cm이므로 넓이 = {1/2} × $side × ${rad(k, 3)} = ${rad(k * k, 3)} (cm²)',
            // 넓이 문제: 높이 AH(보조선)는 해설로.
            figure: geoUsed(geoFig(pts, poly: 'ABC', tick: const [('AB', 1), ('BC', 1), ('CA', 1)], side: [('BC', '$side cm')])))
            .withSolution(fig);
    }
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        while (true) {
          final a = rnd(r, 1, 8), b = rnd(r, 1, 8), c = rnd(r, 1, 8);
          final d2 = a * a + b * b + c * c;
          if (isSq(d2) || (a == b && b == c)) continue;
          final (k, s) = sqParts(d2);
          return strQ('가로, 세로, 높이가 각각 $a cm, $b cm, $c cm인 직육면체의 대각선 AG의 길이는 몇 cm일까요?', rad(k, s),
              'AG^{2} = $a^{2} + $b^{2} + $c^{2} = $d2이므로 AG = √{$d2}${k == 1 ? '' : ' = ${rad(k, s)}'} (cm)',
              figure: geoFig(_box(a, b, c), seg: _boxSeg, dash: [..._boxHidden, 'AG'], side: [('AB', '$a cm'), ('BC', '$b cm'), ('CG', '$c cm')]));
        }
      case 1:
        while (true) {
          final rr = rnd(r, 1, 8), l = rnd(r, rr + 1, 14);
          final h2 = l * l - rr * rr;
          if (isSq(h2)) continue;
          final (k, s) = sqParts(h2);
          final pts = <String, GeoPt>{'A': (0, sqrt(h2)), 'B': (-rr.toDouble(), 0), 'C': (rr.toDouble(), 0), 'O': (0, 0)};
          return strQ('밑면의 반지름의 길이가 $rr cm, 모선의 길이가 $l cm인 원뿔의 높이는 몇 cm일까요?', rad(k, s),
              '높이를 h라 하면 h^{2} = $l^{2} − $rr^{2} = $h2이므로 h = √{$h2}${k == 1 ? '' : ' = ${rad(k, s)}'} (cm)',
              figure: geoFig(pts, poly: 'ABC', dash: const ['AO'], right: const ['AOC'], side: [('AC', '$l cm'), ('OC', '$rr cm'), ('AO', '?')]));
        }
      default:
        while (true) {
          final a = rnd(r, 1, 6), b = rnd(r, 1, 6), c = rnd(r, 2, 8);
          final d2 = (a + b) * (a + b) + c * c;
          if (isSq(d2)) continue;
          final (k, s) = sqParts(d2);
          final pts = _box(a, b, c);
          pts['p'] = gLerp(pts['B']!, pts['F']!, a / (a + b));
          return strQ('가로, 세로, 높이가 각각 $a cm, $b cm, $c cm인 직육면체의 겉면을 따라 꼭짓점 A에서 모서리 BF를 지나 꼭짓점 G까지 갈 때, 가장 짧은 거리는 몇 cm일까요?', rad(k, s),
              '두 옆면 ABFE, BCGF를 펼치면 가로 $a + $b = ${a + b} (cm), 세로 $c cm인 직사각형의 대각선이에요. ${a + b}^{2} + $c^{2} = $d2이므로 √{$d2}${k == 1 ? '' : ' = ${rad(k, s)}'} (cm)',
              figure: geoFig(pts, seg: [..._boxSeg, 'Ap', 'pG'], dash: _boxHidden, side: [('AB', '$a cm'), ('BC', '$b cm'), ('CG', '$c cm')]));
        }
    }
  },
  speed: (r, i) {
    while (true) {
      final k = rnd(r, 2, 5), s = pick3(r, _small);
      if (i.isEven) return strQ('${eul('√{${k * k * s}}')} 간단히 하면?', rad(k, s), '√{${k * k * s}} = √{$k^{2} × $s} = ${rad(k, s)}');
      return strQ('${eul('$k√{$s} + √{$s}')} 계산하면?', rad(k + 1, s), '($k + 1)√{$s} = ${rad(k + 1, s)}');
    }
  },
);

final ElemUnit unitM3Radical = ElemUnit(
  id: 'm3-radical',
  grade: 9,
  term: 1,
  title: '근호를 포함한 식의 계산',
  achievementCodes: const ['9수01-10'],
  trees: [_m3Rad1, _m3Rad2, _m3Rad3, _m3Rad4],
  applied: _m3RadApplied,
);
