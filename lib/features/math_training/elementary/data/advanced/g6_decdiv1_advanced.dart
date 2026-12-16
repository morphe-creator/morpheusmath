/// 초6 「소수의 나눗셈」 1학기(대단원 `g6-decdiv1`, 저장 기준 `초6-소나1-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 1학기 범위((소수) ÷ (자연수), (자연수) ÷ (자연수)의 몫을 소수로)와 5학년 소수의 곱셈만 쓴다.
/// 답은 자연수 또는 끝자리 0이 없는 유한소수이고 검증식을 함께 낸다.
/// - Lv 2 응용: 몇 개의 무게, 1 L로 가는 거리 비교, 자르고 남는 길이, 정다각형 한 변, 평균, 빠르기, 빈 상자 빼기
/// - Lv 3 심화: 잘못 계산한 식 바로잡기, 소수점을 빠뜨린 몫, 나누어떨어지는 조건, □ 역산, 수직선 눈금, 평균 역산, 나무 사이 간격
/// - Lv 4 최상위: 몫을 반올림한 값으로 원래 수의 범위, 수 카드로 가장 큰 · 작은 몫, 몫의 차로 어떤 수, 터널을 지나는 기차, 가중 평균
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_decdiv1_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// 끝자리가 0이 아닌 수.
int _nz(Random r, int lo, int hi) {
  var v = rnd(r, lo, hi);
  if (v % 10 == 0) v++;
  return v;
}

/// num/den을 유한소수로: (값, 소수 자리 수). 끝나지 않으면 자리 수 -1.
(int, int) _q(int num, int den) {
  var n = num;
  for (var p = 0; p <= 6; p++) {
    if (n % den == 0) return (n ~/ den, p);
    n *= 10;
  }
  return (0, -1);
}

/// num/den 답(자연수면 advNum, 아니면 advDec).
ElemAdvancedItem _ans(String prompt, int num, int den, String expl, List<String> facts, {List<String> bound = const [], bool boundMax = true}) {
  final (v, p) = _q(num, den);
  return p == 0
      ? advNum(prompt, v, expl, facts, bound: bound, boundMax: boundMax)
      : advDec(prompt, v, p, expl, facts, bound: bound, boundMax: boundMax);
}

/// num/den 글.
String _d(int num, int den) {
  final (v, p) = _q(num, den);
  return dq(v, p);
}

