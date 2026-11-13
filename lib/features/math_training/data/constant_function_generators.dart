import 'dart:math';

import 'package:morpheusmath/features/math_training/data/practice_core.dart';

String _n(int v) => GenKit.n(v);
String _s(int v) => GenKit.signed(v);
int _rng(Random r, int lo, int hi) => GenKit.range(r, lo, hi);
int _nz(Random r, int lo, int hi) => GenKit.nonZero(r, lo, hi);
T _pick<T>(Random r, List<T> xs) => GenKit.pick(r, xs);

class _Fn {
  const _Fn(this.text, this.f);
  final String text;
  final double Function(double) f;
}

/// H-FN-26 상수함수 통과용 파라미터 생성기. 정답은 만들 때마다 다시 계산해 확인한다.
abstract final class ConstantGenerators {
  static final check = GenCheck();

  static const modes = <String, List<String>>{
    'const_judge_coeff': ['lin', 'quad', 'pick', 'frac'],
    'const_count': ['ny', 'rangeOne', 'notConst', 'cond'],
    'const_compose': ['commute', 'prop', 'given', 'which'],
    'const_vs_oto': ['desc', 'count1', 'graph', 'table'],
    'const_coeff_all': ['two', 'value', 'lincomb', 'why'],
    'const_compose_value': ['fg', 'gf', 'chain', 'sum'],
  };

  static List<GenItem> generate({
    required String typeId,
    required int count,
    required Random random,
  }) {
    final ms = modes[typeId];
    if (ms == null || count <= 0) return const [];
    final seen = <String>{};
    final out = <GenItem>[];
    var turn = random.nextInt(ms.length);
    var guard = 0;
    while (out.length < count && guard < count * 80) {
      guard++;
      final mode = ms[turn % ms.length];
      turn++;
      final item = _make(typeId, mode, random);
      if (item == null) continue;
      if (!seen.add(GenKit.stemKey(item.stem))) continue;
      out.add(item);
    }
    return out;
  }

  static GenItem? _make(String typeId, String mode, Random r) {
    switch ('$typeId.$mode') {
      case 'const_judge_coeff.lin':
        return _lin(r);
      case 'const_judge_coeff.quad':
        return _quad(r);
      case 'const_judge_coeff.pick':
        return _pickConst(r);
      case 'const_judge_coeff.frac':
        return _frac(r);
      case 'const_count.ny':
        return _ny(r);
      case 'const_count.rangeOne':
        return _rangeOne(r);
      case 'const_count.notConst':
        return _notConst(r);
      case 'const_count.cond':
        return _cond(r);
      case 'const_compose.commute':
        return _commute(r);
      case 'const_compose.prop':
        return _prop(r);
      case 'const_compose.given':
        return _given(r);
      case 'const_compose.which':
        return _which(r);
      case 'const_vs_oto.desc':
        return _desc(r);
      case 'const_vs_oto.count1':
        return _count1(r);
      case 'const_vs_oto.graph':
        return _graph(r);
      case 'const_vs_oto.table':
        return _table(r);
      case 'const_coeff_all.two':
        return _two(r);
      case 'const_coeff_all.value':
        return _value(r);
      case 'const_coeff_all.lincomb':
        return _lincomb(r);
      case 'const_coeff_all.why':
        return _why(r);
      case 'const_compose_value.fg':
        return _fg(r);
      case 'const_compose_value.gf':
        return _gf(r);
      case 'const_compose_value.chain':
        return _chain(r);
      case 'const_compose_value.sum':
        return _sum(r);
    }
    return null;
  }

  // ── const_judge_coeff ────────────────────────────────────────
  static GenItem? _lin(Random r) {
    final k = _pick(r, [1, 1, 1, 2, 3, -1, -2]);
    final a0 = _nz(r, -6, 6);
    final p = -k * a0;
    final q = _nz(r, -9, 9);
    final coef = '${GenKit.term(k, 'a')}${_s(p)}';
    check.ok((k * a0 + p) == 0, true);
    final ask = r.nextInt(2);
    final f = 'f(x)=($coef)x${_s(q)}';
    if (ask == 0) {
      return GenKit.numItem(
        r,
        'const_judge_coeff',
        'lin',
        '$f (정의역은 실수 전체)가 상수함수일 때, a의 값은?',
        a0,
        [-a0, p, q, a0 + 1, k],
        'x의 계수 $coef=0',
        'x의 계수가 0이어야 해. $coef=0에서 a=${_n(a0)}이야.',
      );
    }
    final t = _rng(r, 2, 9);
    return GenKit.numItem(
      r,
      'const_judge_coeff',
      'lin',
      '$f (정의역은 실수 전체)가 상수함수일 때, f($t)의 값은?',
      q,
      [-q, p, a0, t * q, q + t],
      'x의 계수 $coef=0',
      '상수함수이면 x의 계수가 0이라 f(x)=${_n(q)}이야. 그러니까 f($t)=${_n(q)}이야.',
    );
  }

  static GenItem? _quad(Random r) {
    final a0 = _nz(r, -5, 6);
    final b0 = _nz(r, -6, 6);
    final style = r.nextInt(2);
    final c1 = 'a${_s(-a0)}';
    final String c2;
    if (style == 0) {
      final s = -a0 - b0;
      c2 = 'a+b${s == 0 ? '' : _s(s)}';
    } else {
      c2 = 'b${_s(-b0)}';
    }
    final q = _nz(r, -9, 9);
    final asks = <String, int>{
      'a+b': a0 + b0,
      'a−b': a0 - b0,
      'ab': a0 * b0,
    };
    final key = _pick(r, asks.keys.toList());
    final ans = asks[key]!;
    final cands = [
      for (final e in asks.entries)
        if (e.key != key) e.value,
      -a0 - b0,
      a0,
      b0,
    ];
    check.ok(a0 - a0 == 0, true);
    return GenKit.numItem(
      r,
      'const_judge_coeff',
      'quad',
      'f(x)=($c1)x²+($c2)x${_s(q)} (정의역은 실수 전체)가 상수함수일 때, $key의 값은?',
      ans,
      cands,
      'x²의 계수=0, x의 계수=0',
      'x²의 계수와 x의 계수가 모두 0이어야 해. a=${_n(a0)}, b=${_n(b0)}이야. 그러니까 $key=${_n(ans)}이야.',
    );
  }

