/// 초5 「분수의 덧셈과 뺄셈」(대단원 `g5-fracadd`, 저장 기준 `초5-분덧-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 상위 문제집의 사고 패턴만 참고한 자체 생성기다. 분수 답은 늘 기약분수(1보다 크면 대분수 보기)이고,
/// 계산 중간에 음수가 생기지 않으며 검증식을 함께 낸다.
/// - Lv 2 응용: 분모가 다른 세 분수의 덧셈 · 뺄셈, 2단계 실생활 문장제, 간단한 □ 역산 · 잘못 계산한 식
/// - Lv 3 심화: 분수 빈칸 역산, 합과 차로 두 분수 찾기, 단위분수 두 개의 합, 일한 양 · 물통 문장제
/// - Lv 4 최상위: 분수 카드로 가장 큰 · 작은 값 만들기, 규칙 있는 분수의 합, 세 사람이 함께 하는 일, 다단계 역산
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_fracadd_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

typedef _Q = (int, int);

_Q _q(int n, int d) {
  final g = gcdInt(n.abs(), d);
  return (n ~/ g, d ~/ g);
}

_Q _add(_Q a, _Q b) => _q(a.$1 * b.$2 + b.$1 * a.$2, a.$2 * b.$2);
_Q _sub(_Q a, _Q b) => _q(a.$1 * b.$2 - b.$1 * a.$2, a.$2 * b.$2);
_Q _mulInt(_Q a, int k) => _q(a.$1 * k, a.$2);
bool _pos(_Q a) => a.$1 > 0;
int _cmp(_Q a, _Q b) => cmpFrac(a.$1, a.$2, b.$1, b.$2);

/// 검증식용 글(가분수).
String _l(_Q a) => qv(a.$1, a.$2);

/// 문제에 보이는 글(진분수 · 대분수 · 자연수).
String _s(_Q a) => frMixedS(a.$1, a.$2);

_Q _rp(Random r, List<int> dens) {
  final d = pick(r, dens);
  var n = rnd(r, 1, d - 1);
  while (gcdInt(n, d) != 1) {
    n = rnd(r, 1, d - 1);
  }
  return (n, d);
}

_Q _rm(Random r, List<int> dens, int wlo, int whi) {
  final p = _rp(r, dens);
  return _add((rnd(r, wlo, whi), 1), p);
}

ElemAdvancedItem _f(Random r, String prompt, _Q v, String ex, List<String> facts, {List<String> bound = const [], bool boundMax = true}) =>
    advFrac(r, prompt, v.$1, v.$2, ex, facts, bound: bound, boundMax: boundMax);

final _denRe = RegExp(r'\d+/(\d+)');
bool _denOk(String s, int max) => _denRe.allMatches(s).every((m) => int.parse(m[1]!) <= max);

ElemAdvancedItem _tidy(Random r, int i, ElemAdvancedItem Function(Random, int) gen) {
  var item = gen(r, i);
  for (var t = 0; t < 40; t++) {
    final p = item.problem;
    if (_denOk(p.prompt, 120) && _denOk([p.answer, ...?p.choices].join(' '), 60)) return item;
    item = gen(r, i);
  }
  return item;
}

const _dA = [2, 3, 4, 5, 6, 8, 9, 10, 12];
const _dB = [3, 4, 5, 6, 7, 8, 9, 10];

int _lcd(List<_Q> xs) => lcmAll([for (final x in xs) x.$2]);

/// Lv 2: 분모가 너무 커지는 문항(답 · 보기 60 초과, 문제 120 초과)은 다시 뽑는다.
ElemAdvancedItem g5FracAddLv2(Random r, int i) => _tidy(r, i, _lv2);

