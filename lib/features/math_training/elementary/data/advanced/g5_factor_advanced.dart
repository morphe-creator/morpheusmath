/// 초5 「약수와 배수」(대단원 `g5-factor`, 저장 기준 `초5-약배-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다(문항을 옮겨 오지 않는다). 답은 모두 깔끔한 자연수이고,
/// 각 문항은 검증식([ElemAdvancedItem.facts])을 함께 낸다.
/// - Lv 2 응용: 공약수 · 공배수 기본 활용, 범위 안 배수 세기, 약수의 개수 · 합, 2단계 실생활 문장제
/// - Lv 3 심화: 나머지가 있는 나눗셈 조건(가장 큰 · 가장 작은 수), 곱 · 최대공약수 · 최소공배수 관계, 둘레에 나무 심기
/// - Lv 4 최상위: 세 수의 공배수(버스 · 톱니바퀴 동시 출발), 세 수 나머지 조건, 가능한 두 수 쌍 세기, 다단계 사고력
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_factor_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

int _sumDiv(int n) => divisorsOf(n).fold(0, (a, b) => a + b);

/// 최대공약수 [g]가 되도록 서로소인 두 몫 p < q.
(int, int) _coprimePair(Random r, {int lo = 2, int hi = 7}) {
  final p = rnd(r, lo, hi);
  final q = coprimeTo(p, p + rnd(r, 1, 4));
  return (p, q);
}

