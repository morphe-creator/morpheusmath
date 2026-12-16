/// 중3 「이차함수와 이차방정식의 관계」(대단원 `m3-quadrel`, 저장 기준 `중3-이차관계-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 두 x절편 사이의 거리, x축과 만나지 않을 조건, 포물선과 직선의 교점, 〈보기〉(교점의 개수 · x절편 · 직선 y = k), 풀이 비교(등호를 넣는 실수).
/// - Lv 3 심화: 직선이 포물선에 접할 조건, 허수의 계산, x축에 접할 조건, 〈보기〉(접선 · 허수 · 허근), 풀이 비교(직선과의 교점을 x축과 혼동).
/// - Lv 4 최상위: 포물선과 직선이 만드는 삼각형, 만나지 않을 조건의 최댓값, 허근을 대입해 계수 구하기, 〈보기〉(교점 · 켤레근 · 직선 y = k), 풀이 비교(만날 조건의 등호).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_quadrel_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

ElemAdvancedItem _int(Random r, String prompt, int v, String exp) =>
    v >= 0 ? m1Num(prompt, v, exp) : m1IntChoice(r, prompt, v, [-v, v * 2, v - 10], exp);

int _nz(Random r, int lo, int hi) => retry(() => rnd(r, lo, hi), (int v) => v != 0);

/// 복소수 글: 3 + 2i, −1 − i, 2i, 5.
String _cx(int p, int q) {
  if (q == 0) return mn(p);
  final qi = q.abs() == 1 ? 'i' : '${q.abs()}i';
  if (p == 0) return q < 0 ? '−$qi' : qi;
  return '${mn(p)} ${q < 0 ? '−' : '+'} $qi';
}

/// y = mx + n 글.
String _line(int m, int n) => 'y = ${poly([(m, 'x'), (n, '')])}';

/// 일차식의 상수항 붙이기: «+ 3» / «− 3» / 0이면 빈 글.
String _c(int v) => v == 0 ? '' : ' ${v > 0 ? '+' : '−'} ${v.abs()}';

/// k의 일차식 글: 3k − 4.
String _kexp(int a, int b) => poly([(a, 'k'), (b, '')]);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Dist(Random r) {
  final m = _nz(r, -5, 5), d = rnd(r, 1, 6), k = m * m - d * d;
  return _int(r, '이차함수 y = x² ${m > 0 ? '−' : '+'} ${2 * m.abs()}x + k의 그래프가 x축과 만나는 두 점 사이의 거리가 ${2 * d}일 때, 상수 k의 값은?', k,
      trig('축이 x = ${m3Raseo(mn(m))} 두 점은 x = ${mn(m - d)}, ${m3Yo(mn(m + d))}. y = ${m3Lin(-(m - d))}${m3Lin(-(m + d))} = ${m3Quad(1, -2 * m, k)}라서 k = ${m3Yo(mn(k))}.'.replaceFirst('${m3Quad(1, -2 * m, k)}라서', m3Raseo(m3Quad(1, -2 * m, k))), '두 x절편은 축에 대하여 대칭이라서 축에서 각각 거리의 절반만큼 떨어져 있어요.', '포물선은 축에 대하여 대칭이라 두 x절편이 축에서 같은 거리에 있고, 그래서 두 절편 사이 거리의 절반씩 떨어져 있어요.'));
}

ElemAdvancedItem _lv2NoMeet(Random r) {
  final b = _nz(r, -6, 6), v = b * b + 1;
  return m1Num('이차함수 y = x² ${b > 0 ? '+' : '−'} ${2 * b.abs()}x + k의 그래프가 x축과 만나지 않도록 하는 정수 k의 최솟값은?', v,
      trig('x축과 만나지 않으려면 b² − 4ac < 0이어야 해요. ${4 * b * b} − 4k < 0에서 k > ${m3Raseo(b * b)} 정수 k의 최솟값은 ${m3Yo(v)}.', 'x축과의 교점의 개수는 판별식의 부호로 정해져요.', 'x축과의 교점은 y = 0인 이차방정식의 근이라서 근의 개수를 정하는 b² − 4ac의 부호가 교점의 개수를 정해요.'));
}

