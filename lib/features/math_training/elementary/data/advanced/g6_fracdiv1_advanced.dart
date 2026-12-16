/// 초6 「분수의 나눗셈」 1학기(대단원 `g6-fracdiv1`, 저장 기준 `초6-분나1-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 1학기 범위((자연수) ÷ (자연수), (분수) ÷ (자연수), (대분수) ÷ (자연수))와 5학년 분수의 곱셈 · 덧셈 · 뺄셈만 쓴다.
/// 답은 자연수 또는 기약분수(1보다 크면 대분수 보기)이고, 분모는 60 이하로 둔다([advTidy]). 검증식을 함께 낸다.
/// - Lv 2 응용: 똑같이 나누어 담고 일부 마시기, 정다각형 한 변, 넓이로 세로 구하기, 하루에 먹는 양, 몇 권의 무게
/// - Lv 3 심화: 잘못 계산한 나눗셈 바로잡기, 빈칸 역산, 단위분수 ÷ 자연수의 범위, 몫의 차로 어떤 수 찾기, 평균
/// - Lv 4 최상위: 수 카드로 만든 (분수) ÷ (자연수)의 최대 · 최소, 나누어 준 뒤 처음 양 역추론, 함께 채우는 물, 빈 상자 무게
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_fracdiv1_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade6_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// 진분수 a/b(기약).
(int, int) _pf(Random r, List<int> dens) {
  while (true) {
    final b = pick(r, dens), a = rnd(r, 1, b - 1);
    if (gcdInt(a, b) == 1) return (a, b);
  }
}

/// 기약 대분수(분수 부분 기약) w와 a/b.
(int, int, int) _mx(Random r, List<int> dens, {int wMax = 4}) {
  final (a, b) = _pf(r, dens);
  return (rnd(r, 1, wMax), a, b);
}

String _ml(int w, int a, int b) => '($w + $a/$b)';

ElemAdvancedItem g6FracDiv1Lv2(Random r, int i) => advTidy(r, i, _lv2);
ElemAdvancedItem g6FracDiv1Lv3(Random r, int i) => advTidy(r, i, _lv3);
ElemAdvancedItem g6FracDiv1Lv4(Random r, int i) => advTidy(r, i, _lv4);