ElemAdvancedItem g5FactorLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final g = rnd(r, 3, 9);
      final (p, q) = _coprimePair(r);
      final a = g * p, b = g * q;
      return advNum(
        '사탕 $a개와 초콜릿 $b개를 남김없이 최대한 많은 친구에게 똑같이 나누어 주려고 한다. 한 친구가 받는 사탕과 초콜릿은 모두 몇 개인지 구하시오.',
        p + q,
        '친구 수는 ${waGwa(a)} $b의 최대공약수 $g명이에요. 한 명이 사탕 $a ÷ $g = $p개, 초콜릿 $b ÷ $g = $q개를 받으니 모두 ${p + q}개예요.',
        ['gcd($a, $b) = $g', '$a ÷ $g + $b ÷ $g = ${p + q}'],
      );
    case 1:
      final a = rnd(r, 4, 12);
      var b = rnd(r, 6, 18);
      if (b == a || b % a == 0 || a % b == 0) b = a + 2;
      final l = lcmInt(a, b);
      return advNum(
        '버스 두 대가 오전 7시에 함께 출발했다. 한 대는 $a분마다, 다른 한 대는 $b분마다 출발한다. 두 번째로 다시 함께 출발하는 것은 오전 7시에서 몇 분 뒤인지 구하시오.',
        2 * l,
        '함께 출발하는 간격은 ${waGwa(a)} $b의 최소공배수 $l분이에요. 두 번째는 $l × 2 = ${2 * l}분 뒤예요.',
        ['lcm($a, $b) × 2 = ${2 * l}'],
      );
    case 2:
      final a = rnd(r, 2, 9) * 2, b = rnd(r, 2, 8) * 3;
      if (a == b) return g5FactorLv2(r, i + 10);
      final l = lcmInt(a, b);
      final n = (l ~/ a) * (l ~/ b);
      return advNum(
        '가로 ${a}cm, 세로 ${b}cm인 직사각형 카드를 같은 방향으로 빈틈없이 늘어놓아 가장 작은 정사각형을 만들려고 한다. 카드는 모두 몇 장 필요한지 구하시오.',
        n,
        '정사각형의 한 변은 ${waGwa(a)} $b의 최소공배수 ${l}cm예요. 가로로 $l ÷ $a = ${l ~/ a}장, 세로로 $l ÷ $b = ${l ~/ b}장이니 ${l ~/ a} × ${l ~/ b} = $n장이에요.',
        ['lcm($a, $b) = $l', '($l ÷ $a) × ($l ÷ $b) = $n'],
      );
    case 3:
      final n = pick(r, const [12, 18, 20, 24, 28, 30, 36, 40, 42, 45, 48, 50, 54, 60, 63, 72]);
      final s = _sumDiv(n);
      return advNum('$n의 약수를 모두 더한 값을 구하시오.', s, '$n의 약수는 ${divisorsOf(n).join(', ')}이고, 모두 더하면 ${yeyo('$s')}.', ['sdiv($n) = $s']);
    case 4:
      final a = rnd(r, 2, 6);
      var b = rnd(r, 3, 9);
      if (b == a) b++;
      final l = lcmInt(a, b);
      final lo = rnd(r, 10, 60), hi = lo + rnd(r, 60, 150);
      final cnt = hi ~/ l - (lo - 1) ~/ l;
      return advNum(
        '$lo부터 $hi까지의 자연수 중에서 ${waGwa(a)} $b의 공배수는 모두 몇 개인지 구하시오.',
        cnt,
        '공배수는 최소공배수 $l의 배수예요. $hi까지 ${hi ~/ l}개, ${lo - 1}까지 ${(lo - 1) ~/ l}개이니 ${hi ~/ l} − ${(lo - 1) ~/ l} = $cnt개예요.',
        ['cntmul($lo, $hi, lcm($a, $b)) = $cnt'],
      );
    case 5:
      final g = rnd(r, 2, 9);
      final (p, q) = _coprimePair(r, lo: 1, hi: 6);
      final a = g * p, b = g * q, l = g * p * q;
      return advNum(
        '두 수의 최대공약수는 $g이고 최소공배수는 $l이다. 한 수가 $a일 때 다른 한 수를 구하시오.',
        b,
        '(두 수의 곱) = (최대공약수) × (최소공배수)예요. $g × $l = ${g * l}이고, ${g * l} ÷ $a = ${yeyo('$b')}.',
        ['$g × $l ÷ $a = $b', 'gcd($a, $b) = $g', 'lcm($a, $b) = $l'],
      );
    case 6:
      final g = pick(r, const [6, 8, 10, 12, 16, 18, 20, 24, 30, 36]);
      final (p, q) = _coprimePair(r, lo: 2, hi: 5);
      final a = g * p, b = g * q, c = divisorsOf(g).length;
      return advNum(
        '${waGwa(a)} $b의 공약수는 모두 몇 개인지 구하시오.',
        c,
        '공약수는 최대공약수 $g의 약수예요. $g의 약수는 ${euro(divisorsOf(g).join(', '))} $c개예요.',
        ['ndiv(gcd($a, $b)) = $c'],
      );
    case 7:
      final a = rnd(r, 2, 6);
      final b = a * rnd(r, 2, 3) + (r.nextBool() ? 0 : 1);
      final l = lcmInt(a, b);
      final hi = rnd(r, 60, 150);
      final ans = hi ~/ a - hi ~/ l;
      return advNum(
        '1부터 $hi까지의 자연수 중에서 $a의 배수이지만 $b의 배수는 아닌 수는 모두 몇 개인지 구하시오.',
        ans,
        '$a의 배수 ${hi ~/ a}개 중 $b의 배수이기도 한 수(최소공배수 $l의 배수) ${hi ~/ l}개를 빼면 $ans개예요.',
        ['cntmul(1, $hi, $a) − cntmul(1, $hi, lcm($a, $b)) = $ans'],
      );
    case 8:
      final m = rnd(r, 3, 15), k = rnd(r, 3, 9), t = k + rnd(r, 3, 12);
      return advNum(
        '어떤 수의 배수를 작은 수부터 차례로 쓸 때 $k번째 수가 ${m * k}이다. $t번째 수를 구하시오.',
        m * t,
        '어떤 수는 ${m * k} ÷ $k = ${yeyo('$m')}. $t번째 수는 $m × $t = ${yeyo('${m * t}')}.',
        ['${m * k} ÷ $k × $t = ${m * t}'],
      );
    default:
      final g = pick(r, const [6, 8, 10, 12, 15, 16, 18, 20]);
      final (p, q) = _coprimePair(r, lo: 2, hi: 5);
      final a = g * p, b = g * q, s = _sumDiv(g);
      return advNum(
        '$a의 약수 중에서 $b의 약수도 되는 수를 모두 더한 값을 구하시오.',
        s,
        '두 수의 공약수는 최대공약수 $g의 약수 ${yeyo(divisorsOf(g).join(', '))}. 모두 더하면 ${yeyo('$s')}.',
        ['sdiv(gcd($a, $b)) = $s'],
      );
  }
}

