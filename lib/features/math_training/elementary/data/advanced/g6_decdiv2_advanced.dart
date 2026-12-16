/// 초6 「소수의 나눗셈」 2학기(대단원 `g6-decdiv2`, 저장 기준 `초6-소나2-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 2학기 범위((소수) ÷ (소수), (자연수) ÷ (소수), 몫의 반올림, 몫을 자연수까지 구하고 남는 양)를 쓴다.
/// 남는 양의 소수점은 처음 나누어지는 수의 소수점 자리를 따른다. 답은 자연수 또는 끝자리 0이 없는 유한소수이고 검증식을 함께 낸다.
/// - Lv 2 응용: 몇 도막 · 몇 배, 몫과 남는 양, 병이 몇 개 필요한지, 1시간 · 1 L당 양, 넓이로 세로, 반올림한 몫
/// - Lv 3 심화: 나머지의 소수점 바로잡기, 남은 끈 나누기, 연비, 반올림한 두 몫의 차, 나무 심기, 몫이 가장 큰 식
/// - Lv 4 최상위: 수 카드로 만든 나눗셈의 최대 · 최소(반올림), 반올림한 몫으로 나누어지는 수 역추론, 기차와 터널, 만나는 시간
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_decdiv2_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade3_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

/// 10의 배수가 아닌 수(소수 끝자리가 0이 되지 않게).
int _nz(Random r, int lo, int hi) {
  var v = rnd(r, lo, hi);
  while (v % 10 == 0) {
    v = rnd(r, lo, hi);
  }
  return v;
}

/// 정수 [v]/10^[p] 를 끝자리 0 없이 줄인 (값, 자리).
(int, int) _red(int v, int p) {
  var a = v, b = p;
  while (b > 0 && a % 10 == 0) {
    a ~/= 10;
    b--;
  }
  return (a, b);
}

/// 값이 정수면 advNum, 아니면 advDec.
ElemAdvancedItem _ans(String prompt, int v, int p, String Function(String) expl, List<String> Function(String) facts, {ElemFigure? figure}) {
  final (a, b) = _red(v, p);
  final s = dq(a, b);
  return b == 0 ? advNum(prompt, a, expl(s), facts(s), figure: figure) : advDec(prompt, a, b, expl(s), facts(s), figure: figure);
}

/// 몫 n/d 를 반올림하여 소수 [p]째 자리까지 나타낸 값(10^p 배 정수).
int _round(int n, int d, int p) {
  final s = pow(10, p).toInt();
  return (2 * n * s + d) ~/ (2 * d);
}