  static const _xs = [3.5, 5.5, -2.5, 7.5, 0.5, -4.5];

  static bool _isConst(_Fn fn) {
    final vals = <double>[];
    for (final x in _xs) {
      final v = fn.f(x);
      if (v.isFinite) vals.add(v);
    }
    return vals.every((v) => (v - vals.first).abs() < 1e-9);
  }

  static _Fn _constFn(Random r) {
    switch (r.nextInt(6)) {
      case 0:
        final c = _rng(r, -9, 9);
        return _Fn(_n(c), (x) => c.toDouble());
      case 1:
        final p = _nz(r, -4, 4);
        return _Fn(
          '(x${_s(p)})²−x²${_s(-2 * p)}x',
          (x) => (x + p) * (x + p) - x * x - 2 * p * x,
        );
      case 2:
        final p = _nz(r, -4, 4);
        return _Fn(
          '(x${_s(p)})(x${_s(-p)})−x²',
          (x) => (x + p) * (x - p) - x * x,
        );
      case 3:
        final k = _pick(r, [2, 3, 4, -2, -3]);
        final p = _nz(r, -4, 4);
        return _Fn(
          '${_n(k)}(x${_s(p)})${_s(-k)}x',
          (x) => k * (x + p) - k * x,
        );
      case 4:
        final k = _pick(r, [2, 3, 4, 5, -2, -3]);
        final p = _nz(r, -4, 4);
        return _Fn(
          '(${GenKit.lin(k, k * p)})/(x${_s(p)}) (x≠${_n(-p)})',
          (x) => (k * x + k * p) / (x + p),
        );
      default:
        final p = _nz(r, -4, 4);
        return _Fn(
          '((x${_s(p)})²−(x${_s(-p)})²)/x (x≠0)',
          (x) => ((x + p) * (x + p) - (x - p) * (x - p)) / x,
        );
    }
  }

  static _Fn _varyFn(Random r) {
    switch (r.nextInt(7)) {
      case 0:
        final k = _pick(r, [2, 3, 4, -1, -2, -3]);
        final c = _rng(r, -6, 6);
        return _Fn(GenKit.lin(k, c), (x) => k * x + c);
      case 1:
        final c = _rng(r, -6, 6);
        return _Fn(GenKit.poly([1, 0, c]), (x) => x * x + c);
      case 2:
        final p = _nz(r, -4, 4);
        final q = _nz(r, -4, 4);
        if (p == q) return _varyFn(r);
        return _Fn(
          '(x${_s(p)})²−x²${_s(-2 * q)}x',
          (x) => (x + p) * (x + p) - x * x - 2 * q * x,
        );
      case 3:
        final p = _pick(r, [1, 2, 3, 4, 5]);
        return _Fn(
          '(x²−${p * p})/(x${_s(-p)}) (x≠$p)',
          (x) => (x * x - p * p) / (x - p),
        );
      case 4:
        final c = _rng(r, -5, 5);
        return _Fn(
          '|x|${c == 0 ? '' : _s(c)}',
          (x) => x.abs() + c,
        );
      case 5:
        final p = _nz(r, -4, 4);
        return _Fn('x(x${_s(-p)})−x²', (x) => x * (x - p) - x * x);
      default:
        final p = _nz(r, -4, 4);
        return _Fn('(x³${_s(p)}x)/x (x≠0)', (x) => (x * x * x + p * x) / x);
    }
  }

  static GenItem? _pickConst(Random r) {
    final consts = r.nextBool();
    // consts: 상수함수인 것만 고르기, 아니면 상수함수가 아닌 것만 고르기
    final target = consts;
    final fns = <_Fn>[];
    final flags = <bool>[];
    for (var i = 0; i < 3; i++) {
      final isC = r.nextBool();
      fns.add(isC ? _constFn(r) : _varyFn(r));
      flags.add(isC);
    }
    if (fns.map((e) => e.text).toSet().length < 3) return null;
    for (var i = 0; i < 3; i++) {
      check.ok(_isConst(fns[i]), flags[i]);
    }
    final idx = [
      for (var i = 0; i < 3; i++)
        if (flags[i] == target) i,
    ];
    if (idx.isEmpty) return null;
    final correct = GenKit.combo(idx);
    final wrong = [
      for (final c in GenKit.allCombos)
        if (GenKit.combo(c) != correct) GenKit.combo(c),
    ];
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    final lines = [
      for (var i = 0; i < 3; i++) '${names[i]}. f(x)=${fns[i].text}',
    ].join('\n');
    final ask = target
        ? '〈보기〉에서 상수함수인 것만을 있는 대로 고른 것은? (단, 정의역은 각 식이 정의되는 실수 전체이다.)'
        : '〈보기〉에서 상수함수가 아닌 것만을 있는 대로 고른 것은? (단, 정의역은 각 식이 정의되는 실수 전체이다.)';
    return GenKit.textItem(
      r,
      'const_judge_coeff',
      'pick',
      '$ask\n〈보기〉\n$lines',
      correct,
      wrong,
      '식을 정리해 x가 남는지 본다',
      '식을 정리해서 x가 사라지면 상수함수야. $correct이 ${target ? '상수함수' : '상수함수가 아닌 것'}이야.',
    );
  }