ElemAdvancedItem g6DecDiv1Lv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final q = _nz(r, 101, 399), k = rnd(r, 3, 8), m = rnd(r, 2, 9);
      if (k == m) return g6DecDiv1Lv2(r, i + 10);
      return _ans('똑같은 통조림 $k개의 무게가 ${dq(q * k, 2)}kg이다. 이 통조림 $m개의 무게는 몇 kg인지 구하시오.', q * m, 100,
          '통조림 한 개는 ${dq(q * k, 2)} ÷ $k = ${dq(q, 2)}kg이에요. $m개는 ${dq(q, 2)} × $m = ${_d(q * m, 100)}kg이에요.',
          ['${dq(q * k, 2)} ÷ $k × $m = ${_d(q * m, 100)}']);
    case 1:
      final a = _nz(r, 91, 189), b = _nz(r, 91, 189), k = rnd(r, 3, 9), m = rnd(r, 3, 9);
      if (a == b) return g6DecDiv1Lv2(r, i + 10);
      final best = max(a, b);
      return advDec('가 자동차는 휘발유 $k L로 ${dq(a * k, 1)}km를 가고, 나 자동차는 휘발유 $m L로 ${dq(b * m, 1)}km를 간다. 휘발유 1 L로 더 멀리 가는 자동차는 1 L로 몇 km를 가는지 구하시오.', best, 1,
          '가 자동차는 ${dq(a * k, 1)} ÷ $k = ${dq(a, 1)}km, 나 자동차는 ${dq(b * m, 1)} ÷ $m = ${dq(b, 1)}km를 가요. 더 멀리 가는 자동차는 ${dq(best, 1)}km를 가요.',
          ['${dq(a * k, 1)} ÷ $k = ${dq(a, 1)}', '${dq(b * m, 1)} ÷ $m = ${dq(b, 1)}', '${dq(best, 1)} >= ${dq(a + b - best, 1)}']);
    case 2:
      final k = rnd(r, 2, 6), q = rnd(r, 3, 12), rem = _nz(r, 1, 10 * k - 1);
      final x = 10 * k * q + rem;
      return advDec('끈 ${dq(x, 1)}m를 $k m씩 잘라 똑같은 도막을 최대한 많이 만들었다. 자르고 남은 끈은 몇 m인지 구하시오.', rem, 1,
          '${dq(x, 1)} ÷ $k의 몫을 자연수까지 구하면 ${yeyo('$q')}. $k × $q = ${k * q}이니 남은 끈은 ${dq(x, 1)} − ${k * q} = ${dq(rem, 1)}m예요.',
          ['${dq(x, 1)} − $k × $q = ${dq(rem, 1)}', '${dq(rem, 1)} < $k']);
    case 3:
      final k = rnd(r, 3, 9), q = _nz(r, 11, 199), p = 1 + r.nextInt(2);
      return advDec('둘레가 ${dq(q * k, p)}cm인 정${['삼각', '사각', '오각', '육각', '칠각', '팔각', '구각'][k - 3]}형의 한 변의 길이는 몇 cm인지 구하시오.', q, p,
          '정다각형은 변의 길이가 모두 같아요. ${dq(q * k, p)} ÷ $k = ${dq(q, p)}cm예요.', ['${dq(q * k, p)} ÷ $k = ${dq(q, p)}']);
    case 4:
      final n = rnd(r, 3, 6), avg = _nz(r, 21, 89);
      final xs = [for (var j = 0; j < n - 1; j++) avg + rnd(r, -15, 15)];
      final last = avg * n - xs.fold<int>(0, (a, b) => a + b);
      if (last < 5 || xs.any((x) => x < 5)) return g6DecDiv1Lv2(r, i + 10);
      xs.add(last);
      return advDec('지우가 $n일 동안 마신 물의 양은 ${[for (final x in xs) dq(x, 1)].join(' L, ')} L이다. 하루에 마신 물의 양은 평균 몇 L인지 구하시오.', avg, 1,
          '모두 더하면 ${dq(avg * n, 1)} L예요. ${dq(avg * n, 1)} ÷ $n = ${dq(avg, 1)} L예요.',
          ['(${[for (final x in xs) dq(x, 1)].join(' + ')}) ÷ $n = ${dq(avg, 1)}']);
    case 5:
      final k = rnd(r, 3, 9), q = _nz(r, 11, 99), p = 1 + r.nextInt(2);
      return advDec('넓이가 ${dq(q * k, p)}m²인 직사각형 모양 화단의 가로가 $k m이다. 이 화단의 세로는 몇 m인지 구하시오.', q, p,
          '(세로) = (넓이) ÷ (가로)예요. ${dq(q * k, p)} ÷ $k = ${dq(q, p)}m예요.', ['${dq(q * k, p)} ÷ $k = ${dq(q, p)}']);
    case 6:
      final b = pick(r, const [4, 5, 8, 20, 25]);
      var a = rnd(r, b + 1, b * 6);
      if (a % b == 0) a++;
      final t = pick(r, const [('식용유', 'L', '병', '를'), ('물감', 'L', '통', '를'), ('콩', 'kg', '자루', '을'), ('설탕', 'kg', '봉지', '을')]);
      return _ans('${t.$1} $a ${t.$2}${t.$4} ${t.$3} $b개에 똑같이 나누어 담았다. 한 ${t.$3}에 담은 ${eunNeun(t.$1)} 몇 ${t.$2}인지 소수로 구하시오.', a, b,
          '$a ÷ $b = ${fr(a, b)} = ${yeyo(_d(a, b))}. 몫이 나누어떨어질 때까지 0을 내려 계산해요.', ['$a ÷ $b = ${_d(a, b)}']);
    case 7:
      final k = pick(r, const [4, 5, 6, 8]), q = _nz(r, 11, 49), m = rnd(r, 10, 30);
      return _ans('자전거를 타고 일정한 빠르기로 $k분 동안 ${dq(q * k, 2)}km를 갔다. 같은 빠르기로 $m분 동안 갈 수 있는 거리는 몇 km인지 구하시오.', q * m, 100,
          '1분 동안 ${dq(q * k, 2)} ÷ $k = ${dq(q, 2)}km를 가요. $m분 동안은 ${dq(q, 2)} × $m = ${_d(q * m, 100)}km예요.',
          ['${dq(q * k, 2)} ÷ $k × $m = ${_d(q * m, 100)}']);
    case 8:
      final q = _nz(r, 11, 99), k = rnd(r, 2, 6), m = rnd(r, 2, 6);
      final x = q * m; // 어떤 수 (소수 두 자리)
      return advDec('어떤 수에 ${eulReul(k)} 곱했더니 ${iGa(_d(x * k, 100))} 되었다. 어떤 수를 ${euro(m)} 나눈 몫을 구하시오.', q, 2,
          '어떤 수는 ${_d(x * k, 100)} ÷ $k = ${yeyo(_d(x, 100))}. ${_d(x, 100)} ÷ $m = ${yeyo(dq(q, 2))}.', ['${_d(x * k, 100)} ÷ $k ÷ $m = ${dq(q, 2)}']);
    default:
      final k = rnd(r, 4, 9), ball = _nz(r, 12, 95), box = _nz(r, 21, 89);
      final tot = ball * k + box;
      return advDec('무게가 같은 공 $k개를 담은 상자의 무게가 ${dq(tot, 2)}kg이다. 빈 상자의 무게가 ${dq(box, 2)}kg이라면, 공 한 개의 무게는 몇 kg인지 구하시오.', ball, 2,
          '공 $k개의 무게는 ${dq(tot, 2)} − ${dq(box, 2)} = ${dq(ball * k, 2)}kg이에요. 공 한 개는 ${dq(ball * k, 2)} ÷ $k = ${dq(ball, 2)}kg이에요.',
          ['(${dq(tot, 2)} − ${dq(box, 2)}) ÷ $k = ${dq(ball, 2)}']);
  }
}