ElemAdvancedItem g6DecDiv2Lv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final b = _nz(r, 2, 19), k = rnd(r, 3, 15);
      return advNum('리본 ${dq(b * k, 1)} m를 ${dq(b, 1)} m씩 자르면 몇 도막이 되는지 구하시오.', k,
          '${dq(b * k, 1)} ÷ ${eunNeun(dq(b, 1))} 둘 다 10배 한 ${b * k} ÷ ${waGwa(b)} 몫이 같아요. 몫은 $k도막이에요.', ['${dq(b * k, 1)} ÷ ${dq(b, 1)} = $k']);
    case 1:
      final b = _nz(r, 11, 99), q = _nz(r, 11, 49);
      return advDec('파란 끈의 길이는 ${dq(b * q, 2)} m이고 빨간 끈의 길이는 ${dq(b, 1)} m이다. 파란 끈의 길이는 빨간 끈의 길이의 몇 배인지 구하시오.', q, 1,
          '${dq(b * q, 2)} ÷ ${dq(b, 1)} = ${dq(b * q, 1)} ÷ $b = ${dq(q, 1)}배예요.', ['${dq(b * q, 2)} ÷ ${dq(b, 1)} = ${dq(q, 1)}']);
    case 2:
      while (true) {
        final b = _nz(r, 12, 45), a = _nz(r, 60, 300);
        final k = a ~/ b, rem = a - k * b;
        if (rem == 0 || k < 2) continue;
        final thing = pick<String>(r, const ['쌀', '콩', '설탕', '소금']);
        return advDec('$thing ${dq(a, 1)} kg을 한 봉지에 ${dq(b, 1)} kg씩 담으려고 한다. 최대한 많은 봉지에 담고 남는 ${eunNeun(thing)} 몇 kg인지 구하시오.', rem, 1,
            '${dq(a, 1)} ÷ ${dq(b, 1)}의 몫을 자연수까지 구하면 $k봉지예요. 남는 양은 ${dq(a, 1)} − ${dq(b, 1)} × $k = ${dq(rem, 1)}kg이에요. 나머지의 소수점은 처음 수의 자리에 맞춰요.',
            ['${dq(a, 1)} − ${dq(b, 1)} × $k = ${dq(rem, 1)}', '${dq(rem, 1)} < ${dq(b, 1)}']);
      }
    case 3:
      while (true) {
        final b = _nz(r, 12, 25), a = _nz(r, 60, 250);
        final k = a ~/ b, rem = a - k * b;
        if (rem == 0) continue;
        return advNum('식혜 ${dq(a, 1)} L를 한 병에 ${dq(b, 1)} L씩 남김없이 모두 나누어 담으려고 한다. 병은 적어도 몇 개 필요한지 구하시오.', k + 1,
            '${dq(a, 1)} ÷ ${dq(b, 1)}의 몫은 $k이고 ${dq(rem, 1)} L가 남아요. 남은 식혜도 담아야 하니 병은 $k + 1 = ${k + 1}개 필요해요.',
            ['${dq(a, 1)} − ${dq(b, 1)} × $k = ${dq(rem, 1)}', '$k + 1 = ${k + 1}']);
      }
    case 4:
      final t = pick<int>(r, const [5, 8, 12, 15, 16, 24, 25, 35, 45]);
      final v = rnd(r, 20, 90);
      final who = pick<String>(r, const ['자동차', '버스', '오토바이', '트럭']);
      return advNum('${iGa(who)} ${dq(t, 1)}시간 동안 ${dq(v * t, 1)} km를 달렸다. 같은 빠르기로 1시간 동안 달리는 거리는 몇 km인지 구하시오.', v,
          '(1시간 동안 간 거리) = (간 거리) ÷ (걸린 시간)이에요. ${dq(v * t, 1)} ÷ ${dq(t, 1)} = ${v * t} ÷ $t = ${v}km예요.', ['${dq(v * t, 1)} ÷ ${dq(t, 1)} = $v']);
    case 5:
      final w = _nz(r, 12, 60), h = _nz(r, 12, 50);
      return advDec('넓이가 ${dq(w * h, 2)} m²인 직사각형 모양 화단의 가로가 ${dq(w, 1)} m이다. 이 화단의 세로는 몇 m인지 구하시오.', h, 1,
          '(세로) = (넓이) ÷ (가로)예요. ${dq(w * h, 2)} ÷ ${dq(w, 1)} = ${dq(h, 1)} m예요.', ['${dq(w * h, 2)} ÷ ${dq(w, 1)} = ${dq(h, 1)}'],
          figure: ElemPolyFigure(kRectPts, sideLabels: ['${dq(w, 1)} m', '?', '', '']));
    case 6:
      while (true) {
        final a = _nz(r, 20, 150), b = pick<int>(r, const [3, 6, 7, 9, 11, 13]);
        if ((a * 100) % b == 0) continue;
        final q = _round(a, b, 1);
        return advDec('${dq(a, 1)} ÷ ${dq(b, 1)}의 몫을 반올림하여 소수 첫째 자리까지 나타내시오.', q, 1,
            '${dq(a, 1)} ÷ ${dq(b, 1)} = $a ÷ ${yeyo('$b')}. 소수 둘째 자리까지 구한 뒤 둘째 자리에서 반올림하면 ${yeyo(dq(q, 1))}.',
            ['${dq(a, 1)} ÷ ${dq(b, 1)} >= ${dq(q, 1)} − 0.05', '${dq(a, 1)} ÷ ${dq(b, 1)} < ${dq(q, 1)} + 0.05']);
      }
    case 7:
      final (b, p) = pick<(int, int)>(r, const [(2, 1), (4, 1), (5, 1), (25, 2), (75, 2), (12, 1), (15, 1)]);
      final sp = pow(10, p).toInt(), g = gcdInt(b, sp), m = rnd(r, 1, 6);
      final n = b ~/ g * m;
      final k = m * sp ~/ g;
      return advNum('물 $n L를 ${dq(b, p)} L들이 컵에 가득 나누어 담으면 컵 몇 개가 되는지 구하시오.', k,
          '$n ÷ ${dq(b, p)} = ${n * pow(10, p).toInt()} ÷ $b = $k개예요.', ['$n ÷ ${dq(b, p)} = $k']);
    case 8:
      final b = _nz(r, 12, 60), q = _nz(r, 81, 180);
      return advDec('어떤 자동차는 휘발유 ${dq(b, 1)} L로 ${dq(b * q, 2)} km를 간다. 이 자동차가 휘발유 1 L로 가는 거리는 몇 km인지 구하시오.', q, 1,
          '${dq(b * q, 2)} ÷ ${dq(b, 1)} = ${dq(b * q, 1)} ÷ $b = ${dq(q, 1)} km예요.', ['${dq(b * q, 2)} ÷ ${dq(b, 1)} = ${dq(q, 1)}']);
    default:
      final b = _nz(r, 12, 45), q = _nz(r, 11, 95);
      return advDec('철근 ${dq(b, 1)} m의 무게가 ${dq(b * q, 3)} kg이다. 이 철근 1 m의 무게는 몇 kg인지 구하시오.', q, 2,
          '${dq(b * q, 3)} ÷ ${dq(b, 1)} = ${dq(b * q, 2)} ÷ $b = ${dq(q, 2)} kg이에요.', ['${dq(b * q, 3)} ÷ ${dq(b, 1)} = ${dq(q, 2)}']);
  }
}

