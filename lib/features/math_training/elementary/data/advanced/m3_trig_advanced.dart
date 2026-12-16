/// 중3 「삼각비」(대단원 `m3-trig`, 저장 기준 `중3-삼각비-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 한 삼각비로 나머지 구하기, 특수각의 삼각비 계산, 특수각으로 변의 길이, 〈보기〉(특수각 · 증감 · 삼각비 사이 관계), 풀이 비교(사인에서 탄젠트).
/// - Lv 3 심화: 두 변과 끼인각으로 삼각형의 넓이(둔각 포함), 평행사변형의 넓이, 올려다본 각으로 높이, 〈보기〉(넓이 · 특수각의 곱), 풀이 비교(둔각인 삼각형의 넓이).
/// - Lv 4 최상위: 두 지점에서 올려다본 높이(같은 쪽 · 양쪽), 대각선으로 사각형의 넓이, 〈보기〉(대각선 넓이 · 여각 · 제곱의 합), 풀이 비교(사인에서 코사인).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_trig_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

const _triples = [(3, 4, 5), (5, 12, 13), (8, 15, 17), (7, 24, 25), (20, 21, 29), (9, 40, 41)];

/// 특수각의 삼각비 값.
Sd _tv(String f, int d) {
  final h = qn(1, 2);
  return switch ((f, d)) {
    ('sin', 30) || ('cos', 60) => Sd(h),
    ('sin', 45) || ('cos', 45) => Sd(qn(0), h, 2),
    ('sin', 60) || ('cos', 30) => Sd(qn(0), h, 3),
    ('tan', 30) => Sd(qn(0), qn(1, 3), 3),
    ('tan', 45) => Sd.i(1),
    ('tan', 60) => Sd.i(0, 1, 3),
    _ => throw ArgumentError('$f $d'),
  };
}

/// 넓이 공식에 쓰는 sin(예각) 값: 둔각이면 180° − θ.
Sd _sinA(int d) => _tv('sin', d > 90 ? 180 - d : d);

String _fr(int n, int d) => fr(n, d);

Sd _q(int n, int d) => Sd(qn(n, d));

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Rest(Random r) {
  final (p, q, c) = pick(r, _triples);
  final sw = r.nextBool(), a = sw ? q : p, b = sw ? p : q;
  final v = _q(b, c) + _q(a, b);
  return m3SdChoice(r, '0° < A < 90°이고 sin A = ${_fr(a, c)}일 때, cos A + tan A의 값은?', v, [_q(a, c) + _q(b, a), _q(b, c) + _q(b, a), _q(a, c) + _q(a, b)],
      trig('빗변이 $c이고 높이가 $a인 직각삼각형을 그리면 나머지 변은 √{${c * c} − ${a * a}} = ${m3Yo(b)}. cos A = ${_fr(b, c)}, tan A = ${m3Raseo(_fr(a, b))} 합은 ${m3Yo(m3Sd(v))}.', '삼각비 하나가 주어지면 직각삼각형을 그려 피타고라스 정리로 나머지 변을 구해요.', '삼각비는 각이 같으면 삼각형의 크기와 상관없이 같아서, 주어진 비대로 편한 직각삼각형을 그려도 돼요.', '구한 세 변이 피타고라스 정리를 만족하는지 확인해요.'));
}

ElemAdvancedItem _lv2Special(Random r) {
  const fs = ['sin', 'cos', 'tan'], ds = [30, 45, 60];
  late String txt;
  late Sd v;
  retry(() {
    try {
      final f1 = pick(r, fs), d1 = pick(r, ds), f2 = pick(r, fs), d2 = pick(r, ds), f3 = pick(r, fs), d3 = pick(r, ds), plus = r.nextBool();
      final a = _tv(f1, d1) * _tv(f2, d2), c = _tv(f3, d3);
      v = plus ? a + c : a - c;
      txt = '$f1 $d1° × $f2 $d2° ${plus ? '+' : '−'} $f3 $d3°';
      return true;
    } on ArgumentError {
      return false;
    }
  }, (bool ok) => ok);
  return m3Ans(r, '$txt의 값은?', v, [-v, v + _q(1, 2), v.scale(qn(2))],
      trig('특수각의 삼각비를 넣어 계산하면 ${m3Yo(m3Sd(v))}.', 'sin 30° = cos 60° = ½, sin 45° = cos 45° = {√{2}/2}, tan 30° = {√{3}/3}, tan 60° = √{3}이에요.'.replaceFirst('½', '{1/2}'), '한 변이 2인 정삼각형을 반으로 자르면 변이 1, √{3}, 2인 직각삼각형이, 직각이등변삼각형은 변이 1, 1, √{2}가 되어 특수각의 값이 나와요.'));
}