ElemAdvancedItem _lv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      for (var t = 0; t < 400; t++) {
        final a = _rp(r, _dA), b = _rp(r, _dA), c = _rp(r, _dA);
        if ({a.$2, b.$2, c.$2}.length < 3) continue;
        final v = _sub(_add(a, b), c);
        if (!_pos(v)) continue;
        final l = _lcd([a, b, c]);
        return _f(r, '${_s(a)} + ${_s(b)} − ${eulReul(_s(c))} 계산하시오.', v,
            '세 분모의 최소공배수 ${euro(l)} 통분해 앞에서부터 계산해요. 답은 ${yeyo(_s(v))}.', ['${_l(a)} + ${_l(b)} − ${_l(c)} = ${_l(v)}']);
      }
      return g5FracAddLv2(r, 1);
    case 1:
      for (var t = 0; t < 400; t++) {
        final a = _rm(r, _dB, 2, 5), b = _rm(r, _dB, 1, 4), c = _rm(r, _dB, 1, 4);
        if ({a.$2, b.$2, c.$2}.length < 3) continue;
        final v = _sub(_add(a, b), c);
        if (!_pos(v)) continue;
        return _f(r, '${_s(a)} + ${_s(b)} − ${eulReul(_s(c))} 계산하시오.', v,
            '자연수끼리, 분수끼리 계산하거나 가분수로 바꾸어 계산해요. 분수 부분은 통분하고, 뺄 수 없으면 자연수에서 1을 받아내려요. 답은 ${yeyo(_s(v))}.',
            ['${_l(a)} + ${_l(b)} − ${_l(c)} = ${_l(v)}']);
      }
      return g5FracAddLv2(r, 0);
    case 2:
      for (var t = 0; t < 400; t++) {
        final w = _rm(r, _dB, 1, 3), x = _rp(r, _dB), y = _rp(r, _dB);
        if (x.$2 == y.$2 || x.$2 == w.$2) continue;
        final left = _sub(w, x);
        if (!_pos(left)) continue;
        final v = _add(left, y);
        return _f(r, '냉장고에 우유가 ${_s(w)}L 있었다. 그중 ${_s(x)}L를 마시고, ${_s(y)}L를 더 사 왔다. 지금 냉장고에 있는 우유는 몇 L인지 구하시오.', v,
            '${_s(w)} − ${_s(x)} = ${_s(left)}, ${_s(left)} + ${_s(y)} = ${_s(v)}L예요.', ['${_l(w)} − ${_l(x)} + ${_l(y)} = ${_l(v)}']);
      }
      return g5FracAddLv2(r, 0);
    case 3:
      for (var t = 0; t < 400; t++) {
        final a = _rm(r, _dB, 1, 3), b = _rm(r, _dB, 1, 3), o = _rp(r, _dB);
        if (a.$2 == b.$2 || _cmp(o, (1, 2)) >= 0) continue;
        final v = _sub(_add(a, b), o);
        return _f(r, '길이가 ${_s(a)}m인 끈과 ${_s(b)}m인 끈을 ${_s(o)}m만큼 겹쳐서 이었다. 이은 끈 전체의 길이는 몇 m인지 구하시오.', v,
            '두 끈의 길이를 더한 뒤 겹친 만큼 한 번 빼요. ${_s(a)} + ${_s(b)} − ${_s(o)} = ${_s(v)}m예요.', ['${_l(a)} + ${_l(b)} − ${_l(o)} = ${_l(v)}']);
      }
      return g5FracAddLv2(r, 0);
    case 4:
      for (var t = 0; t < 400; t++) {
        final a = _rp(r, _dA), c = _rp(r, _dA);
        if (a.$2 == c.$2) continue;
        final v = _add(c, a);
        return _f(r, '□ − ${_s(a)} = ${_s(c)}일 때, □ 안에 알맞은 수를 구하시오.', v,
            '뺄셈은 덧셈으로 거꾸로 풀어요. □ = ${_s(c)} + ${_s(a)} = ${yeyo(_s(v))}.', ['${_l(v)} − ${_l(a)} = ${_l(c)}']);
      }
      return g5FracAddLv2(r, 0);
    case 5:
      for (var t = 0; t < 400; t++) {
        final a = _rp(r, _dA), c = _rp(r, _dA);
        if (a.$2 == c.$2) continue;
        final x = _add(c, a), v = _add(x, a);
        return _f(r, '어떤 수에 ${eulReul(_s(a))} 더해야 할 것을 잘못하여 뺐더니 ${iGa(_s(c))} 되었다. 바르게 계산한 값을 구하시오.', v,
            '어떤 수는 ${_s(c)} + ${_s(a)} = ${yeyo(_s(x))}. 바르게 계산하면 ${_s(x)} + ${_s(a)} = ${yeyo(_s(v))}.',
            ['${_l(x)} − ${_l(a)} = ${_l(c)}', '${_l(x)} + ${_l(a)} = ${_l(v)}']);
      }
      return g5FracAddLv2(r, 0);
    case 6:
      for (var t = 0; t < 400; t++) {
        final a = _rp(r, _dB), b = _rp(r, _dB), c = _rm(r, _dB, 1, 2);
        if (a.$2 == b.$2) continue;
        final ab = _add(a, b);
        final v = _sub(c, ab);
        if (!_pos(v)) continue;
        return _f(r, '집에서 공원을 거쳐 학교까지 가는 길은 ${_s(a)}km와 ${_s(b)}km이고, 집에서 학교까지 바로 가는 큰길은 ${_s(c)}km이다. 공원을 거쳐 가는 길이 큰길보다 몇 km 더 짧은지 구하시오.', v,
            '공원을 거쳐 가는 길은 ${_s(a)} + ${_s(b)} = ${_s(ab)}km예요. ${_s(c)} − ${_s(ab)} = ${_s(v)}km 더 짧아요.', ['${_l(c)} − (${_l(a)} + ${_l(b)}) = ${_l(v)}']);
      }
      return g5FracAddLv2(r, 0);
    case 7:
      for (var t = 0; t < 400; t++) {
        final a = rnd(r, 5, 12), b = rnd(r, 6, 15);
        if (a == b) continue;
        final day = _add((1, a), (1, b));
        final v = _sub((1, 1), _mulInt(day, 2));
        if (!_pos(v)) continue;
        return _f(r, '어떤 일을 하루에 형은 전체의 ${fr(1, a)}, 동생은 전체의 ${fr(1, b)}만큼 한다. 두 사람이 함께 2일 동안 일했을 때 남은 일은 전체의 얼마인지 구하시오.', v,
            '하루에 함께 하는 일은 ${fr(1, a)} + ${fr(1, b)} = ${_s(day)}이고, 2일 동안 ${yeyo(_s(_mulInt(day, 2)))}. 1 − ${_s(_mulInt(day, 2))} = ${yeyo(_s(v))}.',
            ['1 − (1/$a + 1/$b) − (1/$a + 1/$b) = ${_l(v)}']);
      }
      return g5FracAddLv2(r, 0);
    case 8:
      for (var t = 0; t < 400; t++) {
        final w = _rm(r, _dB, 3, 6), a = _rm(r, _dB, 1, 3);
        if (w.$2 == a.$2) continue;
        final v = _sub(w, a);
        if (!_pos(v) || _cmp(v, (1, 1)) >= 0) continue;
        return _f(r, '사과를 담은 바구니의 무게는 ${_s(w)}kg이고, 사과만의 무게는 ${_s(a)}kg이다. 빈 바구니의 무게는 몇 kg인지 구하시오.', v,
            '(바구니 무게) = (전체 무게) − (사과 무게) = ${_s(w)} − ${_s(a)} = ${_s(v)}kg예요.', ['${_l(w)} − ${_l(a)} = ${_l(v)}']);
      }
      return g5FracAddLv2(r, 0);
    default:
      final dens = [2, 3, 4, 5, 6, 10, 12, 15, 20];
      for (var t = 0; t < 400; t++) {
        final a = _rp(r, dens), b = _rp(r, dens);
        if (a.$2 == b.$2) continue;
        final v = _add(a, b);
        final m = v.$1 * 60 ~/ v.$2;
        return advNum('수영을 ${fr(a.$1, a.$2)}시간 하고 이어서 달리기를 ${fr(b.$1, b.$2)}시간 했다. 운동한 시간은 모두 몇 분인지 구하시오.', m,
            '${fr(a.$1, a.$2)}시간 = ${a.$1 * 60 ~/ a.$2}분, ${fr(b.$1, b.$2)}시간 = ${b.$1 * 60 ~/ b.$2}분이니 모두 $m분이에요.', ['(${_l(a)} + ${_l(b)}) × 60 = $m']);
      }
      return g5FracAddLv2(r, 0);
  }
}