ElemAdvancedItem _lv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (a, b) = _pf(r, const [2, 3, 4, 5, 6, 7, 8]);
      final k = rnd(r, 3, 6), m = rnd(r, 2, k - 1);
      return advFrac(r, '주스 ${frS(a, b)} L를 컵 $k개에 똑같이 나누어 담고, 그중 $m컵을 마셨다. 마신 주스는 몇 L인지 구하시오.', a * m, b * k,
          '한 컵에 ${frS(a, b)} ÷ $k = ${frS(a, b * k)} L씩 담겨요. $m컵이면 ${frS(a, b * k)} × $m = ${frS(a * m, b * k)} L예요.',
          ['${frS(a, b)} ÷ $k × $m = ${qv(a * m, b * k)}']);
    case 1:
      final n = rnd(r, 3, 8);
      final (w, a, b) = _mx(r, const [2, 3, 4, 5, 6, 7]);
      final name = '정${kPolyNames6[n - 3]}형';
      return advFrac(r, '둘레가 ${mixed(w, a, b)} cm인 $name의 한 변의 길이는 몇 cm인지 구하시오.', w * b + a, b * n,
          '${eunNeun(name)} 변이 $n개이고 길이가 모두 같아요. ${mixed(w, a, b)} = ${fr(w * b + a, b)}이니 ${fr(w * b + a, b)} ÷ $n = ${frMixedS(w * b + a, b * n)} cm예요.',
          ['${_ml(w, a, b)} ÷ $n = ${qv(w * b + a, b * n)}']);
    case 2:
      final (a, b) = _pf(r, const [3, 4, 5, 7, 8, 9]);
      final k = rnd(r, 2, 7);
      final w = rnd(r, 1, 6);
      final n = a + w * b;
      return advFrac(r, '넓이가 ${mixed(w, a, b)} m²인 직사각형 모양 꽃밭의 가로가 $k m이다. 이 꽃밭의 세로는 몇 m인지 구하시오.', n, b * k,
          '(세로) = (넓이) ÷ (가로)예요. ${fr(n, b)} ÷ $k = ${frMixedS(n, b * k)} m예요.', ['${_ml(w, a, b)} ÷ $k = ${qv(n, b * k)}']);
    case 3:
      final a = rnd(r, 2, 20), b = rnd(r, 3, 9), c = rnd(r, 2, 4);
      if (a % b == 0) return _lv2(r, i + 10);
      return advFrac(r, '리본 $a m를 $b명이 똑같이 나누어 가졌다. 한 사람이 받은 리본으로 똑같은 꽃 $c송이를 만들었다면, 꽃 한 송이에 사용한 리본은 몇 m인지 구하시오.', a, b * c,
          '한 사람이 받은 리본은 $a ÷ $b = ${frMixedS(a, b)} m예요. 꽃 한 송이에는 ${frMixedS(a, b)} ÷ $c = ${frMixedS(a, b * c)} m를 썼어요.',
          ['$a ÷ $b ÷ $c = ${qv(a, b * c)}']);
    case 4:
      final (w, a, b) = _mx(r, const [2, 3, 4, 5, 6]);
      final d = pick(r, const [5, 6, 7]);
      final m = rnd(r, 2, d - 1);
      final n = w * b + a;
      return advFrac(r, '쌀 ${mixed(w, a, b)} kg을 $d일 동안 날마다 똑같이 나누어 먹으려고 한다. $m일 동안 먹는 쌀은 몇 kg인지 구하시오.', n * m, b * d,
          '하루에 ${fr(n, b)} ÷ $d = ${frS(n, b * d)} kg씩 먹어요. $m일 동안은 ${frS(n, b * d)} × $m = ${frMixedS(n * m, b * d)} kg이에요.',
          ['${_ml(w, a, b)} ÷ $d × $m = ${qv(n * m, b * d)}']);
    case 5:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 7, 8, 9]);
      final k = rnd(r, 2, 6);
      return advFrac(r, '어떤 분수에 ${eulReul(k)} 곱했더니 ${iGa(frS(a, b))} 되었다. 어떤 분수를 구하시오.', a, b * k,
          '어떤 분수를 □라 하면 □ × $k = ${yeyo(frS(a, b))}. □ = ${frS(a, b)} ÷ $k = ${yeyo(frS(a, b * k))}.', ['${frS(a, b)} ÷ $k = ${qv(a, b * k)}']);
    case 6:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 7, 8]);
      final (c, d) = _pf(r, const [3, 4, 5, 6, 7, 8]);
      final k = rnd(r, 2, 5), m = rnd(r, 2, 5);
      final s = cmpFrac(a, b * k, c, d * m);
      final ans = s > 0 ? '가 모둠' : (s < 0 ? '나 모둠' : '두 모둠이 같다');
      return advChoice(r, '가 모둠은 물 ${frS(a, b)} L를 $k명이, 나 모둠은 물 ${frS(c, d)} L를 $m명이 똑같이 나누어 마셨다. 한 사람이 마신 물이 더 많은 모둠을 고르시오.', ans,
          ['가 모둠', '나 모둠', '두 모둠이 같다'],
          '가 모둠은 한 사람이 ${frS(a, b)} ÷ $k = ${frS(a, b * k)} L, 나 모둠은 ${frS(c, d)} ÷ $m = ${frS(c, d * m)} L를 마셨어요.',
          ['${frS(a, b)} ÷ $k = ${qv(a, b * k)}', '${frS(c, d)} ÷ $m = ${qv(c, d * m)}']);
    case 7:
      final k = rnd(r, 3, 8);
      final m = rnd(r, 2, 9);
      final (w, a, b) = _mx(r, const [2, 3, 4, 5, 8], wMax: 6);
      final n = w * b + a;
      return advFrac(r, '똑같은 책 $k권의 무게가 ${mixed(w, a, b)} kg이다. 이 책 $m권의 무게는 몇 kg인지 구하시오.', n * m, b * k,
          '책 한 권은 ${fr(n, b)} ÷ $k = ${frS(n, b * k)} kg이에요. $m권은 ${frS(n, b * k)} × $m = ${frMixedS(n * m, b * k)} kg이에요.',
          ['${_ml(w, a, b)} ÷ $k × $m = ${qv(n * m, b * k)}']);
    case 8:
      final (a, b) = _pf(r, const [2, 3, 4, 5, 6]);
      final k = pick(r, const [3, 4, 5, 6]);
      final w = rnd(r, 1, 3);
      final t = rnd(r, 2, 5);
      final n = w * b + a;
      return advFrac(r, '일정한 빠르기로 $k분 동안 ${mixed(w, a, b)} km를 걸었다. 같은 빠르기로 $t분 동안 걸을 수 있는 거리는 몇 km인지 구하시오.', n * t, b * k,
          '1분 동안 ${fr(n, b)} ÷ $k = ${frS(n, b * k)} km를 걸어요. $t분 동안은 ${frMixedS(n * t, b * k)} km예요.',
          ['${_ml(w, a, b)} ÷ $k × $t = ${qv(n * t, b * k)}']);
    default:
      var a = rnd(r, 1, 15);
      if (a % 2 == 0) a++;
      return advFrac(r, '둘레가 $a m인 정사각형 모양 텃밭이 있다. 이 텃밭의 넓이는 몇 m²인지 구하시오.', a * a, 16,
          '한 변은 $a ÷ 4 = ${frMixedS(a, 4)} m예요. 넓이는 ${fr(a, 4)} × ${fr(a, 4)} = ${frMixedS(a * a, 16)} m²예요.',
          ['$a ÷ 4 × ($a ÷ 4) = ${qv(a * a, 16)}']);
  }
}