ElemAdvancedItem g5FactorLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
    case 1:
      // 어떤 수로 a, b를 나누면 나머지가 r1, r2 → 가장 큰 수(0) / 될 수 있는 수의 개수(1).
      for (var t = 0; t < 400; t++) {
        final g = pick(r, const [12, 18, 20, 24, 28, 30, 36, 40, 42, 48]);
        final r1 = rnd(r, 1, 5), r2 = rnd(r, 1, 5);
        final a = g * rnd(r, 2, 5) + r1, b = g * rnd(r, 2, 6) + r2;
        final gg = gcdInt(a - r1, b - r2);
        final m = max(r1, r2);
        if (gg <= m || a == b) continue;
        final cands = [for (final d in divisorsOf(gg)) if (d > m) d];
        if (i % 10 == 0) {
          return advNum(
            '어떤 수로 ${eulReul(a)} 나누면 나머지가 $r1이고, ${eulReul(b)} 나누면 나머지가 $r2이다. 어떤 수 중에서 가장 큰 수를 구하시오.',
            gg,
            '어떤 수는 ${waGwa(a - r1)} ${eulReul(b - r2)} 모두 나누어떨어지게 해요. 두 수의 최대공약수는 ${yeyo('$gg')}. 나머지 $m보다 커야 하는데 ${eunNeun(gg)} 조건에 맞아요.',
            ['gcd($a − $r1, $b − $r2) = $gg', 'mod($a, $gg) = $r1', 'mod($b, $gg) = $r2'],
          );
        }
        if (cands.length < 2) continue;
        return advNum(
          '어떤 수로 ${eulReul(a)} 나누면 나머지가 $r1이고, ${eulReul(b)} 나누면 나머지가 $r2이다. 어떤 수가 될 수 있는 수는 모두 몇 개인지 구하시오.',
          cands.length,
          '어떤 수는 ${waGwa(a - r1)} ${b - r2}의 공약수, 곧 $gg의 약수예요. 그중 나머지 $m보다 큰 수 ${cands.join(', ')}만 되니 ${cands.length}개예요.',
          ['ndivgt($gg, $m) = ${cands.length}', 'gcd($a − $r1, $b − $r2) = $gg'],
        );
      }
      return g5FactorLv3(r, 4);
    case 2:
      final a = rnd(r, 4, 9);
      var b = rnd(r, 6, 15);
      if (b == a || b % a == 0) b = a + 1;
      final l = lcmInt(a, b);
      final rem = rnd(r, 1, min(a, b) - 1);
      var x = rem;
      while (x < 100) {
        x += l;
      }
      return advNum(
        '${euro(a)} 나누어도 나머지가 $rem이고, ${euro(b)} 나누어도 나머지가 $rem인 수 중에서 가장 작은 세 자리 수를 구하시오.',
        x,
        '(그 수) − ${eunNeun(rem)} ${waGwa(a)} $b의 공배수, 곧 $l의 배수예요. $l의 배수에 ${eulReul(rem)} 더한 수 중 100 이상인 가장 작은 수는 ${yeyo('$x')}.',
        ['mod($x, $a) = $rem', 'mod($x, $b) = $rem', '$x >= 100', '$x − $l < 100'],
      );
    case 3:
      final a = rnd(r, 3, 8);
      var b = rnd(r, 4, 12);
      if (b == a || b % a == 0) b = a + 1;
      final l = lcmInt(a, b);
      return advNum(
        '${euro(a)} 나누면 나머지가 ${a - 1}이고, ${euro(b)} 나누면 나머지가 ${b - 1}인 자연수 중에서 가장 작은 수를 구하시오.',
        l - 1,
        '그 수에 1을 더하면 ${waGwa(a)} ${euro(b)} 모두 나누어떨어져요. 최소공배수 $l에서 1을 빼면 ${yeyo('${l - 1}')}.',
        ['mod(${l - 1}, $a) = ${a - 1}', 'mod(${l - 1}, $b) = ${b - 1}', 'lcm($a, $b) − 1 = ${l - 1}'],
      );
    case 4:
      final g = rnd(r, 2, 9);
      final (p, q) = _coprimePair(r);
      final a = g * p, b = g * q, l = g * p * q;
      return advNum(
        '두 자연수의 곱이 ${a * b}이고 최대공약수가 $g이다. 두 수의 최소공배수를 구하시오.',
        l,
        '(두 수의 곱) = (최대공약수) × (최소공배수)이니 ${a * b} ÷ $g = ${yeyo('$l')}.',
        ['${a * b} ÷ $g = $l'],
      );
    case 5:
      for (var t = 0; t < 400; t++) {
        final g = rnd(r, 2, 9);
        final (p, q) = _coprimePair(r, lo: 2, hi: 6);
        final l = g * p * q, s = g * (p + q);
        // 같은 최대공약수 · 최소공배수 · 합을 갖는 다른 쌍이 없어야 한다.
        final pairs = <(int, int)>[
          for (var x = 1; x * x <= p * q; x++)
            if ((p * q) % x == 0 && gcdInt(x, p * q ~/ x) == 1 && g * (x + p * q ~/ x) == s) (x, p * q ~/ x),
        ];
        if (pairs.length != 1) continue;
        return advNum(
          '두 자연수의 최대공약수는 $g, 최소공배수는 $l이고, 두 수의 합은 $s이다. 두 수 중 큰 수를 구하시오.',
          g * q,
          '두 수를 $g × ㉠, $g × ㉡이라 하면 ㉠ × ㉡ = $l ÷ $g = ${p * q}, ㉠ + ㉡ = $s ÷ $g = ${yeyo('${p + q}')}. 두 수는 ${g * p}, ${g * q}이니 큰 수는 ${yeyo('${g * q}')}.',
          ['gcd(${g * p}, ${g * q}) = $g', 'lcm(${g * p}, ${g * q}) = $l', '${g * p} + ${g * q} = $s'],
        );
      }
      return g5FactorLv3(r, 4);
    case 6:
      final g = rnd(r, 3, 12);
      final (p, q) = _coprimePair(r, lo: 2, hi: 6);
      final a = g * p, b = g * q;
      final n = 2 * (p + q);
      return advNum(
        '가로 ${a}m, 세로 ${b}m인 직사각형 모양 땅의 둘레에 같은 간격으로 나무를 심으려고 한다. 네 모퉁이에는 꼭 심고 나무 사이의 간격은 될 수 있는 대로 넓게 할 때, 나무는 모두 몇 그루 필요한지 구하시오.',
        n,
        '간격은 ${waGwa(a)} $b의 최대공약수 ${g}m예요. 둘레 ($a + $b) × 2 = ${2 * (a + b)}m에 ${g}m 간격으로 심으면 둘레가 이어져 있어 ${2 * (a + b)} ÷ $g = $n그루예요.',
        ['gcd($a, $b) = $g', '($a + $b) × 2 ÷ $g = $n'],
      );
    case 7:
      final a = pick(r, const [12, 15, 16, 18, 20, 24]);
      var b = pick(r, const [18, 21, 27, 28, 30, 32, 36, 40]);
      if (b == a || b % a == 0) b = a + 9;
      final l = lcmInt(a, b);
      return advNum(
        '톱니가 $a개인 톱니바퀴 ㉮와 $b개인 톱니바퀴 ㉯가 맞물려 돌고 있다. 처음 맞물렸던 두 톱니가 다시 처음으로 맞물리는 것은 ㉮가 몇 바퀴 돈 뒤인지 구하시오.',
        l ~/ a,
        '맞물린 톱니 수가 ${waGwa(a)} $b의 공배수일 때 다시 만나요. 최소공배수 $l개만큼 돌았을 때이니 ㉮는 $l ÷ $a = ${l ~/ a}바퀴예요.',
        ['lcm($a, $b) ÷ $a = ${l ~/ a}'],
      );
    case 8:
      for (var t = 0; t < 400; t++) {
        final g = rnd(r, 6, 15);
        final r1 = rnd(r, 1, 4), r2 = rnd(r, 1, 4);
        final a = g * rnd(r, 3, 6) + r1, b = g * rnd(r, 3, 7) - r2;
        final gg = gcdInt(a - r1, b + r2);
        if (gg != g || r1 >= gg || r2 >= gg) continue;
        return advNum(
          '연필 $a자루와 지우개 $b개를 학생들에게 똑같이 나누어 주려고 한다. 연필은 $r1자루가 남고 지우개는 $r2개가 모자란다고 할 때, 학생은 최대 몇 명인지 구하시오.',
          gg,
          '연필은 $a − $r1 = ${a - r1}자루, 지우개는 $b + $r2 = ${b + r2}개면 똑같이 나누어져요. 두 수의 최대공약수는 $gg이고 남는 수 $r1보다 크니 $gg명이에요.',
          ['gcd($a − $r1, $b + $r2) = $gg', 'mod($a, $gg) = $r1', 'mod($b + $r2, $gg) = 0'],
        );
      }
      return g5FactorLv3(r, 6);
    default:
      final a = rnd(r, 2, 5);
      var b = rnd(r, 3, 9);
      if (b == a || b % a == 0) b = a + 1;
      final l = lcmInt(a, b);
      final n = rnd(r, 60, 200);
      final ans = n - n ~/ a - n ~/ b + n ~/ l;
      return advNum(
        '1부터 $n까지의 자연수 중에서 $a의 배수도 아니고 $b의 배수도 아닌 수는 모두 몇 개인지 구하시오.',
        ans,
        '$a의 배수 ${n ~/ a}개, $b의 배수 ${n ~/ b}개, 둘 다의 배수(최소공배수 $l의 배수) ${n ~/ l}개예요. $n − ${n ~/ a} − ${n ~/ b} + ${n ~/ l} = $ans개예요.',
        ['$n − cntmul(1, $n, $a) − cntmul(1, $n, $b) + cntmul(1, $n, lcm($a, $b)) = $ans'],
      );
  }
}