ElemAdvancedItem g6DecDiv2Lv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      while (true) {
        final b = _nz(r, 12, 48), a = _nz(r, 300, 2500);
        final k = a ~/ (b * 10), rem = a - k * b * 10;
        if (rem == 0 || k < 2) continue;
        return _ans('끈 ${dq(a, 2)} m를 ${dq(b, 1)} m씩 잘라 끈 도막을 최대한 많이 만들었다. 남는 끈은 몇 m인지 구하시오.', rem, 2,
            (s) => '${dq(a, 2)} ÷ ${dq(b, 1)}의 몫을 자연수까지 구하면 ${yeyo('$k')}. 남는 끈은 ${dq(a, 2)} − ${dq(b, 1)} × $k = ${s}m예요.',
            (s) => ['${dq(a, 2)} − ${dq(b, 1)} × $k = $s', '$s < ${dq(b, 1)}']);
      }
    case 1:
      while (true) {
        final b = rnd(r, 2, 9), a = _nz(r, 21, 99);
        final k = a ~/ b, rem = a % b;
        if (rem == 0) continue;
        final name = pick<String>(r, const ['민수', '지아', '서준', '하린']);
        return advDec('${eunNeun(name)} ${dq(a, 1)} ÷ ${eulReul(dq(b, 1))} $a ÷ ${euro(b)} 바꾸어 계산하고 몫을 $k, 나머지를 $rem이라고 했다. 몫을 자연수까지 구할 때 바른 나머지를 구하시오.', rem, 1,
            '몫은 ${euro(k)} 맞지만 나머지는 처음 나누어지는 수 ${dq(a, 1)}의 소수점 자리를 따라야 해요. ${dq(a, 1)} − ${dq(b, 1)} × $k = ${yeyo(dq(rem, 1))}.',
            ['${dq(a, 1)} − ${dq(b, 1)} × $k = ${dq(rem, 1)}']);
      }
    case 2:
      while (true) {
        final b = _nz(r, 12, 35), a = _nz(r, 100, 400), n = pick<int>(r, const [2, 4, 5]);
        final k = a ~/ b, rem = a - k * b;
        if (rem == 0) continue;
        return _ans('철사 ${dq(a, 1)} m에서 ${dq(b, 1)} m씩 최대한 많이 잘라 낸 뒤, 남은 철사를 $n도막으로 똑같이 나누었다. 한 도막의 길이는 몇 m인지 구하시오.', rem * (n == 2 ? 50 : n == 4 ? 25 : 20), 3,
            (s) => '${dq(b, 1)} m씩 $k도막을 잘라 내면 ${dq(a, 1)} − ${dq(b, 1)} × $k = ${dq(rem, 1)} m가 남아요. ${dq(rem, 1)} ÷ $n = ${s}m예요.',
            (s) => ['(${dq(a, 1)} − ${dq(b, 1)} × $k) ÷ $n = $s']);
      }
    case 3:
      final q = _nz(r, 81, 160), l = _nz(r, 12, 60);
      return _ans('어떤 자동차는 휘발유 2.5 L로 ${dq(q * 25, 2)} km를 간다. 이 자동차로 ${dq(q * l, 2)} km를 가려면 휘발유가 몇 L 필요한지 구하시오.', l, 1,
          (s) => '1 L로 ${dq(q * 25, 2)} ÷ 2.5 = ${dq(q, 1)} km를 가요. ${dq(q * l, 2)} ÷ ${dq(q, 1)} = $s L예요.',
          (s) => ['${dq(q * l, 2)} ÷ (${dq(q * 25, 2)} ÷ 2.5) = $s']);
    case 4:
      final b = pick<int>(r, const [4, 5, 8, 25, 125]);
      final p = b == 4 || b == 5 || b == 8 ? 1 : 2;
      final x = _nz(r, 11, 99);
      // 어떤 수 x/10, 잘못: × b/10^p, 바르게: ÷ b/10^p
      final bs = dq(b, p);
      final wrongV = x * b; // 10^(1+p) 자리
      final s10 = pow(10, p).toInt();
      return _ans('어떤 수를 ${euro(bs)} 나누어야 할 것을 잘못하여 곱했더니 ${iGa(dq(wrongV, 1 + p))} 되었다. 바르게 계산한 몫을 구하시오.', x * s10 * 1000 ~/ b, 4,
          (s) => '어떤 수는 ${dq(wrongV, 1 + p)} ÷ $bs = ${yeyo(dq(x, 1))}. 바르게 계산하면 ${dq(x, 1)} ÷ $bs = ${yeyo(s)}.',
          (s) => ['${dq(wrongV, 1 + p)} ÷ $bs ÷ $bs = $s']);
    case 5:
      while (true) {
        final a = _nz(r, 20, 99), b = pick<int>(r, const [3, 6, 7, 9, 11, 12, 13]);
        if ((a * 1000) % b == 0) continue;
        final q2 = _round(a, b, 2), q1 = _round(a, b, 1);
        final d = (q2 - q1 * 10).abs();
        if (d == 0) continue;
        return advDec('${dq(a, 1)} ÷ ${dq(b, 1)}의 몫을 반올림하여 소수 둘째 자리까지 나타낸 수와 소수 첫째 자리까지 나타낸 수의 차를 구하시오.', d, 2,
            '몫을 반올림하면 소수 둘째 자리까지 ${dq(q2, 2)}, 소수 첫째 자리까지 ${yeyo(dq(q1, 1))}. 차는 ${yeyo(dq(d, 2))}.',
            [
              '${dq(a, 1)} ÷ ${dq(b, 1)} >= ${dq(q2, 2)} − 0.005',
              '${dq(a, 1)} ÷ ${dq(b, 1)} < ${dq(q2, 2)} + 0.005',
              '${dq(a, 1)} ÷ ${dq(b, 1)} >= ${dq(q1, 1)} − 0.05',
              '${dq(a, 1)} ÷ ${dq(b, 1)} < ${dq(q1, 1)} + 0.05',
              q2 > q1 * 10 ? '${dq(q2, 2)} − ${dq(q1, 1)} = ${dq(d, 2)}' : '${dq(q1, 1)} − ${dq(q2, 2)} = ${dq(d, 2)}',
            ]);
      }
    case 6:
      final b = _nz(r, 15, 65), k = rnd(r, 8, 30);
      return advNum('길이가 ${dq(b * k, 1)} m인 길의 한쪽에 처음부터 끝까지 ${dq(b, 1)} m 간격으로 나무를 심으려고 한다. 길의 양 끝에도 심을 때, 나무는 모두 몇 그루 필요한지 구하시오.', k + 1,
          '간격의 수는 ${dq(b * k, 1)} ÷ ${dq(b, 1)} = ${yeyo('$k')}. 양 끝에도 심으니 나무는 $k + 1 = ${k + 1}그루예요.', ['${dq(b * k, 1)} ÷ ${dq(b, 1)} + 1 = ${k + 1}']);
    case 7:
      final b = _nz(r, 12, 48), t = pick<int>(r, const [5, 15, 25, 35, 45, 55, 65, 75]);
      return _ans('들이가 ${dq(b * t, 2)} L인 빈 물통에 1분에 ${dq(b, 1)} L씩 물을 받는다. 물통을 가득 채우는 데 몇 분이 걸리는지 소수로 구하시오.', t, 1,
          (s) => '${dq(b * t, 2)} ÷ ${dq(b, 1)} = ${dq(b * t, 1)} ÷ $b = ${yeyo('$s분')}.',
          (s) => ['${dq(b * t, 2)} ÷ ${dq(b, 1)} = $s']);
    case 8:
      final b = _nz(r, 12, 35), k = rnd(r, 5, 20), p = rnd(r, 15, 60) * 100;
      return advNum('땅콩 ${dq(b * k, 1)} kg을 한 봉지에 ${dq(b, 1)} kg씩 담아 한 봉지에 $p원씩 받고 모두 팔았다. 판 돈은 모두 몇 원인지 구하시오.', k * p,
          '봉지는 ${dq(b * k, 1)} ÷ ${dq(b, 1)} = $k개이니 판 돈은 $p × $k = ${k * p}원이에요.', ['${dq(b * k, 1)} ÷ ${dq(b, 1)} × $p = ${k * p}']);
    default:
      final exprs = <(String, int, int)>[];
      while (exprs.length < 4) {
        final b = _nz(r, 2, 19), q = _nz(r, 11, 99);
        if (exprs.any((e) => e.$3 == q)) continue;
        exprs.add(('${dq(b * q, 2)} ÷ ${dq(b, 1)}', b, q));
      }
      exprs.sort((x, y) => y.$3.compareTo(x.$3));
      final best = exprs.first;
      return advChoice(r, '몫이 가장 큰 나눗셈을 고르시오.', best.$1, [for (final e in exprs.skip(1)) e.$1],
          '몫을 구하면 ${[for (final e in exprs) '${e.$1} = ${dq(e.$3, 1)}'].join(', ')}이에요. 가장 큰 것은 ${yeyo(best.$1)}.',
          [for (final e in exprs.skip(1)) '${best.$1} > ${e.$1}']);
  }
}