/// 1/x + 1/y = s (x < y)가 하나뿐인 경우만.
(int, int, _Q)? _unitPair(Random r) {
  for (var t = 0; t < 200; t++) {
    final x = rnd(r, 2, 8), y = rnd(r, x + 1, 24);
    final s = _add((1, x), (1, y));
    var cnt = 0;
    // 1/a + 1/b = p/q, a < b → q/p < a < 2q/p, b = a q / (a p − q)
    for (var a = 2; a * s.$1 < 2 * s.$2; a++) {
      final den = a * s.$1 - s.$2;
      if (den > 0 && (a * s.$2) % den == 0 && a * s.$2 ~/ den > a) cnt++;
    }
    if (cnt == 1) return (x, y, s);
  }
  return null;
}

/// Lv 3: 분모가 너무 커지는 문항(답 · 보기 60 초과, 문제 120 초과)은 다시 뽑는다.
ElemAdvancedItem g5FracAddLv3(Random r, int i) => _tidy(r, i, _lv3);

ElemAdvancedItem _lv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      for (var t = 0; t < 400; t++) {
        final a = _rp(r, _dA), c = _rp(r, _dA), e = _rm(r, _dA, 0, 1);
        if ({a.$2, c.$2, e.$2}.length < 3) continue;
        final v = _sub(_add(e, c), a);
        if (!_pos(v)) continue;
        return _f(r, '${_s(a)} + □ − ${_s(c)} = ${_s(e)}일 때, □ 안에 알맞은 수를 구하시오.', v,
            '${_s(a)} + □ = ${_s(e)} + ${_s(c)} = ${_s(_add(e, c))}이니 □ = ${_s(_add(e, c))} − ${_s(a)} = ${yeyo(_s(v))}.',
            ['${_l(a)} + ${_l(v)} − ${_l(c)} = ${_l(e)}']);
      }
      return g5FracAddLv3(r, 1);
    case 1:
      for (var t = 0; t < 400; t++) {
        final big = _rp(r, _dA), small = _rp(r, _dA);
        if (big.$2 == small.$2 || _cmp(big, small) <= 0) continue;
        final s = _add(big, small), d = _sub(big, small);
        return _f(r, '두 분수의 합은 ${_s(s)}이고 차는 ${_s(d)}이다. 두 분수 중 큰 분수를 구하시오.', big,
            '(큰 분수) + (작은 분수) = ${_s(s)}, (큰 분수) − (작은 분수) = ${yeyo(_s(d))}. 두 식을 더하면 큰 분수의 2배가 ${_s(_add(s, d))}이니 큰 분수는 ${yeyo(_s(big))}.',
            ['${_l(big)} + ${_l(small)} = ${_l(s)}', '${_l(big)} − ${_l(small)} = ${_l(d)}']);
      }
      return g5FracAddLv3(r, 0);
    case 2:
      final u = _unitPair(r);
      if (u == null) return g5FracAddLv3(r, 0);
      final (x, y, s) = u;
      return advNum('1/□ + 1/△ = ${_s(s)}이다. □와 △는 서로 다른 자연수이고 □ < △일 때, □ + △의 값을 구하시오.', x + y,
          '분모가 작은 단위분수부터 넣어 보며 나머지가 단위분수가 되는지 확인해요. ${_s(s)} = ${fr(1, x)} + ${fr(1, y)}이니 □ = $x, △ = $y이고 합은 ${yeyo('${x + y}')}.',
          ['1/$x + 1/$y = ${_l(s)}', '$x + $y = ${x + y}']);
    case 3:
      for (var t = 0; t < 400; t++) {
        final a = rnd(r, 2, 8), b = rnd(r, 3, 10), c = rnd(r, 4, 15);
        if ({a, b, c}.length < 3) continue;
        final v = _sub(_add((1, a), (1, b)), (1, c));
        if (!_pos(v)) continue;
        return _f(r, '빈 물통에 물을 넣는 관 ㉮는 1시간에 물통의 ${fr(1, a)}, 관 ㉯는 ${fr(1, b)}만큼 물을 채우고, 관 ㉰는 1시간에 물통의 ${fr(1, c)}만큼 물을 뺀다. 세 관을 동시에 열면 1시간 동안 물통의 얼마만큼 물이 차는지 구하시오.', v,
            '${fr(1, a)} + ${fr(1, b)} − ${eulReul(fr(1, c))} 통분해 계산하면 ${yeyo(_s(v))}.', ['1/$a + 1/$b − 1/$c = ${_l(v)}']);
      }
      return g5FracAddLv3(r, 0);
    case 4:
      for (var t = 0; t < 400; t++) {
        final x = _rm(r, _dB, 1, 2), more = _rp(r, _dB), z = _rm(r, _dB, 0, 1);
        if ({x.$2, more.$2, z.$2}.length < 3) continue;
        final second = _add(x, more);
        final v = _add(_add(x, second), z);
        return _f(r, '리본을 첫째 날에 ${_s(x)}m 쓰고, 둘째 날에는 첫째 날보다 ${_s(more)}m 더 많이 썼더니 ${_s(z)}m가 남았다. 처음 리본은 몇 m였는지 구하시오.', v,
            '둘째 날 쓴 리본은 ${_s(x)} + ${_s(more)} = ${_s(second)}m예요. 처음 리본은 ${_s(x)} + ${_s(second)} + ${_s(z)} = ${_s(v)}m예요.',
            ['${_l(x)} + (${_l(x)} + ${_l(more)}) + ${_l(z)} = ${_l(v)}']);
      }
      return g5FracAddLv3(r, 0);
    case 5:
      for (var t = 0; t < 400; t++) {
        final w = _rm(r, _dB, 1, 3), x = _rm(r, _dB, 6, 9);
        if (w.$2 == x.$2) continue;
        final orig = _sub(x, w), v = _sub(orig, w);
        if (!_pos(v)) continue;
        return _f(r, '어떤 수에서 ${eulReul(_s(w))} 빼야 할 것을 잘못하여 더했더니 ${iGa(_s(x))} 되었다. 바르게 계산한 값을 구하시오.', v,
            '어떤 수는 ${_s(x)} − ${_s(w)} = ${yeyo(_s(orig))}. 바르게 계산하면 ${_s(orig)} − ${_s(w)} = ${yeyo(_s(v))}.',
            ['${_l(orig)} + ${_l(w)} = ${_l(x)}', '${_l(orig)} − ${_l(w)} = ${_l(v)}']);
      }
      return g5FracAddLv3(r, 0);
    case 6:
      for (var t = 0; t < 400; t++) {
        final a = _rp(r, _dA), b = _rp(r, _dA), c = _rp(r, _dA), d = _rp(r, _dA);
        final p = _add(a, b), q = _add(c, d);
        if (_cmp(p, q) == 0 || {a.$2, b.$2}.length < 2 || {c.$2, d.$2}.length < 2) continue;
        final (hi, lo, hs, ls) = _cmp(p, q) > 0 ? (p, q, '${_s(a)} + ${_s(b)}', '${_s(c)} + ${_s(d)}') : (q, p, '${_s(c)} + ${_s(d)}', '${_s(a)} + ${_s(b)}');
        final v = _sub(hi, lo);
        return _f(r, '㉠ ${_s(a)} + ${waGwa(_s(b))} ㉡ ${_s(c)} + ${_s(d)} 중에서 큰 값에서 작은 값을 뺀 차를 구하시오.', v,
            '$hs = ${_s(hi)}, $ls = ${yeyo(_s(lo))}. 차는 ${_s(hi)} − ${_s(lo)} = ${yeyo(_s(v))}.', ['${_l(hi)} − ${_l(lo)} = ${_l(v)}', '${_l(a)} + ${_l(b)} = ${_l(p)}', '${_l(c)} + ${_l(d)} = ${_l(q)}']);
      }
      return g5FracAddLv3(r, 0);
    case 7:
      for (var t = 0; t < 400; t++) {
        final a = rnd(r, 3, 12), b = rnd(r, 3, 15);
        if (a == b) continue;
        final s = _add((1, a), (1, b));
        return advNum('어떤 일을 형과 동생이 함께 하면 하루에 전체의 ${_s(s)}만큼 할 수 있다. 형이 혼자 하면 $a일 걸린다고 할 때, 동생이 혼자 하면 며칠 걸리는지 구하시오.', b,
            '형은 하루에 ${fr(1, a)}만큼 해요. 동생은 하루에 ${_s(s)} − ${fr(1, a)} = ${fr(1, b)}만큼 하니 혼자 하면 $b일 걸려요.', ['1 ÷ (${_l(s)} − 1/$a) = $b']);
      }
      return g5FracAddLv3(r, 0);
    case 8:
      for (var t = 0; t < 400; t++) {
        final x = _rm(r, _dB, 1, 2), y = _rp(r, _dB);
        if (x.$2 == y.$2 || _cmp(y, (1, 2)) >= 0) continue;
        final v = _sub(_mulInt(x, 3), _mulInt(y, 2));
        return _f(r, '길이가 ${_s(x)}m인 색 테이프 3장을 ${_s(y)}m씩 겹쳐서 한 줄로 이어 붙였다. 이어 붙인 색 테이프 전체의 길이는 몇 m인지 구하시오.', v,
            '3장을 이으면 겹친 곳은 2군데예요. ${_s(x)} + ${_s(x)} + ${_s(x)} − ${_s(y)} − ${_s(y)} = ${_s(v)}m예요.',
            ['${_l(x)} + ${_l(x)} + ${_l(x)} − ${_l(y)} − ${_l(y)} = ${_l(v)}']);
      }
      return g5FracAddLv3(r, 0);
    default:
      for (var t = 0; t < 400; t++) {
        final a = _rp(r, _dA), b = _rp(r, _dA), s = _rm(r, _dA, 1, 2);
        if ({a.$2, b.$2, s.$2}.length < 3) continue;
        final v = _sub(_sub(s, a), b);
        if (!_pos(v)) continue;
        return _f(r, '세 수 □, ${_s(a)}, ${_s(b)}의 합이 ${_s(s)}일 때, □ 안에 알맞은 수를 구하시오.', v,
            '□ = ${_s(s)} − ${_s(a)} − ${_s(b)} = ${yeyo(_s(v))}.', ['${_l(v)} + ${_l(a)} + ${_l(b)} = ${_l(s)}']);
      }
      return g5FracAddLv3(r, 0);
  }
}