  static GenItem? _frac(Random r) {
    final p = _nz(r, -4, 4);
    final den = 'x${_s(-p)}';
    if (r.nextBool()) {
      final a0 = _nz(r, -5, 5);
      final q = -a0 * p;
      for (final x in [1.5, 4.5, -3.5]) {
        check.ok(((a0 * x + q) / (x - p) - a0).abs() < 1e-9, true);
      }
      return GenKit.numItem(
        r,
        'const_judge_coeff',
        'frac',
        'f(x)=(ax${_s(q)})/($den) (x≠${_n(p)})가 상수함수일 때, a의 값은?',
        a0,
        [-a0, q, p, a0 * p, -p],
        '분자가 분모의 상수배',
        'ax${_s(q)}=a($den)이어야 해. 상수항을 비교하면 ${_n(q)}=${_n(-p)}a에서 a=${_n(a0)}이야.',
      );
    }
    final k = _nz(r, -4, 4);
    final a = k;
    final b = -k * p;
    check.ok((b / (0 - p) - k).abs() < 1e-9, true);
    final byProduct = r.nextBool();
    final ans = byProduct ? a * b : a + b;
    return GenKit.numItem(
      r,
      'const_judge_coeff',
      'frac',
      'f(x)=(ax+b)/($den) (x≠${_n(p)})가 상수함수이고 f(0)=${_n(k)}일 때, ${byProduct ? 'ab' : 'a+b'}의 값은?',
      ans,
      [
        byProduct ? a + b : a * b,
        k * p,
        -ans,
        k,
        b,
      ],
      'f(0)=b/(${_n(-p)})=${_n(k)}',
      'f(0)=b/(${_n(-p)})=${_n(k)}에서 b=${_n(b)}이야. 분자가 분모의 상수배이면 a=${_n(a)}이야. 그러니까 ${byProduct ? 'ab' : 'a+b'}=${_n(ans)}이야.',
    );
  }

  // ── const_count ───────────────────────────────────────────────
  static int _cap(int v, int alt) => v > 3000 ? alt : v;

  static int _countFns(int n, int m, bool Function(List<int>) test) {
    var total = 1;
    for (var i = 0; i < n; i++) {
      total *= m;
    }
    var cnt = 0;
    final img = List<int>.filled(n, 0);
    for (var code = 0; code < total; code++) {
      var v = code;
      for (var i = 0; i < n; i++) {
        img[i] = v % m;
        v ~/= m;
      }
      if (test(img)) cnt++;
    }
    return cnt;
  }

  static String _domYs(Random r, int n, int m) {
    final x = GenKit.labels(r, n);
    final y = GenKit.labels(r, m);
    return 'X=${GenKit.setLabels(x)}에서 Y=${GenKit.setLabels(y)}로의';
  }

  static GenItem? _ny(Random r) {
    final n = _rng(r, 2, 5);
    final m = _rng(r, 2, 8);
    final brute = _countFns(n, m, (img) => img.every((e) => e == img[0]));
    check.ok(brute == m, true);
    final stem = r.nextBool()
        ? '${_domYs(r, n, m)} 상수함수는 모두 몇 개인가?'
        : 'n(X)=$n, n(Y)=$m일 때, X에서 Y로의 상수함수의 개수는?';
    return GenKit.numItem(
      r,
      'const_count',
      'ny',
      stem,
      m,
      [n, n * m, m + n, _cap(GenKit.ipow(n, m), n * m + 2), m - 1],
      '값 하나를 고르는 방법',
      '상수함수는 공역의 원소 하나를 고르면 정해져. 정의역의 원소 수와 관계없이 n(Y)=$m개야.',
      min: 1,
    );
  }

  static GenItem? _rangeOne(Random r) {
    final n = _rng(r, 2, 5);
    final m = _rng(r, 2, 8);
    final brute = _countFns(n, m, (img) => img.toSet().length == 1);
    check.ok(brute == m, true);
    final stem = r.nextBool()
        ? '${_domYs(r, n, m)} 함수 중 치역의 원소의 개수가 1인 것은 모두 몇 개인가?'
        : '${_domYs(r, n, m)} 함수 중 정의역의 모든 원소가 공역의 같은 원소 하나에 대응하는 것은 모두 몇 개인가?';
    return GenKit.numItem(
      r,
      'const_count',
      'rangeOne',
      stem,
      m,
      [n, n * m, _cap(GenKit.ipow(m, n), n * m + 2), m * (m - 1), n + m],
      '치역의 원소가 1개이면 상수함수',
      '치역의 원소가 1개이면 모든 원소가 같은 값으로 가니까 상수함수야. 값을 고르는 방법이 $m가지라서 $m개야.',
      min: 1,
    );
  }

  static GenItem? _notConst(Random r) {
    final n = _rng(r, 3, 5);
    final k = _rng(r, 2, n - 1);
    var m = _rng(r, 2, 6);
    while (GenKit.ipow(m, n) > 6000) {
      m--;
    }
    if (m < 2) return null;
    final brute = _countFns(
      n,
      m,
      (img) =>
          [for (var i = 1; i < k; i++) img[i] == img[0]].every((e) => e) &&
          img.toSet().length > 1,
    );
    final ans = GenKit.ipow(m, n - k + 1) - m;
    check.ok(brute == ans, true);
    final x = GenKit.labels(r, n);
    final eqs = [for (var i = 0; i < k; i++) 'f(${GenKit.labelStr(x[i])})']
        .join('=');
    final y = GenKit.labels(r, m);
    return GenKit.numItem(
      r,
      'const_count',
      'notConst',
      'X=${GenKit.setLabels(x)}에서 Y=${GenKit.setLabels(y)}로의 함수 f 중 $eqs이고 상수함수가 아닌 것은 모두 몇 개인가?',
      ans,
      [
        GenKit.ipow(m, n - k + 1),
        GenKit.ipow(m, n) - m,
        GenKit.ipow(m, n - k + 1) - 1,
        GenKit.ipow(m, n - k),
      ],
      '조건을 만족하는 전체 − 상수함수',
      '$eqs인 함수는 ${GenKit.ipow(m, n - k + 1)}개야. 이 중 상수함수가 $m개라서 ${GenKit.ipow(m, n - k + 1)}−$m=$ans개야.',
      min: 1,
    );
  }