ElemAdvancedItem _lv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final (a, b) = _pf(r, const [2, 3, 4, 5, 6, 7]);
      final k = rnd(r, 2, 3);
      final wrong = a * k * k; // 어떤 분수 × k
      return advFrac(r, '어떤 분수를 ${euro(k)} 나누어야 할 것을 잘못하여 ${eulReul(k)} 곱했더니 ${iGa(frMixedS(wrong, b * k))} 되었다. 바르게 계산한 값을 구하시오.', a, b * k,
          '어떤 분수는 ${frMixedS(wrong, b * k)} ÷ $k = ${yeyo(frMixedS(a * k, b * k))}. 바르게 계산하면 ${frMixedS(a * k, b * k)} ÷ $k = ${yeyo(frS(a, b * k))}.',
          ['${qv(wrong, b * k)} ÷ $k ÷ $k = ${qv(a, b * k)}']);
    case 1:
      final (w, a, b) = _mx(r, const [3, 4, 5, 6, 7]);
      final k = rnd(r, 2, 6);
      final n = w * b + a;
      return advNum('${mixed(w, a, b)} ÷ □ = ${frMixedS(n, b * k)}일 때, □ 안에 알맞은 자연수를 구하시오.', k,
          '${mixed(w, a, b)} = ${fr(n, b)}이고, ${fr(n, b)} ÷ □ = ${iGa(fr(n, b * k))} 되려면 분모가 $k배가 되어야 해요. □ = ${yeyo('$k')}.',
          ['${_ml(w, a, b)} ÷ $k = ${qv(n, b * k)}']);
    case 2:
      final (a, b) = _pf(r, const [3, 4, 5, 7, 8]);
      final k = rnd(r, 2, 6);
      final m = rnd(r, 2, 8);
      if (k == m) return _lv3(r, i + 10);
      return advFrac(r, '어떤 수를 ${euro(k)} 나눈 몫은 ${yeyo(frS(a, b))}. 어떤 수를 ${euro(m)} 나눈 몫을 구하시오.', a * k, b * m,
          '어떤 수는 ${frS(a, b)} × $k = ${yeyo(frMixedS(a * k, b))}. ${euro(m)} 나누면 ${frMixedS(a * k, b)} ÷ $m = ${yeyo(frMixedS(a * k, b * m))}.',
          ['${frS(a, b)} × $k ÷ $m = ${qv(a * k, b * m)}']);
    case 3:
      final a = rnd(r, 2, 6), nN = pick(r, const [20, 24, 30, 36, 40, 45, 50]);
      final mx = (nN + a - 1) ~/ a - 1;
      return advNum('1/$a ÷ □ > 1/$nN일 때, □ 안에 들어갈 수 있는 자연수 중에서 가장 큰 수를 구하시오.', mx,
          '1/$a ÷ □ = 1/($a × □)예요. 단위분수는 분모가 작을수록 크니 $a × □ < ${eulReul(nN)} 만족해야 해요. 가장 큰 □는 ${yeyo('$mx')}.',
          ['$a × $mx < $nN', '$a × ${mx + 1} >= $nN', '1/$a ÷ $mx > 1/$nN']);
    case 4:
      final (w, a, b) = _mx(r, const [2, 3, 4, 5]);
      final k = rnd(r, 2, 4);
      final (c, d) = _pf(r, const [3, 4, 5]);
      final n = w * b + a;
      return advFrac(r, '끈 ${mixed(w, a, b)} m를 $k명이 똑같이 나누어 가진 뒤, 한 사람이 받은 끈의 ${eulReul(frS(c, d))} 사용했다. 이 사람에게 남은 끈은 몇 m인지 구하시오.', n * (d - c), b * k * d,
          '한 사람이 받은 끈은 ${fr(n, b)} ÷ $k = ${frS(n, b * k)} m예요. 남은 끈은 그중 1 − ${frS(c, d)} = ${frS(d - c, d)}이니 ${frS(n, b * k)} × ${frS(d - c, d)} = ${frS(n * (d - c), b * k * d)} m예요.',
          ['${_ml(w, a, b)} ÷ $k × (1 − $c/$d) = ${qv(n * (d - c), b * k * d)}']);
    case 5:
      final (a, b) = _pf(r, const [3, 4, 5, 6, 8]);
      final q = rnd(r, 1, 4);
      final k = a * q; // k분 동안 a/b → 1분에 1/(b q)
      final total = b * q;
      return advNum('빈 물통에 일정한 빠르기로 물을 받고 있다. $k분 동안 물통의 ${frS(a, b)}만큼 찼다면, 물통을 가득 채우는 데 모두 몇 분이 걸리는지 구하시오.', total,
          '1분 동안 물통의 ${frS(a, b)} ÷ $k = ${frS(1, total)}만큼 차요. 가득 채우려면 ${frS(1, total)}이 $total번 있어야 하니 $total분이 걸려요.',
          ['$a/$b ÷ $k × $total = 1']);
    case 6:
      final b = pick(r, const [3, 4, 5, 6, 8]);
      final xs = [for (var j = 0; j < 3; j++) rnd(r, b + 1, 4 * b)];
      final s = xs.fold<int>(0, (p, q) => p + q);
      return advFrac(r, '감자 세 봉지의 무게가 각각 ${[for (final x in xs) frMixedS(x, b)].join(' kg, ')} kg이다. 한 봉지의 평균 무게는 몇 kg인지 구하시오.', s, b * 3,
          '세 봉지 무게의 합은 ${frMixedS(s, b)} kg이에요. 평균은 ${frMixedS(s, b)} ÷ 3 = ${frMixedS(s, b * 3)} kg이에요.',
          ['(${[for (final x in xs) qv(x, b)].join(' + ')}) ÷ 3 = ${qv(s, b * 3)}']);
    case 7:
      final (k, m) = pick(r, const [(2, 3), (3, 4), (2, 5), (4, 5), (3, 5), (2, 4)]);
      final (a, b) = _pf(r, const [2, 3, 4, 5, 7]);
      final x = a * rnd(r, 1, 3); // 어떤 분수 x/b
      final dn = x * (m - k), dd = b * k * m;
      return advFrac(r, '어떤 분수를 ${euro(k)} 나눈 몫과 ${euro(m)} 나눈 몫의 차는 ${frS(dn, dd)}이다. 어떤 분수를 구하시오.', x, b,
          '어떤 분수를 □라 하면 □ ÷ $k − □ ÷ $m = □ × ${frS(m - k, k * m)} = ${yeyo(frS(dn, dd))}. □ = ${frS(dn, dd)} ÷ ${frS(m - k, k * m)} = ${yeyo(frMixedS(x, b))}.',
          ['${qv(x, b)} ÷ $k − ${qv(x, b)} ÷ $m = ${qv(dn, dd)}']);
    case 8:
      final (w, a, b) = _mx(r, const [2, 3, 4, 5], wMax: 9);
      final n = w * b + a;
      return advFrac(r, '둘레가 ${mixed(w, a, b)} m인 직사각형이 있다. 가로가 세로의 2배일 때, 세로는 몇 m인지 구하시오.', n, b * 6,
          '가로와 세로의 합은 둘레의 반, ${fr(n, b)} ÷ 2 = ${frMixedS(n, b * 2)} m예요. 세로를 1로 보면 가로는 2이니 세로는 ${frMixedS(n, b * 2)} ÷ 3 = ${frMixedS(n, b * 6)} m예요.',
          ['${_ml(w, a, b)} ÷ 2 ÷ 3 = ${qv(n, b * 6)}']);
    default:
      final (w, a, b) = _mx(r, const [2, 3, 4, 5]);
      final m = rnd(r, 3, 5);
      final k = rnd(r, 2, 4);
      final n = w * b + a;
      return advFrac(r, '밀가루 ${mixed(w, a, b)} kg 중에서 ${frS(1, m)}만큼 빵을 만드는 데 쓰고, 나머지를 봉지 $k개에 똑같이 나누어 담았다. 한 봉지에 담은 밀가루는 몇 kg인지 구하시오.',
          n * (m - 1), b * m * k,
          '남은 밀가루는 ${fr(n, b)} × ${frS(m - 1, m)} = ${frMixedS(n * (m - 1), b * m)} kg이에요. 한 봉지에는 ${frMixedS(n * (m - 1), b * m)} ÷ $k = ${frMixedS(n * (m - 1), b * m * k)} kg이에요.',
          ['${_ml(w, a, b)} × (1 − 1/$m) ÷ $k = ${qv(n * (m - 1), b * m * k)}']);
  }
}