ElemAdvancedItem g6DecDiv1Lv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final q = _nz(r, 11, 99), k = rnd(r, 2, 5);
      return advDec('어떤 소수를 ${euro(k)} 나누어야 할 것을 잘못하여 ${eulReul(k)} 곱했더니 ${iGa(_d(q * k * k, 100))} 되었다. 바르게 계산한 몫을 구하시오.', q, 2,
          '어떤 소수는 ${_d(q * k * k, 100)} ÷ $k = ${yeyo(_d(q * k, 100))}. 바르게 계산하면 ${_d(q * k, 100)} ÷ $k = ${yeyo(dq(q, 2))}.',
          ['${_d(q * k * k, 100)} ÷ $k ÷ $k = ${dq(q, 2)}']);
    case 1:
      final k = rnd(r, 3, 9), q = _nz(r, 12, 98), p = 1 + r.nextInt(2);
      final x = q * k;
      if (x % 10 == 0) return g6DecDiv1Lv3(r, i + 10);
      return advDec('${dq(x, p)} ÷ ${eulReul(k)} 계산하는데 ${dq(x, p)}의 소수점을 빠뜨리고 $x ÷ ${eulReul(k)} 계산했더니 몫이 ${iGa(q)} 되었다. 바르게 계산한 몫을 구하시오.', q, p,
          '소수점을 빠뜨리면 나누어지는 수가 ${p == 1 ? 10 : 100}배가 되어 몫도 ${p == 1 ? 10 : 100}배가 돼요. 바른 몫은 $q ÷ ${p == 1 ? 10 : 100} = ${yeyo(dq(q, p))}.',
          ['${dq(x, p)} ÷ $k = ${dq(q, p)}', '$x ÷ $k = $q']);
    case 2:
      final (k, f) = pick(r, const [(3, 3), (6, 3), (9, 9), (12, 3)]);
      final a = rnd(r, 1, 9);
      final ok = [for (var d = 0; d <= 9; d++) if ((10 * a + d) % f == 0) d];
      final s = ok.fold<int>(0, (x, y) => x + y);
      if (s == 0) return g6DecDiv1Lv3(r, i + 10);
      return advNum('$a.□ ÷ $k의 몫을 소수로 구할 때, 0을 내려 계속 나누면 나누어떨어진다고 한다. □ 안에 0부터 9까지의 수가 들어갈 수 있을 때, 알맞은 수를 모두 더하면 얼마인지 구하시오.', s,
          '$a.□ ÷ $k = $a□ ÷ ${yeyo('${k * 10}')}. ${eunNeun(k * 10)} 2와 5 말고 ${eulReul(f == 9 ? 9 : 3)} 약수로 가지니, $a□가 $f의 배수일 때만 나누어떨어져요. □는 ${ok.join(', ')}이고 합은 ${yeyo('$s')}.',
          [for (var d = 0; d <= 9; d++) ok.contains(d) ? 'mod(${10 * a + d}, $f) = 0' : 'mod(${10 * a + d}, $f) != 0', '${ok.join(' + ')} = $s']);
    case 3:
      final k = rnd(r, 3, 9), q = _nz(r, 11, 199), p = 1 + r.nextInt(2);
      return advNum('${dq(q * k, p)} ÷ □ = ${dq(q, p)}일 때, □ 안에 알맞은 자연수를 구하시오.', k,
          '□ = ${dq(q * k, p)} ÷ ${dq(q, p)}이지만, 곱셈으로 바꾸면 ${dq(q, p)} × □ = ${yeyo(dq(q * k, p))}. ${q * k} ÷ $q = $k이니 □ = ${yeyo('$k')}.',
          ['${dq(q, p)} × $k = ${dq(q * k, p)}']);
    case 4:
      final a = _nz(r, 11, 59), dd = rnd(r, 3, 19), k = pick(r, const [2, 4, 5, 8]), m = rnd(r, 1, k - 1);
      final v = a * 1000 + dd * 1000 * m ~/ k; // 소수 네 자리
      return advDec('수직선에서 ${waGwa(dq(a, 1))} ${dq(a + dd, 1)} 사이를 $k칸으로 똑같이 나누었다. ${dq(a, 1)}에서 오른쪽으로 $m번째 눈금이 나타내는 수를 구하시오.', v, 4,
          '두 수의 차는 ${dq(dd, 1)}이고 한 칸은 ${dq(dd, 1)} ÷ $k = ${yeyo(_d(dd, 10 * k))}. ${dq(a, 1)} + ${_d(dd, 10 * k)} × $m = ${yeyo(dq(v, 4))}.',
          ['${dq(a, 1)} + ${dq(dd, 1)} ÷ $k × $m = ${dq(v, 4)}']);
    case 5:
      final exprs = <(int, int)>[];
      final small = (_nz(r, 11, 59), rnd(r, 6, 9));
      if (small.$1 >= small.$2 * 10) return g6DecDiv1Lv3(r, i + 10);
      exprs.add(small);
      while (exprs.length < 4) {
        final k = rnd(r, 2, 9), x = _nz(r, 10 * k + 1, 10 * k + 60);
        if (exprs.every((e) => e.$1 != x)) exprs.add((x, k));
      }
      String s((int, int) e) => '${dq(e.$1, 1)} ÷ ${e.$2}';
      return advChoice(r, '몫이 1보다 작은 나눗셈을 고르시오.', s(small), [for (final e in exprs.skip(1)) s(e)],
          '나누어지는 수가 나누는 수보다 작으면 몫이 1보다 작아요. ${dq(small.$1, 1)} < ${small.$2}이니 ${s(small)}의 몫이 1보다 작아요.',
          ['${dq(small.$1, 1)} < ${small.$2}', for (final e in exprs.skip(1)) '${dq(e.$1, 1)} > ${e.$2}']);
    case 6:
      final q = _nz(r, 11, 49), m = rnd(r, 2, 5), k = rnd(r, 2, 6);
      return _ans('물을 병 $k개에 똑같이 나누어 담고, 그중 한 병의 물을 다시 컵 $m개에 똑같이 나누어 담았더니 컵 한 개에 ${dq(q, 2)} L씩 담겼다. 처음 물은 몇 L인지 구하시오.', q * m * k, 100,
          '거꾸로 생각해요. 한 병의 물은 ${dq(q, 2)} × $m = ${_d(q * m, 100)} L, 처음 물은 ${_d(q * m, 100)} × $k = ${_d(q * m * k, 100)} L예요.',
          ['${dq(q, 2)} × $m × $k = ${_d(q * m * k, 100)}']);
    case 7:
      final n = rnd(r, 3, 7), a = _nz(r, 301, 459);
      var nw = rnd(r, 300, 480);
      final total0 = a * n + nw;
      nw += ((n + 1) - total0 % (n + 1)) % (n + 1);
      final b = (a * n + nw) ~/ (n + 1);
      if (nw % 10 == 0 || b % 10 == 0) return g6DecDiv1Lv3(r, i + 10);
      return advDec('모둠 학생 $n명의 몸무게의 평균은 ${dq(a, 1)}kg이다. 새로운 학생 한 명이 들어와 평균이 ${dq(b, 1)}kg이 되었다. 새로 들어온 학생의 몸무게는 몇 kg인지 구하시오.', nw, 1,
          '처음 $n명의 몸무게의 합은 ${dq(a, 1)} × $n = ${dq(a * n, 1)}kg, ${n + 1}명의 합은 ${dq(b, 1)} × ${n + 1} = ${dq(b * (n + 1), 1)}kg이에요. 새 학생은 ${dq(b * (n + 1), 1)} − ${dq(a * n, 1)} = ${dq(nw, 1)}kg이에요.',
          ['${dq(b, 1)} × ${n + 1} − ${dq(a, 1)} × $n = ${dq(nw, 1)}']);
    case 8:
      final k = rnd(r, 3, 8), q = _nz(r, 11, 99), y = _nz(r, 11, 99);
      final x = q * k + y * 10; // 소수 두 자리
      return advDec('물 ${dq(x, 2)} L 중에서 ${dq(y, 1)} L를 마시고, 남은 물을 병 $k개에 똑같이 나누어 담았다. 한 병에 담은 물은 몇 L인지 구하시오.', q, 2,
          '남은 물은 ${dq(x, 2)} − ${dq(y, 1)} = ${dq(q * k, 2)} L예요. 한 병에는 ${dq(q * k, 2)} ÷ $k = ${dq(q, 2)} L예요.', ['(${dq(x, 2)} − ${dq(y, 1)}) ÷ $k = ${dq(q, 2)}']);
    default:
      final k = rnd(r, 5, 13), q = _nz(r, 11, 99), p = 1 + r.nextInt(2);
      return advDec('길이가 ${dq(q * (k - 1), p)}m인 길의 한쪽에 처음부터 끝까지 같은 간격으로 나무 $k그루를 심었다. 나무 사이의 간격은 몇 m인지 구하시오(나무의 두께는 생각하지 않는다).', q, p,
          '길 한쪽에 처음부터 끝까지 심으면 간격은 나무 수보다 1 적은 ${k - 1}군데예요. ${dq(q * (k - 1), p)} ÷ ${k - 1} = ${dq(q, p)}m예요.',
          ['${dq(q * (k - 1), p)} ÷ ($k − 1) = ${dq(q, p)}']);
  }
}