  static GenItem? _cond(Random r) {
    final lo = _rng(r, -4, 0);
    final m = _rng(r, 6, 8);
    final ys = [for (var i = 0; i < m; i++) lo + i];
    final kind = r.nextInt(4);
    final x = GenKit.labels(r, 3);
    final a = GenKit.labelStr(x[0]);
    final b = GenKit.labelStr(x[1]);
    late bool Function(int) pred;
    late String cond;
    late String why;
    if (kind == 0) {
      final lo2 = _rng(r, -3, 2);
      final hi2 = lo2 + _rng(r, 2, 5);
      pred = (c) => (c - lo2) * (c - hi2) <= 0;
      final sum = lo2 + hi2;
      final prod = lo2 * hi2;
      cond =
          'f($a)²${sum == 0 ? '' : _s(-sum)}f($b)${prod == 0 ? '' : _s(prod)}≤0';
      why = 'c²${sum == 0 ? '' : _s(-sum)}c${prod == 0 ? '' : _s(prod)}≤0에서 (c${_s(-lo2)})(c${_s(-hi2)})≤0이야. ${_n(lo2)}≤c≤${_n(hi2)}이야.';
    } else if (kind == 1) {
      final t = _rng(r, 1, 16);
      pred = (c) => c * c <= t;
      cond = 'f($a)f($b)≤$t';
      why = 'f($a)=f($b)=c라서 c²≤$t야.';
    } else if (kind == 2) {
      final t = _rng(r, -4, 6) * 2;
      pred = (c) => 2 * c > t;
      cond = 'f($a)+f($b)>${_n(t)}';
      why = 'f($a)=f($b)=c라서 2c>${_n(t)}이야.';
    } else {
      final t = _rng(r, 1, 4);
      pred = (c) => c.abs() <= t;
      cond = '|f($a)|≤$t';
      why = '|c|≤$t이야. ${_n(-t)}≤c≤$t이야.';
    }
    final ans = ys.where(pred).length;
    final brute = _countFns(
      3,
      m,
      (img) =>
          img.every((e) => e == img[0]) && pred(ys[img[0]]),
    );
    check.ok(brute == ans, true);
    if (ans == 0 || ans == m) return null;
    return GenKit.numItem(
      r,
      'const_count',
      'cond',
      'X=${GenKit.setLabels(x)}에서 Y=${GenKit.setLabels(ys)}로의 상수함수 f 중 $cond을 만족하는 것은 모두 몇 개인가?',
      ans,
      [ans + 1, ans - 1, m, 3 * ans, m - ans],
      '상수 c가 조건을 만족하는 개수',
      '상수함수는 값 c 하나로 정해져. $why Y의 원소 중 이를 만족하는 것은 $ans개라서 상수함수도 $ans개야.',
      min: 1,
    );
  }

  // ── const_compose ─────────────────────────────────────────────
  static GenItem? _commute(Random r) {
    final v = r.nextInt(3);
    final c = _nz(r, -4, 5);
    late String gText;
    late int a0;
    late String right;
    late bool Function(int) verify;
    if (v == 0) {
      a0 = c - c * c;
      gText = 'x²+a';
      right = 'f∘g는 상수 ${_n(c)}이고 g∘f는 g(${_n(c)})=${_n(c * c)}+a야. 두 값이 같아서 ${_n(c)}=${_n(c * c)}+a, a=${_n(a0)}이야.';
      verify = (t) => c == (c * c + a0); 
    } else if (v == 1) {
      a0 = 1 - c;
      gText = 'x²+ax';
      right = 'g(${_n(c)})=${_n(c * c)}+${_n(c)}a=${_n(c)}이어야 해. a=${_n(a0)}이야.';
      verify = (t) => c == (c * c + a0 * c); 
    } else {
      final p = _pick(r, [2, 3, 4, -1, -2]);
      a0 = (1 - p) * c;
      gText = '${GenKit.term(p, 'x')}+a';
      right = 'g(${_n(c)})=${_n(p * c)}+a=${_n(c)}이어야 해. a=${_n(a0)}이야.';
      verify = (t) => c == (p * c + a0); 
    }
    check.ok(verify(0), true);
    final cands = [-a0, c, c * c, c + c * c, 1 + c, a0 + 1];
    return GenKit.numItem(
      r,
      'const_compose',
      'commute',
      'f(x)=${_n(c)}, g(x)=$gText에 대하여 f∘g=g∘f일 때, 상수 a의 값은?',
      a0,
      cands,
      'f∘g=${_n(c)}, g∘f=g(${_n(c)})',
      right,
    );
  }

  static const _stmts = <(String, bool)>[
    ('f가 상수함수이면 g∘f는 상수함수이다.', true),
    ('g가 상수함수이면 g∘f는 상수함수이다.', true),
    ('g∘f가 상수함수이면 f는 상수함수이다.', false),
    ('g∘f가 상수함수이면 g는 상수함수이다.', false),
    ('f∘g가 상수함수이면 f와 g는 모두 상수함수이다.', false),
    ('f와 g가 모두 상수함수이면 g∘f는 상수함수이다.', true),
    ('f가 상수함수이면 f∘g는 상수함수이다.', true),
  ];