ElemAdvancedItem _lv4(Random r, int i) {
  switch (i % 10) {
    case 0:
    case 5:
      final cards = pickCards(r, 3, lo: 2, hi: 9);
      final big = i % 10 == 0;
      final vals = [for (final p in permsOf(cards)) (p[0], p[1], p[2])];
      var best = vals.first;
      for (final v in vals) {
        final c = cmpFrac(v.$1, v.$2 * v.$3, best.$1, best.$2 * best.$3);
        if (big ? c > 0 : c < 0) best = v;
      }
      final (x, y, z) = best;
      return advFrac(r, '수 카드 ${eulReul(cards.join(', '))} 한 번씩 모두 사용하여 (□/□) ÷ □ 꼴의 나눗셈을 만들려고 한다. 만들 수 있는 몫 중 가장 ${big ? '큰' : '작은'} 값을 구하시오.', x, y * z,
          '(□/□) ÷ □ = □/(□ × □)이니 ${big ? '분자는 가장 크게, 분모의 두 수는 가장 작게' : '분자는 가장 작게, 분모의 두 수는 가장 크게'} 해요. $x/$y ÷ $z = ${yeyo(frMixedS(x, y * z))}.',
          ['$x/$y ÷ $z = ${qv(x, y * z)}'],
          bound: [for (final v in vals) '${v.$1}/${v.$2} ÷ ${v.$3}'], boundMax: big);
    case 1:
      final (a, b) = _pf(r, const [2, 3, 4, 5, 6]);
      final k = rnd(r, 2, 5);
      final m = rnd(r, 2, 5);
      return advFrac(r, '처음 가지고 있던 리본의 ${eulReul(frS(1, m))} 사용하고, 남은 리본을 $k명이 똑같이 나누어 가졌더니 한 사람이 ${frS(a, b)} m씩 가졌다. 처음 가지고 있던 리본은 몇 m인지 구하시오.',
          a * k * m, b * (m - 1),
          '남은 리본은 ${frS(a, b)} × $k = ${frMixedS(a * k, b)} m이고, 이것이 처음 리본의 ${yeyo(frS(m - 1, m))}. 처음 리본은 ${frMixedS(a * k, b)} ÷ ${m - 1} × $m = ${frMixedS(a * k * m, b * (m - 1))} m예요.',
          ['$a/$b × $k ÷ (1 − 1/$m) = ${qv(a * k * m, b * (m - 1))}']);
    case 2:
      final (p, q) = pick(r, const [(3, 4), (3, 5), (4, 5), (3, 6), (4, 6), (5, 6), (3, 8), (4, 8)]);
      final (w, a, b) = _mx(r, const [2, 3, 4, 5], wMax: 9);
      final n = w * b + a;
      final np = '정${kPolyNames6[p - 3]}형', nq = '정${kPolyNames6[q - 3]}형';
      return advFrac(r, '철사 ${mixed(w, a, b)} m를 남김없이 모두 사용하여 $np 1개와 $nq 1개를 만들었다. 두 도형의 한 변의 길이가 같을 때, 한 변의 길이는 몇 m인지 구하시오.', n, b * (p + q),
          '두 도형의 변은 모두 $p + $q = ${p + q}개이고 길이가 같아요. 한 변은 ${fr(n, b)} ÷ ${p + q} = ${frS(n, b * (p + q))} m예요.',
          ['${_ml(w, a, b)} ÷ ($p + $q) = ${qv(n, b * (p + q))}']);
    case 3:
      final p = rnd(r, 2, 5), a = rnd(r, 2, 4), q = rnd(r, 2, 5), bb = rnd(r, 2, 4);
      final nn = q * bb + p * a, dd = p * a * q * bb;
      return advFrac(r, '가 수도로는 $a분 동안 물통의 ${frS(1, p)}만큼, 나 수도로는 $bb분 동안 물통의 ${frS(1, q)}만큼 물을 채울 수 있다. 두 수도를 함께 틀면 1분 동안 물통의 몇 분의 몇을 채울 수 있는지 구하시오.',
          nn, dd,
          '가 수도는 1분에 ${frS(1, p)} ÷ $a = ${frS(1, p * a)}, 나 수도는 ${frS(1, q)} ÷ $bb = ${frS(1, q * bb)}만큼 채워요. 함께 틀면 ${frS(1, p * a)} + ${frS(1, q * bb)} = ${yeyo(frS(nn, dd))}.',
          ['1/$p ÷ $a + 1/$q ÷ $bb = ${qv(nn, dd)}']);
    case 4:
      final (a, b) = _pf(r, const [2, 3, 4, 5]);
      final (c, d) = (a * 2 + 1, b * 2);
      if (cmpFrac(c, d, a, b) <= 0 || c >= d * 2) return _lv4(r, i + 10);
      final k = pick(r, const [3, 4, 5, 6]), m = rnd(r, 1, k - 1);
      // a/b와 c/d 사이를 k등분, m번째 눈금
      final gn = c * b - a * d, gd = d * b; // 간격 전체
      final vn = a * d * k + gn * m, vd = b * d * k;
      return advFrac(r, '수직선에서 ${waGwa(frS(a, b))} ${frS(c, d)} 사이를 $k칸으로 똑같이 나누었다. ${frS(a, b)}에서 오른쪽으로 $m번째 눈금이 나타내는 수를 구하시오.', vn, vd,
          '두 수의 차는 ${frS(c, d)} − ${frS(a, b)} = ${frS(gn, gd)}이고, 한 칸은 ${frS(gn, gd)} ÷ $k = ${yeyo(frS(gn, gd * k))}. ${frS(a, b)} + ${frS(gn, gd * k)} × $m = ${yeyo(frMixedS(vn, vd))}.',
          ['$a/$b + ($c/$d − $a/$b) ÷ $k × $m = ${qv(vn, vd)}']);
    case 6:
      final d = pick(r, const [4, 5, 6, 7, 8]), k = pick(r, const [2, 3]);
      final (p, q) = pick(r, const [(1, 4), (1, 3), (1, 5), (2, 5), (1, 6)]);
      final (s, t) = pick(r, const [(1, 2), (2, 3), (3, 4), (3, 5)]);
      if (p * t >= s * q) return _lv4(r, i + 10);
      final dk = d * k;
      final cnt = [for (var x = 1; x < dk * 2; x++) if (x * q > p * dk && x * t < s * dk) x].length;
      if (cnt == 0) return _lv4(r, i + 10);
      return advNum('□/$d ÷ $k의 몫이 ${frS(p, q)}보다 크고 ${frS(s, t)}보다 작을 때, □ 안에 들어갈 수 있는 자연수는 모두 몇 개인지 구하시오.', cnt,
          '□/$d ÷ $k = □/${yeyo('$dk')}. □/${iGa(dk)} ${frS(p, q)}보다 크고 ${frS(s, t)}보다 작은 □를 세면 $cnt개예요.',
          ['between($dk, $p/$q, $s/$t) = $cnt']);
    case 7:
      final k = rnd(r, 5, 9), m = rnd(r, 2, k - 2);
      final (ba, bb) = _pf(r, const [3, 4, 5, 6, 8]); // 공 한 개 ba/bb
      final box = rnd(r, 1, 2) * bb + rnd(r, 1, bb - 1);
      final an = box + ba * k, bn = box + ba * m; // 분모 bb
      return advFrac(r, '무게가 같은 공 $k개를 담은 상자의 무게는 ${frMixedS(an, bb)} kg이고, 같은 공 $m개를 담은 같은 상자의 무게는 ${frMixedS(bn, bb)} kg이다. 빈 상자의 무게는 몇 kg인지 구하시오.',
          box, bb,
          '공 ${k - m}개의 무게가 ${frMixedS(an, bb)} − ${frMixedS(bn, bb)} = ${frMixedS(an - bn, bb)} kg이니 공 한 개는 ${frMixedS(an - bn, bb)} ÷ ${k - m} = ${frS(ba, bb)} kg이에요. 빈 상자는 ${frMixedS(an, bb)} − ${frS(ba, bb)} × $k = ${frMixedS(box, bb)} kg이에요.',
          ['${qv(an, bb)} − (${qv(an, bb)} − ${qv(bn, bb)}) ÷ ${k - m} × $k = ${qv(box, bb)}']);
    case 8:
      final a = rnd(r, 4, 10), b = rnd(r, 4, 12), c = rnd(r, 1, 3);
      final un = c * (a + b), ud = a * b;
      if (un >= ud) return _lv4(r, i + 10);
      return advFrac(r, '어떤 일을 하는 데 민수가 혼자 하면 $a일, 지아가 혼자 하면 $b일이 걸린다. 두 사람이 함께 $c일 동안 일했다면, 남은 일은 전체의 몇 분의 몇인지 구하시오.', ud - un, ud,
          '하루에 민수는 1 ÷ $a = ${frS(1, a)}, 지아는 1 ÷ $b = ${frS(1, b)}만큼 일해요. $c일 동안 (${frS(1, a)} + ${frS(1, b)}) × $c = ${frS(un, ud)}만큼 했으니 남은 일은 ${yeyo(frS(ud - un, ud))}.',
          ['1 − (1 ÷ $a + 1 ÷ $b) × $c = ${qv(ud - un, ud)}']);
    default:
      final (a, b) = _pf(r, const [2, 3, 4, 5, 6]);
      final k = rnd(r, 2, 5);
      final (p, q) = _pf(r, const [3, 4, 6]);
      // (x ÷ k) + p/q = R → x = (R − p/q) × k
      final rn = a * q + p * b, rd = b * q; // R = a/b + p/q (x ÷ k = a/b)
      return advFrac(r, '어떤 분수를 ${euro(k)} 나눈 다음 ${eulReul(frS(p, q))} 더했더니 ${iGa(frMixedS(rn, rd))} 되었다. 어떤 분수를 구하시오.', a * k, b,
          '거꾸로 생각해요. ${frMixedS(rn, rd)} − ${frS(p, q)} = ${frS(a, b)}이고, 이것이 어떤 분수를 ${euro(k)} 나눈 몫이니 어떤 분수는 ${frS(a, b)} × $k = ${yeyo(frMixedS(a * k, b))}.',
          ['(${qv(rn, rd)} − $p/$q) × $k = ${qv(a * k, b)}']);
  }
}

