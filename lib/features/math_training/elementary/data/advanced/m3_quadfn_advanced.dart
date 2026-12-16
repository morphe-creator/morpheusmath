/// 중3 「이차함수」(대단원 `m3-quadfn`, 저장 기준 `중3-이차함수-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 꼭짓점, 평행이동한 그래프가 지나는 점, 증가 · 감소 범위, 〈보기〉(꼭짓점 · 축 · y절편), 풀이 비교(꼭짓점의 부호).
/// - Lv 3 심화: 꼭짓점과 한 점으로 식 구하기, 세 점으로 식 구하기, x절편 · y절편이 만드는 삼각형, 〈보기〉(그래프 위의 점 · 최대 최소 · 두 x절편 사이 거리), 풀이 비교(y좌표가 같은 두 점과 축).
/// - Lv 4 최상위: 최댓값 활용, 최솟값의 최댓값, 꼭짓점과 x절편이 만드는 삼각형, 〈보기〉(합과 곱 · 최솟값 · 범위에서의 최댓값), 풀이 비교(최댓값과 완전제곱식).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_quadfn_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

ElemAdvancedItem _int(Random r, String prompt, int v, String exp) =>
    v >= 0 ? m1Num(prompt, v, exp) : m1IntChoice(r, prompt, v, [-v, v * 2, v - 10], exp);

int _nz(Random r, int lo, int hi) => retry(() => rnd(r, lo, hi), (int v) => v != 0);

String _co(int a) => a == 1 ? '' : (a == -1 ? '−' : mn(a));

/// y = a(x − p)² + q 글.
String _vf(int a, int p, int q) => 'y = ${_co(a)}${m3Lin(-p)}²${q == 0 ? '' : ' ${q > 0 ? '+' : '−'} ${q.abs()}'}';

/// y = a(x − p)² + q를 전개한 일반형 글.
String _gf(int a, int p, int q) => 'y = ${m3Quad(a, -2 * a * p, a * p * p + q)}';

int _f(int a, int p, int q, int x) => a * (x - p) * (x - p) + q;

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Vertex(Random r) {
  final a = pick(r, const [1, -1, 2, -2, 3]), p = _nz(r, -5, 5), q = rnd(r, -9, 9), v = p + q;
  return _int(r, '이차함수 ${_gf(a, p, q)}의 그래프의 꼭짓점의 좌표를 (p, q)라 할 때, p + q의 값은?', v,
      trig('완전제곱식으로 고치면 ${m3Raseo(_vf(a, p, q))} 꼭짓점은 ${m3Yo(m3Pt(p, q))}. p + q = ${m3Yo(mn(v))}.', 'y = a(x − p)² + q 꼴로 고치면 꼭짓점은 (p, q)예요.', '(x − p)²은 0 이상이고 x = p일 때만 0이라, 그때 y가 q로 가장 작거나 가장 커서 꼭짓점이 (p, q)예요.', '구한 점의 좌표를 식에 넣어 y의 값이 맞는지 확인해요.'));
}

ElemAdvancedItem _lv2Shift(Random r) {
  final a = pick(r, const [1, -1, 2, -2, 3, -3]), m = _nz(r, -4, 4), n = _nz(r, -8, 8);
  final x0 = retry(() => rnd(r, -4, 4), (int v) => v != m), y0 = _f(a, m, n, x0);
  return _int(r, '이차함수 y = ${_co(a)}x²의 그래프를 x축의 방향으로 ${mn(m)}만큼, y축의 방향으로 n만큼 평행이동한 그래프가 ${m3Eul('점 ${m3Pt(x0, y0)}')} 지날 때, n의 값은?', n,
      trig('평행이동한 식은 ${_vf(a, m, 0)} + n이에요. ${m3Eul('x = ${mn(x0)}')} 넣으면 ${mn(y0)} = ${a * (x0 - m) * (x0 - m) == 0 ? '0' : mn(a * (x0 - m) * (x0 - m))} + n이라서 n = ${m3Yo(mn(n))}.', 'x축 방향 m만큼은 x 대신 x − m, y축 방향 n만큼은 끝에 + n이에요.', '새 그래프의 x에서의 높이는 원래 그래프의 x − m에서의 높이와 같아서 x 대신 x − m을 넣고, 위로 n만큼 옮기면 n을 더해요.', '구한 점의 좌표를 식에 넣어 y의 값이 맞는지 확인해요.'));
}