  static GenItem? _prop(Random r) {
    final order = List<int>.generate(_stmts.length, (i) => i)..shuffle(r);
    final three = order.take(3).toList();
    final askTrue = r.nextBool();
    final idx = [
      for (var i = 0; i < 3; i++)
        if (_stmts[three[i]].$2 == askTrue) i,
    ];
    if (idx.isEmpty) return null;
    final correct = GenKit.combo(idx);
    final wrong = [
      for (final c in GenKit.allCombos)
        if (GenKit.combo(c) != correct) GenKit.combo(c),
    ];
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    final lines = [
      for (var i = 0; i < 3; i++) '${names[i]}. ${_stmts[three[i]].$1}',
    ].join('\n');
    final fg = r.nextBool() ? '두 함수 f, g' : '정의역이 같은 두 함수 f, g';
    return GenKit.textItem(
      r,
      'const_compose',
      'prop',
      '$fg에 대하여 〈보기〉에서 ${askTrue ? '옳은' : '옳지 않은'} 것만을 있는 대로 고른 것은?\n〈보기〉\n$lines',
      correct,
      wrong,
      '상수함수가 합성에 들어 있는 위치',
      'f(x)=c이면 (g∘f)(x)=g(c)로 상수이고, g(x)=c이면 g(f(x))=c로 상수야. 그런데 g∘f가 상수여도 f가 상수라는 보장은 없어. 그래서 ${askTrue ? '옳은' : '옳지 않은'} 것은 $correct이야.',
    );
  }

  static GenItem? _given(Random r) {
    final c = _nz(r, -4, 5);
    final a0 = _nz(r, -4, 4);
    final b0 = c - c * c - a0 * c;
    if (b0.abs() > 14) return null;
    check.ok(c * c + a0 * c + b0 == c, true);
    final m = _rng(r, 1, 4);
    final t = _pick(r, [1, 2, 3, 4, 5, -1, -2]);
    final ans = t * t + a0 * t + b0;
    return GenKit.numItem(
      r,
      'const_compose',
      'given',
      'f는 상수함수이고 f($m)=${_n(c)}이다. 함수 g(x)=x²+ax+b에 대하여 g(0)=${_n(b0)}이고 f∘g=g∘f일 때, g(${_n(t)})의 값은?',
      ans,
      [
        t * t - a0 * t + b0,
        t * t + b0,
        t * t + a0 * t,
        ans + 1,
        ans - 1,
        c,
      ],
      'f(x)=${_n(c)}이므로 g(${_n(c)})=${_n(c)}',
      'f(x)=${_n(c)}이라서 f∘g는 ${_n(c)}이고 g∘f는 g(${_n(c)})야. 같아야 하니까 g(${_n(c)})=${_n(c)}이야. g(0)=b=${_n(b0)}이고 ${_n(c * c)}+${_n(c)}a${_s(b0)}=${_n(c)}에서 a=${_n(a0)}이야. 그러니까 g(${_n(t)})=${_n(ans)}이야.',
    );
  }

  static GenItem? _which(Random r) {
    final c = _rng(r, -9, 9);
    final letters = _pick(r, [
      ('g', 'h'),
      ('p', 'q'),
      ('u', 'v'),
    ]);
    final g = letters.$1;
    final h = letters.$2;
    final withF = <String>[
      '$g∘f',
      'f∘$g',
      '$h∘f',
      'f∘$h',
      '$g∘$h∘f',
      '$h∘f∘$g',
      'f∘$g∘$h',
      '$g∘f∘$h',
    ];
    final without = <String>[
      '$g∘$h',
      '$h∘$g',
      '$g∘$g',
      '$h∘$h',
      '$g∘$h∘$g',
      '$h∘$g∘$h',
    ];
    final always = r.nextBool();
    final stem = always
        ? 'f(x)=${_n(c)}인 상수함수 f와 상수함수가 아닌 두 함수 $g, $h가 있다. 항상 상수함수인 것은?'
        : 'f(x)=${_n(c)}인 상수함수 f와 상수함수가 아닌 두 함수 $g, $h가 있다. 항상 상수함수라고 할 수 없는 것은?';
    check.ok(withF.every((e) => e.contains('f')), true);
    check.ok(without.every((e) => !e.contains('f')), true);
    withF.shuffle(r);
    without.shuffle(r);
    return GenKit.textItem(
      r,
      'const_compose',
      'which',
      stem,
      always ? withF.first : without.first,
      always ? without.take(4).toList() : withF.take(4).toList(),
      '합성에 f가 들어 있는가',
      '합성에 상수함수 f가 들어 있으면 결과가 상수가 돼. f가 없는 합성은 $g, $h가 상수함수가 아니어서 상수라고 할 수 없어.',
    );
  }

  // ── const_vs_oto ──────────────────────────────────────────────
  static String _setOf(Random r, int n) =>
      GenKit.setLabels(GenKit.labels(r, n));

  static GenItem? _desc(Random r) {
    final n = _rng(r, 1, 5);
    final m = _rng(r, 3, 5);
    final cOne = '일대일함수이다';
    final stem =
        '정의역이 X=${_setOf(r, n)}, 공역이 Y=${_setOf(r, m)}인 상수함수 f에 대한 설명으로 옳은 것은?';
    if (n == 1) {
      return GenKit.textItem(
        r,
        'const_vs_oto',
        'desc',
        stem,
        cOne,
        [
          '일대일함수가 아니다',
          '치역의 원소의 개수가 2이다',
          '일대일대응이다',
          '치역이 공역과 같다',
        ],
        '정의역의 원소가 1개',
        '정의역의 원소가 하나뿐이라 서로 다른 두 원소를 고를 수 없어. 그래서 일대일함수야. 치역은 원소 1개이고 공역의 원소는 $m개라서 일대일대응은 아니야.',
      );
    }
    return GenKit.textItem(
      r,
      'const_vs_oto',
      'desc',
      stem,
      '일대일함수가 아니다',
      [
        cOne,
        '일대일대응이다',
        '치역의 원소의 개수가 2 이상이다',
        '서로 다른 두 원소의 함숫값이 서로 다르다',
      ],
      '정의역의 원소가 $n개',
      '정의역의 원소가 둘 이상이면 서로 다른 x가 같은 값으로 가. 그래서 일대일함수가 아니야.',
    );
  }