List<(int, int, int, int)>? _unitTriples;

/// 1/a + 1/b + 1/c = 1/k (a < b < c ≤ 60, k ≥ 2).
List<(int, int, int, int)> _triples() => _unitTriples ??= [
      for (var a = 3; a <= 30; a++)
        for (var b = a + 1; b <= 45; b++)
          for (var c = b + 1; c <= 60; c++)
            if ((a * b * c) % (a * b + b * c + a * c) == 0 && (a * b * c) ~/ (a * b + b * c + a * c) >= 2)
              (a, b, c, (a * b * c) ~/ (a * b + b * c + a * c)),
    ];

/// Lv 4: 분모가 너무 커지는 문항(답 · 보기 60 초과, 문제 120 초과)은 다시 뽑는다.
ElemAdvancedItem g5FracAddLv4(Random r, int i) => _tidy(r, i, _lv4);

ElemAdvancedItem _lv4(Random r, int i) {
  switch (i % 10) {
    case 0:
    case 1:
      final maxMode = i % 10 == 0;
      for (var t = 0; t < 400; t++) {
        final cs = pickCards(r, 4, lo: 1, hi: 9);
        final exprs = <String>[];
        final vals = <_Q>[];
        for (final p in permsOf(cs)) {
          if (p[0] >= p[1] || p[2] >= p[3]) continue;
          final x = (p[0], p[1]), y = (p[2], p[3]);
          if (maxMode) {
            exprs.add('${p[0]}/${p[1]} + ${p[2]}/${p[3]}');
            vals.add(_add(x, y));
          } else {
            exprs.add('${p[0]}/${p[1]} − ${p[2]}/${p[3]}');
            final d = _sub(x, y);
            if (d.$1 == 0) {
              vals.clear();
              break;
            }
            if (_pos(d)) vals.add(d);
          }
        }
        if (vals.isEmpty) continue;
        vals.sort(_cmp);
        final best = maxMode ? vals.last : vals.first;
        if (vals.where((v) => _cmp(v, best) == 0).length > 1 && !maxMode) continue;
        return _f(
          r,
          maxMode
              ? '수 카드 ${eulReul(cs.join(', '))} 한 번씩 모두 써서 진분수 두 개를 만들어 더하려고 한다. 계산 결과가 가장 클 때의 값을 구하시오.'
              : '수 카드 ${eulReul(cs.join(', '))} 한 번씩 모두 써서 진분수 두 개를 만들어 큰 분수에서 작은 분수를 빼려고 한다. 계산 결과가 가장 작을 때의 값을 구하시오.',
          best,
          maxMode
              ? '합이 크려면 분모는 작게, 분자는 크게 해야 하지만 진분수여야 해요. 가능한 경우를 따져 보면 가장 큰 합은 ${yeyo(_s(best))}.'
              : '차가 작으려면 두 분수의 크기가 비슷해야 해요. 가능한 경우를 통분해 비교하면 가장 작은 차는 ${yeyo(_s(best))}.',
          ['${_l(best)} > 0'],
          bound: exprs,
          boundMax: maxMode,
        );
      }
      return g5FracAddLv4(r, 2);
    case 2:
      final n = rnd(r, 4, 9);
      final terms = [for (var k = 1; k <= n; k++) '1/${k * (k + 1)}'];
      return _f(r, '분모가 1 × 2, 2 × 3, 3 × 4, …처럼 커지는 단위분수의 합 ${terms.take(3).join(' + ')} + … + ${eulReul(terms.last)} 계산하시오.', (n, n + 1),
          '${fr(1, 2)} = 1 − ${fr(1, 2)}, ${fr(1, 6)} = ${fr(1, 2)} − ${fr(1, 3)}, ${fr(1, 12)} = ${fr(1, 3)} − ${fr(1, 4)}…처럼 쪼개면 가운데가 모두 지워져요. 1 − ${fr(1, n + 1)} = ${yeyo(fr(n, n + 1))}.',
          ['${terms.join(' + ')} = $n/${n + 1}']);
    case 3:
      final n = rnd(r, 3, 7);
      final terms = [for (var k = 1; k <= n; k++) '1/${(2 * k - 1) * (2 * k + 1)}'];
      return _f(r, '${terms.take(3).join(' + ')} + … + ${eulReul(terms.last)} 계산하시오.', (n, 2 * n + 1),
          '${fr(1, 3)} = (1 − ${fr(1, 3)}) ÷ 2, ${fr(1, 15)} = (${fr(1, 3)} − ${fr(1, 5)}) ÷ 2…처럼 쪼개면 가운데가 지워져요. (1 − ${fr(1, 2 * n + 1)}) ÷ 2 = ${yeyo(fr(n, 2 * n + 1))}.',
          ['${terms.join(' + ')} = $n/${2 * n + 1}']);
    case 4:
      final (a, b, c, k) = pick(r, _triples());
      return advNum('어떤 일을 하는 데 혼자서 ㉮는 $a일, ㉯는 $b일, ㉰는 $c일이 걸린다. 세 사람이 함께 하면 며칠 만에 끝낼 수 있는지 구하시오.', k,
          '하루에 ㉮는 ${fr(1, a)}, ㉯는 ${fr(1, b)}, ㉰는 ${fr(1, c)}만큼 해요. 합은 ${fr(1, a)} + ${fr(1, b)} + ${fr(1, c)} = ${fr(1, k)}이니 $k일 걸려요.',
          ['1 ÷ (1/$a + 1/$b + 1/$c) = $k']);
    case 5:
      for (var t = 0; t < 400; t++) {
        final a = rnd(r, 4, 15), x = rnd(r, 1, a - 1), b = rnd(r, 4, 24);
        final left = _q(a - x, a);
        if ((left.$1 * b) % left.$2 != 0) continue;
        final y = left.$1 * b ~/ left.$2;
        return advNum('어떤 일을 ㉮가 혼자 하면 $a일, ㉯가 혼자 하면 $b일 걸린다. 이 일을 ㉮가 혼자 $x일 동안 한 뒤 나머지를 ㉯가 혼자 끝냈다. ㉯가 일한 날은 며칠인지 구하시오.', y,
            '㉮가 $x일 동안 한 일은 ${_s(_q(x, a))}이니 남은 일은 ${yeyo(_s(left))}. ㉯는 하루에 ${fr(1, b)}만큼 하니 ${_s(left)} ÷ ${fr(1, b)} = $y일이에요.',
            ['(1 − $x/$a) ÷ 1/$b = $y']);
      }
      return g5FracAddLv4(r, 4);
    case 6:
      for (var t = 0; t < 400; t++) {
        final a = _rp(r, _dA), b = _rp(r, _dA), e = pick(r, const [6, 8, 10, 12, 15, 20]);
        final lo = _add(a, b);
        if (a.$2 == b.$2 || _cmp(lo, (2, 1)) >= 0) continue;
        final ks = [for (var k = 1; k < 2 * e; k++) if (k * lo.$2 > lo.$1 * e) k];
        if (ks.length < 2) continue;
        return advNum('${_s(a)} + ${_s(b)} < □/$e < 2일 때, □ 안에 들어갈 수 있는 자연수는 모두 몇 개인지 구하시오.', ks.length,
            '${_s(a)} + ${_s(b)} = ${_s(lo)}이고 2 = ${yeyo(fr(2 * e, e))}. 분모 ${euro(e)} 비교하면 □는 ${ks.first}부터 ${ks.last}까지 ${ks.length}개예요.',
            ['between($e, ${_l(a)} + ${_l(b)}, 2) = ${ks.length}']);
      }
      return g5FracAddLv4(r, 4);
    case 7:
      for (var t = 0; t < 400; t++) {
        final lo = _rp(r, _dA), hi = _rm(r, _dA, 0, 1);
        if (_cmp(lo, hi) >= 0 || lo.$2 == hi.$2) continue;
        final n = rnd(r, 3, 6), k = rnd(r, 1, n - 1);
        final step = _q((hi.$1 * lo.$2 - lo.$1 * hi.$2), hi.$2 * lo.$2 * n);
        final v = _add(lo, _q(step.$1 * k, step.$2));
        return _f(r, '수직선에서 ${waGwa(_s(lo))} ${_s(hi)} 사이를 $n등분했다. ${_s(lo)}에서 오른쪽으로 $k번째 눈금이 나타내는 수를 구하시오.', v,
            '두 수의 차는 ${_s(_sub(hi, lo))}이고 $n등분한 한 칸은 ${yeyo(_s(step))}. ${_s(lo)} + ${_s(step)} × $k = ${yeyo(_s(v))}.',
            ['${_l(lo)} + (${_l(hi)} − ${_l(lo)}) × $k ÷ $n = ${_l(v)}']);
      }
      return g5FracAddLv4(r, 4);
    case 8:
      final cs = pickCards(r, 3, lo: 1, hi: 9);
      _Q? mx, mn;
      for (final p in permsOf(cs)) {
        if (p[1] >= p[2]) continue;
        final v = _add((p[0], 1), (p[1], p[2]));
        if (mx == null || _cmp(v, mx) > 0) mx = v;
        if (mn == null || _cmp(v, mn) < 0) mn = v;
      }
      final v = _sub(mx!, mn!);
      return _f(r, '수 카드 ${eulReul(cs.join(', '))} 한 번씩 모두 써서 대분수를 만들려고 한다. 만들 수 있는 가장 큰 대분수와 가장 작은 대분수의 차를 구하시오.', v,
          '가장 큰 대분수는 자연수 부분이 가장 큰 ${_s(mx)}, 가장 작은 대분수는 자연수 부분이 가장 작은 ${yeyo(_s(mn))}. 차는 ${_s(mx)} − ${_s(mn)} = ${yeyo(_s(v))}.',
          ['${_l(mx)} − ${_l(mn)} = ${_l(v)}']);
    default:
      for (var t = 0; t < 400; t++) {
        final x = _rp(r, _dA), a = _rp(r, _dA), c = _rp(r, _dA), e = _rp(r, _dA);
        if ({x.$2, a.$2, c.$2, e.$2}.length < 3) continue;
        final s1 = _add(x, a), s2 = _sub(s1, c);
        if (!_pos(s2)) continue;
        final g = _add(s2, e);
        return _f(r, '어떤 수에 ${eulReul(_s(a))} 더하고 ${eulReul(_s(c))} 뺀 다음 ${eulReul(_s(e))} 더했더니 ${iGa(_s(g))} 되었다. 어떤 수를 구하시오.', x,
            '거꾸로 풀어요. ${_s(g)} − ${_s(e)} = ${_s(s2)}, ${_s(s2)} + ${_s(c)} = ${_s(s1)}, ${_s(s1)} − ${_s(a)} = ${yeyo(_s(x))}.',
            ['${_l(x)} + ${_l(a)} − ${_l(c)} + ${_l(e)} = ${_l(g)}']);
      }
      return g5FracAddLv4(r, 4);
  }
}