ElemAdvancedItem _lv2Line(Random r) {
  final (r1, r2) = retry(() => (rnd(r, -5, 4), rnd(r, -4, 5)), ((int, int) v) => v.$1 < v.$2);
  final m = _nz(r, -4, 4), n = rnd(r, -6, 6), b = m - (r1 + r2), c = n + r1 * r2;
  final v = m * (r1 + r2) + 2 * n;
  return _int(r, '이차함수 y = ${m3Quad(1, b, c)}의 그래프와 직선 ${_line(m, n)}의 두 교점의 y좌표의 합은?', v,
      trig('${m3Quad(1, b, c)} = ${poly([(m, 'x'), (n, '')])}에서 ${m3Quad(1, b - m, c - n)} = 0, ${m3Lin(-r1)}${m3Lin(-r2)} = 0이라서 x = ${mn(r1)}, ${m3Yo(mn(r2))}. y좌표는 ${mn(m * r1 + n)}, ${m3Raseo(mn(m * r2 + n))} 합은 ${m3Yo(mn(v))}.', '교점의 x좌표는 두 식을 같게 놓은 이차방정식의 해예요.', '교점에서는 두 그래프의 높이가 같아서 두 식을 같게 놓은 방정식의 해가 교점의 x좌표예요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt cnt(bool t) {
    final (b, c) = retry(() => (rnd(r, -7, 7), rnd(r, -8, 8)), ((int, int) v) => (v.$1 * v.$1 - 4 * v.$2 > 0) == t);
    final d = b * b - 4 * c;
    return (text: '이차함수 y = ${m3Quad(1, b, c)}의 그래프는 x축과 서로 다른 두 점에서 만난다.', truth: t, why: 'b² − 4ac = ${m3Raseo(mn(d))} ${d > 0 ? '두 점에서 만나요' : d == 0 ? '한 점에서 만나요' : '만나지 않아요'}');
  }

  HapStmt xint(bool t) {
    final (p, q) = retry(() => (_nz(r, -6, 6), _nz(r, -6, 6)), ((int, int) v) => v.$1 < v.$2 && v.$1 + v.$2 != 0);
    final s = t ? '${mn(p)}, ${mn(q)}' : '${mn(-q)}, ${mn(-p)}';
    return (text: '이차함수 y = ${m3Quad(1, -(p + q), p * q)}의 그래프가 x축과 만나는 점의 x좌표는 $s이다.', truth: t, why: 'y = ${m3Lin(-p)}${m3Lin(-q)}라서 x = ${mn(p)}, ${m3Yo(mn(q))}'.replaceFirst('${m3Lin(-q)}라서', m3Raseo(m3Lin(-q))));
  }

  HapStmt yk(bool t) {
    final p = rnd(r, -4, 4), q = rnd(r, -6, 6), k = t ? q - rnd(r, 1, 4) : q + rnd(r, 0, 4);
    return (text: '이차함수 y = ${m3Lin(-p)}²${_c(q)}의 그래프와 직선 ${m3Eun('y = ${mn(k)}')} 만나지 않는다.', truth: t, why: '꼭짓점의 y좌표가 ${mn(q)}이고 아래로 볼록해서 ${m3Wa('y = ${mn(k)}')} ${k < q ? '만나지 않아요' : '만나요'}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [cnt, xint, yk]), '교점의 개수는 판별식, 교점의 x좌표는 방정식의 해예요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final b = rnd(r, 2, 4), v = b * b - 1, bad = b * b;
  return m3Compare(
      r,
      '이차함수 y = x² − ${2 * b}x + k의 그래프가 x축과 서로 다른 두 점에서 만나도록 하는 자연수 k의 개수는?',
      '${4 * b * b} − 4k > 0에서 k < ${m3Raseo(b * b)} 자연수 k는 1, 2, …, ${b * b - 1}의 $v개다. 따라서 답은 $v이다.',
      'y = (x − $b)² + k − ${b * b}에서 꼭짓점의 y좌표가 음수여야 하므로 k < ${b * b}이다. 따라서 답은 $v이다.',
      '${4 * b * b} − 4k ≥ 0에서 k ≤ ${m3Raseo(b * b)} 자연수 k는 $bad개다. 따라서 답은 $bad이다.',
      '$v',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(v)}.' : '서로 다른 두 점이면 판별식이 0보다 커야 해요. 등호를 넣으면 접하는 경우까지 세요. 바른 답은 ${m3Yo(v)}.', '서로 다른 두 점은 D > 0, 접하면 D = 0, 만나지 않으면 D < 0이에요.', '근의 공식에서 √{D} 부분이 양수면 두 근, 0이면 한 근, 음수면 실근이 없어서 교점의 개수도 그렇게 정해져요.'));
}

ElemAdvancedItem m3QuadrelLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Dist(r),
      1 => _lv2NoMeet(r),
      2 => _lv2Line(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Tangent(Random r) {
  final b = rnd(r, -6, 6), m = retry(() => _nz(r, -6, 6), (int v) => (b - v) % 2 == 0), c = rnd(r, -6, 6), e = (b - m) ~/ 2;
  final n = c - e * e, cn = c == 0 ? '−n' : '${mn(c)} − n';
  return _int(r, '직선 y = ${poly([(m, 'x')])} + n이 이차함수 y = ${m3Quad(1, b, c)}의 그래프에 접할 때, 상수 n의 값은?', n,
      trig('두 식을 같게 놓으면 ${m3Quad(1, b - m, 0)} + ($cn) = 0이고, 이 방정식이 중근을 가져야 해요. 좌변이 완전제곱식이 되려면 $cn = ${m3Raseo(e * e)} n = ${m3Yo(mn(n))}.', '직선이 포물선에 접하면 두 식을 같게 놓은 이차방정식이 중근을 가져요.', '접하면 교점이 하나뿐이라 두 식을 같게 놓은 이차방정식의 근도 하나, 곧 중근이에요.'));
}

ElemAdvancedItem _lv3Imag(Random r) {
  if (r.nextBool()) {
    final a = _nz(r, -4, 4), b = _nz(r, -4, 4), c = _nz(r, -4, 4), d = _nz(r, -4, 4);
    final p = a * c - b * d, q = a * d + b * c, v = p + q;
    return _int(r, 'i² = −1일 때, (${_cx(a, b)})(${_cx(c, d)}) = p + qi를 만족하는 실수 p, q에 대하여 p + q의 값은?', v,
        trig('전개하면 ${a * c} ${a * d < 0 ? '−' : '+'} ${(a * d).abs()}i ${b * c < 0 ? '−' : '+'} ${(b * c).abs()}i ${b * d < 0 ? '−' : '+'} ${(b * d).abs()}i²이에요. i² = −1을 쓰면 ${m3Raseo(_cx(p, q))} p + q = ${m3Yo(mn(v))}.'.replaceFirst('전개하면 ${a * c} ', '전개하면 ${mn(a * c)} '), 'i²이 나오면 −1로 바꾸고, 실수 부분과 i가 붙은 부분을 따로 모아요.', 'i는 제곱하면 −1이 되도록 약속한 수라서 i²을 −1로 바꾸고, 나머지는 문자처럼 동류항끼리 모아요.'));
  }
  final p = _nz(r, -5, 5), q = rnd(r, 1, 4), b = -2 * p, c = p * p + q * q;
  String sol(int pp, int qq) => pp == 0 ? 'x = ±${qq == 1 ? '' : qq}i' : 'x = ${mn(pp)} ± ${qq == 1 ? '' : qq}i';
  final ans = sol(p, q);
  return m1Choice(r, 'i² = −1일 때, 이차방정식 ${m3Quad(1, b, c)} = 0의 해는?', ans, [sol(-p, q), sol(p, q + 1), sol(2 * p, q), sol(-p, q + 1)].where((w) => w != ans),
      trig('${m3Lin(-p)}² = −${m3Raseo(q * q)} x ${p > 0 ? '−' : '+'} ${p.abs()} = ±${q == 1 ? '' : q}i예요. 답은 ${m3Yo(ans)}.', '완전제곱식으로 고친 뒤, 음수의 제곱근은 i를 써서 나타내요.', '음수의 제곱근은 실수에 없어서 √{−k} = √{k}i로 약속하면 완전제곱식에서 근을 끝까지 구할 수 있어요.'));
}

ElemAdvancedItem _lv3Touch(Random r) {
  final (k1, k2) = retry(() => (_nz(r, -6, 6), _nz(r, -6, 6)), ((int, int) v) => v.$1 < v.$2 && v.$1 + v.$2 != 0);
  final al = k1 + k2, be = -k1 * k2, v = k1 + k2;
  return _int(r, '이차함수 y = x² − 2kx ${al > 0 ? '+' : '−'} ${_kexp(al.abs(), al > 0 ? be : -be)}의 그래프가 x축에 접하도록 하는 모든 상수 k의 값의 합은?', v,
      trig('x축에 접하려면 (2k)² − 4(${_kexp(al, be)}) = 0이라서 ${m3Quad(1, -al, -be, 'k')} = 0이에요. ${m3Lin(-k1, 'k')}${m3Lin(-k2, 'k')} = 0에서 k = ${mn(k1)}, ${m3Raseo(mn(k2))} 합은 ${m3Yo(mn(v))}.', 'x축에 접한다 ⇔ 판별식이 0이에요. k에 대한 이차방정식이 돼요.', 'x축에 접하면 y = 0인 이차방정식이 중근을 가져야 해서 판별식을 0으로 놓으면 k에 대한 방정식이 돼요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt tan(bool t) {
    final b = rnd(r, -5, 5), m = retry(() => _nz(r, -5, 5), (int v) => (b - v) % 2 == 0), c = rnd(r, -5, 5), e = (b - m) ~/ 2;
    final n = c - e * e + (t ? 0 : _nz(r, -2, 2));
    return (text: '${m3Eun('직선 ${_line(m, n)}')} 이차함수 y = ${m3Quad(1, b, c)}의 그래프에 접한다.', truth: t, why: '두 식을 같게 놓은 이차방정식의 판별식이 ${t ? '0이라서 접해요' : '0이 아니라서 접하지 않아요'}');
  }

  HapStmt sq(bool t) {
    final a = _nz(r, -4, 4), p = a * a - 1, q = 2 * a;
    return (text: '(${_cx(a, 1)})² = ${t ? _cx(p, q) : _cx(a * a + 1, q)}이다.', truth: t, why: '${a * a} ${a < 0 ? '−' : '+'} ${(2 * a).abs()}i + i² = ${m3Yo(_cx(p, q))}'.replaceFirst('${a * a} ${a < 0 ? '−' : '+'} 2i', '${a * a} ${a < 0 ? '−' : '+'} 2i'));
  }

  HapStmt imag(bool t) {
    final (b, c) = retry(() => (rnd(r, -6, 6), rnd(r, -6, 9)), ((int, int) v) => (v.$1 * v.$1 - 4 * v.$2 < 0) == t && v.$1 * v.$1 - 4 * v.$2 != 0);
    final d = b * b - 4 * c;
    return (text: '이차방정식 ${m3Quad(1, b, c)} = 0은 서로 다른 두 허근을 갖는다.', truth: t, why: 'b² − 4ac = ${m3Raseo(mn(d))} ${d < 0 ? '허근을 가져요' : '실근을 가져요'}');
  }

  return m1Hap('i² = −1일 때, 다음에 대하여', m3Uniq(r, [tan, sq, imag]), '접하면 판별식이 0, 판별식이 음수면 허근이에요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final (b, c, m, n) = retry(() => (rnd(r, -6, 6), rnd(r, -6, 6), _nz(r, -4, 4), rnd(r, -6, 6)), ((int, int, int, int) v) {
    final d1 = (v.$1 - v.$3) * (v.$1 - v.$3) - 4 * (v.$2 - v.$4), d2 = v.$1 * v.$1 - 4 * v.$2;
    return d1.sign != d2.sign;
  });
  int cnt(int d) => d > 0 ? 2 : (d == 0 ? 1 : 0);
  final d = (b - m) * (b - m) - 4 * (c - n), d0 = b * b - 4 * c, v = cnt(d), bad = cnt(d0);
  return m3Compare(
      r,
      '이차함수 y = ${m3Quad(1, b, c)}의 그래프와 직선 ${_line(m, n)}의 교점의 개수는?',
      '두 식을 같게 놓으면 ${m3Quad(1, b - m, c - n)} = 0이고 판별식은 ${mn(d)}이다. 따라서 답은 $v이다.',
      '${m3Quad(1, b - m, c - n)} = 0에서 b² − 4ac를 계산하면 ${mn(d)}이므로 교점은 $v개다. 따라서 답은 $v이다.',
      '${m3Quad(1, b, c)} = 0의 판별식은 ${mn(d0)}이다. 따라서 답은 $bad이다.',
      '$v',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(v)}.' : '직선과의 교점은 두 식을 같게 놓은 방정식으로 따져야 해요. 그대로 쓰면 x축과의 교점을 센 거예요. 바른 답은 ${m3Yo(v)}.', '「직선과의 교점」은 (이차식) = (일차식)을 정리한 방정식의 판별식으로 따져요.', '포물선과 직선의 교점은 두 식을 같게 놓은 이차방정식의 근이라, 그 방정식의 판별식으로 교점의 개수를 따질 수 있어요.'));
}

ElemAdvancedItem m3QuadrelLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Tangent(r),
      1 => _lv3Imag(r),
      2 => _lv3Touch(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Area(Random r) {
  final (r1, r2) = retry(() => (rnd(r, -6, -1), rnd(r, 1, 6)), ((int, int) v) => (-v.$1 * v.$2) * (v.$2 - v.$1) % 2 == 0);
  final m = r1 + r2, n = -r1 * r2, s = n * (r2 - r1) ~/ 2;
  return m1Num('이차함수 y = x²의 그래프와 직선 ${_line(m, n)}의 두 교점을 A, B, 원점을 O라 할 때, △OAB의 넓이는?', s,
      trig('x² = ${poly([(m, 'x'), (n, '')])}에서 ${m3Lin(-r1)}${m3Lin(-r2)} = 0이라서 x = ${mn(r1)}, ${m3Yo(r2)}. 직선이 y축과 만나는 ${m3Eul('점 (0, $n)')} 기준으로 나누면 넓이는 ½ × $n × ($r2 − (${mn(r1)})) = ${m3Yo(s)}.', '△OAB를 y축으로 잘라 두 삼각형으로 나누면 밑변은 y절편, 높이는 두 x좌표의 차예요.', 'y축으로 자르면 두 삼각형이 y축 위의 같은 밑변을 함께 쓰고, 높이는 각 교점의 x좌표의 절댓값이라 합치면 두 x좌표의 차가 돼요.'));
}

ElemAdvancedItem _lv4NoMeetMax(Random r) {
  final b = rnd(r, -6, 6), m = retry(() => rnd(r, -5, 5), (int v) => (b - v) % 2 == 0 && v != b), c = rnd(r, -6, 8), e = (b - m) ~/ 2, v = c - e * e - 1;
  final ln = m == 0 ? 'y = k' : 'y = ${poly([(m, 'x')])} + k', ck = c == 0 ? '−k' : '${mn(c)} − k';
  return _int(r, '이차함수 y = ${m3Quad(1, b, c)}의 그래프와 직선 ${m3I(ln)} 만나지 않도록 하는 정수 k의 최댓값은?', v,
      trig('두 식을 같게 놓으면 ${m3Quad(1, b - m, 0)} + ($ck) = 0이에요. 판별식이 음수여야 해서 ${(b - m) * (b - m)} − 4($ck) < 0, k < ${m3Raseo(mn(c - e * e))} 정수 k의 최댓값은 ${m3Yo(mn(v))}.', '만나지 않는다 ⇔ 두 식을 같게 놓은 방정식의 판별식이 음수예요.', '만나지 않으면 두 식을 같게 놓은 방정식의 실근이 없어야 해서 판별식이 음수예요.'));
}

ElemAdvancedItem _lv4Conj(Random r) {
  final p = _nz(r, -5, 5), q = rnd(r, 1, 5), a = -2 * p, b = p * p + q * q, v = a + b;
  final z = _cx(p, q), z2 = _cx(p * p - q * q, 2 * p * q);
  return _int(r, 'i² = −1일 때, 이차방정식 x² + ax + b = 0의 한 근이 ${m3Myeon(z)}, 실수 a, b에 대하여 a + b의 값은?', v,
      trig('($z)² = ${m3Raseo(z2)} ${m3Eul('x = $z')} 넣으면 ($z2) + a($z) + b = 0이에요. i가 붙은 부분에서 ${mn(2 * p * q)} + ${q == 1 ? '' : q}a = 0이라서 a = ${m3Yo(mn(a))}. 실수 부분에서 ${mn(p * p - q * q)} + ${pn(a)} × ${pn(p)} + b = 0이라서 b = ${m3Yo(b)}. a + b = ${m3Yo(mn(v))}.', '허근을 대입한 뒤 실수 부분과 i가 붙은 부분이 각각 0이 되게 해요.', 'p + qi = 0에서 q가 0이 아니면 i가 실수로 나타나 모순이라서, 실수 부분과 i가 붙은 부분이 모두 0이어야 해요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt meet(bool t) {
    final (m, n) = retry(() => (_nz(r, -5, 5), rnd(r, -6, 6)), ((int, int) v) => (v.$1 * v.$1 + 4 * v.$2 > 0) == t && v.$1 * v.$1 + 4 * v.$2 != 0);
    final d = m * m + 4 * n;
    return (text: '이차함수 y = x²의 그래프와 직선 ${m3Eun(_line(m, n))} 서로 다른 두 점에서 만난다.', truth: t, why: '${m3Quad(1, -m, -n)} = 0의 판별식이 ${m3Raseo(mn(d))} ${d > 0 ? '두 점에서 만나요' : '만나지 않아요'}');
  }

  HapStmt conj(bool t) {
    final p = _nz(r, -4, 4), q = rnd(r, 1, 4);
    return (text: '계수가 실수인 이차방정식의 한 근이 ${m3Myeon(_cx(p, q))} 다른 한 근은 ${t ? _cx(p, -q) : _cx(-p, q)}이다.', truth: t, why: '계수가 실수이면 허근은 켤레로 짝지어 나와서 다른 근은 ${m3Yo(_cx(p, -q))}');
  }

  HapStmt yk(bool t) {
    final p = rnd(r, -4, 4), q = rnd(r, -6, 6), k = t ? q : q + _nz(r, -2, 2);
    return (text: '이차함수 y = ${m3Quad(1, -2 * p, p * p + q)}의 그래프와 직선 y = ${mn(k)}가 한 점에서 만난다.'.replaceFirst('y = ${mn(k)}가', m3I('y = ${mn(k)}')), truth: t, why: '꼭짓점이 ${m3Raseo(m3Pt(p, q))} 한 점에서 만나는 직선은 y = ${m3Yo(mn(q))}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [meet, conj, yk]), '교점은 판별식으로, 허근은 켤레로, 직선 y = k는 꼭짓점과 비교해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final aa = _nz(r, -4, 6), c = 1 - 2 * aa, bad = aa - 1;
  return m3Compare(
      r,
      '이차함수 y = x² − 2(k − 1)x + k²${_c(c)}의 그래프가 x축과 만나도록 하는 정수 k의 최댓값은?',
      '판별식을 4로 나눈 값이 0 이상이어야 하므로 (k − 1)² − (k²${_c(c)}) ≥ 0이다. 정리하면 −2k ${1 - c >= 0 ? '+' : '−'} ${(1 - c).abs()} ≥ 0, k ≤ ${mn(aa)}이다. 따라서 답은 ${mn(aa)}이다.',
      '4(k − 1)² − 4(k²${_c(c)}) ≥ 0을 정리하면 −8k ${4 * (1 - c) >= 0 ? '+' : '−'} ${(4 * (1 - c)).abs()} ≥ 0이므로 k ≤ ${mn(aa)}이다. 따라서 답은 ${mn(aa)}이다.',
      '판별식이 0보다 커야 하므로 (k − 1)² − (k²${_c(c)}) > 0에서 k < ${m3I(mn(aa))} 되어 정수 k의 최댓값은 ${mn(bad)}이다. 따라서 답은 ${mn(bad)}이다.',
      mn(aa),
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(mn(aa))}.' : '「만난다」에는 접하는 경우(한 점)도 들어가서 판별식 ≥ 0이에요. 바른 답은 ${m3Yo(mn(aa))}.', '만난다 ⇔ D ≥ 0, 서로 다른 두 점 ⇔ D > 0을 구별해요.', '접하는 경우도 한 점에서 만나는 것이라 「만난다」에는 D = 0이 들어가고 「서로 다른 두 점」에는 들어가지 않아요.'));
}

ElemAdvancedItem m3QuadrelLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Area(r),
      1 => _lv4NoMeetMax(r),
      2 => _lv4Conj(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m3QuadrelLadder = ElemAdvancedLadder(
  unitId: 'm3-quadrel',
  treeId: '중3-이차관계-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: 'x축과의 교점 · 포물선과 직선',
      summary: '두 x절편 사이의 거리와 x축과 만날 조건을 판별식으로 다루고, 포물선과 직선의 교점을 구해요.',
      typeTitles: const ['두 x절편 사이의 거리', 'x축과 만나지 않을 조건', '포물선과 직선의 교점', '〈보기〉 교점의 개수 · x절편 · 직선 y = k', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m3QuadrelLv2,
      guideSource: m3QuadrelGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '접할 조건 · 허수',
      summary: '직선이나 x축에 접할 조건을 판별식으로 세우고, 허수단위 i를 써서 계산하고 허근을 구해요.',
      typeTitles: const ['직선이 포물선에 접할 조건', '허수의 계산과 허근', 'x축에 접할 조건', '〈보기〉 접선 · 허수 · 허근', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m3QuadrelLv3,
      guideSource: m3QuadrelGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '교점이 만드는 도형 · 허근 대입',
      summary: '포물선과 직선이 만드는 삼각형의 넓이, 만나지 않을 조건을 다루고, 허근을 대입해 계수를 구해요.',
      typeTitles: const ['포물선과 직선이 만드는 삼각형', '만나지 않을 조건의 최댓값', '허근을 대입해 계수 구하기', '〈보기〉 교점 · 켤레근 · 직선 y = k', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m3QuadrelLv4,
      guideSource: m3QuadrelGuideLv4,
    ),
  ],
);