ElemAdvancedItem _lv2Range(Random r) {
  final a = pick(r, const [1, -1, 2, -2]), p = _nz(r, -6, 6), q = retry(() => rnd(r, -9, 9), (int v) => v != p && v != -p);
  final inc = r.nextBool();
  final up = (a > 0) == inc; // 오른쪽(x > p)에서 원하는 변화
  String rg(String op, int v) => 'x $op ${mn(v)}';
  final ans = rg(up ? '>' : '<', p);
  final ws = [rg(up ? '<' : '>', p), rg('>', -p), rg('<', -p), rg(up ? '>' : '<', q)];
  return m1Choice(r, '이차함수 ${_gf(a, p, q)}에서 x의 값이 증가할 때 y의 값이 ${inc ? '증가' : '감소'}하는 x의 값의 범위는?', ans, ws,
      trig('${m3Raseo(_vf(a, p, q))} 축은 x = ${m3Yo(mn(p))}. 그래프가 ${a > 0 ? '아래로' : '위로'} 볼록해서 축의 ${up ? '오른쪽' : '왼쪽'}에서 y가 ${inc ? '증가' : '감소'}해요. 답은 ${m3Yo(ans)}.', '축을 기준으로 볼록한 방향을 그려 보면 증가 · 감소 구간이 보여요.', '포물선은 축에 대하여 대칭이고 꼭짓점에서 방향이 바뀌니, 볼록한 방향과 축의 위치로 증가와 감소가 정해져요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt vert(bool t) {
    final a = pick(r, const [1, -1, 2, -3]), p = _nz(r, -5, 5), q = _nz(r, -7, 7);
    return (text: '이차함수 ${_vf(a, p, q)}의 그래프의 꼭짓점의 좌표는 ${m3Pt(t ? p : -p, q)}이다.', truth: t, why: '꼭짓점은 ${m3Yo(m3Pt(p, q))}');
  }

  HapStmt axis(bool t) {
    final a = pick(r, const [1, -1, 2, -2]), p = _nz(r, -5, 5), q = rnd(r, -7, 7);
    return (text: '이차함수 ${_gf(a, p, q)}의 그래프의 축의 방정식은 x = ${mn(t ? p : -p)}이다.', truth: t, why: '${m3Raseo(_vf(a, p, q))} 축은 x = ${m3Yo(mn(p))}');
  }

  HapStmt yint(bool t) {
    final a = pick(r, const [1, -1, 2, -2]), p = _nz(r, -4, 4), q = rnd(r, -7, 7), c = a * p * p + q;
    return (text: '이차함수 ${_vf(a, p, q)}의 그래프가 y축과 만나는 점의 y좌표는 ${mn(t ? c : q)}이다.', truth: t || c == q, why: '${m3Eul('x = 0')} 넣으면 y = ${m3Yo(mn(c))}');
  }

  return m1Hap('이차함수의 그래프에 대하여', m3Uniq(r, [vert, axis, yint]), '꼭짓점 · 축은 완전제곱식에서, y축과 만나는 점은 x = 0을 넣어 구해요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = pick(r, const [1, -1, 2, -2]), p = _nz(r, -5, 5), q = retry(() => rnd(r, -8, 8), (int v) => v != 0 && v - p != v + p);
  final v = p + q, bad = -p + q;
  final b = -2 * a * p;
  return m3Compare(
      r,
      '이차함수 ${_gf(a, p, q)}의 그래프의 꼭짓점의 x좌표와 y좌표의 합은?',
      '완전제곱식으로 고치면 ${_vf(a, p, q)}이므로 꼭짓점은 ${m3Pt(p, q)}이다. 따라서 답은 ${mn(v)}이다.',
      '축의 방정식은 x = −{${mn(b)}/${2 * a}}에서 x = ${mn(p)}이고 이때 y = ${mn(q)}이다. 따라서 답은 ${mn(v)}이다.'.replaceFirst('−{${mn(b)}/${2 * a}}', '−(${mn(b)}) ÷ ${pn(2 * a)}'),
      '완전제곱식으로 고치면 ${_vf(a, p, q)}이므로 꼭짓점은 ${m3Pt(-p, q)}이다. 따라서 답은 ${mn(bad)}이다.',
      mn(v),
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(mn(v))}.' : 'y = a(x − p)² + q의 꼭짓점은 (p, q)인데 부호를 반대로 읽었어요. 꼭짓점은 ${m3Raseo(m3Pt(p, q))} 바른 답은 ${m3Yo(mn(v))}.', '괄호 안이 (x − p) 꼴이면 꼭짓점의 x좌표는 +p예요.', '(x − p)² = 0이 되는 x는 p라서 꼭짓점의 x좌표는 괄호 안 부호와 반대인 p예요.'));
}

ElemAdvancedItem m3QuadfnLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Vertex(r),
      1 => _lv2Shift(r),
      2 => _lv2Range(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3VertexPt(Random r) {
  final a = pick(r, const [1, -1, 2, -2, 3, -3]), p = _nz(r, -4, 4), q = rnd(r, -8, 8);
  final x0 = retry(() => rnd(r, -3, 4), (int v) => v != p), y0 = _f(a, p, q, x0), v = _f(a, p, q, 1);
  return _int(r, '꼭짓점의 좌표가 ${m3Pt(p, q)}이고 ${m3Eul('점 ${m3Pt(x0, y0)}')} 지나는 이차함수 y = ax² + bx + c에 대하여 a + b + c의 값은?', v,
      trig('y = a${m3Lin(-p)}²${q == 0 ? '' : ' ${q > 0 ? '+' : '−'} ${q.abs()}'}에 점을 넣으면 a = ${m3Yo(mn(a))}. a + b + c는 x = 1일 때의 y의 값이라서 ${m3Yo(mn(v))}.', '꼭짓점을 알면 y = a(x − p)² + q로 놓고, a + b + c는 x = 1을 넣은 값이에요.', '꼭짓점을 쓰면 미지수가 a 하나라 한 점만 대입하면 되고, y = ax² + bx + c에 x = 1을 넣으면 y = a + b + c예요.', '구한 점의 좌표를 식에 넣어 y의 값이 맞는지 확인해요.'));
}

ElemAdvancedItem _lv3Three(Random r) {
  final a = pick(r, const [1, -1, 2, -2, 3]), b = rnd(r, -6, 6), c = rnd(r, -6, 6);
  int y(int x) => a * x * x + b * x + c;
  final v = a - b + c;
  return _int(r, '이차함수 y = ax² + bx + c의 그래프가 세 점 ${m3Pt(0, c)}, ${m3Pt(1, y(1))}, ${m3Pt(2, y(2))}를 지날 때, a − b + c의 값은?'.replaceFirst('${m3Pt(2, y(2))}를', m3Eul(m3Pt(2, y(2)))), v,
      trig('x = 0에서 c = ${m3Yo(mn(c))}. a + b = ${mn(y(1) - c)}, 4a + 2b = ${m3Raseo(mn(y(2) - c))} a = ${mn(a)}, b = ${m3Yo(mn(b))}. a − b + c = ${m3Yo(mn(v))}.', '(0, c)가 있으면 c부터 구하고, 나머지 두 점으로 연립방정식을 세워요.', 'x = 0을 넣으면 ax²과 bx가 모두 0이 되어 y = c라서 c가 바로 나오고, 남은 a, b는 두 점으로 연립방정식을 세워요.', '구한 점의 좌표를 식에 넣어 y의 값이 맞는지 확인해요.'));
}

ElemAdvancedItem _lv3Tri(Random r) {
  final (p, q, a) = retry(() => (rnd(r, -6, -1), rnd(r, 1, 6), pick(r, const [1, -1])), ((int, int, int) v) => (v.$2 - v.$1) * (v.$1 * v.$2).abs() % 2 == 0);
  final b = -a * (p + q), c = a * p * q, s = (q - p) * c.abs() ~/ 2;
  return m1Num('이차함수 y = ${m3Quad(a, b, c)}의 그래프가 x축과 만나는 두 점을 A, B, y축과 만나는 점을 C라 할 때, △ABC의 넓이는?', s,
      trig('y = 0에서 ${a == 1 ? '' : '−'}${m3Lin(-p)}${m3Lin(-q)} = 0이라서 x = ${mn(p)}, ${m3Yo(q)}. AB = ${m3Yo(q - p)}. C의 y좌표는 ${m3Raseo(mn(c))} 넓이는 ½ × ${q - p} × ${c.abs()} = ${m3Yo(s)}.', 'x절편은 y = 0, y절편은 x = 0을 넣어 구해요.', 'x축 위의 점은 y좌표가 0, y축 위의 점은 x좌표가 0이라서 그렇게 넣으면 절편이 나와요.', '구한 점의 좌표를 식에 넣어 y의 값이 맞는지 확인해요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt pt(bool t) {
    final a = pick(r, const [1, -1, 2, -2]), p = _nz(r, -4, 4), q = rnd(r, -6, 6), x0 = rnd(r, -3, 3), y0 = _f(a, p, q, x0) + (t ? 0 : _nz(r, -2, 2));
    return (text: '${m3Eun('점 ${m3Pt(x0, y0)}')} 이차함수 ${_gf(a, p, q)}의 그래프 위의 점이다.', truth: t, why: 'x = ${mn(x0)}일 때 y = ${m3Raseo(mn(_f(a, p, q, x0)))} ${t ? '그래프 위에 있어요' : '그래프 위에 없어요'}');
  }

  HapStmt ext(bool t) {
    final a = t ? pick(r, const [-1, -2, -3]) : pick(r, const [1, 2, 3]), p = _nz(r, -4, 4), q = rnd(r, -6, 6);
    return (text: '이차함수 ${m3Eun(_gf(a, p, q))} x = ${mn(p)}일 때 최댓값 ${mn(q)}를 갖는다.'.replaceFirst('최댓값 ${mn(q)}를', '최댓값 ${m3Eul(mn(q))}'), truth: t, why: '${m3Raseo(_vf(a, p, q))} ${a < 0 ? '최댓값 ${m3Eul(mn(q))} 가져요' : '최솟값 ${m3Eul(mn(q))} 갖고 최댓값은 없어요'}');
  }

  HapStmt dist(bool t) {
    final (p, q) = retry(() => (rnd(r, -6, 5), rnd(r, -5, 6)), ((int, int) v) => v.$1 < v.$2);
    return (text: '이차함수 y = ${m3Quad(1, -(p + q), p * q)}의 그래프가 x축과 만나는 두 점 사이의 거리는 ${t ? q - p : q - p + 1}이다.', truth: t, why: 'x = ${mn(p)}, ${m3Raseo(mn(q))} 거리는 ${m3Yo(q - p)}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [pt, ext, dist]), '점은 대입, 최대 · 최소는 볼록한 방향, 거리는 두 x절편의 차예요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final (m, n) = retry(() => (rnd(r, -6, 6), rnd(r, -6, 8)), ((int, int) v) => v.$1 < v.$2 && (v.$1 + v.$2) % 2 == 0 && v.$1 + v.$2 != 0);
  final a = pick(r, const [1, -1, 2]), t = (m + n) ~/ 2, c = rnd(r, -5, 5), k = _f(a, t, c, m), bad = m + n;
  return m3Compare(
      r,
      '이차함수 y = ax² + bx + c(a ≠ 0)의 그래프가 두 점 ${m3Pt(m, k)}, ${m3Eul(m3Pt(n, k))} 지날 때, 이 그래프의 축의 방정식을 x = t라 하면 t의 값은?',
      'y좌표가 같은 두 점은 축에 대하여 대칭이므로 t는 ${mn(m)}와 ${mn(n)}의 한가운데인 ${mn(t)}이다. 따라서 답은 ${mn(t)}이다.'.replaceFirst('${mn(m)}와', m3Wa(mn(m))),
      '두 점을 넣어 빼면 a(${pn(m)}² − ${pn(n)}²) + b(${pn(m)} − ${pn(n)}) = 0이라서 b = −${(m + n) == 1 ? '' : pn(m + n)}a이고 t = −{b/2a} = ${mn(t)}이다. 따라서 답은 ${mn(t)}이다.'.replaceFirst('−{b/2a}', '−b ÷ 2a'),
      'y좌표가 같은 두 점은 축에 대하여 대칭이므로 t = ${pn(m)} + ${pn(n)} = ${mn(bad)}이다. 따라서 답은 ${mn(bad)}이다.',
      mn(t),
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(mn(t))}.' : '축은 두 점의 한가운데라서 두 x좌표를 더한 뒤 2로 나누어야 해요. 바른 답은 ${m3Yo(mn(t))}.', 'y좌표가 같은 두 점의 x좌표의 평균이 축이에요.', '포물선은 축에 대하여 대칭이라 같은 높이의 두 점은 축에서 같은 거리에 있어요. 그래서 x좌표의 평균이 축이에요.'));
}

ElemAdvancedItem m3QuadfnLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3VertexPt(r),
      1 => _lv3Three(r),
      2 => _lv3Tri(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Max(Random r) {
  switch (rnd(r, 0, 2)) {
    case 0:
      final l = rnd(r, 3, 15), v = l * l;
      return m1Num('길이가 ${4 * l} m인 철망으로 직사각형 모양의 울타리를 만들 때, 울타리 안의 넓이의 최댓값은 몇 m²인가?', v,
          trig('가로를 x m라 하면 세로는 (${2 * l} − x) m이고 넓이는 x(${2 * l} − x) = −(x − $l)² + ${m3Yo(v)}. x = $l일 때 최댓값은 ${m3Yo(v)}.', '넓이를 x에 대한 이차함수로 놓고 완전제곱식으로 고쳐요.', '위로 볼록한 이차함수는 꼭짓점에서 가장 큰 값을 가지니 넓이를 x에 대한 식으로 써서 꼭짓점을 찾아요.', '꼭짓점의 x의 값이 길이가 양수인 범위 안에 있는지 확인해요.'));
    case 1:
      final l = rnd(r, 3, 15), v = 2 * l * l;
      return m1Num('한쪽 면이 벽인 곳에 길이가 ${4 * l} m인 철망으로 세 면을 둘러 직사각형 모양의 꽃밭을 만들 때, 꽃밭의 넓이의 최댓값은 몇 m²인가?', v,
          trig('벽과 수직인 변을 x m라 하면 넓이는 x(${4 * l} − 2x) = −2(x − $l)² + ${m3Raseo(v)} x = $l일 때 최댓값은 ${m3Yo(v)}.', '벽 쪽은 철망이 필요 없어요. 넓이를 이차함수로 놓아요.', '벽이 한 변을 대신하니 철망은 나머지 세 변에만 쓰여서, 그 조건으로 넓이를 한 문자에 대한 이차함수로 쓸 수 있어요.', '꼭짓점의 x의 값이 길이가 양수인 범위 안에 있는지 확인해요.'));
    default:
      final s = rnd(r, 2, 15) * 2, v = s * s ~/ 2;
      return m1Num('합이 $s인 두 수 x, y에 대하여 x² + y²의 최솟값은?', v,
          trig('y = $s − x라서 x² + ($s − x)² = 2x² − ${2 * s}x + ${s * s} = 2(x − ${s ~/ 2})² + ${m3Yo(v)}. 최솟값은 ${m3Yo(v)}.', '한 문자를 없애 이차함수로 만든 뒤 꼭짓점을 찾아요.', '두 문자의 합이 정해져 있으면 하나를 다른 하나로 나타낼 수 있어서 한 문자에 대한 이차함수가 돼요.', '꼭짓점의 x의 값이 길이가 양수인 범위 안에 있는지 확인해요.'));
  }
}

ElemAdvancedItem _lv4MaxMin(Random r) {
  final c = _nz(r, -5, 5), d = _nz(r, -9, 9), v = c * c + d;
  final lin = '${c > 0 ? '+' : '−'} ${(2 * c).abs()}a ${d > 0 ? '+' : '−'} ${d.abs()}';
  return _int(r, '이차함수 y = x² − 2ax $lin의 최솟값을 m이라 할 때, a의 값에 따라 달라지는 m의 최댓값은?', v,
      trig('y = (x − a)² − a² ${m3Raseo(lin)} m = −a² $lin = −(a ${c > 0 ? '−' : '+'} ${c.abs()})² ${v >= 0 ? '+' : '−'} ${m3Yo(v.abs())}. a = ${mn(c)}일 때 m의 최댓값은 ${m3Yo(mn(v))}.', '최솟값 m을 a에 대한 이차식으로 쓰고 다시 꼭짓점을 찾아요.', '최솟값이 a에 따라 변하는 값이라 a에 대한 새 함수로 보고, 그 함수의 꼭짓점에서 최댓값을 찾아요.'));
}

ElemAdvancedItem _lv4VertexTri(Random r) {
  final k = rnd(r, 1, 5), p = rnd(r, -4, 4), down = r.nextBool(), a = down ? -1 : 1, q = down ? k * k : -k * k, v = k * k * k;
  return m1Num('이차함수 ${_gf(a, p, q)}의 그래프의 꼭짓점을 A, x축과 만나는 두 점을 B, C라 할 때, △ABC의 넓이는?', v,
      trig('${m3Raseo(_vf(a, p, q))} 꼭짓점은 ${m3Yo(m3Pt(p, q))}. y = 0에서 x = ${mn(p - k)}, ${m3Raseo(mn(p + k))} BC = ${m3Yo(2 * k)}. 넓이는 ½ × ${2 * k} × ${k * k} = ${m3Yo(v)}.', '높이는 꼭짓점의 y좌표의 절댓값, 밑변은 두 x절편 사이의 거리예요.', '두 x절편이 x축 위에 있으니 그 사이가 밑변이고, 꼭짓점에서 x축까지의 거리, 곧 꼭짓점의 y좌표의 절댓값이 높이예요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt prod(bool t) {
    final s = rnd(r, 2, 12) * 2, v = s * s ~/ 4;
    return (text: '합이 $s인 두 수의 곱의 최댓값은 ${t ? v : v + 1}이다.', truth: t, why: 'x($s − x) = −(x − ${s ~/ 2})² + ${m3Raseo(v)} 최댓값은 ${m3Yo(v)}');
  }

  HapStmt minv(bool t) {
    final a = pick(r, const [1, 2, 3]), p = _nz(r, -4, 4), q = rnd(r, -8, 8);
    return (text: '이차함수 ${_gf(a, p, q)}의 최솟값은 ${mn(t ? q : q + a)}이다.', truth: t, why: '${m3Raseo(_vf(a, p, q))} 최솟값은 ${m3Yo(mn(q))}');
  }

  HapStmt range(bool t) {
    final p = rnd(r, -1, 2), q = rnd(r, -5, 5), lo = -1, hi = 2;
    final vals = [_f(1, p, q, lo), _f(1, p, q, hi)], mx = vals.reduce(max);
    return (text: '−1 ≤ x ≤ 2에서 이차함수 ${_vf(1, p, q)}의 최댓값은 ${mn(t ? mx : q)}이다.', truth: t || mx == q, why: '그래프가 아래로 볼록해서 최댓값은 x = −1, x = 2일 때의 값 중 큰 값인 ${m3Yo(mn(mx))}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [prod, minv, range]), '완전제곱식으로 꼭짓점을 찾고, 범위가 있으면 양 끝값도 비교해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final b = _nz(r, -5, 5), mm = rnd(r, -6, 12), k = mm - b * b, bad = mm + b * b;
  final lin = '${b > 0 ? '+' : '−'} ${(2 * b).abs()}x';
  return m3Compare(
      r,
      '이차함수 y = −x² $lin + k의 최댓값이 ${mn(mm)}일 때, 상수 k의 값은?',
      '완전제곱식으로 고치면 y = −${m3Lin(-b)}² + ${b * b} + k이므로 최댓값은 ${b * b} + k = ${mn(mm)}이다. 따라서 답은 ${mn(k)}이다.',
      '축이 x = ${mn(b)}이므로 x = ${mn(b)}일 때 y = −${b * b} + ${2 * b * b} + k = ${b * b} + k가 최댓값이고 ${b * b} + k = ${mn(mm)}이다. 따라서 답은 ${mn(k)}이다.',
      '완전제곱식으로 고치면 y = −${m3Lin(-b)}² − ${b * b} + k이므로 −${b * b} + k = ${mn(mm)}이다. 따라서 답은 ${mn(bad)}이다.',
      mn(k),
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(mn(k))}.' : '−x² $lin = −(x² ${b > 0 ? '−' : '+'} ${(2 * b).abs()}x)에서 괄호 안에 ${b * b}를 더하고 빼면 밖으로는 +${b * b}가 나와요. 바른 답은 ${m3Yo(mn(k))}.'.replaceFirst('${b * b}를 더하고', '${m3Eul(b * b)} 더하고').replaceFirst('+${b * b}가', '+${m3I(b * b)}'), 'x²의 계수가 음수일 때 완전제곱식에서 나오는 상수항의 부호를 조심해요.', '−(x² − 2px)로 묶은 뒤 p²을 더하고 빼면, 괄호 밖으로 나올 때 −p²이 +p²으로 바뀌어서 부호를 놓치기 쉬워요.'));
}

ElemAdvancedItem m3QuadfnLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Max(r),
      1 => _lv4MaxMin(r),
      2 => _lv4VertexTri(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m3QuadfnLadder = ElemAdvancedLadder(
  unitId: 'm3-quadfn',
  treeId: '중3-이차함수-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '꼭짓점 · 평행이동 · 증가와 감소',
      summary: '일반형을 완전제곱식으로 고쳐 꼭짓점과 축을 찾고, 평행이동한 그래프와 증가 · 감소 범위를 다뤄요.',
      typeTitles: const ['꼭짓점의 좌표', '평행이동한 그래프가 지나는 점', '증가 · 감소하는 범위', '〈보기〉 꼭짓점 · 축 · y절편', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m3QuadfnLv2,
      guideSource: m3QuadfnGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '식 구하기 · 절편이 만드는 도형',
      summary: '꼭짓점과 한 점, 또는 세 점으로 이차함수의 식을 구하고, 절편이 만드는 삼각형의 넓이를 구해요.',
      typeTitles: const ['꼭짓점과 한 점으로 식 구하기', '세 점으로 식 구하기', 'x절편 · y절편이 만드는 삼각형', '〈보기〉 그래프 위의 점 · 최대 최소 · 거리', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m3QuadfnLv3,
      guideSource: m3QuadfnGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '최대 · 최소의 활용',
      summary: '넓이와 곱의 최댓값을 구하고, 최솟값의 최댓값과 꼭짓점이 만드는 삼각형을 다뤄요.',
      typeTitles: const ['최댓값 · 최솟값의 활용', '최솟값의 최댓값', '꼭짓점과 x절편이 만드는 삼각형', '〈보기〉 곱의 최댓값 · 최솟값 · 범위', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m3QuadfnLv4,
      guideSource: m3QuadfnGuideLv4,
    ),
  ],
);