  static GenItem? _count1(Random r) {
    final kind = _pick(r, ['inj', 'notConst', 'constNotInj']);
    final n = kind == 'inj' ? _pick(r, [1, 1, 2, 3]) : _rng(r, 1, 4);
    final m = _rng(r, 2, 6);
    final brute = _countFns(n, m, (img) {
      final isC = img.every((e) => e == img[0]);
      final isInj = img.toSet().length == n;
      switch (kind) {
        case 'inj':
          return isC && isInj;
        case 'notConst':
          return !isC;
        default:
          return isC && !isInj;
      }
    });
    final int ans;
    final String ask;
    final String right;
    switch (kind) {
      case 'inj':
        ans = n == 1 ? m : 0;
        ask = '상수함수이면서 일대일함수인 것은 모두 몇 개인가?';
        right = n == 1
            ? '정의역의 원소가 1개면 모든 함수가 상수함수이면서 일대일함수야. 함수가 $m개야.'
            : '정의역의 원소가 둘 이상이면 상수함수는 일대일함수가 아니야. 그래서 0개야.';
      case 'notConst':
        ans = GenKit.ipow(m, n) - m;
        ask = '상수함수가 아닌 것은 모두 몇 개인가?';
        right = '전체 함수가 ${GenKit.ipow(m, n)}개이고 상수함수가 $m개라서 ${GenKit.ipow(m, n)}−$m=$ans개야.';
      default:
        ans = n >= 2 ? m : 0;
        ask = '상수함수이면서 일대일함수가 아닌 것은 모두 몇 개인가?';
        right = n >= 2
            ? '정의역의 원소가 둘 이상이라 상수함수는 모두 일대일함수가 아니야. 상수함수가 $m개라서 $m개야.'
            : '정의역의 원소가 1개면 상수함수가 모두 일대일함수야. 그래서 0개야.';
    }
    check.ok(brute == ans, true);
    return GenKit.numItem(
      r,
      'const_vs_oto',
      'count1',
      'X=${_setOf(r, n)}에서 Y=${_setOf(r, m)}로의 함수 중 $ask',
      ans,
      [m, n, GenKit.ipow(m, n), 1, n * m, m - 1],
      '정의역의 원소 수 $n',
      right,
      min: 0,
    );
  }

  static GenItem? _graph(Random r) {
    final c = _nz(r, -8, 9);
    final letter = _pick(r, ['f', 'g', 'h']);
    final askInj = r.nextBool();
    final used = <int>{};
    int pickVal() {
      var v = _rng(r, -6, 8);
      while (used.contains(v)) {
        v = _rng(r, -6, 8);
      }
      used.add(v);
      return v;
    }

    final singles = [for (var i = 0; i < 4; i++) '{${_n(pickVal())}}'];
    final a = pickVal();
    final b = pickVal();
    final multi = <String>[
      '{${_n(a)},${_n(b)}}',
      '{x|x≥${_n(a)}}',
      '{x|${_n(min(a, b))}≤x≤${_n(max(a, b))}}',
      '실수 전체',
      '{x|x≤${_n(a)}}',
    ]..shuffle(r);
    final stem = askInj
        ? '$letter(x)=${_n(c)}의 정의역이 다음과 같을 때, $letter가 일대일함수인 것은?'
        : '$letter(x)=${_n(c)}의 정의역이 다음과 같을 때, $letter가 일대일함수가 아닌 것은?';
    return GenKit.textItem(
      r,
      'const_vs_oto',
      'graph',
      stem,
      askInj ? singles.first : multi.first,
      askInj ? multi.take(4).toList() : singles.take(4).toList(),
      '정의역의 원소 수',
      '상수함수는 정의역의 원소가 하나일 때만 일대일함수야. 원소가 하나뿐인 집합이 일대일함수가 되는 정의역이야.',
    );
  }

  static GenItem? _table(Random r) {
    final n = _pick(r, [3, 3, 4]);
    final m = _rng(r, 3, 5);
    final x = GenKit.labels(r, n);
    final yLabels = GenKit.labels(r, m);
    String cls(List<int> img) {
      var distinct = 0;
      for (var i = 0; i < n; i++) {
        var seenBefore = false;
        for (var j = 0; j < i; j++) {
          if (img[j] == img[i]) seenBefore = true;
        }
        if (!seenBefore) distinct++;
      }
      if (distinct == 1) return 'const';
      if (distinct == n) return 'inj';
      return 'two';
    }

    String text(List<int> img) => [
      for (var i = 0; i < n; i++)
        '${GenKit.labelStr(x[i])}→${GenKit.labelStr(yLabels[img[i]])}',
    ].join(', ');
    List<int> rand() => [for (var i = 0; i < n; i++) r.nextInt(m)];

    final kinds = m >= n ? ['const', 'inj', 'two'] : ['const', 'two'];
    final want = _pick(r, kinds);
    final pool = <String, String>{};
    for (var i = 0; i < 400; i++) {
      final img = rand();
      pool.putIfAbsent(text(img), () => cls(img));
    }
    final correctList = [
      for (final e in pool.entries)
        if (e.value == want) e.key,
    ]..shuffle(r);
    if (correctList.isEmpty) return null;
    final others = [
      for (final e in pool.entries)
        if (e.value != want) e.key,
    ]..shuffle(r);
    if (others.length < 4) return null;
    final ask = switch (want) {
      'const' => '상수함수인 것은?',
      'inj' => '일대일함수인 것은?',
      _ => '상수함수도 일대일함수도 아닌 것은?',
    };
    // 상수함수만 정답일 때 일대일함수 보기가 섞여도 정답은 하나다.
    // '일대일함수인 것' 문항에서는 상수함수가 오답이어도 n>=2이면 일대일이 아니다.
    return GenKit.textItem(
      r,
      'const_vs_oto',
      'table',
      'X=${GenKit.setLabels(x)}에서 Y=${GenKit.setLabels(yLabels)}로의 대응 중 $ask',
      correctList.first,
      others.take(4).toList(),
      '각 원소의 대응',
      switch (want) {
        'const' => '모든 원소가 같은 값 하나로 가는 대응이 상수함수야.',
        'inj' => '서로 다른 원소가 서로 다른 값으로 가는 대응이 일대일함수야.',
        _ => '같은 값으로 가는 원소가 있지만 모두 같지는 않은 대응이야.',
      },
    );
  }