ElemAdvancedItem g5FactorLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      for (var t = 0; t < 400; t++) {
        final xs = pickCards(r, 3, lo: 4, hi: 20);
        final l = lcmAll(xs);
        if (l > 150 || l < 30) continue;
        final cnt = 300 ~/ l + 1;
        return advNum(
          '버스 세 대가 오전 7시에 함께 출발했다. 세 버스는 각각 ${xs[0]}분, ${xs[1]}분, ${xs[2]}분마다 출발한다. 오전 7시부터 낮 12시까지 세 버스가 함께 출발하는 것은 오전 7시를 포함해 모두 몇 번인지 구하시오.',
          cnt,
          '세 수의 최소공배수는 $l이니 $l분마다 함께 출발해요. 300분 동안 300 ÷ $l의 몫 ${300 ~/ l}번에 오전 7시 1번을 더하면 $cnt번이에요.',
          ['lcm(${xs[0]}, ${xs[1]}, ${xs[2]}) = $l', 'cntmul(0, 300, $l) = $cnt'],
        );
      }
      return g5FactorLv4(r, 1);
    case 1:
      for (var t = 0; t < 400; t++) {
        final xs = pickCards(r, 3, lo: 8, hi: 30);
        final l = lcmAll(xs);
        if (l > 400) continue;
        final a = xs[0];
        return advNum(
          '톱니 수가 각각 ${xs[0]}개, ${xs[1]}개, ${xs[2]}개인 세 톱니바퀴 ㉮, ㉯, ㉰가 차례로 맞물려 돌고 있다. 처음에 맞물렸던 자리가 세 톱니바퀴 모두 처음 위치로 동시에 돌아오는 것은 ㉮가 적어도 몇 바퀴 돈 뒤인지 구하시오.',
          l ~/ a,
          '세 톱니바퀴가 모두 제자리로 오려면 돌아간 톱니 수가 세 수의 공배수여야 해요. 최소공배수는 $l이니 ㉮는 $l ÷ $a = ${l ~/ a}바퀴예요.',
          ['lcm(${xs[0]}, ${xs[1]}, ${xs[2]}) ÷ $a = ${l ~/ a}'],
        );
      }
      return g5FactorLv4(r, 0);
    case 2:
      for (var t = 0; t < 400; t++) {
        final xs = pickCards(r, 3, lo: 3, hi: 12);
        final l = lcmAll(xs);
        if (l > 300) continue;
        final rem = rnd(r, 1, xs[0] - 1);
        var big = rem;
        while (big + l <= 999) {
          big += l;
        }
        if (big < 100) continue;
        return advNum(
          '${xs[0]}, ${xs[1]}, ${xs[2]}의 어느 수로 나누어도 나머지가 $rem인 세 자리 수 중에서 가장 큰 수를 구하시오.',
          big,
          '(그 수) − ${eunNeun(rem)} 세 수의 공배수, 곧 최소공배수 $l의 배수예요. $l의 배수에 ${eulReul(rem)} 더한 수 중 999 이하로 가장 큰 수는 ${yeyo('$big')}.',
          ['mod($big, ${xs[0]}) = $rem', 'mod($big, ${xs[1]}) = $rem', 'mod($big, ${xs[2]}) = $rem', '$big <= 999', '$big + $l > 999'],
        );
      }
      return g5FactorLv4(r, 0);
    case 3:
      for (var t = 0; t < 400; t++) {
        final g = rnd(r, 8, 25);
        final rs = [rnd(r, 1, 6), rnd(r, 1, 6), rnd(r, 1, 6)];
        final xs = [for (final x in rs) g * rnd(r, 2, 9) + x];
        if (xs.toSet().length < 3) continue;
        final gg = gcdAll([for (var k = 0; k < 3; k++) xs[k] - rs[k]]);
        if (gg <= rs.reduce(max)) continue;
        return advNum(
          '어떤 수로 ${xs[0]}, ${xs[1]}, ${eulReul(xs[2])} 나누면 나머지가 각각 ${rs[0]}, ${rs[1]}, ${rs[2]}이다. 어떤 수 중에서 가장 큰 수를 구하시오.',
          gg,
          '어떤 수는 ${xs[0] - rs[0]}, ${xs[1] - rs[1]}, ${eulReul(xs[2] - rs[2])} 모두 나누어떨어지게 해요. 세 수의 최대공약수 ${iGa(gg)} 나머지보다 크니 답은 ${yeyo('$gg')}.',
          [
            'gcd(${xs[0]} − ${rs[0]}, ${xs[1]} − ${rs[1]}, ${xs[2]} − ${rs[2]}) = $gg',
            for (var k = 0; k < 3; k++) 'mod(${xs[k]}, $gg) = ${rs[k]}',
          ],
        );
      }
      return g5FactorLv4(r, 2);
    case 4:
      final g = rnd(r, 2, 8);
      final m = pick(r, const [6, 10, 12, 15, 18, 20, 24, 30, 36, 42, 60]);
      final l = g * m;
      final pairs = <(int, int)>[
        for (var x = 1; x * x <= m; x++)
          if (m % x == 0 && gcdInt(x, m ~/ x) == 1) (x, m ~/ x),
      ];
      return advNum(
        '최대공약수가 $g이고 최소공배수가 $l인 두 자연수 (작은 수, 큰 수)의 쌍은 모두 몇 가지인지 구하시오.',
        pairs.length,
        '두 수를 $g × ㉠, $g × ㉡(㉠, ㉡은 서로 공약수가 1뿐)이라 하면 ㉠ × ㉡ = $l ÷ $g = ${yeyo('$m')}. 가능한 (㉠, ㉡)은 ${euro([for (final (x, y) in pairs) '($x, $y)'].join(', '))} ${pairs.length}가지예요.',
        ['glp($g, $l) = ${pairs.length}'],
      );
    case 5:
      final n = rnd(r, 30, 200);
      final ps = [for (var p = 2; p * p <= n; p++) if (divisorsOf(p).length == 2) p];
      return advNum(
        '1부터 $n까지의 자연수 중에서 약수가 꼭 3개인 수는 모두 몇 개인지 구하시오.',
        ps.length,
        '약수가 3개인 수는 (1, 소수, 소수 × 소수)처럼 「소수 × 소수」 꼴이에요. $n 이하는 ${[for (final p in ps) '${p * p}'].join(', ')}로 ${ps.length}개예요.',
        ['cntdiv($n, 3) = ${ps.length}'],
      );
    case 6:
      for (var t = 0; t < 400; t++) {
        final a = rnd(r, 2, 9) * 2, b = rnd(r, 2, 9) * 3;
        if (a == b) continue;
        final l = lcmInt(a, b);
        final cs = [for (final d in divisorsOf(l)) if (d > 1 && d < l && d != a && d != b) d];
        if (cs.isEmpty || l > 72) continue;
        final c = pick(r, cs);
        final n = (l ~/ c) * (l ~/ c);
        return advNum(
          '가로 ${a}cm, 세로 ${b}cm인 직사각형 카드를 같은 방향으로 늘어놓아 가장 작은 정사각형을 만들었다. 이 정사각형을 한 변이 ${c}cm인 정사각형 타일로 빈틈없이 덮으면 타일은 몇 장 필요한지 구하시오.',
          n,
          '가장 작은 정사각형의 한 변은 ${waGwa(a)} $b의 최소공배수 ${l}cm예요. 한 줄에 $l ÷ $c = ${l ~/ c}장씩 ${l ~/ c}줄이니 ${l ~/ c} × ${l ~/ c} = $n장이에요.',
          ['lcm($a, $b) = $l', '($l ÷ $c) × ($l ÷ $c) = $n'],
        );
      }
      return g5FactorLv4(r, 4);
    case 7:
      for (var t = 0; t < 400; t++) {
        final a = rnd(r, 2, 6);
        var b = rnd(r, 3, 10);
        if (b == a || b % 7 == 0 || a % 7 == 0) continue;
        final l = lcmInt(a, b);
        final ans = lcmInt(l, 7);
        return advNum(
          '진우는 $a일마다, 소라는 $b일마다 도서관에 간다. 오늘 월요일에 두 사람이 함께 도서관에 갔다. 다음에 두 사람이 월요일에 함께 도서관에 가는 것은 오늘부터 며칠 뒤인지 구하시오.',
          ans,
          '함께 가는 날은 $l일마다예요. 월요일은 7일마다 돌아오니 ${waGwa(l)} 7의 최소공배수 $ans일 뒤예요.',
          ['lcm(lcm($a, $b), 7) = $ans'],
        );
      }
      return g5FactorLv4(r, 5);
    case 8:
      for (var t = 0; t < 400; t++) {
        final s = rnd(r, 3, 9);
        final ks = [rnd(r, 2, 6), rnd(r, 2, 7), rnd(r, 2, 6), rnd(r, 2, 7)];
        final dims = [for (final k in ks) s * k];
        final gg = gcdAll(dims);
        if (gg != s) continue;
        final n = (dims[0] ~/ s) * (dims[1] ~/ s) + (dims[2] ~/ s) * (dims[3] ~/ s);
        return advNum(
          '가로 ${dims[0]}cm, 세로 ${dims[1]}cm인 종이와 가로 ${dims[2]}cm, 세로 ${dims[3]}cm인 종이가 있다. 두 종이를 남김없이 잘라 크기가 모두 같은 가장 큰 정사각형을 만들면 정사각형은 모두 몇 개인지 구하시오.',
          n,
          '정사각형의 한 변은 네 길이의 최대공약수 ${s}cm예요. 첫 종이에서 ${dims[0] ~/ s} × ${dims[1] ~/ s} = ${(dims[0] ~/ s) * (dims[1] ~/ s)}개, 둘째 종이에서 ${dims[2] ~/ s} × ${dims[3] ~/ s} = ${(dims[2] ~/ s) * (dims[3] ~/ s)}개이니 모두 $n개예요.',
          ['gcd(${dims[0]}, ${dims[1]}, ${dims[2]}, ${dims[3]}) = $s', '(${dims[0]} ÷ $s) × (${dims[1]} ÷ $s) + (${dims[2]} ÷ $s) × (${dims[3]} ÷ $s) = $n'],
        );
      }
      return g5FactorLv4(r, 4);
    default:
      for (var t = 0; t < 400; t++) {
        final a = rnd(r, 3, 9);
        var b = rnd(r, 4, 11);
        if (b == a || gcdInt(a, b) != 1) continue;
        final rem = rnd(r, 1, b - 1);
        final l = a * b;
        final xs = [for (var x = 10; x <= 99; x++) if (x % a == 0 && x % b == rem) x];
        if (xs.length < 2) continue;
        final big = xs.last;
        return advNum(
          '두 자리 수 중에서 $a의 배수이면서 ${euro(b)} 나누면 나머지가 $rem인 수는 여러 개 있다. 이 중에서 가장 큰 수를 구하시오.',
          big,
          '조건에 맞는 수를 작은 수부터 찾으면 ${xs.first}이고, ${waGwa(a)} $b의 최소공배수 $l씩 커져요. 두 자리 수 중 가장 큰 수는 ${yeyo('$big')}.',
          ['mod($big, $a) = 0', 'mod($big, $b) = $rem', '$big <= 99', '$big + $l > 99'],
        );
      }
      return g5FactorLv4(r, 5);
  }
}