ElemAdvancedItem g6DecDiv2Lv4(Random r, int i) {
  switch (i % 10) {
    case 0:
    case 9:
      final four = i % 10 == 9;
      final cards = pickCards(r, four ? 4 : 3, lo: 1, hi: 9);
      final big = r.nextBool();
      // 3장: □.□ ÷ 0.□, 4장: □.□ ÷ □.□
      final opts = <(int, int, String, String)>[];
      for (final p in permsOf(cards)) {
        final n = p[0] * 10 + p[1];
        final d = four ? p[2] * 10 + p[3] : p[2];
        opts.add((n, d, '${p[0]}.${p[1]}', four ? '${p[2]}.${p[3]}' : '0.${p[2]}'));
      }
      opts.sort((x, y) => cmpFrac(x.$1, x.$2, y.$1, y.$2));
      final o = big ? opts.last : opts.first;
      final q = _round(o.$1, o.$2, 1);
      if (q % 10 == 0) return g6DecDiv2Lv4(r, i + 10);
      final form = four ? '□.□ ÷ □.□' : '□.□ ÷ 0.□';
      return advDec('수 카드 ${eulReul(cards.join(', '))} 한 번씩 모두 사용하여 $form의 나눗셈을 만들려고 한다. 몫이 가장 ${big ? '클' : '작을'} 때, 그 몫을 반올림하여 소수 첫째 자리까지 나타내시오.', q, 1,
          '몫을 ${big ? '크게 하려면 나누어지는 수는 크게, 나누는 수는 작게' : '작게 하려면 나누어지는 수는 작게, 나누는 수는 크게'} 만들어요. ${o.$3} ÷ ${o.$4}의 몫을 반올림하면 ${yeyo(dq(q, 1))}.',
          [
            '${o.$3} ÷ ${o.$4} >= ${dq(q, 1)} − 0.05',
            '${o.$3} ÷ ${o.$4} < ${dq(q, 1)} + 0.05',
            for (final x in opts)
              if (x != o) big ? '${o.$3} ÷ ${o.$4} >= ${x.$3} ÷ ${x.$4}' : '${o.$3} ÷ ${o.$4} <= ${x.$3} ÷ ${x.$4}',
          ]);
    case 1:
      final bt = pick<int>(r, const [12, 15, 16, 24, 25, 32, 35]); // 나누는 수(10배)
      final n = rnd(r, 3, 12);
      final big = r.nextBool();
      // x(10배) / bt ∈ [n − 0.5, n + 0.5)
      final cands = [for (var x = 1; x < 2000; x++) if (x % 10 != 0 && 2 * x >= bt * (2 * n - 1) && 2 * x < bt * (2 * n + 1)) x];
      final x = big ? cands.last : cands.first;
      return advDec('소수 한 자리 수인 어떤 수를 ${euro(dq(bt, 1))} 나눈 몫을 반올림하여 자연수로 나타내면 $n이다. 어떤 수가 될 수 있는 수 중에서 가장 ${big ? '큰' : '작은'} 수를 구하시오.', x, 1,
          '몫이 ${n - 1}.5 이상 $n.5 미만이어야 해요. 어떤 수는 ${dq(bt, 1)} × ${n - 1}.5 = ${dq(bt * (2 * n - 1) * 5, 2)} 이상, ${dq(bt, 1)} × $n.5 = ${dq(bt * (2 * n + 1) * 5, 2)} 미만이니 가장 ${big ? '큰' : '작은'} 수는 ${yeyo(dq(x, 1))}.',
          [
            '${dq(x, 1)} ÷ ${dq(bt, 1)} >= ${n - 1}.5',
            '${dq(x, 1)} ÷ ${dq(bt, 1)} < $n.5',
          ],
          bound: [for (final c in cands) dq(c, 1)], boundMax: big);
    case 2:
      while (true) {
        final b = _nz(r, 12, 45), k = rnd(r, 3, 15), rem = rnd(r, 1, b - 1);
        final x = b * k + rem; // 10배
        final c = pick<int>(r, const [2, 4, 5, 8]);
        if (rem % 10 == 0) continue;
        final cv = x * (c == 2 ? 50 : c == 4 ? 25 : c == 8 ? 125 : 20);
        final cp = c == 8 ? 4 : 3;
        return _ans('어떤 수를 ${euro(dq(b, 1))} 나누어 몫을 자연수까지 구했더니 몫이 $k이고 ${iGa(dq(rem, 1))} 남았다. 어떤 수를 ${euro(c)} 나눈 몫을 구하시오.', cv, cp,
            (s) => '어떤 수는 ${dq(b, 1)} × $k + ${dq(rem, 1)} = ${yeyo(dq(x, 1))}. ${dq(x, 1)} ÷ $c = ${yeyo(s)}.',
            (s) => ['(${dq(b, 1)} × $k + ${dq(rem, 1)}) ÷ $c = $s']);
      }
    case 3:
      final t = rnd(r, 15, 60), v = _nz(r, 105, 395);
      final l = rnd(r, 8, 30) * 5;
      final total = v * t; // 10배
      if (total <= l * 10 || total % 10 != 0) return g6DecDiv2Lv4(r, i + 10);
      final tunnel = total ~/ 10 - l;
      return advNum('길이가 $l m인 기차가 1초에 ${dq(v, 1)} m를 가는 빠르기로 길이가 $tunnel m인 터널을 지나려고 한다. 기차가 터널에 들어가기 시작하여 완전히 빠져나올 때까지 몇 초가 걸리는지 구하시오.', t,
          '기차가 움직이는 거리는 (터널) + (기차) = $tunnel + $l = ${tunnel + l}m예요. ${tunnel + l} ÷ ${dq(v, 1)} = $t초예요.',
          ['($tunnel + $l) ÷ ${dq(v, 1)} = $t']);
    case 4:
      final b = pick<int>(r, const [4, 5, 8, 16, 25]);
      final p = b >= 16 ? 2 : 1;
      final s10 = pow(10, p).toInt();
      final xs = rnd(r, 2, 40) * b; // 어떤 수 = xs / s10 ... 몫 = xs / b
      final x2 = xs * b; // 잘못 곱한 값 = xs*b / s10^2
      return _ans('어떤 수를 ${euro(dq(b, p))} 나누어야 할 것을 잘못하여 ${eulReul(dq(b, p))} 곱했더니 ${iGa(dq(x2, 2 * p))} 되었다. 바르게 계산한 몫과 잘못 계산한 값의 차를 구하시오.', xs ~/ b * s10 * s10 - x2, 2 * p,
          (s) => '어떤 수는 ${dq(x2, 2 * p)} ÷ ${dq(b, p)} = ${yeyo(dq(xs, p))}. 바른 몫은 ${dq(xs, p)} ÷ ${dq(b, p)} = ${xs ~/ b}이니 차는 ${xs ~/ b} − ${dq(x2, 2 * p)} = ${yeyo(s)}.',
          (s) => ['${dq(x2, 2 * p)} ÷ ${dq(b, p)} ÷ ${dq(b, p)} − ${dq(x2, 2 * p)} = $s']);
    case 5:
      final a = pick<int>(r, const [24, 36, 48, 60, 72, 84, 90, 96]);
      final ok = [for (var d = 1; d <= 9; d++) if (a % d == 0) d];
      return advNum('${dq(a, 1)} ÷ 0.□의 몫이 자연수가 되도록 □ 안에 1부터 9까지의 수를 넣으려고 한다. 넣을 수 있는 수는 모두 몇 개인지 구하시오.', ok.length,
          '${dq(a, 1)} ÷ 0.□ = $a ÷ □이니 □는 $a의 약수예요. 1부터 9까지에서 ${euro(ok.join(', '))} ${ok.length}개예요.',
          [for (var d = 1; d <= 9; d++) a % d == 0 ? 'mod($a, $d) = 0' : 'mod($a, $d) != 0', '${[for (final _ in ok) 1].join(' + ')} = ${ok.length}']);
    case 6:
      final bt = pick<int>(r, const [12, 15, 24, 25, 32, 45]);
      final nt = _nz(r, 21, 79);
      final big = r.nextBool();
      // x(100배): 10x ∈ [bt(10nt−5), bt(10nt+5))
      final cands = [for (var x = 1; x < 50000; x++) if (x % 10 != 0 && 10 * x >= bt * (10 * nt - 5) && 10 * x < bt * (10 * nt + 5)) x];
      final x = big ? cands.last : cands.first;
      return advDec('소수 두 자리 수인 어떤 수를 ${euro(dq(bt, 1))} 나눈 몫을 반올림하여 소수 첫째 자리까지 나타내면 ${dq(nt, 1)}이다. 어떤 수가 될 수 있는 수 중에서 가장 ${big ? '큰' : '작은'} 수를 구하시오.', x, 2,
          '몫은 ${dq(nt * 10 - 5, 2)} 이상 ${dq(nt * 10 + 5, 2)} 미만이에요. 어떤 수는 ${dq(bt, 1)} × ${dq(nt * 10 - 5, 2)} 이상, ${dq(bt, 1)} × ${dq(nt * 10 + 5, 2)} 미만이니 가장 ${big ? '큰' : '작은'} 수는 ${yeyo(dq(x, 2))}.',
          [
            '${dq(x, 2)} ÷ ${dq(bt, 1)} >= ${dq(nt * 10 - 5, 2)}',
            '${dq(x, 2)} ÷ ${dq(bt, 1)} < ${dq(nt * 10 + 5, 2)}',
          ],
          bound: [for (final c in cands) dq(c, 2)], boundMax: big);
    case 7:
      while (true) {
        final a = _nz(r, 25, 60), b = _nz(r, 8, 20);
        if (b >= a) continue;
        final t = pick<int>(r, const [15, 25, 35, 45, 55, 65, 75, 85]);
        final vol = (a - b) * t; // 100배
        if (vol % 10 == 0) continue;
        return _ans('들이가 ${dq(vol, 2)} L인 빈 물통에 1분에 ${dq(a, 1)} L씩 물을 넣는데, 물통 바닥의 구멍으로 1분에 ${dq(b, 1)} L씩 물이 샌다. 물통이 가득 차는 데 몇 분이 걸리는지 소수로 구하시오.', t, 1,
            (s) => '1분에 ${dq(a, 1)} − ${dq(b, 1)} = ${dq(a - b, 1)} L씩 차요. ${dq(vol, 2)} ÷ ${dq(a - b, 1)} = ${yeyo('$s분')}.',
            (s) => ['${dq(vol, 2)} ÷ (${dq(a, 1)} − ${dq(b, 1)}) = $s']);
      }
    default:
      final v1 = _nz(r, 11, 19), v2 = _nz(r, 11, 19), t = rnd(r, 12, 60);
      final dist = (v1 + v2) * t; // 10배
      return advNum('${dq(dist, 1)} km 떨어진 두 곳에서 자동차와 오토바이가 서로를 향해 동시에 출발하였다. 자동차는 1분에 ${dq(v1, 1)} km, 오토바이는 1분에 ${dq(v2, 1)} km를 간다. 두 차가 만나는 것은 출발한 지 몇 분 후인지 구하시오.', t,
          '1분에 ${dq(v1, 1)} + ${dq(v2, 1)} = ${dq(v1 + v2, 1)} km씩 가까워져요. ${dq(dist, 1)} ÷ ${dq(v1 + v2, 1)} = $t분이에요.',
          ['${dq(dist, 1)} ÷ (${dq(v1, 1)} + ${dq(v2, 1)}) = $t']);
  }
}

