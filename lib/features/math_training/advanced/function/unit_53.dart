import 'dart:math';

import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

// H-FN-53 함수일반 실전 [심화]
const _t1 = 'exam_comp_inv';
const _t2 = 'exam_oto_count';
const _t3 = 'exam_graph_yx';
const _t4 = 'exam_multi_cond';
const _t5 = 'exam_inv_comp_val';

final GenCheck _chk = GenCheck();
const _names = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'];
const _inv = 'f⁻¹';

GenItem? _num(Random r, String t, String m, String stem, int ans, List<int> c, String l, String rt, {int? min}) {
  final w = <int>[];
  for (final x in c) {
    if (x != ans && !w.contains(x) && (min == null || x >= min)) w.add(x);
  }
  if (w.length < 4) return null;
  if (min != null) return numI(r, t, m, stem, ans, w, l, rt, min: min);
  return numI(r, t, m, stem, ans, w, l, rt);
}

String _z(int q) => q == 0 ? '' : sS(q);
String _pt(int x, int y) => '(${nS(x)}, ${nS(y)})';

List<List<int>> _perms(int n) {
  final out = <List<int>>[];
  final cur = <int>[];
  final used = List<bool>.filled(n + 1, false);
  void rec() {
    if (cur.length == n) {
      out.add(List<int>.of(cur));
      return;
    }
    for (var v = 1; v <= n; v++) {
      if (used[v]) continue;
      used[v] = true;
      cur.add(v);
      rec();
      cur.removeLast();
      used[v] = false;
    }
  }

  rec();
  return out;
}

String _setX(int n) => 'X={${[for (var i = 1; i <= n; i++) i].join(', ')}}';

// ───────── 유형 1. 합성·역함수의 값과 식 ─────────

GenItem? _t1GFinvVal(Random r) {
  final p = pk<int>(r, [2, 3, -2, 4, -3]);
  final q = rI(r, -5, 5);
  final gb = rI(r, -3, 3), gc = rI(r, -4, 4);
  final t = rI(r, -4, 5);
  final w = p * t + q;
  final found = [for (var x = -300; x <= 300; x++) if (p * x + q == w) x];
  _chk.ok(found.length == 1 && found.first == t, true);
  final ans = t * t + gb * t + gc;
  return _num(
    r,
    _t1,
    'g_finv_val',
    'f(x)=${linS(p, q)}, g(x)=${quadS(1, gb, gc)}일 때, (g∘$_inv)(${nS(w)})의 값은?',
    ans,
    [t, w, ans + 1, ans - 1, -ans, ans + 2, w * w + gb * w + gc],
    '(g∘$_inv)(a)는 $_inv(a)=t로 놓고 f(t)=a에서 t를 구한 뒤 g(t)를 계산해.',
    '$_inv(${nS(w)})=t이면 f(t)=${nS(w)}이니까 ${linS(p, q).replaceAll('x', 't')}=${nS(w)}에서 t=${nS(t)}이야. g(${nS(t)})=${nS(ans)}이야.',
  );
}

