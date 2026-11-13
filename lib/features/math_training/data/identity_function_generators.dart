import 'dart:math';

import 'package:morpheusmath/features/math_training/data/practice_core.dart';

String _n(int v) => GenKit.n(v);
String _s(int v) => GenKit.signed(v);
int _rng(Random r, int lo, int hi) => GenKit.range(r, lo, hi);
int _nz(Random r, int lo, int hi) => GenKit.nonZero(r, lo, hi);
T _pick<T>(Random r, List<T> xs) => GenKit.pick(r, xs);

typedef _F = double Function(double);

/// 〈보기〉 한 줄: 식 문장, 참 여부(수치 검산 포함).
class _Row {
  const _Row(this.text, this.truth);
  final String text;
  final bool truth;
}

/// H-FN-27 항등함수 통과용 파라미터 생성기. 정답은 만들 때마다 다시 계산해 확인한다.
abstract final class IdentityGenerators {
  static final check = GenCheck();

  static const modes = <String, List<String>>{
    'id_judge_coeff': ['lin', 'finite', 'pick', 'domain'],
    'id_count': ['sum', 'fixed', 'neq', 'perm'],
    'id_compose': ['fi', 'ff', 'pick', 'swap'],
    'id_compose_property': ['eval', 'prop', 'sets', 'chain'],
    'id_ff_identity': ['cmx', 'findk', 'which', 'mapping'],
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
      case 'id_judge_coeff.lin':
        return _lin(r);
      case 'id_judge_coeff.finite':
        return _finite(r);
      case 'id_judge_coeff.pick':
        return _pickId(r);
      case 'id_judge_coeff.domain':
        return _domain(r);
      case 'id_count.sum':
        return _sum(r);
      case 'id_count.fixed':
        return _fixed(r);
      case 'id_count.neq':
        return _neq(r);
      case 'id_count.perm':
        return _perm(r);
      case 'id_compose.fi':
        return _fi(r);
      case 'id_compose.ff':
        return _ff(r);
      case 'id_compose.pick':
        return _pickLin(r);
      case 'id_compose.swap':
        return _swap(r);
      case 'id_compose_property.eval':
        return _eval(r);
      case 'id_compose_property.prop':
        return _prop(r);
      case 'id_compose_property.sets':
        return _sets(r);
      case 'id_compose_property.chain':
        return _chain(r);
      case 'id_ff_identity.cmx':
        return _cmx(r);
      case 'id_ff_identity.findk':
        return _findk(r);
      case 'id_ff_identity.which':
        return _which(r);
      case 'id_ff_identity.mapping':
        return _mapping(r);
    }
    return null;
  }

  // ── 도구 ─────────────────────────────────────────────────────
  static List<int> _ints(Random r, int n) {
    final fams = <List<int>>[
      [1, 2, 3, 4, 5, 6, 7],
      [0, 1, 2, 3, 4, 5, 6],
      [1, 3, 5, 7, 9, 11, 13],
      [2, 4, 6, 8, 10, 12, 14],
      [-1, 0, 1, 2, 3, 4, 5],
    ];
    return _pick(r, fams).take(n).toList();
  }

  static String _set(List<Object> xs) => GenKit.setLabels(xs);

  static String _pw(int base, int times) =>
      times <= 0 ? '1' : List.filled(times, '$base').join('×');

  static List<List<int>> _perms(int n) {
    final out = <List<int>>[];
    void rec(List<int> cur, List<bool> used) {
      if (cur.length == n) {
        out.add([...cur]);
        return;
      }
      for (var i = 0; i < n; i++) {
        if (used[i]) continue;
        used[i] = true;
        cur.add(i);
        rec(cur, used);
        cur.removeLast();
        used[i] = false;
      }
    }

    rec([], List<bool>.filled(n, false));
    return out;
  }

  static int _countFns(int n, bool Function(List<int>) test) {
    final total = GenKit.ipow(n, n);
    final img = List<int>.filled(n, 0);
    var cnt = 0;
    for (var code = 0; code < total; code++) {
      var v = code;
      for (var i = 0; i < n; i++) {
        img[i] = v % n;
        v ~/= n;
      }
      if (test(img)) cnt++;
    }
    return cnt;
  }

  static const _xs = [3.5, 5.5, -2.5, 7.5, 0.5, -4.5];

  static bool _same(_F f, _F g) {
    for (final x in _xs) {
      final a = f(x);
      final b = g(x);
      if (a.isFinite && b.isFinite && (a - b).abs() > 1e-9) return false;
    }
    return true;
  }

  // ── id_judge_coeff ───────────────────────────────────────────
  static GenItem? _lin(Random r) {
    final k = _pick(r, [1, 1, 2, -1]);
    final a0 = _nz(r, -5, 5);
    final s = 1 - k * a0;
    final b0 = _nz(r, -6, 6);
    final t = -b0;
    check.ok(k * a0 + s == 1 && b0 + t == 0, true);
    final c1 = '${GenKit.term(k, 'a')}${s == 0 ? '' : _s(s)}';
    final c2 = 'b${_s(t)}';
    final asks = <String, int>{
      'a+b': a0 + b0,
      'a−b': a0 - b0,
      'ab': a0 * b0,
      'a': a0,
    };
    final key = _pick(r, asks.keys.toList());
    final trap = (-s % k == 0) ? -s ~/ k : a0 + 1;
    final cands = [
      for (final e in asks.entries)
        if (e.key != key) e.value,
      a0 + (b0 - t),
      trap + b0,
      -asks[key]!,
    ];
    return GenKit.numItem(
      r,
      'id_judge_coeff',
      'lin',
      'f(x)=($c1)x+($c2) (정의역과 공역은 실수 전체)가 항등함수일 때, $key의 값은?',
      asks[key]!,
      cands,
      'x의 계수=1, 상수항=0',
      '항등함수이면 f(x)=x라서 x의 계수가 1이고 상수항이 0이야. $c1=1에서 a=${_n(a0)}이고 $c2=0에서 b=${_n(b0)}이야. 그러니까 $key=${_n(asks[key]!)}이야.',
    );
  }

  static GenItem? _finite(Random r) {
    if (r.nextBool()) {
      final p = _rng(r, 1, 5);
      final q = p + _rng(r, 1, 4);
      final a = p + q - 1;
      final b = p * q;
      check.ok(p * p - a * p + b == p && q * q - a * q + b == q, true);
      final asks = <String, int>{'a+b': a + b, 'a−b': a - b, 'ab': a * b, 'b': b};
      final key = _pick(r, asks.keys.toList());
      return GenKit.numItem(
        r,
        'id_judge_coeff',
        'finite',
        'X={$p,$q}에서 X로의 함수 f(x)=x²−ax+b가 항등함수일 때, $key의 값은?',
        asks[key]!,
        [
          for (final e in asks.entries)
            if (e.key != key) e.value,
          a,
          p + q,
          -asks[key]!,
        ],
        'f($p)=$p, f($q)=$q',
        'f($p)=$p에서 ${p * p}−${p}a+b=$p이고 f($q)=$q에서 ${q * q}−${q}a+b=$q야. 두 식을 연립하면 a=$a, b=$b야. 그러니까 $key=${_n(asks[key]!)}이야.',
      );
    }
    final p = _rng(r, -1, 1);
    final q = p + _rng(r, 1, 2);
    final u = q + _rng(r, 1, 2);
    final a = -(p + q + u);
    final b = p * q + p * u + q * u + 1;
    final c = -p * q * u;
    double f(int x) => (x * x * x + a * x * x + b * x + c).toDouble();
    check.ok(f(p) == p && f(q) == q && f(u) == u, true);
    final m = _pick(r, [3, 4, 5, -1, -2]);
    final ans = f(m).toInt();
    return GenKit.numItem(
      r,
      'id_judge_coeff',
      'finite',
      'X={${_n(p)},${_n(q)},${_n(u)}}에서 X로의 함수 f(x)=x³+ax²+bx+c가 항등함수일 때, f(${_n(m)})의 값은?',
      ans,
      [m, ans + 1, ans - 1, ans + m, -ans, m * m * m],
      'f(x)−x=(x−${_n(p)})(x−${_n(q)})(x−${_n(u)})',
      '세 원소에서 f(x)=x라서 f(x)−x가 (x−${_n(p)})(x−${_n(q)})(x−${_n(u)})야. 그러니까 f(x)=(x−${_n(p)})(x−${_n(q)})(x−${_n(u)})+x야. f(${_n(m)})=${_n(ans)}이야.',
    );
  }

  static _Row _idRow(Random r) {
    switch (r.nextInt(6)) {
      case 0:
        return const _Row('f(x)=x (정의역과 공역은 실수 전체)', true);
      case 1:
        final c = _nz(r, -3, 3);
        return _Row('f(x)=x${_s(c)} (정의역과 공역은 실수 전체)', false);
      case 2:
        return const _Row('f(x)=x² (정의역과 공역은 실수 전체)', false);
      case 3:
        final p = _nz(r, -3, 4);
        check.ok(_same((x) => (x * x - p * x) / (x - p), (x) => x), true);
        return _Row(
          'f(x)=(x²${_s(-p)}x)/(x${_s(-p)}) (정의역과 공역은 {x|x≠${_n(p)}})',
          true,
        );
      case 4:
        final p = _nz(r, -3, 4);
        check.ok(_same((x) => (x * x - p * p) / (x - p), (x) => x), false);
        return _Row(
          'f(x)=(x²−${p * p})/(x${_s(-p)}) (정의역과 공역은 {x|x≠${_n(p)}})',
          false,
        );
      default:
        final pool = [-1, 0, 1, 2, 3];
        final k = _rng(r, 2, 3);
        final xs = (pool.toList()..shuffle(r)).take(k).toList()..sort();
        final exprs = <String, int Function(int)>{
          'x²': (x) => x * x,
          'x³': (x) => x * x * x,
          '|x|': (x) => x.abs(),
          '−x': (x) => -x,
        };
        final key = _pick(r, ['x²', 'x³', '|x|', '−x']);
        final fn = exprs[key]!;
        final truth = xs.every((x) => fn(x) == x);
        return _Row(
          'X=${_set(xs.cast<Object>())}에서 X로의 함수 f(x)=$key',
          truth,
        );
    }
  }

  static GenItem? _pickId(Random r) {
    final rows = [for (var i = 0; i < 3; i++) _idRow(r)];
    if (rows.map((e) => e.text).toSet().length < 3) return null;
    final askTrue = r.nextBool();
    final idx = [
      for (var i = 0; i < 3; i++)
        if (rows[i].truth == askTrue) i,
    ];
    if (idx.isEmpty) return null;
    final correct = GenKit.combo(idx);
    final wrong = [
      for (final c in GenKit.allCombos)
        if (GenKit.combo(c) != correct) GenKit.combo(c),
    ];
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    final lines = [for (var i = 0; i < 3; i++) '${names[i]}. ${rows[i].text}'].join('\n');
    return GenKit.textItem(
      r,
      'id_judge_coeff',
      'pick',
      '〈보기〉에서 항등함수${askTrue ? '인' : '가 아닌'} 것만을 있는 대로 고른 것은?\n〈보기〉\n$lines',
      correct,
      wrong,
      '정의역과 공역이 같고 f(x)=x인지',
      '각 식이 정의역의 모든 x에서 f(x)=x인지 확인해. ${askTrue ? '항등함수인 것' : '항등함수가 아닌 것'}은 $correct이야.',
    );
  }

  static GenItem? _domain(Random r) {
    final n = _rng(r, 2, 4);
    final pool = [1, 2, 3, 4, 5, 6, 7]..shuffle(r);
    final xs = pool.take(n).toList()..sort();
    final same = r.nextInt(3) == 0;
    final extra = _rng(r, 1, 2);
    final ys = same
        ? xs
        : ([...xs, ...pool.skip(n).take(extra)]..sort());
    final stem = same
        ? 'X=${_set(xs.cast<Object>())}에서 X로의 함수 f(x)=x에 대한 설명으로 옳은 것은?'
        : 'X=${_set(xs.cast<Object>())}에서 Y=${_set(ys.cast<Object>())}로의 함수 f(x)=x에 대한 설명으로 옳은 것은?';
    check.ok(ys.length == xs.length, same);
    if (same) {
      return GenKit.textItem(
        r,
        'id_judge_coeff',
        'domain',
        stem,
        '항등함수이면서 일대일대응이다',
        [
          '상수함수이다',
          '일대일함수가 아니다',
          '공역의 원소 중 함숫값이 아닌 것이 있다',
          '치역이 공역보다 작다',
        ],
        '정의역과 공역이 같다',
        '모든 원소가 자기 자신으로 가고 정의역과 공역이 같아서 항등함수야. 치역이 공역과 같아서 일대일대응이기도 해.',
      );
    }
    return GenKit.textItem(
      r,
      'id_judge_coeff',
      'domain',
      stem,
      '일대일함수이지만 항등함수는 아니다',
      [
        '항등함수이다',
        '상수함수이다',
        '일대일대응이다',
        '함수가 아니다',
      ],
      '정의역과 공역이 다르다',
      '서로 다른 값으로 가서 일대일함수야. 하지만 공역 Y에 함숫값이 아닌 원소가 남아 정의역과 공역이 달라. 그래서 항등함수도 일대일대응도 아니야.',
    );
  }

  // ── id_count ─────────────────────────────────────────────────
  static GenItem? _sum(Random r) {
    final n = _rng(r, 3, 6);
    final xs = _ints(r, n);
    final style = r.nextInt(3);
    final names = [for (final x in xs) 'f(${_n(x)})'];
    late int ans;
    late String expr;
    late String why;
    if (style == 0) {
      ans = xs.fold(0, (a, b) => a + b);
      expr = names.join('+');
      why = '항등함수라서 f(x)=x야. 모두 더하면 ${xs.map(_n).join('+')}=${_n(ans)}이야.';
    } else if (style == 1) {
      ans = xs.first + xs.last;
      expr = '${names.first}+${names.last}';
      why = '항등함수라서 f(x)=x야. ${_n(xs.first)}+${_n(xs.last)}=${_n(ans)}이야.';
    } else {
      ans = xs.last - xs.first;
      expr = '${names.last}−${names.first}';
      why = '항등함수라서 f(x)=x야. ${_n(xs.last)}−${xs.first < 0 ? '(${_n(xs.first)})' : _n(xs.first)}=${_n(ans)}이야.';
    }
    final identity = {for (final x in xs) x: x};
    check.ok(identity.keys.every((x) => identity[x] == x), true);
    return GenKit.numItem(
      r,
      'id_count',
      'sum',
      'X=${_set(xs.cast<Object>())}에서 X로의 항등함수 f에 대하여 $expr의 값은?',
      ans,
      [n, ans + n, ans - 1, xs.fold(0, (a, b) => a + b), xs.last * 2, -ans],
      'f(x)=x',
      why,
    );
  }

  static GenItem? _fixed(Random r) {
    final n = _rng(r, 3, 5);
    final k = _rng(r, 1, n - 1);
    final xs = _ints(r, n);
    final fixedIdx = (List<int>.generate(n, (i) => i)..shuffle(r)).take(k).toList()..sort();
    final brute = _countFns(n, (img) => fixedIdx.every((i) => img[i] == i));
    final ans = GenKit.ipow(n, n - k);
    check.ok(brute == ans, true);
    final conds = [for (final i in fixedIdx) 'f(${_n(xs[i])})=${_n(xs[i])}'].join(', ');
    return GenKit.numItem(
      r,
      'id_count',
      'fixed',
      'X=${_set(xs.cast<Object>())}에서 X로의 함수 f 중 $conds인 것은 모두 몇 개인가?',
      ans,
      [GenKit.ipow(n, k), n * (n - k), ans * n, GenKit.ipow(n, n) - ans, ans - 1, n - k],
      '정해진 원소는 1가지, 나머지는 n가지',
      '정해진 원소 ${k}개는 선택지가 1가지이고, 나머지 ${n - k}개는 각각 $n가지야. 그러니까 ${_pw(n, n - k)}=$ans개야.',
      min: 1,
    );
  }

  static GenItem? _neq(Random r) {
    final n = _rng(r, 3, 5);
    final xs = _ints(r, n);
    final v = r.nextInt(3);
    late int ans;
    late String cond;
    late String why;
    late bool Function(List<int>) test;
    if (v == 0) {
      ans = (n - 1) * GenKit.ipow(n, n - 2);
      cond = 'f(${_n(xs[0])})=${_n(xs[0])}이고 f(${_n(xs[1])})≠${_n(xs[1])}';
      test = (img) => img[0] == 0 && img[1] != 1;
      why = '${_n(xs[0])}은 1가지, ${_n(xs[1])}은 ${n - 1}가지, 나머지 ${n - 2}개는 각각 $n가지야. ${n - 1}×${_pw(n, n - 2)}=$ans개야.';
    } else if (v == 1) {
      ans = (n - 1) * GenKit.ipow(n, n - 1);
      cond = 'f(${_n(xs[0])})≠${_n(xs[0])}';
      test = (img) => img[0] != 0;
      why = '${_n(xs[0])}은 ${n - 1}가지, 나머지 ${n - 1}개는 각각 $n가지야. ${n - 1}×${_pw(n, n - 1)}=$ans개야.';
    } else {
      ans = (n - 1) * (n - 1) * GenKit.ipow(n, n - 3);
      cond =
          'f(${_n(xs[0])})=${_n(xs[0])}이고 f(${_n(xs[1])})≠${_n(xs[1])}이고 f(${_n(xs[2])})≠${_n(xs[2])}';
      test = (img) => img[0] == 0 && img[1] != 1 && img[2] != 2;
      why = '${_n(xs[0])}은 1가지, ${_n(xs[1])}과 ${_n(xs[2])}는 각각 ${n - 1}가지, 나머지 ${n - 3}개는 각각 $n가지야. 모두 $ans개야.';
    }
    check.ok(_countFns(n, test) == ans, true);
    return GenKit.numItem(
      r,
      'id_count',
      'neq',
      'X=${_set(xs.cast<Object>())}에서 X로의 함수 f 중 $cond인 것은 모두 몇 개인가?',
      ans,
      [GenKit.ipow(n, n - 2), ans + n, ans - n, GenKit.ipow(n, n - 1), (n - 1) * (n - 1) * GenKit.ipow(n, n - 2), n * (n - 1)],
      '정해진 원소와 아닌 원소의 선택지',
      why,
      min: 1,
    );
  }

  static GenItem? _perm(Random r) {
    const der = [1, 0, 1, 2, 9, 44];
    int fact(int m) => m <= 1 ? 1 : m * fact(m - 1);
    int comb(int a, int b) => fact(a) ~/ (fact(b) * fact(a - b));
    final n = _rng(r, 3, 5);
    final xs = _ints(r, n);
    final kind = r.nextInt(3);
    late int ans;
    late String cond;
    late String why;
    late bool Function(List<int>) test;
    if (kind == 0) {
      ans = fact(n) - der[n];
      cond = 'f(x)=x인 x가 적어도 하나 있는';
      test = (p) => List.generate(n, (i) => p[i] == i).any((e) => e);
      why = '일대일대응은 모두 $n!=${fact(n)}개야. f(x)=x인 x가 하나도 없는 것이 ${der[n]}개라서 ${fact(n)}−${der[n]}=$ans개야.';
    } else if (kind == 1) {
      ans = der[n];
      cond = '모든 x에 대하여 f(x)≠x인';
      test = (p) => List.generate(n, (i) => p[i] != i).every((e) => e);
      why = '자기 자신으로 가는 원소가 없는 일대일대응을 직접 세면 $ans개야.';
    } else {
      final k = _rng(r, 1, n - 2);
      ans = comb(n, k) * der[n - k];
      cond = 'f(x)=x인 x가 정확히 $k개인';
      test = (p) => List.generate(n, (i) => p[i] == i).where((e) => e).length == k;
      why = '자기 자신으로 가는 원소 $k개를 고르는 방법이 ${comb(n, k)}가지이고, 나머지 ${n - k}개는 모두 자기 자신으로 가지 않아야 해서 ${der[n - k]}가지야. ${comb(n, k)}×${der[n - k]}=$ans개야.';
    }
    final brute = _perms(n).where(test).length;
    check.ok(brute == ans, true);
    return GenKit.numItem(
      r,
      'id_count',
      'perm',
      'X=${_set(xs.cast<Object>())}에서 X로의 일대일대응 f 중 $cond 것은 모두 몇 개인가?',
      ans,
      [fact(n), ans + 1, ans - 1, der[n], fact(n) - ans, n],
      '일대일대응은 모두 $n!개',
      why,
      min: 0,
    );
  }

  // ── id_compose ───────────────────────────────────────────────
  static ({String text, int Function(int) f}) _fform(Random r) {
    if (r.nextBool()) {
      final a = _pick(r, [2, 3, 4, -1, -2, -3]);
      final b = _rng(r, -6, 6);
      return (text: GenKit.lin(a, b), f: (x) => a * x + b);
    }
    final p = _rng(r, -3, 3);
    final q = _rng(r, -5, 5);
    return (text: GenKit.poly([1, p, q]), f: (x) => x * x + p * x + q);
  }

  static GenItem? _fi(Random r) {
    final fn = _fform(r);
    final t = _rng(r, -3, 6);
    final s = _rng(r, -3, 6);
    final style = r.nextInt(3);
    late int ans;
    late String expr;
    late String why;
    if (style == 0) {
      ans = fn.f(t) + fn.f(s);
      expr = '(f∘I)($t)+(I∘f)($s)';
      why = '(f∘I)($t)=f(I($t))=f($t)=${_n(fn.f(t))}이고 (I∘f)($s)=I(f($s))=f($s)=${_n(fn.f(s))}이야. 합은 ${_n(ans)}이야.';
    } else if (style == 1) {
      ans = fn.f(t) - fn.f(s);
      expr = '(f∘I)($t)−(I∘f)($s)';
      why = '(f∘I)($t)=f($t)=${_n(fn.f(t))}이고 (I∘f)($s)=f($s)=${_n(fn.f(s))}이야. 차는 ${_n(ans)}이야.';
    } else {
      ans = fn.f(t);
      expr = '(I∘f∘I)($t)';
      why = '항등함수 I는 값을 바꾸지 않아서 (I∘f∘I)($t)=f($t)=${_n(ans)}이야.';
    }
    return GenKit.numItem(
      r,
      'id_compose',
      'fi',
      'f(x)=${fn.text}이고 I는 항등함수일 때, $expr의 값은?',
      ans,
      [fn.f(t), fn.f(s), t + s, fn.f(t) + s, ans + 1, -ans],
      '항등함수는 합성해도 그대로',
      why,
    );
  }

  static GenItem? _ff(Random r) {
    final m = _rng(r, -3, 6);
    final v = _rng(r, -6, 6);
    final b = m + v;
    final nn = _rng(r, -4, 8);
    if (nn == m) return null;
    double f(double x) => -x + b;
    for (final x in _xs) {
      check.ok((f(f(x)) - x).abs() < 1e-9, true);
    }
    check.ok(f(m.toDouble()) == v.toDouble(), true);
    final style = r.nextInt(3);
    late int ans;
    late String ask;
    late String why;
    if (style == 0) {
      ans = b - nn;
      ask = 'f(${_n(nn)})의 값은?';
      why = 'a=−1이고 f(${_n(m)})=${_n(-m)}+b=${_n(v)}에서 b=${_n(b)}이야. f(x)=−x${_s(b)}이라서 f(${_n(nn)})=${_n(ans)}이야.';
    } else if (style == 1) {
      ans = b;
      ask = '상수 b의 값은?';
      why = 'a=−1이고 f(${_n(m)})=${_n(-m)}+b=${_n(v)}에서 b=${_n(b)}이야.';
    } else {
      ans = -1 + b;
      ask = 'a+b의 값은?';
      why = 'a=−1이고 f(${_n(m)})=${_n(-m)}+b=${_n(v)}에서 b=${_n(b)}이야. a+b=${_n(ans)}이야.';
    }
    return GenKit.numItem(
      r,
      'id_compose',
      'ff',
      'f(x)=ax+b에 대하여 f∘f가 항등함수이고 f(${_n(m)})=${_n(v)}이다. f가 항등함수가 아닐 때, $ask',
      ans,
      [v - nn, b + nn, nn - b, ans + 1, 1 + b, -ans],
      'f∘f=I이면 a²=1, ab+b=0',
      why,
    );
  }

  static GenItem? _pickLin(Random r) {
    final rows = <_Row>[];
    final seen = <String>{};
    for (var i = 0; i < 3; i++) {
      final a = _pick(r, [-1, -1, 1, 2, -2, 3]);
      final b = _rng(r, -3, 3);
      final text = 'f(x)=${GenKit.lin(a, b)}';
      if (!seen.add(text)) return null;
      final brute = _same((x) => a * (a * x + b) + b, (x) => x);
      check.ok(brute, a == -1 || (a == 1 && b == 0));
      rows.add(_Row(text, brute));
    }
    final askTrue = r.nextBool();
    final idx = [
      for (var i = 0; i < 3; i++)
        if (rows[i].truth == askTrue) i,
    ];
    if (idx.isEmpty) return null;
    final correct = GenKit.combo(idx);
    final wrong = [
      for (final c in GenKit.allCombos)
        if (GenKit.combo(c) != correct) GenKit.combo(c),
    ];
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    final lines = [for (var i = 0; i < 3; i++) '${names[i]}. ${rows[i].text}'].join('\n');
    return GenKit.textItem(
      r,
      'id_compose',
      'pick',
      '일차함수 f에 대하여 f∘f가 항등함수${askTrue ? '인' : '가 아닌'} 것만을 〈보기〉에서 있는 대로 고른 것은?\n〈보기〉\n$lines',
      correct,
      wrong,
      'f(f(x))를 직접 구한다',
      'f(x)=ax+b이면 f(f(x))=a²x+ab+b야. 이것이 x와 같으려면 a²=1이고 ab+b=0이야. 각 식에 대입해 보면 ${askTrue ? '조건을 만족하는' : '조건을 만족하지 않는'} 것은 $correct이야.',
    );
  }

  static GenItem? _swap(Random r) {
    final p = _rng(r, 1, 4);
    final q = p + _rng(r, 1, 3);
    final a = -1 - p - q;
    final b = q - p * p - a * p;
    final f = (int x) => x * x + a * x + b;
    check.ok(f(p) == q && f(q) == p, true);
    final asks = <String, int>{'ab': a * b, 'a+b': a + b, 'a−b': a - b, 'b': b};
    final key = _pick(r, asks.keys.toList());
    return GenKit.numItem(
      r,
      'id_compose',
      'swap',
      'X={$p,$q}에서 X로의 함수 f(x)=x²+ax+b에 대하여 f∘f가 항등함수이고 f는 항등함수가 아닐 때, $key의 값은?',
      asks[key]!,
      [
        for (final e in asks.entries)
          if (e.key != key) e.value,
        a,
        -asks[key]!,
      ],
      'f($p)=$q, f($q)=$p',
      'f∘f가 항등함수이고 f는 항등함수가 아니니까 두 원소를 서로 바꿔. f($p)=$q에서 ${p * p}+${p}a+b=$q, f($q)=$p에서 ${q * q}+${q}a+b=$p야. 연립하면 a=${_n(a)}, b=${_n(b)}이야. 그러니까 $key=${_n(asks[key]!)}이야.',
    );
  }

  // ── id_compose_property ──────────────────────────────────────
  static GenItem? _eval(Random r) {
    final lin = r.nextBool();
    late String correct;
    late List<String> wrong;
    late String fText;
    late _F f;
    final cand = <(String, _F)>[];
    if (lin) {
      final a = _pick(r, [2, 3, -1, -2, 4]);
      final b = _nz(r, -6, 6);
      fText = GenKit.lin(a, b);
      f = (x) => a * x + b;
      correct = fText;
      cand.addAll([
        ('x', (x) => x),
        (GenKit.lin(a, 0), (x) => a * x),
        (GenKit.lin(1, b), (x) => x + b),
        (GenKit.lin(b, a), (x) => b * x + a),
        (GenKit.lin(a * a, a * b + b), (x) => a * a * x + a * b + b),
        (GenKit.lin(a, -b), (x) => a * x - b),
      ]);
    } else {
      final p = _rng(r, -3, 3);
      final q = _nz(r, -5, 5);
      fText = GenKit.poly([1, p, q]);
      f = (x) => x * x + p * x + q;
      correct = fText;
      cand.addAll([
        ('x', (x) => x),
        (GenKit.poly([1, p, 0]), (x) => x * x + p * x),
        (GenKit.poly([1, 0, q]), (x) => x * x + q),
        (GenKit.poly([1, -p, q]), (x) => x * x - p * x + q),
        (GenKit.poly([1, p, q + 1]), (x) => x * x + p * x + q + 1),
      ]);
    }
    for (final c in cand) {
      if (c.$1 == correct) continue;
      check.ok(_same(c.$2, f), false);
    }
    final form = _pick(r, [
      '(f∘I)(x)',
      '(I∘f)(x)',
      '(I∘f∘I)(x)',
    ]);
    wrong = [for (final c in cand) c.$1];
    return GenKit.textItem(
      r,
      'id_compose_property',
      'eval',
      'f(x)=$fText이고 I는 항등함수일 때, $form와 같은 것은?',
      correct,
      wrong,
      'I(x)=x',
      'I(x)=x이므로 항등함수를 합성해도 변화가 없어. $form=f(x)=$fText야.',
    );
  }

  static GenItem? _prop(Random r) {
    final fn = _fform(r);
    final t = _rng(r, -3, 6);
    final ft = fn.f(t);
    final trues = <String>[
      'f∘I=I∘f=f이다',
      '(f∘I)($t)=${_n(ft)}이다',
      '(I∘f)($t)=${_n(ft)}이다',
      'f∘I와 I∘f는 서로 같다',
    ];
    final falses = <String>[
      'f∘I=I이다',
      'I∘f=I이다',
      '(I∘f)($t)=${_n(ft + 1)}이다',
      'f∘I와 I∘f는 서로 다르다',
      'f∘I는 항상 상수함수이다',
      if (ft != t) '(f∘I)($t)=${_n(t)}이다',
    ];
    trues.shuffle(r);
    falses.shuffle(r);
    final askTrue = r.nextBool();
    final stem = askTrue
        ? 'I가 항등함수이고 f(x)=${fn.text} (정의역과 공역은 실수 전체)일 때, 옳은 것은?'
        : 'I가 항등함수이고 f(x)=${fn.text} (정의역과 공역은 실수 전체)일 때, 옳지 않은 것은?';
    return GenKit.textItem(
      r,
      'id_compose_property',
      'prop',
      stem,
      askTrue ? trues.first : falses.first,
      askTrue ? falses.take(4).toList() : trues.take(4).toList(),
      'f∘I=I∘f=f',
      'I(x)=x라서 f(I(x))=f(x)이고 I(f(x))=f(x)야. f($t)=${_n(ft)}이므로 (f∘I)($t)와 (I∘f)($t)도 ${_n(ft)}이야.',
    );
  }

  static const _pool = <_Row>[
    _Row('f∘I=f이다.', true),
    _Row('I∘f=f이다.', true),
    _Row('I∘I=I이다.', true),
    _Row('f가 항등함수이면 f∘f=f이다.', true),
    _Row('f가 항등함수이면 g∘f=g이다.', true),
    _Row('f∘I=I∘f이다.', true),
    _Row('f∘f=I이면 f는 항등함수이다.', false),
    _Row('f∘g=I이면 f=g이다.', false),
    _Row('f가 일대일대응이면 f는 항등함수이다.', false),
    _Row('I∘f=f이면 f는 항등함수이다.', false),
    _Row('f∘I=I이다.', false),
    _Row('f∘f=f이면 f는 항등함수이다.', false),
  ];

  static GenItem? _sets(Random r) {
    final order = List<int>.generate(_pool.length, (i) => i)..shuffle(r);
    final three = order.take(3).toList();
    final askTrue = r.nextBool();
    final idx = [
      for (var i = 0; i < 3; i++)
        if (_pool[three[i]].truth == askTrue) i,
    ];
    if (idx.isEmpty) return null;
    final correct = GenKit.combo(idx);
    final wrong = [
      for (final c in GenKit.allCombos)
        if (GenKit.combo(c) != correct) GenKit.combo(c),
    ];
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    final lines = [for (var i = 0; i < 3; i++) '${names[i]}. ${_pool[three[i]].text}'].join('\n');
    final lead = r.nextBool() ? '정의역과 공역이 같은 두 함수 f, g와 항등함수 I' : '항등함수 I와 정의역이 같은 두 함수 f, g';
    return GenKit.textItem(
      r,
      'id_compose_property',
      'sets',
      '$lead에 대하여 〈보기〉에서 ${askTrue ? '옳은' : '옳지 않은'} 것만을 있는 대로 고른 것은?\n〈보기〉\n$lines',
      correct,
      wrong,
      '항등함수와의 합성은 변화가 없다',
      'f∘I=I∘f=f이고 I∘I=I야. 하지만 f∘f=I나 f∘f=f이어도 f가 항등함수라고 할 수 없어. 예를 들어 f(x)=−x이면 f∘f=I이고 상수함수이면 f∘f=f일 수 있어. ${askTrue ? '옳은' : '옳지 않은'} 것은 $correct이야.',
    );
  }

  static String _nest(int k) {
    var s = 'x';
    for (var i = 0; i < k; i++) {
      s = 'f($s)';
    }
    return s;
  }

  static GenItem? _chain(Random r) {
    final k = _rng(r, 1, 4);
    final j = _rng(r, 1, 3);
    final seq = [for (var i = 0; i < k; i++) 'f', for (var i = 0; i < j; i++) 'I']..shuffle(r);
    if (seq.length < 3) return null;
    check.ok(seq.where((e) => e == 'f').length == k, true);
    final wrong = <String>{
      'x',
      _nest(k + 1),
      _nest(k + 2),
      if (k > 1) _nest(k - 1) else 'f(x)+x',
      'f(x)+x',
      '2f(x)',
    }..remove(_nest(k));
    return GenKit.textItem(
      r,
      'id_compose_property',
      'chain',
      'I가 항등함수일 때, (${seq.join('∘')})(x)와 같은 것은?',
      _nest(k),
      wrong.toList(),
      'I는 있어도 없어도 같다',
      'I를 모두 지우면 f가 $k번 남아. 그러니까 ${_nest(k)}야.',
    );
  }

  // ── id_ff_identity ───────────────────────────────────────────
  static GenItem? _cmx(Random r) {
    final c = _rng(r, -5, 9);
    final t = _rng(r, -4, 8);
    final s = _rng(r, -4, 8);
    double f(double x) => c - x;
    for (final x in _xs) {
      check.ok((f(f(x)) - x).abs() < 1e-9, true);
    }
    final style = r.nextInt(4);
    late int ans;
    late String expr;
    late String why;
    switch (style) {
      case 0:
        ans = t;
        expr = '(f∘f)(${_n(t)})';
        why = 'f(${_n(t)})=${_n(c - t)}이고 f(${_n(c - t)})=${_n(t)}이야. f∘f는 항등함수라서 값이 그대로야.';
      case 1:
        ans = t + c - s;
        expr = '(f∘f)(${_n(t)})+f(${_n(s)})';
        why = '(f∘f)(${_n(t)})=${_n(t)}이고 f(${_n(s)})=${_n(c - s)}이야. 합은 ${_n(ans)}이야.';
      case 2:
        ans = c - t;
        expr = '(f∘f∘f)(${_n(t)})';
        why = 'f∘f가 항등함수라서 (f∘f∘f)(${_n(t)})=f(${_n(t)})=${_n(c - t)}이야.';
      default:
        ans = t - (c - t);
        expr = '(f∘f)(${_n(t)})−f(${_n(t)})';
        why = '(f∘f)(${_n(t)})=${_n(t)}이고 f(${_n(t)})=${_n(c - t)}이야. 차는 ${_n(ans)}이야.';
    }
    return GenKit.numItem(
      r,
      'id_ff_identity',
      'cmx',
      'f(x)=${_n(c)}−x일 때, $expr의 값은?',
      ans,
      [t, c - t, c, -t, ans + 1, ans - 1, c + t],
      'f(f(x))=x',
      why,
    );
  }

  static GenItem? _findk(Random r) {
    final m = _rng(r, -4, 6);
    final v = _rng(r, -5, 7);
    final k = m + v;
    final nn = _rng(r, -4, 8);
    check.ok(k - m == v, true);
    final style = r.nextInt(3);
    late int ans;
    late String ask;
    late String why;
    if (style == 0) {
      ans = k;
      ask = '상수 k의 값은?';
      why = 'f(${_n(m)})=k${_s(-m)}=${_n(v)}에서 k=${_n(k)}이야.';
    } else if (style == 1) {
      ans = k - nn;
      ask = 'f(${_n(nn)})의 값은?';
      why = 'f(${_n(m)})=k${_s(-m)}=${_n(v)}에서 k=${_n(k)}이야. f(${_n(nn)})=${_n(k)}−${_n(nn)}=${_n(ans)}이야.';
    } else {
      ans = nn + k;
      ask = '(f∘f)(${_n(nn)})+k의 값은?';
      why = 'k=${_n(k)}이고 f∘f는 항등함수라서 (f∘f)(${_n(nn)})=${_n(nn)}이야. 합은 ${_n(ans)}이야.';
    }
    return GenKit.numItem(
      r,
      'id_ff_identity',
      'findk',
      'f(x)=k−x에 대하여 f(${_n(m)})=${_n(v)}일 때, $ask',
      ans,
      [v - m, k + m, -k, ans + 1, ans - 1, v + nn],
      'f(x)=k−x',
      why,
    );
  }

  static GenItem? _which(Random r) {
    final rows = <_Row>[];
    final texts = <String>{};
    for (var i = 0; i < 3; i++) {
      late String text;
      late _F f;
      switch (r.nextInt(8)) {
        case 0:
          final c = _nz(r, -5, 7);
          text = 'f(x)=${_n(c)}−x';
          f = (x) => c - x;
        case 1:
          final c = _pick(r, [1, 2, 3, -1, -2, -3]);
          text = 'f(x)=${GenKit.term(1, 'x')}${_s(c)}';
          f = (x) => x + c;
        case 2:
          final c = _pick(r, [2, 3, -2, -3]);
          text = 'f(x)=${GenKit.term(c, 'x')}';
          f = (x) => c * x;
        case 3:
          final c = _pick(r, [1, 2, 3, 4]);
          text = 'f(x)=${c}/x (x≠0)';
          f = (x) => c / x;
        case 4:
          final c = _pick(r, [1, 2, 3]);
          text = 'f(x)=−${c}/x (x≠0)';
          f = (x) => -c / x;
        case 5:
          text = 'f(x)=1/(x+1) (x≠−1)';
          f = (x) => 1 / (x + 1);
        case 6:
          text = 'f(x)=(x+1)/(x−1) (x≠1)';
          f = (x) => (x + 1) / (x - 1);
        default:
          text = 'f(x)=x';
          f = (x) => x;
      }
      if (!texts.add(text)) return null;
      final truth = _same((x) => f(f(x)), (x) => x);
      rows.add(_Row(text, truth));
    }
    final askTrue = r.nextBool();
    final idx = [
      for (var i = 0; i < 3; i++)
        if (rows[i].truth == askTrue) i,
    ];
    if (idx.isEmpty) return null;
    final correct = GenKit.combo(idx);
    final wrong = [
      for (final c in GenKit.allCombos)
        if (GenKit.combo(c) != correct) GenKit.combo(c),
    ];
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    final lines = [for (var i = 0; i < 3; i++) '${names[i]}. ${rows[i].text}'].join('\n');
    return GenKit.textItem(
      r,
      'id_ff_identity',
      'which',
      '〈보기〉에서 f∘f가 항등함수${askTrue ? '인' : '가 아닌'} 것만을 있는 대로 고른 것은? (단, 정의역은 각 식이 정의되는 실수 전체이다.)\n〈보기〉\n$lines',
      correct,
      wrong,
      'f(f(x))=x인지 확인한다',
      '각 식에서 f(f(x))를 구해 x와 같은지 봐. ${askTrue ? 'f∘f가 항등함수인 것' : 'f∘f가 항등함수가 아닌 것'}은 $correct이야.',
    );
  }

  static GenItem? _mapping(Random r) {
    const invs = [1, 1, 2, 4, 10, 26];
    final n = _rng(r, 2, 5);
    final xs = GenKit.labels(r, n);
    final kind = r.nextInt(3);
    late int ans;
    late String cond;
    late String why;
    late bool Function(List<int>) test;
    bool isInv(List<int> p) => List.generate(n, (i) => p[p[i]] == i).every((e) => e);
    if (kind == 0) {
      ans = invs[n];
      cond = 'f∘f가 항등함수인';
      test = isInv;
      why = 'f∘f가 항등함수이면 각 원소는 자기 자신으로 가거나 다른 원소와 서로 바뀌어야 해. 이런 일대일대응을 모두 세면 $ans개야.';
    } else if (kind == 1) {
      ans = invs[n] - 1;
      cond = 'f∘f가 항등함수이고 f는 항등함수가 아닌';
      test = (p) => isInv(p) && List.generate(n, (i) => p[i] == i).any((e) => !e);
      why = 'f∘f가 항등함수인 일대일대응은 ${invs[n]}개야. 그중 항등함수 1개를 빼면 $ans개야.';
    } else {
      if (n < 3) return null;
      ans = invs[n - 2];
      cond =
          'f(${GenKit.labelStr(xs[0])})=${GenKit.labelStr(xs[1])}이고 f∘f가 항등함수인';
      test = (p) => p[0] == 1 && isInv(p);
      why = 'f(${GenKit.labelStr(xs[0])})=${GenKit.labelStr(xs[1])}이면 f(${GenKit.labelStr(xs[1])})=${GenKit.labelStr(xs[0])}로 정해져. 나머지 ${n - 2}개로 같은 일을 하면 $ans개야.';
    }
    final brute = _perms(n).where(test).length;
    check.ok(brute == ans, true);
    return GenKit.numItem(
      r,
      'id_ff_identity',
      'mapping',
      'X=${_set(xs)}에서 X로의 일대일대응 f 중 $cond 것은 모두 몇 개인가?',
      ans,
      [ans + 1, ans - 1, invs[n], _perms(n).length, n, ans * 2],
      '서로 바꾸는 원소의 쌍',
      why,
      min: 0,
    );
  }
}