final ElemAdvancedLadder g6DecDiv2Ladder = ElemAdvancedLadder(
  unitId: 'g6-decdiv2',
  treeId: '초6-소나2-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '(소수) ÷ (소수) 몫과 남는 양',
      summary: '소수점을 똑같이 옮겨 자연수의 나눗셈으로 바꾸고, 몫을 자연수까지 구해 남는 양과 필요한 개수, 반올림한 몫을 구해요.',
      typeTitles: const ['몇 도막 · 몇 배', '몫과 남는 양', '1시간 · 1 L당 양'],
      seconds: 50,
      gen: g6DecDiv2Lv2,
      guideSource: g6DecDiv2GuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '남는 양의 소수점 · 반올림',
      summary: '자연수 몫과 소수 나머지를 바르게 구하고, 남은 양을 다시 나누고, 반올림한 두 몫을 비교해요.',
      typeTitles: const ['나머지의 소수점', '두 번 나누기 · 연비', '반올림 · 나무 심기'],
      seconds: 80,
      gen: g6DecDiv2Lv3,
      guideSource: g6DecDiv2GuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '카드 최대 · 최소와 반올림 역추론',
      summary: '수 카드로 만든 나눗셈의 최대 · 최소, 반올림한 몫으로 나누어지는 수의 범위, 기차와 터널, 만나는 시간을 해결해요.',
      typeTitles: const ['수 카드 최대 · 최소', '반올림 역추론', '기차 · 만나는 시간'],
      seconds: 100,
      gen: g6DecDiv2Lv4,
      guideSource: g6DecDiv2GuideLv4,
    ),
  ],
);