final ElemAdvancedLadder g5FactorLadder = ElemAdvancedLadder(
  unitId: 'g5-factor',
  treeId: '초5-약배-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '공약수 · 공배수 활용 · 2단계 문장제',
      summary: '최대공약수 · 최소공배수를 실생활 문장제에 쓰고, 범위 안 배수 세기와 약수의 개수 · 합을 구해요.',
      typeTitles: const ['공약수 · 공배수 기본 활용', '범위 안 배수 · 약수 세기', '2단계 실생활 문장제'],
      seconds: 50,
      gen: g5FactorLv2,
      guideSource: g5FactorGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '나머지 조건 · 곱과 최대공약수 · 둘레 나무 심기',
      summary: '나머지가 있는 나눗셈 조건으로 가장 큰 · 가장 작은 수를 찾고, 곱 · 최대공약수 · 최소공배수의 관계를 써요.',
      typeTitles: const ['나머지가 남는 최대 · 최소 수', '곱 · 최대공약수 · 최소공배수 관계', '조건이 겹친 문장제'],
      seconds: 80,
      gen: g5FactorLv3,
      guideSource: g5FactorGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '세 수의 공배수 · 톱니바퀴 · 경우의 수',
      summary: '세 수의 공배수로 버스 · 톱니바퀴 동시 출발을 풀고, 가능한 두 수의 쌍과 약수 조건을 따져요.',
      typeTitles: const ['세 수의 공배수 · 동시 출발', '세 수 나머지 조건', '가능한 경우 세기 · 다단계'],
      seconds: 100,
      gen: g5FactorLv4,
      guideSource: g5FactorGuideLv4,
    ),
  ],
);