final ElemAdvancedLadder g5FracAddLadder = ElemAdvancedLadder(
  unitId: 'g5-fracadd',
  treeId: '초5-분덧-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '분모가 다른 세 분수 · 2단계 문장제',
      summary: '분모가 다른 세 분수의 덧셈 · 뺄셈을 하고, 두 단계로 푸는 실생활 문장제와 간단한 □ 역산을 풀어요.',
      typeTitles: const ['분모가 다른 세 분수 계산', '2단계 실생활 문장제', '□ 역산 · 잘못 계산한 식'],
      seconds: 60,
      gen: g5FracAddLv2,
      guideSource: g5FracAddGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '분수 빈칸 역산 · 합과 차 · 단위분수',
      summary: '분수 빈칸을 거꾸로 구하고, 합과 차로 두 분수를 찾고, 단위분수의 합과 일한 양 · 물통 문장제를 풀어요.',
      typeTitles: const ['분수 빈칸 역산', '합과 차 · 단위분수의 합', '일한 양 · 물통 · 이어 붙이기'],
      seconds: 90,
      gen: g5FracAddLv3,
      guideSource: g5FracAddGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '분수 카드 최대 · 최소 · 규칙 있는 합 · 다단계',
      summary: '분수 카드로 가장 큰 · 작은 값을 만들고, 규칙 있는 분수의 합을 쪼개어 계산하고, 세 사람이 함께 하는 일에 도전해요.',
      typeTitles: const ['분수 카드 최대 · 최소', '규칙 있는 분수의 합', '세 사람 일 · 다단계 역산'],
      seconds: 110,
      gen: g5FracAddLv4,
      guideSource: g5FracAddGuideLv4,
    ),
  ],
);