ElemAdvancedItem _lv2Side(Random r) {
  final d = pick(r, const [30, 45, 60]), c = rnd(r, 2, 8) * 2, ask = rnd(r, 0, 2);
  final ac = _tv('sin', d).scale(qn(c)), bc = _tv('cos', d).scale(qn(c));
  final v = switch (ask) { 0 => ac, 1 => bc, _ => (ac * bc).scale(qn(1, 2)) };
  final q = switch (ask) { 0 => 'AC의 길이는?', 1 => 'BC의 길이는?', _ => '△ABC의 넓이는?' };
  return m3Ans(r, '∠C = 90°인 직각삼각형 ABC에서 AB = $c, ∠B = $d°일 때, $q', v, [ac == v ? bc : ac, v.scale(qn(2)), v + Sd.i(1)].where((w) => !w.eq(v)).toList(),
      trig('AC = AB × sin B = ${m3Sd(ac)}, BC = AB × cos B = ${m3Raseo(m3Sd(bc))} ${switch (ask) { 0 => 'AC = ${m3Yo(m3Sd(v))}', 1 => 'BC = ${m3Yo(m3Sd(v))}', _ => '넓이는 {1/2} × AC × BC = ${m3Yo(m3Sd(v))}' }}.', '빗변과 ∠B를 알면 높이는 빗변 × sin B, 밑변은 빗변 × cos B예요.', 'sin B = (높이) ÷ (빗변), cos B = (밑변) ÷ (빗변)이라서 양변에 빗변을 곱하면 높이와 밑변이 나와요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt sum(bool t) {
    while (true) {
      try {
        final f1 = pick(r, const ['sin', 'cos', 'tan']), d1 = pick(r, const [30, 45, 60]), f2 = pick(r, const ['sin', 'cos']), d2 = pick(r, const [30, 45, 60]);
        final v = _tv(f1, d1) + _tv(f2, d2), w = t ? v : v + _q(1, 2);
        return (text: '$f1 $d1° + $f2 $d2° = ${m3Sd(w)}이다.', truth: t, why: '계산하면 ${m3Yo(m3Sd(v))}');
      } on ArgumentError {
        continue;
      }
    }
  }

  HapStmt mono(bool t) {
    final f = pick(r, const ['sin', 'cos', 'tan']), up = f != 'cos';
    final say = t ? up : !up;
    return (text: '0° < x < 90°에서 x의 크기가 커지면 $f x의 값은 ${say ? '커진다' : '작아진다'}.', truth: t, why: '$f x의 값은 x가 커질수록 ${up ? '커져요' : '작아져요'}');
  }

  HapStmt rel(bool t) {
    final (p, q, c) = pick(r, _triples);
    return (text: '0° < A < 90°이고 sin A = ${_fr(p, c)}일 때 tan A = ${t ? _fr(p, q) : _fr(q, p)}이다.', truth: t, why: '나머지 변이 ${m3Raseo(q)} tan A = ${m3Yo(_fr(p, q))}');
  }

  return m1Hap('삼각비에 대하여', m3Uniq(r, [sum, mono, rel]), '특수각의 값은 외워 두고, 삼각비 하나가 주어지면 직각삼각형을 그려요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final (p, q, c) = pick(r, _triples);
  final sw = r.nextBool(), a = sw ? q : p, b = sw ? p : q;
  final v = _fr(a, b), bad = _fr(b, a);
  return m3Compare(
      r,
      '0° < A < 90°이고 sin A = ${_fr(a, c)}일 때, tan A의 값은?',
      '빗변이 $c, 높이가 $a인 직각삼각형을 그리면 밑변은 $b이므로 tan A = $v이다. 따라서 답은 $v이다.',
      'cos A = ${_fr(b, c)}이고 tan A = sin A ÷ cos A = ${_fr(a, c)} ÷ ${_fr(b, c)}이다. 따라서 답은 $v이다.',
      '빗변이 $c, 높이가 $a인 직각삼각형을 그리면 밑변은 $b이므로 tan A = (밑변) ÷ (높이)이다. 따라서 답은 $bad이다.',
      v,
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(v)}.' : 'tan A는 (높이) ÷ (밑변)이라서 거꾸로 나누면 안 돼요. 바른 답은 ${m3Yo(v)}.', 'tan A는 높이 ÷ 밑변, sin A는 높이 ÷ 빗변, cos A는 밑변 ÷ 빗변이에요.', '삼각비는 각을 기준으로 변의 비를 정한 약속이라, 기준 각의 마주 보는 변과 이웃한 변을 먼저 정해야 헷갈리지 않아요.'));
}

ElemAdvancedItem m3TrigLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Rest(r),
      1 => _lv2Special(r),
      2 => _lv2Side(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Area(Random r) {
  final a = rnd(r, 2, 10), b = rnd(r, 2, 10), d = pick(r, const [30, 45, 60, 120, 135, 150]);
  final v = _sinA(d).scale(qn(a * b, 2));
  return m3Ans(r, 'AB = $a, AC = $b, ∠A = $d°인 △ABC의 넓이는?', v, [v.scale(qn(2)), (d > 90 ? _tv('cos', 180 - d) : _tv('cos', d)).scale(qn(a * b, 2))].where((w) => !w.eq(v)).toList(),
      trig('넓이는 {1/2} × $a × $b × sin ${d > 90 ? '(180° − $d°)' : '$d°'} = ${m3Yo(m3Sd(v))}.', '두 변과 끼인각을 알면 넓이는 {1/2}ab sin C, 끼인각이 둔각이면 sin(180° − C)를 써요.', '꼭짓점에서 수선을 내리면 높이 = b sin C라서 넓이는 {1/2}ab sin C이고, 둔각이면 바깥으로 내린 수선이라 180° − C의 사인을 써요.'));
}

ElemAdvancedItem _lv3Para(Random r) {
  final a = rnd(r, 2, 12), b = rnd(r, 2, 12), d = pick(r, const [30, 45, 60, 120, 135, 150]);
  final v = _sinA(d).scale(qn(a * b));
  return m3Ans(r, '이웃하는 두 변의 길이가 $a, $b이고 그 끼인각의 크기가 $d°인 평행사변형의 넓이는?', v, [v.scale(qn(1, 2)), v + Sd.i(a)].where((w) => !w.eq(v)).toList(),
      trig('평행사변형은 대각선으로 넓이가 같은 두 삼각형으로 나뉘어서 넓이는 $a × $b × sin ${d > 90 ? '(180° − $d°)' : '$d°'} = ${m3Yo(m3Sd(v))}.', '평행사변형의 넓이는 ab sin x, 삼각형의 2배예요.', '평행사변형은 대각선으로 합동인 삼각형 두 개로 나뉘니 넓이가 삼각형 {1/2}ab sin x의 두 배예요.'));
}

ElemAdvancedItem _lv3Tree(Random r) {
  final d = pick(r, const [30, 45, 60]), dist = rnd(r, 2, 10) * (d == 30 ? 3 : 1), h = pick(r, const [1, 2]);
  final v = Sd.i(h) + _tv('tan', d).scale(qn(dist));
  return m3Ans(r, '나무로부터 $dist m 떨어진 곳에서 나무의 꼭대기를 올려다본 각의 크기가 $d°이고 눈의 높이가 $h m일 때, 나무의 높이는 몇 m인가?', v, [_tv('tan', d).scale(qn(dist)), Sd.i(h) + _tv('sin', d).scale(qn(dist)), Sd.i(h) + _tv('cos', d).scale(qn(dist))].where((w) => !w.eq(v)).toList(),
      trig('눈높이 위의 부분은 $dist × tan $d° = ${m3Raseo(m3Sd(_tv('tan', d).scale(qn(dist))))} 나무의 높이는 ${m3Sd(_tv('tan', d).scale(qn(dist)))} + $h = ${m3Yo(m3Sd(v))}.', '올려다본 각은 수평선과 이루는 각이에요. 눈높이를 더하는 것을 잊지 말아요.', 'tan = (높이) ÷ (밑변)이라 높이 = 거리 × tan이고, 각을 눈높이에서 쟀으니 눈높이를 더해야 실제 높이예요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt area(bool t) {
    final a = rnd(r, 2, 8), b = rnd(r, 2, 8) * 2, d = pick(r, const [30, 150]), v = _q(a * b, 4);
    return (text: 'AB = $a, BC = $b, ∠B = $d°인 △ABC의 넓이는 ${m3Sd(t ? v : v.scale(qn(2)))}이다.', truth: t, why: '{1/2} × $a × $b × sin 30° = ${m3Yo(m3Sd(v))}');
  }

  HapStmt para(bool t) {
    final a = rnd(r, 2, 9), b = rnd(r, 2, 9), d = pick(r, const [45, 60, 120, 135]);
    final v = _sinA(d).scale(qn(a * b)), w = t ? v : v.scale(qn(1, 2));
    return (text: '이웃하는 두 변의 길이가 $a, $b이고 끼인각의 크기가 $d°인 평행사변형의 넓이는 ${m3Sd(w)}이다.', truth: t, why: '$a × $b × sin ${d > 90 ? 180 - d : d}° = ${m3Yo(m3Sd(v))}');
  }

  HapStmt prod(bool t) {
    final d1 = pick(r, const [30, 45, 60]), d2 = pick(r, const [30, 45, 60]);
    final v = _tv('tan', d1) * _tv('tan', d2), w = t ? v : v + Sd.i(1);
    return (text: 'tan $d1° × tan $d2° = ${m3Sd(w)}이다.', truth: t, why: '계산하면 ${m3Yo(m3Sd(v))}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [area, para, prod]), '넓이는 두 변과 끼인각의 sin으로 구하고, 둔각이면 180°에서 뺀 각을 써요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final a = rnd(r, 2, 10), b = rnd(r, 2, 10), d = pick(r, const [120, 150]);
  final v = _sinA(d).scale(qn(a * b, 2)), bad = _tv('cos', 180 - d).scale(qn(a * b, 2));
  return m3Compare(
      r,
      'AB = $a, BC = $b, ∠B = $d°인 △ABC의 넓이는?',
      '넓이는 {1/2} × $a × $b × sin(180° − $d°)이고 sin ${180 - d}° = ${m3Sd(_sinA(d))}이므로 ${m3Sd(v)}이다. 따라서 답은 ${m3Sd(v)}이다.',
      'A에서 직선 BC에 내린 수선의 길이는 $a × sin ${180 - d}° = ${m3Sd(_sinA(d).scale(qn(a)))}이고 밑변이 BC = $b이므로 넓이는 ${m3Sd(v)}이다. 따라서 답은 ${m3Sd(v)}이다.',
      '넓이는 {1/2} × $a × $b × cos ${180 - d}°이므로 ${m3Sd(bad)}이다. 따라서 답은 ${m3Sd(bad)}이다.',
      m3Sd(v),
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(m3Sd(v))}.' : '삼각형의 넓이에는 끼인각의 sin을 써야 해요. 바른 답은 ${m3Yo(m3Sd(v))}.', '끼인각이 둔각이면 {1/2}ab sin(180° − B)예요.', '둔각에서는 수선이 삼각형 바깥에 생겨서 높이를 만드는 각이 180° − B가 돼요.'));
}

ElemAdvancedItem m3TrigLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Area(r),
      1 => _lv3Para(r),
      2 => _lv3Tree(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4SameSide(Random r) {
  final d = rnd(r, 2, 15) * 2, v = Sd(qn(0), qn(d, 2), 3);
  return m3SdChoice(r, '탑의 아래끝 H와 같은 직선 위에 있는 두 지점 A, B에서 탑의 꼭대기 P를 올려다본 각의 크기가 각각 30°, 60°이다. A, B, H가 이 순서로 놓여 있고 AB = $d m일 때, 탑의 높이는 몇 m인가?', v, [Sd.i(0, d, 3), Sd.i(d), Sd(qn(0), qn(d, 3), 3)],
      trig('∠APB = 60° − 30° = 30°라서 △ABP는 AB = BP인 이등변삼각형이에요. BP = ${m3Raseo(d)} 높이는 $d × sin 60° = ${m3Yo(m3Sd(v))}.', '바깥각을 이용하면 이등변삼각형이 보여요. 높이를 h로 놓고 tan으로 식을 세워도 돼요.', '삼각형의 외각은 이웃하지 않는 두 내각의 합이라 ∠APB가 바로 나오고, 두 각이 같으면 이등변삼각형이 되어 길이를 옮길 수 있어요.'));
}

ElemAdvancedItem _lv4Between(Random r) {
  final d = rnd(r, 2, 12) * 2, v = Sd(qn(3 * d, 2), qn(-d, 2), 3);
  return m3SdChoice(r, '두 지점 A, B 사이에 탑의 아래끝 H가 있다. A, B에서 탑의 꼭대기를 올려다본 각의 크기가 각각 45°, 60°이고 AB = $d m일 때, 탑의 높이는 몇 m인가?', v, [Sd(qn(d, 2)), Sd(qn(3 * d, 2), qn(d, 2), 3), Sd(qn(0), qn(d, 3), 3)],
      trig('높이를 h라 하면 AH = h, BH = h ÷ tan 60° = {h/√{3}}이에요. h + {h/√{3}} = ${m3Raseo(d)} h = ${m3Yo(m3Sd(v))}.'.replaceAll('{h/√{3}}', '{√{3}h/3}'), '탑의 높이를 h로 놓고 두 밑변의 합이 AB가 되게 식을 세워요.', '높이 h를 공통으로 두면 각 지점까지의 밑변을 h ÷ tan으로 쓸 수 있고, 두 밑변의 합이 주어진 거리라서 일차방정식이 돼요.'));
}

ElemAdvancedItem _lv4Quad(Random r) {
  final p = rnd(r, 3, 12), q = rnd(r, 3, 12), d = pick(r, const [30, 45, 60]);
  final v = _tv('sin', d).scale(qn(p * q, 2));
  return m3Ans(r, '두 대각선의 길이가 $p, $q이고 두 대각선이 이루는 예각의 크기가 $d°인 사각형의 넓이는?', v, [v.scale(qn(2)), _tv('cos', d).scale(qn(p * q, 2))].where((w) => !w.eq(v)).toList(),
      trig('사각형의 넓이는 {1/2} × $p × $q × sin $d° = ${m3Yo(m3Sd(v))}.', '대각선을 둘러싸는 평행사변형을 그리면 넓이는 그 절반, {1/2}pq sin x예요.', '대각선 끝을 지나 다른 대각선에 평행한 선을 그으면 넓이가 두 배인 평행사변형이 생겨서 사각형의 넓이는 {1/2}pq sin x예요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt diag(bool t) {
    final p = rnd(r, 2, 10), q = rnd(r, 2, 10), v = _q(p * q, 4);
    return (text: '두 대각선의 길이가 $p, $q이고 두 대각선이 이루는 예각의 크기가 30°인 사각형의 넓이는 ${m3Sd(t ? v : v.scale(qn(2)))}이다.', truth: t, why: '{1/2} × $p × $q × sin 30° = ${m3Yo(m3Sd(v))}');
  }

  HapStmt comp(bool t) {
    final a = pick(r, const [30, 60]);
    return (text: '∠C = 90°, ∠A = $a°인 직각삼각형 ABC에서 sin A = ${t ? 'cos' : 'sin'} B이다.', truth: t, why: '∠B = ${90 - a}°라서 sin A = cos B, sin A ≠ sin B예요');
  }

  HapStmt sq(bool t) {
    final a = pick(r, const [30, 60]);
    return (text: '(sin $a°)² + (cos ${t ? a : 90 - a}°)² = 1이다.', truth: t, why: t ? '직각삼각형에서 항상 (sin A)² + (cos A)² = 1이에요' : 'cos ${90 - a}° = sin $a°라서 값은 ${m3Yo(m3Sd(_tv('sin', a) * _tv('sin', a) + _tv('sin', a) * _tv('sin', a)))}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [diag, comp, sq]), '여각 관계 sin A = cos(90° − A)와 (sin A)² + (cos A)² = 1을 떠올려요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (a, c) = pick(r, const [(1, 3), (2, 3), (1, 4), (3, 4), (2, 5), (1, 5), (3, 7), (4, 7)]);
  final v = Sd(qn(0), qn(1, c), c * c - a * a), bad = _q(c - a, c);
  return m3Compare(
      r,
      '0° < A < 90°이고 sin A = ${_fr(a, c)}일 때, cos A의 값은?',
      '빗변이 $c, 높이가 $a인 직각삼각형을 그리면 밑변은 √{${c * c} − ${a * a}} = ${m3Sd(Sd(qn(0), qn(1), c * c - a * a))}이므로 cos A = ${m3Sd(v)}이다. 따라서 답은 ${m3Sd(v)}이다.',
      '(sin A)² + (cos A)² = 1이므로 (cos A)² = 1 − ${_fr(a * a, c * c)} = ${_fr(c * c - a * a, c * c)}이고 cos A > 0이다. 따라서 답은 ${m3Sd(v)}이다.',
      'cos A = 1 − sin A이므로 1 − ${_fr(a, c)}를 계산한다. 따라서 답은 ${m3Sd(bad)}이다.'.replaceFirst('${_fr(a, c)}를', m3Eul(_fr(a, c))),
      m3Sd(v),
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(m3Sd(v))}.' : 'sin A + cos A = 1이 아니라 (sin A)² + (cos A)² = 1이에요. 바른 답은 ${m3Yo(m3Sd(v))}.', '삼각비 사이의 관계는 제곱의 합이 1이에요.', '빗변을 1로 두면 높이가 sin A, 밑변이 cos A라서 피타고라스 정리가 곧 (sin A)² + (cos A)² = 1이에요.'));
}

ElemAdvancedItem m3TrigLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4SameSide(r),
      1 => _lv4Between(r),
      2 => _lv4Quad(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m3TrigLadder = ElemAdvancedLadder(
  unitId: 'm3-trig',
  treeId: '중3-삼각비-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '삼각비의 값 · 특수각',
      summary: '삼각비 하나로 나머지를 구하고, 30° · 45° · 60°의 삼각비로 식의 값과 변의 길이를 구해요.',
      typeTitles: const ['한 삼각비로 나머지 구하기', '특수각의 삼각비 계산', '특수각으로 변의 길이', '〈보기〉 특수각 · 증감 · 관계', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m3TrigLv2,
      guideSource: m3TrigGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '넓이와 높이',
      summary: '두 변과 끼인각으로 삼각형 · 평행사변형의 넓이를 구하고, 올려다본 각으로 높이를 구해요.',
      typeTitles: const ['두 변과 끼인각으로 삼각형의 넓이', '평행사변형의 넓이', '올려다본 각으로 높이', '〈보기〉 넓이 · 특수각의 곱', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m3TrigLv3,
      guideSource: m3TrigGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '두 지점에서의 높이 · 사각형의 넓이',
      summary: '두 지점에서 올려다본 각으로 높이를 구하고, 대각선과 끼인각으로 사각형의 넓이를 구해요.',
      typeTitles: const ['두 지점에서 올려다본 높이', '탑을 사이에 둔 두 지점', '대각선으로 사각형의 넓이', '〈보기〉 대각선 넓이 · 여각 · 제곱의 합', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m3TrigLv4,
      guideSource: m3TrigGuideLv4,
    ),
  ],
);