GenItem? _t1FfLin(Random r) {
  final a0 = rI(r, 1, 5), b0 = zI(r, -6, 6);
  final aa = a0 * a0, bb = (a0 + 1) * b0;
  final found = <(int, int)>[];
  for (var a = 1; a <= 30; a++) {
    for (var b = -100; b <= 100; b++) {
      var ok = true;
      for (var x = -3; x <= 3; x++) {
        if (a * (a * x + b) + b != aa * x + bb) ok = false;
      }
      if (ok) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final ask = r.nextInt(3);
  final t = rI(r, -3, 4);
  final what = ['f(${nS(t)})', 'a+b', 'f(0)'][ask];
  final ans = [a0 * t + b0, a0 + b0, b0][ask];
  return _num(
    r,
    _t1,
    'ff_lin',
    '일차함수 f(x)=ax+b (a>0)에 대하여 (f∘f)(x)=${linS(aa, bb)}일 때, $what의 값은?',
    ans,
    [a0 + b0, a0 * t + b0, b0, a0, -ans, ans + 1, ans - 1, bb],
    '(f∘f)(x)=a²x+ab+b야. 계수를 비교해서 연립해.',
    '(f∘f)(x)=a²x+ab+b이니까 a²=$aa이고 ab+b=${nS(bb)}이야. a>0이라서 a=$a0이고 ${nS(a0 + 1)}b=${nS(bb)}에서 b=${nS(b0)}이야. $what의 값은 ${nS(ans)}이야.',
  );
}

GenItem? _t1FinvGA(Random r) {
  final p = pk<int>(r, [2, 3, -2, 4, 5]);
  final q = rI(r, -4, 4);
  final k = rI(r, -3, 3), m = rI(r, -3, 5);
  final a0 = p * m + q - k * k;
  if (a0.abs() > 40) return null;
  final found = [for (var a = -200; a <= 200; a++) if (k * k + a == p * m + q) a];
  _chk.ok(found.length == 1 && found.first == a0, true);
  final t = rI(r, -3, 4);
  final ft = p * t + q;
  final ans = ft * ft + a0;
  return _num(
    r,
    _t1,
    'finv_g_a',
    'f(x)=${linS(p, q)}, g(x)=x²+a에 대하여 ($_inv∘g)(${nS(k)})=${nS(m)}일 때, (g∘f)(${nS(t)})의 값은?',
    ans,
    [a0, ft, ans + 1, ans - 1, -ans, ans + 2, ft * ft],
    '($_inv∘g)(k)=m은 g(k)=f(m)과 같아. 그 식으로 a를 먼저 구해.',
    'g(${nS(k)})=f(${nS(m)})이니까 ${nS(k * k)}+a=${nS(p * m + q)}에서 a=${nS(a0)}이야. f(${nS(t)})=${nS(ft)}이고 g(${nS(ft)})=${nS(ans)}이야.',
  );
}

GenItem? _t1TwoCondG(Random r) {
  final h = rI(r, -1, 3), v = rI(r, -3, 4);
  int f(int x) => (x - h) * (x - h) + v;
  final m1 = h + rI(r, 0, 4), m2 = h + rI(r, 0, 4);
  if (m1 == m2) return null;
  final x1 = rI(r, -3, 3), x2 = rI(r, -3, 3);
  if (x1 == x2 || (f(m1) - f(m2)) % (x1 - x2) != 0) return null;
  final a0 = (f(m1) - f(m2)) ~/ (x1 - x2), b0 = f(m1) - a0 * x1;
  if (a0 == 0 || a0.abs() > 20) return null;
  final found = <(int, int)>[];
  for (var a = -40; a <= 40; a++) {
    for (var b = -300; b <= 300; b++) {
      if (a * x1 + b == f(m1) && a * x2 + b == f(m2)) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final t = h + rI(r, 0, 3);
  final ans = a0 * f(t) + b0;
  return _num(
    r,
    _t1,
    'two_cond_g',
    'f(x)=${quadS(1, -2 * h, h * h + v)} (x≥${nS(h)})과 일차함수 g(x)=ax+b에 대하여 ($_inv∘g)(${nS(x1)})=${nS(m1)}, ($_inv∘g)(${nS(x2)})=${nS(m2)}일 때, (g∘f)(${nS(t)})의 값을 구하시오.',
    ans,
    [a0 * t + b0, f(t), -ans, ans + 1, ans - 1, a0 + b0, ans + 2],
    '($_inv∘g)(x)=m은 g(x)=f(m)과 같아. 두 식으로 a, b를 구해.',
    'g(${nS(x1)})=f(${nS(m1)})=${nS(f(m1))}, g(${nS(x2)})=f(${nS(m2)})=${nS(f(m2))}이야. 연립하면 a=${nS(a0)}, b=${nS(b0)}이야. f(${nS(t)})=${nS(f(t))}이니까 (g∘f)(${nS(t)})=${nS(ans)}이야.',
  );
}

GenItem? _t1FfThree(Random r) {
  final a0 = pk<int>(r, [-3, -2, -1, 2, 3]), b0 = zI(r, -5, 5);
  final aa = a0 * a0 * a0, bb = b0 * (a0 * a0 + a0 + 1);
  final found = <(int, int)>[];
  for (var a = -10; a <= 10; a++) {
    for (var b = -300; b <= 300; b++) {
      var ok = true;
      for (var x = -2; x <= 2; x++) {
        if (a * (a * (a * x + b) + b) + b != aa * x + bb) ok = false;
      }
      if (ok) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final t = rI(r, -3, 4);
  final ans = a0 * t + b0;
  return _num(
    r,
    _t1,
    'ff_three',
    '일차함수 f(x)=ax+b에 대하여 (f∘f∘f)(x)=${linS(aa, bb)}일 때, f(${nS(t)})의 값은?',
    ans,
    [a0 + b0, b0, -ans, ans + 1, ans - 1, bb, ans + 2],
    '(f∘f∘f)(x)=a³x+b(a²+a+1)야. 계수를 비교해.',
    '(f∘f∘f)(x)=a³x+(a²+a+1)b이니까 a³=${nS(aa)}에서 a=${nS(a0)}이야. ${nS(a0 * a0 + a0 + 1)}b=${nS(bb)}에서 b=${nS(b0)}이야. f(${nS(t)})=${nS(ans)}이야.',
  );
}

// ───────── 유형 2. 일대일(대응)과 개수 ─────────

GenItem? _t2LinCount(Random r) {
  final n = rI(r, 3, 6), k = rI(r, -n, n);
  final flip = r.nextBool();
  var cnt = 0;
  for (var a = -n; a <= n; a++) {
    final slope = flip ? k - a : a - k;
    if (segsBijectiveR([Seg(slope, 1, -inf, false, inf, false)])) cnt++;
  }
  _chk.ok(cnt == 2 * n, true);
  final sum = [for (var a = -n; a <= n; a++) if (a != k) a].fold<int>(0, (x, y) => x + y);
  final ask = r.nextBool();
  final ans = ask ? cnt : sum;
  return _num(
    r,
    _t2,
    'lin_count',
    '정의역과 공역이 모두 실수 전체인 함수 f(x)=(${flip ? '${nS(k)}−a' : 'a${sS(-k)}'})x+1이 일대일대응이 되도록 하는 정수 a (${nS(-n)}≤a≤$n)의 ${ask ? '개수' : '값의 합'}은?',
    ans,
    [cnt, sum, cnt + 1, cnt - 1, 2 * n + 1, -ans, ans + 1, ans - 1],
    '일차함수가 일대일대응이려면 기울기가 0이 아니어야 해.',
    '기울기 ${flip ? '${nS(k)}−a' : 'a${sS(-k)}'}가 0이 아니어야 하니까 a≠${nS(k)}이야. ${nS(-n)}부터 $n까지의 정수는 ${2 * n + 1}개이고 ${nS(k)}를 빼면 $cnt개야.${ask ? '' : ' 이 정수들의 합은 ${nS(sum)}이야.'}',
    min: ask ? 1 : null,
  );
}

GenItem? _t2CountNeq(Random r) {
  const m = 3;
  final n = rI(r, 4, 7);
  final two = r.nextBool();
  final conds = <(int, int)>[(1, rI(r, 1, n))];
  if (two) {
    conds.add((2, rI(r, 1, n)));
  }
  var cnt = 0;
  for (var a = 1; a <= n; a++) {
    for (var b = 1; b <= n; b++) {
      for (var c = 1; c <= n; c++) {
        if (a == b || b == c || a == c) continue;
        final f = [a, b, c];
        if (conds.every((e) => f[e.$1 - 1] != e.$2)) cnt++;
      }
    }
  }
  final all = n * (n - 1) * (n - 2);
  final text = conds.map((e) => 'f(${e.$1})≠${e.$2}').join('이고 ');
  final ys = n <= 5 ? '{${[for (var i = 1; i <= n; i++) i].join(', ')}}' : '{1, 2, 3, …, $n}';
  return _num(
    r,
    _t2,
    'count_neq',
    '${_setX(m)}에서 Y=$ys로의 일대일함수 f 중 $text인 것의 개수는?',
    cnt,
    [all, all - n, cnt + n, cnt - n, cnt + 1, cnt - 1, cnt + 6, cnt - 6],
    '일대일함수 전체에서 조건에 반대되는 경우를 빼서 세.',
    '일대일함수 전체는 $all개야. 조건을 어기는 경우를 빼면 $cnt개야.',
    min: 1,
  );
}

GenItem? _t2PieceDec(Random r) {
  final c = zI(r, -2, 3), m = rI(r, 1, 3), q2 = rI(r, -5, 5), q1 = rI(r, -5, 5);
  if ((-m * c + q2 - q1) % c != 0) return null;
  final a0 = (-m * c + q2 - q1) ~/ c;
  if (a0 >= 0 || a0 < -12) return null;
  final found = [
    for (var a = -30; a <= 30; a++)
      if (segsBijectiveR([Seg(a, q1, -inf, false, c.toDouble(), false), Seg(-m, q2, c.toDouble(), true, inf, false)])) a,
  ];
  _chk.ok(found.length == 1 && found.first == a0, true);
  return _num(
    r,
    _t2,
    'piece_dec',
    'f(x)=ax${_z(q1)} (x<${nS(c)}), f(x)=${linS(-m, q2)} (x≥${nS(c)})이 실수 전체의 집합에서 일대일대응일 때, 상수 a의 값은?',
    a0,
    [-a0, -m, a0 + 1, a0 - 1, q1, a0 - 2, a0 + 2],
    '오른쪽 구간이 감소하니까 왼쪽 구간도 감소해야 해서 a<0이야. 경계에서 값이 이어져야 해.',
    '경계 x=${nS(c)}에서 ${tS(c, 'a')}${_z(q1)}=${nS(-m * c + q2)}이니까 a=${nS(a0)}이야. a<0을 만족해.',
  );
}

GenItem? _t2PieceMax(Random r) {
  final p = rI(r, 1, 4), rr = p + rI(r, 3, 8), c = rI(r, 1, 4);
  final q1 = rI(r, -4, 4), q2 = rI(r, -4, 4);
  final okA = <int>[];
  for (var a = -30; a <= 30; a++) {
    if (segsInjective([Seg(a - p, q1, -inf, false, c.toDouble(), false), Seg(rr - a, q2, c.toDouble(), true, inf, false)])) okA.add(a);
  }
  if (okA.length < 2 || okA.last >= 30 || okA.first <= -30) return null;
  final mm = okA.last;
  int f(int x) => x < c ? (mm - p) * x + q1 : (rr - mm) * x + q2;
  final t = rI(r, -2, 3);
  final ans = f(f(t));
  return _num(
    r,
    _t2,
    'piece_max_ff',
    '정수 a에 대하여 f(x)=(a${sS(-p)})x${_z(q1)} (x<${nS(c)}), f(x)=(${nS(rr)}−a)x${_z(q2)} (x≥${nS(c)})이 일대일함수가 되도록 하는 a의 최댓값을 M이라 하자. a=M일 때, (f∘f)(${nS(t)})의 값을 구하시오.',
    ans,
    [f(t), -ans, ans + 1, ans - 1, f(f(t)) + 2, ans + 3, f(t) * 2],
    '기울기의 부호가 같아야 하고, 증가하면 경계에서 왼쪽 끝값이 오른쪽 시작값 이하여야 해.',
    '둘 다 양수이면 ${nS(p)}<a<${nS(rr)}이야. 경계 조건으로 정수 a의 최댓값은 M=${nS(mm)}이야. 그때 f(x)=${linS(mm - p, q1)} (x<${nS(c)}), ${linS(rr - mm, q2)} (x≥${nS(c)})이야. f(${nS(t)})=${nS(f(t))}이고 (f∘f)(${nS(t)})=${nS(ans)}이야.',
  );
}

GenItem? _t2CountCond(Random r) {
  final n = rI(r, 4, 6);
  final preds = <(String, bool Function(List<int>))>[
    ('f(1)<f(2)', (f) => f[0] < f[1]),
    ('f(1)이 짝수', (f) => f[0].isEven),
    ('f(1)+f(2)가 홀수', (f) => (f[0] + f[1]).isOdd),
    ('f(2)>f(3)', (f) => f[1] > f[2]),
    ('f(1)이 f(2)의 약수', (f) => f[1] % f[0] == 0),
    ('f(1)<f(2)<f(3)', (f) => f[0] < f[1] && f[1] < f[2]),
  ];
  final pr = pk<(String, bool Function(List<int>))>(r, preds);
  var cnt = 0;
  for (var a = 1; a <= n; a++) {
    for (var b = 1; b <= n; b++) {
      for (var c = 1; c <= n; c++) {
        if (a == b || b == c || a == c) continue;
        if (pr.$2([a, b, c])) cnt++;
      }
    }
  }
  if (cnt == 0) return null;
  final all = n * (n - 1) * (n - 2);
  return _num(
    r,
    _t2,
    'count_cond',
    '${_setX(3)}에서 Y={${[for (var i = 1; i <= n; i++) i].join(', ')}}로의 일대일함수 f 중 ${pr.$1}인 것의 개수는?',
    cnt,
    [all, cnt + 1, cnt - 1, all ~/ 2, cnt + 2, cnt - 2, cnt * 2],
    '일대일함수의 개수를 곱셈으로 센 뒤 조건에 맞는 경우만 골라.',
    '일대일함수 전체는 $all개야. 이 중 ${pr.$1}인 것을 세면 $cnt개야.',
    min: 1,
  );
}

// ───────── 유형 3. 그래프와 직선 y=x ─────────

GenItem? _t3SelfF3(Random r) {
  final b0 = rI(r, -8, 9);
  final t = rI(r, -4, 6);
  final found = <int>[];
  for (var a = -6; a <= 6; a++) {
    if (a == 1 || a == 0) continue;
    var ok = true;
    for (var x = -5; x <= 5; x++) {
      if (a * (a * x + b0) + b0 != x) ok = false;
    }
    if (ok) found.add(a);
  }
  _chk.ok(found.length == 1 && found.first == -1, true);
  final ans = -t + b0;
  return _num(
    r,
    _t3,
    'self_f3',
    'f(x)=ax${_z(b0)} (a≠1)에 대하여 f=$_inv일 때, f(${nS(t)})의 값은?',
    ans,
    [t + b0, b0, -ans, ans + 1, ans - 1, b0 - 1, ans + 2],
    'f=$_inv이면 f(f(x))=x야. f(f(x))=a²x+ab+b에서 a를 구해.',
    'f(f(x))=a²x+ab+b=x이니까 a²=1이고 ab+b=0이야. a≠1이라서 a=−1이야. f(x)=${linS(-1, b0)}이니까 f(${nS(t)})=${nS(ans)}이야.',
  );
}

double _fqh(int h, int v, double x) => (x - h) * (x - h) + v;

GenItem? _t3QuadMeet(Random r) {
  final h = rI(r, -3, 4);
  // f(x)=x의 해: x=h, h+1 (v=h)
  var cnt = 0;
  for (var i = 0; i <= 640; i++) {
    final x = h + i / 64.0;
    if ((_fqh(h, h, x) - x).abs() < 1e-12) cnt++;
  }
  _chk.ok(cnt == 2, true);
  final ask = r.nextInt(3);
  final what = ['x좌표의 합', 'x좌표의 곱', 'y좌표의 합'][ask];
  final ans = [2 * h + 1, h * (h + 1), 2 * h + 1][ask];
  return _num(
    r,
    _t3,
    'quad_meet',
    'f(x)=${quadS(1, -2 * h, h * h + h)} (x≥${nS(h)})의 그래프와 y=$_inv(x)의 그래프의 두 교점의 $what은?',
    ans,
    [2 * h + 1, h * (h + 1), h, h + 1, -ans, ans + 1, ans - 1, 2 * h],
    'f는 x≥${nS(h)}에서 증가하니까 교점은 f(x)=x의 해야.',
    'f(x)=x에서 (x${sS(-h)})(x${sS(-(h + 1))})=0이야. 두 해 ${nS(h)}, ${nS(h + 1)}은 둘 다 x≥${nS(h)}를 만족해. $what은 ${nS(ans)}이야.',
  );
}

GenItem? _t3PtAFinv(Random r) {
  final t = pk<int>(r, [-4, -3, -2, 2, 3, 4, 5]);
  final a0 = pk<int>(r, [2, 3, 4, 5]);
  final b0 = t * (1 - a0);
  if (b0.abs() > 20 || b0 == 0) return null;
  final u = rI(r, -3, 6);
  final w = a0 * u + b0;
  final found = [for (var a = -30; a <= 30; a++) if (a > 0 && a != 1 && a * t + b0 == t) a];
  _chk.ok(found.length == 1 && found.first == a0, true);
  return _num(
    r,
    _t3,
    'pt_a_finv',
    'f(x)=ax${_z(b0)} (a>0, a≠1)의 그래프와 y=$_inv(x)의 그래프가 점 ${_pt(t, t)}에서 만날 때, $_inv(${nS(w)})의 값은?',
    u,
    [a0, w, -u, u + 1, u - 1, a0 * w + b0, u + 2],
    '점 ${_pt(t, t)}이 f의 그래프 위에 있으니까 f(${nS(t)})=${nS(t)}로 a를 구해.',
    'f(${nS(t)})=${nS(t)}이니까 ${tS(t, 'a')}${_z(b0)}=${nS(t)}에서 a=${nS(a0)}이야. $_inv(${nS(w)})=s이면 f(s)=${nS(w)}이니까 ${linS(a0, b0).replaceAll('x', 's')}=${nS(w)}에서 s=${nS(u)}이야.',
  );
}

({int h, int v, int x0, int y0, int k, double px})? _pqSetup(Random r) {
  final h = rI(r, -1, 3), v = rI(r, -2, 4);
  final x0 = h + rI(r, 0, 4);
  final y0 = (x0 - h) * (x0 - h) + v;
  if (x0 == y0) return null;
  final k = x0 + y0;
  // 격자 탐색: x+f(x)=k 인 x≥h
  double? root;
  var cnt = 0;
  for (var i = 0; i <= 64 * 20; i++) {
    final x = h + i / 64.0;
    if ((x + _fqh(h, v, x) - k).abs() < 1e-12) {
      root = x;
      cnt++;
    }
  }
  _chk.ok(cnt == 1 && root == x0.toDouble(), true);
  return (h: h, v: v, x0: x0, y0: y0, k: k, px: root ?? 0);
}

GenItem? _t3TriXy(Random r) {
  final s = _pqSetup(r);
  if (s == null) return null;
  final cross = (s.x0 * s.x0 - s.y0 * s.y0).abs();
  if (cross % 2 != 0) return null;
  final area = cross ~/ 2;
  return _num(
    r,
    _t3,
    'tri_xy',
    'f(x)=${quadS(1, -2 * s.h, s.h * s.h + s.v)} (x≥${nS(s.h)})에 대하여 직선 x+y=${nS(s.k)} 위의 점 중 y=f(x)의 그래프 위의 점을 P, y=$_inv(x)의 그래프 위의 점을 Q라 하자. 원점 O에 대하여 삼각형 OPQ의 넓이를 구하시오.',
    area,
    [cross, area + 1, area - 1, s.x0 * s.y0, area * 2 + 1, area + 2, s.k],
    'P를 먼저 구해. Q는 P의 x좌표와 y좌표를 바꾼 점이야.',
    'x+f(x)=${nS(s.k)}에서 x=${nS(s.x0)}이니까 P=${_pt(s.x0, s.y0)}이야. Q=${_pt(s.y0, s.x0)}이야. 넓이는 ${nS(area)}이야.',
    min: 1,
  );
}

GenItem? _t3PqDist(Random r) {
  final s = _pqSetup(r);
  if (s == null) return null;
  final ask = r.nextInt(3);
  final what = ['선분 PQ의 길이의 제곱', 'Q의 x좌표', 'Q의 x좌표와 y좌표의 곱'][ask];
  final ans = [2 * (s.x0 - s.y0) * (s.x0 - s.y0), s.y0, s.x0 * s.y0][ask];
  return _num(
    r,
    _t3,
    'pq_dist',
    'f(x)=${quadS(1, -2 * s.h, s.h * s.h + s.v)} (x≥${nS(s.h)})에 대하여 직선 x+y=${nS(s.k)} 위의 점 중 y=f(x)의 그래프 위의 점을 P, y=$_inv(x)의 그래프 위의 점을 Q라 하자. $what은?',
    ans,
    [2 * (s.x0 - s.y0) * (s.x0 - s.y0), s.y0, s.x0 * s.y0, s.x0, s.k, ans + 1, ans - 1, -ans],
    '직선 x+y=k는 y=x와 수직이라서 P와 Q는 y=x에 대칭이야.',
    'x+f(x)=${nS(s.k)}에서 x=${nS(s.x0)}이니까 P=${_pt(s.x0, s.y0)}이고 Q=${_pt(s.y0, s.x0)}이야. $what은 ${nS(ans)}이야.',
  );
}

const _viewTrue = [
  'y=f(x)와 y=f⁻¹(x)의 교점은 직선 y=x 위에 있다.',
  'f(a)=b이면 f⁻¹(b)=a이다.',
  'y=f(x)와 y=f⁻¹(x)의 그래프는 직선 y=x에 대하여 대칭이다.',
  '모든 실수 x에 대하여 (f⁻¹∘f)(x)=x이다.',
  '방정식 f(x)=x의 해는 두 그래프의 교점의 x좌표이다.',
  'f(a)=a이면 f⁻¹(a)=a이다.',
];
const _viewFalse = [
  'y=f(x)와 y=f⁻¹(x)의 그래프는 항상 만난다.',
  'f(a)=b이면 f⁻¹(a)=b이다.',
  'y=f(x)와 y=f⁻¹(x)의 그래프는 항상 평행하다.',
  '두 그래프의 교점은 항상 한 개이다.',
  'f⁻¹(x)=1/f(x)이다.',
  'f⁻¹(a)=b이면 f(a)=b이다.',
];

GenItem? _t3ViewYx(Random r) {
  final nT = rI(r, 1, 2);
  final ts = [..._viewTrue]..shuffle(r);
  final fs = [..._viewFalse]..shuffle(r);
  final items = <(String, bool)>[
    for (var i = 0; i < nT; i++) (ts[i], true),
    for (var i = 0; i < 3 - nT; i++) (fs[i], false),
  ]..shuffle(r);
  final correct = GenKit.combo([for (var i = 0; i < 3; i++) if (items[i].$2) i]);
  return txtI(
    r,
    _t3,
    'view_yx',
    '증가하는 일대일대응 f에 대하여 옳은 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${_names[i]}. ${items[i].$1}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '증가하는 함수와 역함수의 교점은 y=x 위에 있고, 두 그래프는 y=x에 대하여 대칭이야. 반례를 찾아 거짓을 판정해.',
    '${[for (var i = 0; i < 3; i++) '${_names[i]}은 ${items[i].$2 ? '맞아' : '틀려'}'].join(', ')}. 답은 $correct이야.',
  );
}

// ───────── 유형 4. 합성·역함수 다조건 추론 ─────────

GenItem? _t4PermChain(Random r) {
  for (var tr = 0; tr < 60; tr++) {
    final n = rI(r, 3, 5);
    final s = [for (var i = 1; i <= n; i++) i]..shuffle(r);
    final a = rI(r, 1, n);
    final b = s[a - 1], c = s[b - 1];
    if (a == b || b == c || a == c) continue;
    final conds = <(int, int)>[(a, b), (b, c)];
    final extra = <int>[];
    if (n > 3 && r.nextBool()) {
      final d = rI(r, 1, n);
      if (d != a && d != b) {
        conds.add((d, s[d - 1]));
        extra.add(d);
      }
    }
    final x = rI(r, 1, n);
    if (conds.any((e) => e.$1 == x)) continue;
    final vals = <int>{};
    for (final p in _perms(n)) {
      if (conds.every((e) => p[e.$1 - 1] == e.$2)) vals.add(p[x - 1]);
    }
    if (vals.length != 1) continue;
    final ans = vals.first;
    final cs = 'f($a)=$b, (f∘f)($a)=$c${extra.isEmpty ? '' : ', f(${extra.first})=${s[extra.first - 1]}'}';
    return _num(
      r,
      _t4,
      'perm_chain',
      '집합 ${_setX(n)}에서 자기 자신으로의 일대일대응 f가 $cs일 때, f($x)의 값은?',
      ans,
      [for (var i = 0; i <= n + 1; i++) i],
      'f(a)=b이면 (f∘f)(a)=f(b)야. 일대일대응이라 같은 값은 한 번만 쓸 수 있어.',
      'f($a)=$b이고 (f∘f)($a)=f($b)=$c이야. 일대일대응이니까 남은 값이 차례로 정해져서 f($x)=$ans이야.',
      min: 0,
    );
  }
  return null;
}

GenItem? _t4PermInv(Random r) {
  for (var tr = 0; tr < 60; tr++) {
    final n = rI(r, 4, 5);
    final s = [for (var i = 1; i <= n; i++) i]..shuffle(r);
    final a = rI(r, 1, n), c = rI(r, 1, n);
    if (a == c) continue;
    final b = s[a - 1], d = s.indexOf(c) + 1; // f(d)=c
    if (d == a || b == c) continue;
    final conds = <(int, int)>[(a, b), (d, c)];
    final used = <int>{a, d};
    for (var k = 0; k < n - 3; k++) {
      final e = rI(r, 1, n);
      if (used.add(e)) conds.add((e, s[e - 1]));
    }
    final x = rI(r, 1, n);
    if (conds.any((e) => e.$2 == x)) continue;
    final vals = <int>{};
    for (final p in _perms(n)) {
      if (conds.every((e) => p[e.$1 - 1] == e.$2)) vals.add(p.indexOf(x) + 1);
    }
    if (vals.length != 1) continue;
    final ans = vals.first;
    final cs = [
      'f($a)=$b',
      '$_inv($c)=$d',
      for (var i = 2; i < conds.length; i++) 'f(${conds[i].$1})=${conds[i].$2}',
    ].join(', ');
    return _num(
      r,
      _t4,
      'perm_inv_val',
      '집합 ${_setX(n)}에서 자기 자신으로의 일대일대응 f가 $cs일 때, $_inv($x)의 값은?',
      ans,
      [for (var i = 0; i <= n + 1; i++) i],
      '$_inv(p)=q이면 f(q)=p야. 알려진 값을 지우면서 남은 값을 찾아.',
      '$_inv($x)의 값은 f(y)=$x인 y야. 조건에서 쓰인 값을 빼고 남은 곳을 채우면 $_inv($x)=$ans이야.',
      min: 0,
    );
  }
  return null;
}

GenItem? _t4PermCount(Random r) {
  final n = rI(r, 4, 5);
  final preds = <(String, bool Function(List<int>))>[
    ('f∘f가 항등함수', (p) => [for (var i = 0; i < p.length; i++) p[p[i] - 1] == i + 1].every((e) => e)),
    ('f(1)≠1이고 f(2)≠2', (p) => p[0] != 1 && p[1] != 2),
    ('모든 x에 대하여 f(x)≠x', (p) => [for (var i = 0; i < p.length; i++) p[i] != i + 1].every((e) => e)),
    ('f(1)<f(2)<f(3)', (p) => p[0] < p[1] && p[1] < p[2]),
    ('f(1)=1 또는 f(2)=2', (p) => p[0] == 1 || p[1] == 2),
    ('(f∘f)(1)=1', (p) => p[p[0] - 1] == 1),
  ];
  final pr = pk<(String, bool Function(List<int>))>(r, preds);
  final cnt = _perms(n).where(pr.$2).length;
  var fact = 1;
  for (var i = 2; i <= n; i++) {
    fact *= i;
  }
  return _num(
    r,
    _t4,
    'perm_count',
    '집합 ${_setX(n)}에서 자기 자신으로의 일대일대응 f 중 ${pr.$1}인 것의 개수는?',
    cnt,
    [fact, cnt + 1, cnt - 1, fact ~/ 2, cnt + 2, cnt - 2, cnt * 2],
    '일대일대응은 모두 n!개야. 조건에 맞는 것만 골라서 세.',
    '${pr.$1}인 일대일대응을 하나씩 따져 세면 $cnt개야.',
    min: 1,
  );
}

GenItem? _t4PermCondCount(Random r) {
  final n = rI(r, 4, 5);
  final a = rI(r, 1, n), b = rI(r, 1, n), c = rI(r, 1, n), d = rI(r, 1, n);
  if (a == c || b == d) return null;
  final cnt = _perms(n).where((p) => p[a - 1] == b && p[c - 1] != d).length;
  if (cnt == 0) return null;
  var fact = 1;
  for (var i = 2; i <= n; i++) {
    fact *= i;
  }
  return _num(
    r,
    _t4,
    'perm_cond_count',
    '집합 ${_setX(n)}에서 자기 자신으로의 일대일대응 f 중 f($a)=$b이고 f($c)≠$d인 것의 개수는?',
    cnt,
    [fact ~/ n, fact, cnt + 1, cnt - 1, cnt + 2, cnt * 2, cnt - 2],
    'f($a)=$b인 것을 먼저 센 다음 f($c)=$d인 경우를 빼.',
    'f($a)=$b인 일대일대응은 ${fact ~/ n}개야. 이 중 f($c)=$d인 것을 빼면 $cnt개야.',
    min: 1,
  );
}

({List<int> f, List<int> g, String table}) _tab(Random r, int n) {
  final f = [for (var i = 1; i <= n; i++) i]..shuffle(r);
  final g = [for (var i = 1; i <= n; i++) i]..shuffle(r);
  final xs = [for (var i = 1; i <= n; i++) i].join(' | ');
  final table = 'x | $xs\nf(x) | ${f.join(' | ')}\ng(x) | ${g.join(' | ')}';
  return (f: f, g: g, table: table);
}

int _at(List<int> p, int x) => p[x - 1];
int _invAt(List<int> p, int y) => p.indexOf(y) + 1;

GenItem? _t4PermTab(Random r) {
  const n = 4;
  final t = _tab(r, n);
  final k = rI(r, 1, n);
  final kind = r.nextInt(3);
  late String ex;
  late int ans;
  if (kind == 0) {
    ex = '($_inv∘g)($k)';
    ans = _invAt(t.f, _at(t.g, k));
  } else if (kind == 1) {
    ex = '(g⁻¹∘f)($k)';
    ans = _invAt(t.g, _at(t.f, k));
  } else {
    ex = '(f∘g⁻¹)($k)';
    ans = _at(t.f, _invAt(t.g, k));
  }
  // 전수 확인: 정의대로 값을 찾는다.
  var brute = -1;
  for (var y = 1; y <= n; y++) {
    if (kind == 0 && _at(t.f, y) == _at(t.g, k)) brute = y;
    if (kind == 1 && _at(t.g, y) == _at(t.f, k)) brute = y;
    if (kind == 2) {
      for (var z = 1; z <= n; z++) {
        if (_at(t.g, z) == k && _at(t.f, z) == y) brute = y;
      }
    }
  }
  _chk.ok(brute == ans, true);
  return _num(
    r,
    _t4,
    'perm_tab',
    '집합 ${_setX(n)}에서 자기 자신으로의 일대일대응 f, g가 다음 표와 같을 때, $ex의 값은?\n${t.table}',
    ans,
    [1, 2, 3, 4, 5, 0],
    '역함수의 값은 표에서 함숫값이 주어진 값인 x를 찾아서 구해.',
    '표를 읽으면 $ex=$ans이야.',
    min: 0,
  );
}

// ───────── 유형 5. 합성의 역함수 함숫값 ─────────

GenItem? _t5InvLin(Random r) {
  final p = pk<int>(r, [1, 1, 2, 3, -1, -2]), q = zI(r, -6, 6);
  final u = pk<int>(r, [2, 3, 1, -1, -2]), v = zI(r, -5, 5);
  if (p == 1 && u == 1) return null;
  final x0 = rI(r, -4, 6);
  final w = p * (u * x0 + v) + q;
  final found = [for (var x = -300; x <= 300; x++) if (p * (u * x + v) + q == w) x];
  _chk.ok(found.length == 1 && found.first == x0, true);
  return _num(
    r,
    _t5,
    'inv_lin',
    'f(x)=${linS(p, q)}, g(x)=${linS(u, v)}일 때, (f∘g)⁻¹(${nS(w)})의 값은?',
    x0,
    [-x0, w, x0 + 1, x0 - 1, (w - q) ~/ (p == 0 ? 1 : p), x0 + 2, x0 - 2],
    '(f∘g)⁻¹=g⁻¹∘f⁻¹야. 순서를 바꿔서 f⁻¹을 먼저 적용해.',
    '(f∘g)(x)=f(g(x))=${nS(w)}를 풀면 x=${nS(x0)}이야. 같은 값을 g⁻¹(f⁻¹(${nS(w)}))로도 구할 수 있어.',
  );
}

GenItem? _t5InvStep(Random r) {
  final p = pk<int>(r, [2, 3, -2, 4]), q = zI(r, -6, 6);
  final u = pk<int>(r, [2, 3, -2, 4, -3]), v = zI(r, -5, 5);
  final x0 = rI(r, -4, 6);
  final s = u * x0 + v; // g(x0)
  final w = p * s + q;
  final found = [for (var x = -300; x <= 300; x++) if (u * x + v == (w - q) ~/ p && (w - q) % p == 0) x];
  _chk.ok(found.length == 1 && found.first == x0, true);
  return _num(
    r,
    _t5,
    'inv_step',
    'f(x)=${linS(p, q)}, g(x)=${linS(u, v)}일 때, g⁻¹($_inv(${nS(w)}))의 값은?',
    x0,
    [-x0, s, w, x0 + 1, x0 - 1, x0 + 2],
    'g⁻¹($_inv(w))는 안쪽 $_inv(w)를 먼저 구하고 그 값에 g⁻¹을 적용해.',
    '$_inv(${nS(w)})=t이면 ${linS(p, q).replaceAll('x', 't')}=${nS(w)}에서 t=${nS(s)}이야. g⁻¹(${nS(s)})=y이면 ${linS(u, v).replaceAll('x', 'y')}=${nS(s)}에서 y=${nS(x0)}이야.',
  );
}

GenItem? _t5QuadInv(Random r) {
  final h = rI(r, -2, 3), v = rI(r, -3, 4);
  final u = pk<int>(r, [2, 3, -1, -2]), vv = zI(r, -5, 5);
  final x0 = h + rI(r, 0, 4);
  int f(int x) => (x - h) * (x - h) + v;
  final w = u * f(x0) + vv;
  final found = [for (var x = h; x <= h + 40; x++) if (u * f(x) + vv == w) x];
  _chk.ok(found.length == 1 && found.first == x0, true);
  return _num(
    r,
    _t5,
    'quad_inv',
    'f(x)=${quadS(1, -2 * h, h * h + v)} (x≥${nS(h)}), g(x)=${linS(u, vv)}일 때, (g∘f)⁻¹(${nS(w)})의 값은?',
    x0,
    [f(x0), -x0 + 2 * h, x0 + 1, x0 - 1, w, x0 + 2, x0 - 2],
    '(g∘f)⁻¹(w)=x는 g(f(x))=w와 같아. f의 정의역 조건으로 해를 골라.',
    'g(f(x))=${nS(w)}에서 f(x)=${nS(f(x0))}이야. ${quadS(1, -2 * h, h * h + v - f(x0))}=0을 풀면 x=${nS(x0)}이고 x≥${nS(h)}를 만족해.',
  );
}

GenItem? _t5TabInv(Random r) {
  const n = 5;
  final t = _tab(r, n);
  final k = rI(r, 1, n);
  final ans = _invAt(t.g, _invAt(t.f, k)); // (f∘g)⁻¹(k)=g⁻¹(f⁻¹(k))
  var brute = -1;
  for (var x = 1; x <= n; x++) {
    if (_at(t.f, _at(t.g, x)) == k) brute = x;
  }
  _chk.ok(brute == ans, true);
  return _num(
    r,
    _t5,
    'tab_inv',
    '집합 ${_setX(n)}에서 자기 자신으로의 일대일대응 f, g가 다음 표와 같을 때, (f∘g)⁻¹($k)의 값은?\n${t.table}',
    ans,
    [1, 2, 3, 4, 5, 0],
    '(f∘g)⁻¹(k)=x는 f(g(x))=k와 같아. 표에서 거꾸로 찾아.',
    'f(g(x))=$k인 x를 표에서 찾으면 x=$ans이야.',
    min: 0,
  );
}

GenItem? _t5ThreeInv(Random r) {
  final p = pk<int>(r, [1, 2, -1, 3]), q = zI(r, -5, 5);
  final u = pk<int>(r, [1, 2, -1, -2]), v = zI(r, -5, 5);
  final a = pk<int>(r, [1, 2, -1, 3]), b = zI(r, -4, 4);
  if (p == 1 && u == 1 && a == 1) return null;
  final x0 = rI(r, -3, 5);
  final w = p * (u * (a * x0 + b) + v) + q;
  final found = [for (var x = -300; x <= 300; x++) if (p * (u * (a * x + b) + v) + q == w) x];
  _chk.ok(found.length == 1 && found.first == x0, true);
  return _num(
    r,
    _t5,
    'three_inv',
    'f(x)=${linS(p, q)}, g(x)=${linS(u, v)}, h(x)=${linS(a, b)}일 때, (f∘g∘h)⁻¹(${nS(w)})의 값은?',
    x0,
    [-x0, w, x0 + 1, x0 - 1, x0 + 2, x0 - 2],
    '(f∘g∘h)⁻¹(w)=x는 f(g(h(x)))=w와 같아. 바깥쪽부터 풀어.',
    'f(g(h(x)))=${nS(w)}를 바깥쪽부터 풀면 x=${nS(x0)}이야.',
  );
}

GenItem? _t5InvEqA(Random r) {
  final h = rI(r, -2, 3), v = rI(r, -3, 4);
  final p = pk<int>(r, [2, 3, 1, -1, -2]), q = zI(r, -6, 6);
  final k = h + rI(r, 0, 4);
  int g(int x) => (x - h) * (x - h) + v;
  final a0 = p * g(k) + q;
  final found = <int>[];
  for (var a = -400; a <= 400; a++) {
    for (var x = h; x <= h + 30; x++) {
      if (p * g(x) + q == a && x == k) found.add(a);
    }
  }
  _chk.ok(found.length == 1 && found.first == a0, true);
  return _num(
    r,
    _t5,
    'inv_eq_a',
    'f(x)=${linS(p, q)}, g(x)=${quadS(1, -2 * h, h * h + v)} (x≥${nS(h)})에 대하여 (f∘g)⁻¹(a)=${nS(k)}일 때, a의 값은?',
    a0,
    [g(k), -a0, a0 + 1, a0 - 1, p * k + q, a0 + 2, a0 - 2],
    '(f∘g)⁻¹(a)=k는 (f∘g)(k)=a와 같아.',
    '(f∘g)(${nS(k)})=f(g(${nS(k)}))=f(${nS(g(k))})=${nS(a0)}이니까 a=${nS(a0)}이야.',
  );
}

PracticeItem _fx(String t, String stem, String c, List<String> w, String l, String rt) => advFixed(t, stem, c, w, l, rt);

List<PracticeItem> _fixed() => [
  _fx(_t1, 'f(x)=3x−2, g(x)=x²−1일 때, (g∘f⁻¹)(7)의 값은?', '8', ['−1', '3', '7', '48'], '(g∘f⁻¹)(a)는 f⁻¹(a)=t로 놓고 f(t)=a에서 t를 구해.', 'f⁻¹(7)=t이면 3t−2=7에서 t=3이야. g(3)=9−1=8이야.'),
  _fx(_t1, '일차함수 f(x)=ax+b (a>0)에 대하여 (f∘f)(x)=4x+9일 때, f(1)의 값은?', '5', ['3', '4', '7', '9'], '(f∘f)(x)=a²x+ab+b야. 계수를 비교해.', '(f∘f)(x)=a²x+ab+b이니까 a²=4이고 ab+b=9야. a>0이라서 a=2이고 3b=9에서 b=3이야. 그러니까 f(1)=5야.'),
  _fx(_t1, 'f(x)=3x−1, g(x)=x²+a에 대하여 (f⁻¹∘g)(1)=2일 때, (g∘f)(2)의 값은?', '29', ['5', '13', '20', '25'], '(f⁻¹∘g)(1)=2는 g(1)=f(2)와 같아.', '(f⁻¹∘g)(1)=2는 g(1)=f(2)와 같아. f(2)=5이니까 1+a=5에서 a=4야. (g∘f)(2)=g(5)=25+4=29야.'),
  _fx(_t1, 'f(x)=x²−2x+3 (x≥1)과 일차함수 g(x)=ax+b에 대하여 (f⁻¹∘g)(1)=3, (f⁻¹∘g)(2)=2일 때, (g∘f)(3)의 값을 구하시오.', '−9', ['9', '−3', '−18', '3'], '(f⁻¹∘g)(x)=m은 g(x)=f(m)과 같아.', '(f⁻¹∘g)(1)=3이면 g(1)=f(3)=6이야. (f⁻¹∘g)(2)=2이면 g(2)=f(2)=3이야. a+b=6, 2a+b=3이니까 a=−3, b=9이고 g(x)=−3x+9야. f(3)=6이니까 (g∘f)(3)=g(6)=−18+9=−9야.'),
  _fx(_t2, '정의역과 공역이 모두 실수 전체인 함수 f(x)=(a−2)x+1이 일대일대응이 되도록 하는 정수 a (−3≤a≤3)의 개수는?', '6', ['3', '5', '7', '8'], '일차함수가 일대일대응이려면 기울기가 0이 아니어야 해.', '기울기 a−2가 0이 아니어야 하니까 a≠2야. −3부터 3까지의 정수는 7개이고 그중 2를 빼면 6개야.'),
  _fx(_t2, 'X={1, 2, 3}에서 Y={1, 2, 3, 4, 5}로의 일대일함수 f 중 f(1)≠1인 것의 개수는?', '48', ['12', '36', '45', '60'], '일대일함수 전체에서 f(1)=1인 경우를 빼서 세.', '일대일함수 전체는 5×4×3=60개야. f(1)=1이면 f(2)는 4가지, f(3)은 3가지라서 12개야. 따라서 60−12=48개야.'),
  _fx(_t2, 'f(x)=ax+7 (x<2), f(x)=−2x+3 (x≥2)이 실수 전체의 집합에서 일대일대응일 때, 상수 a의 값은?', '−4', ['−8', '−2', '2', '4'], '오른쪽 구간이 감소하니까 왼쪽 구간도 감소해야 해.', '오른쪽 구간은 감소하니까 왼쪽 구간도 감소해야 해서 a<0이야. 경계에서 값이 이어져야 하니까 2a+7=−4+3=−1에서 a=−4야. a<0을 만족해.'),
  _fx(_t2, '정수 a에 대하여 f(x)=(a−2)x+1 (x<3), f(x)=(8−a)x−2 (x≥3)이 일대일함수가 되도록 하는 a의 최댓값을 M이라 하자. a=M일 때, (f∘f)(1)의 값을 구하시오.', '10', ['3', '7', '13', '16'], '기울기의 부호가 같아야 하고, 증가하면 왼쪽 끝값이 오른쪽 시작값 이하여야 해.', '두 기울기의 부호가 같아야 해. 둘 다 양수이면 2<a<8이고, 둘 다 음수이면 a<2이고 a>8이라서 불가능해. 증가하니까 왼쪽 끝값 3(a−2)+1=3a−5가 오른쪽 시작값 3(8−a)−2=22−3a 이하여야 해. 3a−5≤22−3a에서 a≤9/2이니까 2<a≤4.5야. 정수 a=3, 4이고 M=4야. f(x)=2x+1 (x<3), f(x)=4x−2 (x≥3)이야. f(1)=3이고 f(3)=10이니까 (f∘f)(1)=10이야.'),
  _fx(_t3, 'f(x)=ax+4 (a≠1)에 대하여 f=f⁻¹일 때, f(3)의 값은?', '1', ['−1', '3', '4', '7'], 'f=f⁻¹이면 f(f(x))=x야.', 'f=f⁻¹이면 f(f(x))=x야. f(f(x))=a²x+ab+b이니까 a²=1이고 ab+b=0이야. a≠1이라서 a=−1이야. f(x)=−x+4이니까 f(3)=1이야.'),
  _fx(_t3, 'f(x)=x²+2x (x≥−1)의 그래프와 y=f⁻¹(x)의 그래프의 두 교점의 x좌표의 합은?', '−1', ['−2', '0', '1', '2'], 'f가 증가하니까 교점은 f(x)=x의 해야.', 'f(x)=(x+1)²−1이고 x≥−1에서 증가해. 교점은 f(x)=x의 해야. x²+x=0에서 x=0 또는 x=−1이야. 둘 다 x≥−1을 만족하니까 합은 −1이야.'),
  _fx(_t3, 'f(x)=ax−4 (a>0, a≠1)의 그래프와 y=f⁻¹(x)의 그래프가 점 (2, 2)에서 만날 때, f⁻¹(8)의 값은?', '4', ['2', '3', '6', '8'], '점 (2, 2)가 f의 그래프 위에 있으니까 f(2)=2야.', '점 (2, 2)가 y=f(x) 위에 있으니까 f(2)=2a−4=2에서 a=3이야. f(x)=3x−4야. f⁻¹(8)=t이면 3t−4=8에서 t=4야.'),
  _fx(_t3, 'f(x)=x²−2x+2 (x≥1)에 대하여 직선 x+y=8이 y=f(x)의 그래프와 만나는 점을 P, y=f⁻¹(x)의 그래프와 만나는 점을 Q라 하자. 원점 O에 대하여 삼각형 OPQ의 넓이를 구하시오.', '8', ['4', '16', '12', '6'], 'P를 먼저 구해. Q는 P의 x좌표와 y좌표를 바꾼 점이야.', 'y=f(x)와 직선이 만나는 점은 x+x²−2x+2=8에서 x²−x−6=0이니까 x=3 또는 x=−2야. 정의역 x≥1이라서 x=3이고 P(3, 5)야. 직선 x+y=8은 직선 y=x와 수직이라서 f⁻¹ 위의 점 Q는 P의 x좌표와 y좌표를 바꾼 (5, 3)이야. 삼각형 OPQ의 넓이는 (1/2)|3×3−5×5|=8이야.'),
  _fx(_t4, '집합 {1, 2, 3}에서 자기 자신으로의 일대일대응 f가 f(1)=2, (f∘f)(1)=3일 때, f(3)의 값은?', '1', ['2', '3', '0', '4'], 'f(1)=2이면 (f∘f)(1)=f(2)야.', 'f(1)=2이고 (f∘f)(1)=f(2)=3이야. 일대일대응이니까 남은 값 1이 f(3)이야.'),
  _fx(_t5, 'f(x)=x+4, g(x)=2x일 때, (f∘g)⁻¹(10)의 값은?', '3', ['1', '2', '4', '5'], '(f∘g)⁻¹=g⁻¹∘f⁻¹야.', '(f∘g)(x)=2x+4이고 역함수는 (x−4)/2야. (10−4)/2=3이야.'),
];

AdvUnit buildUnit53() => AdvUnit(
  levelId: 'H-FN-53',
  title: '함수 일반 실전 [심화]',
  groupLabel: '함수 일반 실전',
  tail: '합성과 역함수는 안쪽부터 한 겹씩 풀고, 구간식은 기울기 부호와 경계값 두 줄로 정리해.',
  check: _chk,
  fixed: _fixed(),
  defs: [
    AdvTypeDef(_t1, '합성·역함수의 값과 식', {
      'g_finv_val': _t1GFinvVal,
      'ff_lin': _t1FfLin,
      'finv_g_a': _t1FinvGA,
      'two_cond_g': _t1TwoCondG,
      'ff_three': _t1FfThree,
    }),
    AdvTypeDef(_t2, '일대일(대응)과 개수', {
      'lin_count': _t2LinCount,
      'count_neq': _t2CountNeq,
      'piece_dec': _t2PieceDec,
      'piece_max_ff': _t2PieceMax,
      'count_cond': _t2CountCond,
    }),
    AdvTypeDef(_t3, '그래프와 직선 y=x', {
      'self_f3': _t3SelfF3,
      'quad_meet': _t3QuadMeet,
      'pt_a_finv': _t3PtAFinv,
      'tri_xy': _t3TriXy,
      'pq_dist': _t3PqDist,
      'view_yx': _t3ViewYx,
    }),
    AdvTypeDef(_t4, '합성·역함수 다조건 추론', {
      'perm_chain': _t4PermChain,
      'perm_inv_val': _t4PermInv,
      'perm_count': _t4PermCount,
      'perm_cond_count': _t4PermCondCount,
      'perm_tab': _t4PermTab,
    }),
    AdvTypeDef(_t5, '합성의 역함수 함숫값', {
      'inv_lin': _t5InvLin,
      'inv_step': _t5InvStep,
      'quad_inv': _t5QuadInv,
      'tab_inv': _t5TabInv,
      'three_inv': _t5ThreeInv,
      'inv_eq_a': _t5InvEqA,
    }),
  ],
);