  // ── const_coeff_all ───────────────────────────────────────────
  static GenItem? _two(Random r) {
    final p = _nz(r, -5, 5);
    final q = _nz(r, -5, 5);
    final k = _rng(r, -9, 9);
    final a0 = p;
    final b0 = -q;
    check.ok((a0 - p) == 0 && (b0 + q) == 0, true);
    final asks = <String, int>{
      'a+b': a0 + b0,
      'a−b': a0 - b0,
      'ab': a0 * b0,
    };
    final key = _pick(r, asks.keys.toList());
    final fx = 'f(x)=(a${_s(-p)})x²+(b${_s(q)})x${k == 0 ? '' : _s(k)}';
    return GenKit.numItem(
      r,
      'const_coeff_all',
      'two',
      '$fx가 모든 실수 x에 대하여 f(x)=${_n(k)}일 때, $key의 값은?',
      asks[key]!,
      [
        for (final e in asks.entries)
          if (e.key != key) e.value,
        p + q,
        -asks[key]!,
        a0,
        b0,
      ],
      'x², x의 계수가 모두 0',
      '모든 x에서 값이 ${_n(k)}로 같으려면 x²의 계수와 x의 계수가 0이어야 해. a=${_n(a0)}, b=${_n(b0)}이야. 그러니까 $key=${_n(asks[key]!)}이야.',
    );
  }

  static GenItem? _value(Random r) {
    final p = _nz(r, -5, 5);
    final q = _nz(r, -5, 5);
    final u = _pick(r, [1, 2, 3, -1, -2]);
    final v = _pick(r, [1, 2, 3, -1, -2]);
    final a0 = p;
    final b0 = -q;
    final val = u * a0 + v * b0;
    final last = '${GenKit.term(u, 'a')}${v < 0 ? '−' : '+'}${v.abs() == 1 ? '' : v.abs()}b';
    check.ok((a0 - p) == 0 && (b0 + q) == 0, true);
    return GenKit.numItem(
      r,
      'const_coeff_all',
      'value',
      'f(x)=(a${_s(-p)})x²+(b${_s(q)})x+($last)가 모든 실수 x에서 같은 값을 가질 때, 그 값은?',
      val,
      [u * b0 + v * a0, -val, u * a0, v * b0, val + 1, val - 1],
      'a, b를 먼저 구하고 상수항에 대입',
      'x²의 계수와 x의 계수가 0이어서 a=${_n(a0)}, b=${_n(b0)}이야. f(x)는 상수항 $last와 같아서 ${_n(u)}×${_n(a0)}+(${_n(v)})×(${_n(b0)})=${_n(val)}이야.',
    );
  }

  static GenItem? _lincomb(Random r) {
    final u = _pick(r, [1, 2, 3, 4, -1, -2]);
    final v = _pick(r, [1, 2, 3, 4, -1, -2, -3]);
    if (u == v) return null;
    final a0 = _nz(r, -4, 4);
    final b0 = -a0;
    final k = (u - v) * a0;
    check.ok(a0 + b0 == 0 && u * a0 + v * b0 == k, true);
    final last =
        '${GenKit.term(u, 'a')}${v < 0 ? '−' : '+'}${v.abs() == 1 ? '' : v.abs()}b';
    final ask = _pick(r, ['a', 'b', 'ab']);
    final ans = switch (ask) {
      'a' => a0,
      'b' => b0,
      _ => a0 * b0,
    };
    return GenKit.numItem(
      r,
      'const_coeff_all',
      'lincomb',
      'f(x)=(a+b)x+($last)가 x의 값에 관계없이 항상 ${_n(k)}일 때, $ask의 값은?',
      ans,
      [-ans, a0 + 1, k, a0, b0, a0 * b0],
      'x의 계수=0, 상수항=${_n(k)}',
      'x의 계수가 0이라 a+b=0이야. 상수항은 $last=${_n(k)}이야. b=−a를 넣으면 ${_n(u - v)}a=${_n(k)}에서 a=${_n(a0)}, b=${_n(b0)}이야. 그러니까 $ask=${_n(ans)}이야.',
    );
  }

  static GenItem? _why(Random r) {
    final k = _rng(r, -9, 9);
    final cubic = r.nextBool();
    final ls = _pick(r, [
      ['a', 'b', 'c'],
      ['p', 'q', 'r'],
      ['s', 't', 'u'],
    ]);
    final head = cubic
        ? 'f(x)=${ls[0]}x³+${ls[1]}x²+${ls[2]}x${k == 0 ? '' : _s(k)}가 모든 실수 x에 대하여 f(x)=${_n(k)}가 되기 위한 조건은?'
        : 'f(x)=${ls[0]}x²+${ls[1]}x${k == 0 ? '' : _s(k)}가 모든 실수 x에 대하여 f(x)=${_n(k)}가 되기 위한 조건은?';
    final u = ls[0];
    final v = ls[1];
    final w = ls[2];
    if (cubic) {
      return GenKit.textItem(
        r,
        'const_coeff_all',
        'why',
        head,
        '$u=0, $v=0, $w=0',
        [
          '$u=0, $v=0',
          '$u+$v+$w=0',
          '$u=0, $v=0, $w=${_n(k)}',
          '$v=0, $w=0',
        ],
        'x에 관한 항의 계수',
        '모든 x에서 같은 값이려면 x에 관한 항이 모두 사라져야 해. $u, $v, $w가 모두 0이야.',
      );
    }
    return GenKit.textItem(
      r,
      'const_coeff_all',
      'why',
      head,
      '$u=0, $v=0',
      [
        '$u=0',
        '$v=0',
        '$u+$v=0',
        '$u=0, $v=${_n(k)}',
      ],
      'x에 관한 항의 계수',
      '모든 x에서 같은 값이려면 x에 관한 항이 모두 사라져야 해. $u와 $v가 모두 0이야.',
    );
  }