final ElemAdvancedLadder g6FracDiv1Ladder = ElemAdvancedLadder(
  unitId: 'g6-fracdiv1',
  treeId: '초6-분나1-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '똑같이 나누기 생활 문제',
      summary: '(분수) ÷ (자연수)로 한 사람 몫 · 한 변 · 세로 · 하루 양을 구하고, 나눈 뒤 다시 곱하는 두 단계 문제를 풀어요.',
      typeTitles: const ['똑같이 나누어 담기', '도형의 변 · 넓이', '몇 개의 무게 · 거리'],
      seconds: 50,
      gen: g6FracDiv1Lv2,
      guideSource: g6FracDiv1GuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '잘못 계산한 식 · 빈칸 역산',
      summary: '잘못 계산한 나눗셈을 바로잡고, □ 안의 수와 어떤 수를 거꾸로 찾고, 몫의 범위와 평균을 따져요.',
      typeTitles: const ['잘못 계산한 식 바로잡기', '□ 안의 수 · 어떤 수', '몫의 범위 · 평균'],
      seconds: 80,
      gen: g6FracDiv1Lv3,
      guideSource: g6FracDiv1GuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '수 카드 최대 · 최소 · 거꾸로 추론',
      summary: '수 카드로 만든 (분수) ÷ (자연수)의 최대 · 최소, 나누어 준 뒤 처음 양 찾기, 함께 채우는 물, 빈 상자 무게를 해결해요.',
      typeTitles: const ['수 카드 최대 · 최소', '처음 양 거꾸로 찾기', '함께 하는 일 · 무게 추론'],
      seconds: 100,
      gen: g6FracDiv1Lv4,
      guideSource: g6FracDiv1GuideLv4,
    ),
  ],
);