ElemAdvancedItem g6DecDiv1Lv4(Random r, int i) {
  switch (i % 10) {
    case 0:
    case 5:
      final k = pick(r, const [6, 7, 9, 12]), n0 = rnd(r, 20, 99);
      int rq(int n) => (20 * n + k) ~/ (2 * k); // 몫 × 10을 반올림
      final q10 = rq(n0);
      if (q10 % 10 == 0) return g6DecDiv1Lv4(r, i + 10);
      final ns = [for (var n = 1; n < 200; n++) if (rq(n) == q10) n];
      final big = i % 10 == 0;
      final ans = big ? ns.last : ns.first;
      final q = dq(q10, 1);
      return advNum('어떤 자연수를 ${euro(k)} 나눈 몫을 반올림하여 소수 첫째 자리까지 나타내었더니 ${iGa(q)} 되었다. 어떤 자연수가 될 수 있는 수 중에서 가장 ${big ? '큰' : '작은'} 수를 구하시오.', ans,
          '몫은 ${dq(q10 * 10 - 5, 2)} 이상 ${dq(q10 * 10 + 5, 2)} 미만이어야 해요. 어떤 자연수는 $k × ${dq(q10 * 10 - 5, 2)} = ${_d((q10 * 10 - 5) * k, 100)} 이상, $k × ${dq(q10 * 10 + 5, 2)} = ${_d((q10 * 10 + 5) * k, 100)} 미만이니 ${ns.join(', ')}이 될 수 있어요. 가장 ${big ? '큰' : '작은'} 수는 ${yeyo('$ans')}.',
          [
            '$ans ÷ $k >= ${dq(q10 * 10 - 5, 2)}',
            '$ans ÷ $k < ${dq(q10 * 10 + 5, 2)}',
            big ? '($ans + 1) ÷ $k >= ${dq(q10 * 10 + 5, 2)}' : '($ans − 1) ÷ $k < ${dq(q10 * 10 - 5, 2)}',
          ]);
    case 1:
      final cards = pickCards(r, 3, lo: 1, hi: 9);
      final divs = (List.of(const [2, 4, 5, 8])..shuffle(r)).take(2).toList()..sort();
      final big = r.nextBool();
      final opts = [for (final p in permsOf(cards)) for (final d in divs) (p[0] * 100 + p[1] * 10 + p[2], d)];
      var best = opts.first;
      for (final o in opts) {
        final c = cmpFrac(o.$1, o.$2, best.$1, best.$2);
        if (big ? c > 0 : c < 0) best = o;
      }
      final (nn, dv) = best;
      return _ans('숫자 카드 ${eulReul(cards.join(', '))} 한 번씩 모두 사용하여 소수 두 자리 수 □.□□를 만들고, 이 수를 수 카드 ${divs[0]}, ${divs[1]} 중 하나로 나누려고 한다. 몫이 가장 ${big ? '큰' : '작은'} 나눗셈의 몫을 구하시오.',
          nn, 100 * dv,
          '몫을 ${big ? '크게 하려면 나누어지는 수는 가장 크게, 나누는 수는 가장 작게' : '작게 하려면 나누어지는 수는 가장 작게, 나누는 수는 가장 크게'} 해요. ${dq(nn, 2)} ÷ $dv = ${yeyo(_d(nn, 100 * dv))}.',
          ['${dq(nn, 2)} ÷ $dv = ${_d(nn, 100 * dv)}'],
          bound: [for (final o in opts) '${dq(o.$1, 2)} ÷ ${o.$2}'], boundMax: big);
    case 2:
      final (k, m) = pick(r, const [(2, 4), (4, 5), (2, 5), (4, 8), (5, 8)]);
      final x = _nz(r, 41, 399);
      final dn = x * (m - k), dd = 10 * k * m;
      return _ans('어떤 소수를 ${euro(k)} 나눈 몫과 ${euro(m)} 나눈 몫의 차가 ${_d(dn, dd)}이다. 어떤 소수를 구하시오.', x, 10,
          '어떤 소수를 □라 하면 □ ÷ $k − □ ÷ $m = □ × ${yeyo(fr(m - k, k * m))}. 이것이 ${_d(dn, dd)}이니 □ = ${_d(dn, dd)} × ${k * m} ÷ ${m - k} = ${yeyo(dq(x, 1))}.',
          ['${dq(x, 1)} ÷ $k − ${dq(x, 1)} ÷ $m = ${_d(dn, dd)}']);
    case 3:
      final circle = r.nextBool();
      final k = rnd(r, 6, 16), q = _nz(r, 11, 99), p = 1 + r.nextInt(2);
      if (circle) {
        return advDec('둘레가 ${dq(q * k, p)}m인 원 모양 호수의 둘레에 같은 간격으로 나무 $k그루를 심었다. 나무 사이의 간격은 몇 m인지 구하시오(나무의 두께는 생각하지 않는다).', q, p,
            '원 모양의 둘레에 심으면 처음과 끝이 만나서 간격의 수는 나무의 수와 같은 $k군데예요. ${dq(q * k, p)} ÷ $k = ${dq(q, p)}m예요.',
            ['${dq(q * k, p)} ÷ $k = ${dq(q, p)}']);
      }
      return advDec('길이가 ${dq(q * (k - 1), p)}m인 길의 양쪽에 처음부터 끝까지 같은 간격으로 나무를 모두 ${2 * k}그루 심었다. 나무 사이의 간격은 몇 m인지 구하시오(나무의 두께는 생각하지 않는다).', q, p,
          '한쪽에 ${2 * k} ÷ 2 = $k그루씩 심었으니 간격은 한쪽에 ${k - 1}군데예요. ${dq(q * (k - 1), p)} ÷ ${k - 1} = ${dq(q, p)}m예요.',
          ['${dq(q * (k - 1), p)} ÷ (${2 * k} ÷ 2 − 1) = ${dq(q, p)}']);
    case 4:
      final k = pick(r, const [8, 16, 20, 25, 40]), tl = rnd(r, 100, 250), tn = rnd(r, 30, 150) * 10;
      return _ans('길이가 ${tl}m인 기차가 일정한 빠르기로 길이가 ${tn}m인 터널에 들어가기 시작하여 완전히 빠져나올 때까지 $k초가 걸렸다. 이 기차는 1초에 몇 m를 가는지 구하시오.', tl + tn, k,
          '기차가 터널을 완전히 빠져나오려면 터널 길이와 기차 길이를 더한 $tn + $tl = ${tn + tl}m를 가야 해요. 1초에 ${tn + tl} ÷ $k = ${_d(tl + tn, k)}m를 가요.',
          ['($tn + $tl) ÷ $k = ${_d(tl + tn, k)}']);
    case 7:
      final k = rnd(r, 3, 15), lo0 = rnd(r, 3, 20), hi0 = lo0 + rnd(r, 2, 9);
      final x = lo0 * k * 10 + _nz(r, 1, 10 * k - 1); // X/k가 lo0과 lo0+1 사이
      final m = rnd(r, 2, 9);
      final y = hi0 * m * 10 + _nz(r, 1, 10 * m - 1); // Y/m이 hi0과 hi0+1 사이
      final lo = lo0 + 1, hi = hi0;
      return advNum('${dq(x, 1)} ÷ $k < □ < ${dq(y, 1)} ÷ $m일 때, □ 안에 들어갈 수 있는 자연수는 모두 몇 개인지 구하시오.', hi - lo + 1,
          '${dq(x, 1)} ÷ ${eunNeun(k)} $lo0보다 크고 ${lo0 + 1}보다 작고, ${dq(y, 1)} ÷ ${eunNeun(m)} $hi0보다 크고 ${hi0 + 1}보다 작아요. □는 $lo부터 $hi까지 ${hi - lo + 1}개예요.',
          ['$lo > ${dq(x, 1)} ÷ $k', '$lo − 1 <= ${dq(x, 1)} ÷ $k', '$hi < ${dq(y, 1)} ÷ $m', '$hi + 1 >= ${dq(y, 1)} ÷ $m', '$hi − $lo + 1 = ${hi - lo + 1}']);
    case 8:
      final k = pick(r, const [6, 12, 15, 24, 36, 45]), x = _nz(r, 301, 899);
      return _ans('자동차가 일정한 빠르기로 1시간에 ${dq(x, 1)}km를 간다. 이 자동차가 같은 빠르기로 $k분 동안 가는 거리는 몇 km인지 구하시오.', x * k, 600,
          '1시간은 60분이니 1분에 ${dq(x, 1)} ÷ 60km를 가요. $k분 동안은 ${dq(x, 1)} ÷ 60 × $k = ${_d(x * k, 600)}km예요. ${dq(x, 1)} × $k ÷ 60으로 계산해도 같아요.',
          ['${dq(x, 1)} ÷ 60 × $k = ${_d(x * k, 600)}']);
    case 9:
      final a = rnd(r, 3, 12), b = pick(r, const [5, 8, 10, 16, 20, 25]);
      final bb = b - a;
      if (bb < 2) return g6DecDiv1Lv4(r, i + 10);
      final x = _nz(r, 301, 459), y = _nz(r, 301, 459);
      if (x == y) return g6DecDiv1Lv4(r, i + 10);
      return _ans('남학생 $a명의 몸무게의 평균은 ${dq(x, 1)}kg이고, 여학생 $bb명의 몸무게의 평균은 ${dq(y, 1)}kg이다. 전체 학생의 몸무게의 평균은 몇 kg인지 구하시오.', a * x + bb * y, 10 * b,
          '남학생 몸무게의 합은 ${dq(x, 1)} × $a = ${dq(a * x, 1)}kg, 여학생은 ${dq(y, 1)} × $bb = ${dq(bb * y, 1)}kg이에요. 모두 $b명이니 (${dq(a * x, 1)} + ${dq(bb * y, 1)}) ÷ $b = ${_d(a * x + bb * y, 10 * b)}kg이에요.',
          ['(${dq(x, 1)} × $a + ${dq(y, 1)} × $bb) ÷ $b = ${_d(a * x + bb * y, 10 * b)}']);
    default:
      final k = rnd(r, 3, 9), m = pick(r, const [2, 4, 5, 8]), ans = _nz(r, 11, 99);
      final x = ans * k; // 어떤 수(소수 두 자리)
      return _ans('어떤 수를 ${euro(k)} 나누어야 할 것을 잘못하여 어떤 수의 소수점을 왼쪽으로 한 자리 옮긴 수를 ${euro(m)} 나누었더니 몫이 ${iGa(_d(x, 1000 * m))} 되었다. 바르게 계산한 몫을 구하시오.',
          ans, 100,
          '잘못 계산한 수는 ${_d(x, 1000 * m)} × $m = ${_d(x, 1000)}이고, 소수점을 다시 오른쪽으로 한 자리 옮기면 어떤 수는 ${yeyo(_d(x, 100))}. 바르게 계산하면 ${_d(x, 100)} ÷ $k = ${yeyo(_d(ans, 100))}.',
          ['${_d(x, 1000 * m)} × $m × 10 ÷ $k = ${_d(ans, 100)}']);
  }
}