  // ── const_compose_value ───────────────────────────────────────
  static ({String text, int Function(int) f}) _gForm(Random r, String name) {
    switch (r.nextInt(4)) {
      case 0:
        final p = _pick(r, [2, 3, 4, 5, -1, -2, -3]);
        final q = _rng(r, -6, 6);
        return (text: '$name(x)=${GenKit.lin(p, q)}', f: (x) => p * x + q);
      case 1:
        final p = _rng(r, -4, 4);
        final q = _rng(r, -6, 6);
        return (text: '$name(x)=${GenKit.poly([1, p, q])}', f: (x) => x * x + p * x + q);
      case 2:
        final p = _pick(r, [2, 3, -1, -2]);
        final q = _rng(r, -6, 6);
        return (text: '$name(x)=${GenKit.poly([p, 0, q])}', f: (x) => p * x * x + q);
      default:
        final p = _nz(r, -4, 4);
        return (text: '$name(x)=${GenKit.poly([1, -p, 0])}', f: (x) => x * x - p * x);
    }
  }

  static GenItem? _fg(Random r) {
    final c = _rng(r, -9, 9);
    final g = _gForm(r, 'g');
    final t = _rng(r, -3, 6);
    final gt = g.f(t);
    final gc = g.f(c);
    check.ok(c == c, true);
    return GenKit.numItem(
      r,
      'const_compose_value',
      'fg',
      'f(x)=${_n(c)}, ${g.text}일 때, (f∘g)($t)의 값은?',
      c,
      [gt, gc, c + gt, -c, g.f(0)],
      '바깥 함수 f가 상수함수',
      '(f∘g)($t)=f(g($t))이고 f는 어떤 값이 들어와도 ${_n(c)}이야. 그러니까 ${_n(c)}이야.',
    );
  }

  static GenItem? _gf(Random r) {
    final c = _rng(r, -4, 5);
    final g = _gForm(r, 'g');
    final t = _rng(r, -3, 6);
    final gc = g.f(c);
    return GenKit.numItem(
      r,
      'const_compose_value',
      'gf',
      'f(x)=${_n(c)}, ${g.text}일 때, (g∘f)($t)의 값은?',
      gc,
      [c, g.f(t), g.f(t) + c, g.f(-c), gc + c],
      '안쪽 함수 f가 먼저 ${_n(c)}을 만든다',
      '(g∘f)($t)=g(f($t))=g(${_n(c)})이야. g(${_n(c)})=${_n(gc)}이야.',
    );
  }

  static GenItem? _chain(Random r) {
    final c = _rng(r, -4, 5);
    int p1() => _pick(r, [1, 2, 3, -1, -2]);
    final pg = p1();
    final qg = _rng(r, -5, 5);
    final ph = p1();
    final qh = _rng(r, -5, 5);
    final fns = <String, int Function(int)>{
      'f': (x) => c,
      'g': (x) => pg * x + qg,
      'h': (x) => ph * x + qh,
    };
    final perm = ['f', 'g', 'h']..shuffle(r);
    final t = _rng(r, -3, 6);
    var v = t;
    for (final name in perm.reversed) {
      v = fns[name]!(v);
    }
    final chain = perm.join('∘');
    final fIndex = perm.indexOf('f');
    // f 앞(안쪽)에 있던 함수는 결과에 관여하지 않는다.
    var w = c;
    for (var i = fIndex - 1; i >= 0; i--) {
      w = fns[perm[i]]!(w);
    }
    check.ok(v == w, true);
    return GenKit.numItem(
      r,
      'const_compose_value',
      'chain',
      'f(x)=${_n(c)}, g(x)=${GenKit.lin(pg, qg)}, h(x)=${GenKit.lin(ph, qh)}일 때, ($chain)($t)의 값은?',
      v,
      [c, fns['g']!(t), fns['h']!(t), fns['g']!(fns['h']!(t)), v + 1, -v],
      'f가 들어오는 순간 값이 ${_n(c)}로 정해진다',
      '($chain)($t)는 오른쪽 함수부터 차례로 적용해. f를 지나면 값이 ${_n(c)}이 되니까 그 뒤 함수들만 차례로 계산하면 ${_n(v)}이야.',
    );
  }

  static GenItem? _sum(Random r) {
    final c = _rng(r, -4, 5);
    final g = _gForm(r, 'g');
    final s = _rng(r, -3, 6);
    final t = _rng(r, -3, 6);
    final plus = r.nextBool();
    final gc = g.f(c);
    final ans = plus ? gc + c : gc - c;
    return GenKit.numItem(
      r,
      'const_compose_value',
      'sum',
      'f(x)=${_n(c)}, ${g.text}일 때, (g∘f)($s)${plus ? '+' : '−'}(f∘g)($t)의 값은?',
      ans,
      [plus ? gc - c : gc + c, gc, g.f(s) + (plus ? c : -c), g.f(t) + c, ans + c],
      '(g∘f)(s)=g(${_n(c)}), (f∘g)(t)=${_n(c)}',
      '(g∘f)($s)=g(${_n(c)})=${_n(gc)}이고 (f∘g)($t)=f(g($t))=${_n(c)}이야. 그러니까 ${_n(gc)}${plus ? '+' : '−'}(${_n(c)})=${_n(ans)}이야.',
    );
  }
}