final ElemAdvancedLadder g6DecDiv1Ladder = ElemAdvancedLadder(
  unitId: 'g6-decdiv1',
  treeId: '초6-소나1-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '소수 나눗셈 생활 문제',
      summary: '(소수) ÷ (자연수)로 하나의 양 · 1 L로 가는 거리 · 남는 길이 · 평균을 구하고, 나눈 뒤 다시 곱하는 두 단계 문제를 풀어요.',
      typeTitles: const ['하나의 양 · 단가 비교', '몫과 남는 양', '평균 · 빠르기'],
      seconds: 50,
      gen: g6DecDiv1Lv2,
      guideSource: g6DecDiv1GuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '잘못 계산한 식 · 나누어떨어지는 조건',
      summary: '잘못 계산하거나 소수점을 빠뜨린 몫을 바로잡고, 나누어떨어지는 조건 · □ 역산 · 수직선 눈금 · 나무 사이 간격을 따져요.',
      typeTitles: const ['잘못 계산한 식 바로잡기', '나누어떨어지는 조건 · □ 역산', '평균 역산 · 간격'],
      seconds: 80,
      gen: g6DecDiv1Lv3,
      guideSource: g6DecDiv1GuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '반올림한 몫 · 가장 큰 몫 · 복합 상황',
      summary: '몫을 반올림한 값으로 원래 수의 범위를 찾고, 수 카드로 가장 큰 · 작은 몫을 만들고, 터널을 지나는 기차와 가중 평균을 해결해요.',
      typeTitles: const ['반올림한 몫의 범위', '수 카드 몫 최대 · 최소', '기차 · 간격 · 가중 평균'],
      seconds: 100,
      gen: g6DecDiv1Lv4,
      guideSource: g6DecDiv1GuideLv4,
    ),
  ],
);
