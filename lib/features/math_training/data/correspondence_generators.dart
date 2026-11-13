import 'dart:math';

/// H-FN-25 통과용 파라미터 생성기. 고정 문항과 섞어 회차마다 다른 문항을 만든다.
/// 정답은 만들 때마다 유한 집합·격자 점으로 다시 계산해 확인한다. 어긋나면 그 문항은 버린다.
class CorrGenItem {
  const CorrGenItem({
    required this.typeId,
    required this.mode,
    required this.stem,
    required this.correct,
    required this.wrong,
    required this.left,
    required this.right,
  });

  final String typeId;
  final String mode;
  final String stem;
  final String correct;
  final List<String> wrong;
  final String left;
  final String right;
}

abstract final class CorrespondenceGenerators {
  /// 다시 계산한 값과 식으로 구한 정답이 어긋난 횟수. 테스트에서 0이어야 한다.
  static int selfCheckFailures = 0;
  static final failSites = <String, int>{};

  static const modes = <String, List<String>>{
    'meaning': ['judge', 'exist', 'always', 'boxed'],
    'arrow': ['table', 'pick', 'last', 'perm'],
    'range': ['rangeOf', 'needCod', 'extra', 'removeOne'],
    'expr': ['pickLin', 'interval', 'constLin', 'constQuad'],
    'codomain': ['which', 'why', 'valueK', 'pair'],
    'count': ['all', 'cond', 'notBij', 'neq'],
    'bij_range_eq': ['rangeLin', 'pickEq', 'codEq', 'misc'],
    'bij_shrink_codomain': ['half', 'finite', 'lin', 'vertex'],
  };

  static List<CorrGenItem> generate({
    required String typeId,
    required int count,
    required Random random,
  }) {
    final ms = modes[typeId];
    if (ms == null || count <= 0) return const [];
    final seen = <String>{};
    final out = <CorrGenItem>[];
    var turn = random.nextInt(ms.length);
    var guard = 0;
    while (out.length < count && guard < count * 80) {
      guard++;
      final mode = ms[turn % ms.length];
      turn++;
      final item = _make(typeId, mode, random);
      if (item == null) continue;
      if (!seen.add(stemKey(item.stem))) continue;
      out.add(item);
    }
    return out;
  }

  static String stemKey(String stem) =>
      stem.replaceAll(RegExp(r'\s+'), ' ').trim();

  static CorrGenItem? _make(String typeId, String mode, Random r) {
    switch ('$typeId.$mode') {
      case 'meaning.judge':
        return _cls(r, 'meaning', mode, 'pairs');
      case 'meaning.exist':
        return _exist(r);
      case 'meaning.always':
        return _always(r);
      case 'meaning.boxed':
        return _boxed(r);
      case 'arrow.table':
        return _cls(r, 'arrow', mode, r.nextBool() ? 'table' : 'arrow');
      case 'arrow.pick':
        return _pickBij(r);
      case 'arrow.last':
        return _lastVal(r);
      case 'arrow.perm':
        return _permFixed(r, 'arrow', mode);
      case 'range.rangeOf':
        return _rangeOf(r);
      case 'range.needCod':
        return _needCod(r);
      case 'range.extra':
        return _extra(r);
      case 'range.removeOne':
        return _removeOne(r);
      case 'expr.pickLin':
        return _pickLin(r);
      case 'expr.interval':
        return _interval(r);
      case 'expr.constLin':
        return _constLin(r);
      case 'expr.constQuad':
        return _constQuad(r);
      case 'codomain.which':
        return _which(r);
      case 'codomain.why':
        return _why(r);
      case 'codomain.valueK':
        return _valueK(r);
      case 'codomain.pair':
        return _pair(r);
      case 'count.all':
        return _countAll(r);
      case 'count.cond':
        return _permFixed(r, 'count', mode);
      case 'count.notBij':
        return _notBij(r);
      case 'count.neq':
        return _neq(r);
      case 'bij_range_eq.rangeLin':
        return _rangeLin(r);
      case 'bij_range_eq.pickEq':
        return _pickEq(r);
      case 'bij_range_eq.codEq':
        return _codEq(r);
      case 'bij_range_eq.misc':
        return _misc(r);
      case 'bij_shrink_codomain.half':
        return _half(r);
      case 'bij_shrink_codomain.finite':
        return _finite(r);
      case 'bij_shrink_codomain.lin':
        return _linShrink(r);
      case 'bij_shrink_codomain.vertex':
        return _vertex(r);
    }
    return null;
  }

  // ── 공통 도구 ─────────────────────────────────────────────
  static bool _check(bool claimed, bool brute) {
    if (claimed != brute) {
      selfCheckFailures++;
      final site = StackTrace.current.toString().split('\n')[1].trim();
      failSites[site] = (failSites[site] ?? 0) + 1;
      return false;
    }
    return true;
  }

  static String _add(int v) => v >= 0 ? '+$v' : '−${-v}';
  static String _n(int v) => v < 0 ? '−${-v}' : '$v';
  static String _set(Iterable<Object> v) => '{${v.join(',')}}';
  static String _lead(int a, String v) =>
      a == 1 ? v : (a == -1 ? '−$v' : '${_n(a)}$v');
  static String _lin(int a, int b) => b == 0
      ? _lead(a, 'x')
      : (b > 0 ? '${_lead(a, 'x')}+$b' : '${_lead(a, 'x')}−${-b}');
  static String _sq(int p, int q, {bool neg = false}) {
    final base = p == 0 ? 'x²' : '(x${p > 0 ? '−$p' : '+${-p}'})²';
    final tail = q == 0 ? '' : (q > 0 ? '+$q' : '−${-q}');
    return '${neg ? '−' : ''}$base$tail';
  }

  static String _xr(int a, int b) => '{x|$a≤x≤$b}';
  static String _yr(int a, int b) =>
      a <= b ? '{y|$a≤y≤$b}' : '{y|$b≤y≤$a}';

  static CorrGenItem? _it(
    Random r,
    String typeId,
    String mode,
    String stem,
    String correct,
    List<String> wrong,
    String left,
    String right,
  ) {
    final w = <String>[];
    for (final x in wrong) {
      if (x != correct && !w.contains(x)) w.add(x);
    }
    if (w.length < 4) return null;
    w.shuffle(r);
    return CorrGenItem(
      typeId: typeId,
      mode: mode,
      stem: stem,
      correct: correct,
      wrong: w.take(4).toList(),
      left: left,
      right: right,
    );
  }

  static CorrGenItem? _num(
    Random r,
    String typeId,
    String mode,
    String stem,
    int correct,
    List<int> cands,
    String left,
    String right, {
    bool allowNeg = false,
    String prefix = '',
    String suffix = '',
  }) {
    final pool = <int>[];
    for (final c in cands) {
      if (c != correct && (allowNeg || c > 0) && !pool.contains(c)) pool.add(c);
    }
    var k = 1;
    while (pool.length < 4 && k < 30) {
      for (final c in [correct + k, correct - k]) {
        if (c != correct && (allowNeg || c > 0) && !pool.contains(c)) pool.add(c);
      }
      k++;
    }
    return _it(
      r,
      typeId,
      mode,
      stem,
      '$prefix${_n(correct)}$suffix',
      [for (final v in pool) '$prefix${_n(v)}$suffix'],
      left,
      right,
    );
  }

  static List<int> _pick(Random r, int n, int lo, int hi) {
    final all = [for (var v = lo; v <= hi; v++) v]..shuffle(r);
    return all.take(n).toList()..sort();
  }

  static int _fact(int n) => n <= 1 ? 1 : n * _fact(n - 1);

  // ── 유한 대응 분류 ─────────────────────────────────────────
  static const _clsText = <String, String>{
    'bij': '일대일대응이다',
    'inj': '일대일함수이지만 치역이 공역과 달라 일대일대응은 아니다',
    'onto': '치역은 공역과 같지만 일대일함수가 아니므로 일대일대응이 아니다',
    'neither': '일대일함수도 아니고 치역도 공역과 다르므로 일대일대응이 아니다',
    'nf': '함수가 아니다',
  };

  static String _kind(List<int> xs, List<Object> ys, List<Object> f) {
    final used = f.toSet();
    final inj = used.length == xs.length;
    final onto = used.length == ys.length;
    if (inj && onto) return 'bij';
    if (inj) return 'inj';
    if (onto) return 'onto';
    return 'neither';
  }

  static CorrGenItem? _cls(Random r, String typeId, String mode, String style) {
    final want = const ['bij', 'bij', 'inj', 'onto', 'neither'][r.nextInt(5)];
    final n = 3 + r.nextInt(2);
    final xs = _pick(r, want == 'onto' ? n + 1 + r.nextInt(2) : n, 1, 9);
    final letters = r.nextBool();
    final ysCount = want == 'inj' ? n + 1 + r.nextInt(2) : n;
    final List<Object> ys = letters
        ? ['a', 'b', 'c', 'd', 'e', 'f'].take(ysCount).toList()
        : _pick(r, ysCount, 1, 9);
    List<Object>? f;
    for (var t = 0; t < 400 && f == null; t++) {
      final cand = [for (var i = 0; i < xs.length; i++) ys[r.nextInt(ys.length)]];
      if (_kind(xs, ys, cand) == want) f = cand;
    }
    if (f == null) return null;
    final kind = _kind(xs, ys, f);
    if (!_check(kind == want, true)) return null;
    final String body;
    switch (style) {
      case 'table':
        body =
            '대응표에서 x가 ${xs.join(', ')}일 때 y는 ${f.join(', ')}이다. ';
      case 'arrow':
        body = '화살표가 ${[for (var i = 0; i < xs.length; i++) '${xs[i]}→${f[i]}'].join(', ')}이다. ';
      default:
        body = '${[for (var i = 0; i < xs.length; i++) 'f(${xs[i]})=${f[i]}'].join(', ')}이다. ';
    }
    final stem =
        '정의역이 ${_set(xs)}이고 공역이 ${_set(ys)}이다. $body이 대응에 대한 설명으로 옳은 것은?';
    final right = switch (want) {
      'bij' => '함숫값이 서로 다르고 치역이 ${_set(ys)}로 공역과 같아.',
      'inj' => '함숫값이 서로 다르지만 치역이 ${_set(f.toSet().toList()..sort((a, b) => '$a'.compareTo('$b')))}라 공역과 달라.',
      'onto' => '치역은 공역과 같지만 같은 함숫값이 둘 있어 일대일함수가 아니야.',
      _ => '같은 함숫값이 있고 공역의 원소도 남아.',
    };
    return _it(
      r,
      typeId,
      mode,
      stem,
      _clsText[want]!,
      [for (final e in _clsText.entries) if (e.key != want) e.value],
      '일대일, 치역=공역',
      right,
    );
  }

  static CorrGenItem? _exist(Random r) {
    if (r.nextBool()) {
      final n = 3 + r.nextInt(6);
      return _num(
        r,
        'meaning',
        'exist',
        'n(X)=$n이고 함수 f:X→Y가 일대일대응일 때 n(Y)의 값은?',
        n,
        [n - 1, n + 1, n + 2, n * 2, n * n],
        '일대일대응이면 원소의 개수가 같다',
        '일대일이라 n(Y)≥n(X)이고 치역이 공역과 같아 n(Y)≤n(X)야. 그래서 n(Y)=$n이야.',
      );
    }
    final n = 2 + r.nextInt(5);
    String t(int a, int b) => 'n(X)=$a, n(Y)=$b';
    final pairs = <String>[];
    for (final d in [-2, -1, 1, 2, 3]) {
      final b = n + d;
      if (b >= 1) pairs.add(t(n, b));
    }
    return _it(
      r,
      'meaning',
      'exist',
      '두 집합 X, Y에 대해 X에서 Y로의 일대일대응이 존재하는 것은?',
      t(n, n),
      pairs,
      '일대일대응이 있으면 원소의 개수가 같다',
      '일대일대응이 있으려면 두 집합의 원소의 개수가 같아야 해. 그래서 ${t(n, n)}야.',
    );
  }

  static CorrGenItem? _always(Random r) {
    final k = 2 + r.nextInt(7);
    final trues = [
      'n(Y)=$k이다',
      '치역의 원소의 개수는 $k이다',
      '공역의 모든 원소가 함숫값이다',
      'f(x₁)=f(x₂)이면 x₁=x₂이다',
      '서로 다른 두 x의 함숫값은 서로 다르다',
    ];
    final falses = [
      'n(Y)>$k이다',
      'n(Y)<$k이다',
      '함숫값이 같은 서로 다른 두 x가 있다',
      '치역은 공역의 진부분집합이다',
      '공역에 함숫값이 아닌 원소가 있다',
      '정의역의 원소가 공역의 원소보다 많다',
    ];
    final c = trues[r.nextInt(trues.length)];
    return _it(
      r,
      'meaning',
      'always',
      '함수 f:X→Y가 일대일대응이고 n(X)=$k일 때, 항상 옳은 것은?',
      c,
      falses,
      '일대일대응의 뜻',
      '일대일대응이면 일대일함수이고 치역이 공역과 같아. 그래서 $c야.',
    );
  }

  static CorrGenItem? _boxed(Random r) {
    final pool = <(String, bool)>[
      ('일대일대응이면 일대일함수이다', true),
      ('일대일함수이면 일대일대응이다', false),
      ('일대일대응이면 치역이 공역과 같다', true),
      ('치역이 공역과 같으면 일대일대응이다', false),
      ('n(X)≠n(Y)이면 일대일대응이 아니다', true),
      ('n(X)=n(Y)인 함수는 모두 일대일대응이다', false),
      ('일대일함수이고 치역이 공역과 같으면 일대일대응이다', true),
      ('공역의 원소가 함숫값으로 모두 나오면 일대일함수이다', false),
    ]..shuffle(r);
    final three = pool.take(3).toList();
    final key = [for (var i = 0; i < 3; i++) if (three[i].$2) 'ㄱㄴㄷ'[i]];
    if (key.isEmpty) return null;
    String join(List<String> v) => v.join(', ');
    final cand = <List<String>>[
      ['ㄱ'], ['ㄴ'], ['ㄷ'], ['ㄱ', 'ㄴ'], ['ㄱ', 'ㄷ'], ['ㄴ', 'ㄷ'], ['ㄱ', 'ㄴ', 'ㄷ'],
    ];
    final correct = join(key);
    final wrong = [for (final c in cand) if (join(c) != correct) join(c)];
    return _it(
      r,
      'meaning',
      'boxed',
      '〈보기〉에서 옳은 것만을 있는 대로 고른 것은?\n'
          'ㄱ. ${three[0].$1}\nㄴ. ${three[1].$1}\nㄷ. ${three[2].$1}',
      correct,
      wrong,
      '일대일, 치역=공역',
      '각 문장을 일대일과 치역=공역으로 나누어 확인해. 옳은 것은 $correct이야.',
    );
  }

  // ── 표·화살표 ──────────────────────────────────────────────

  static CorrGenItem? _pickBij(Random r) {
    final n = 3 + r.nextInt(2);
    final xs = _pick(r, n, 1, 9);
    final ys = ['a', 'b', 'c', 'd', 'e'].take(n).toList();
    final good = [...ys]..shuffle(r);
    String arrows(List<Object> f) =>
        [for (var i = 0; i < n; i++) '${xs[i]}→${f[i]}'].join(', ');
    final wrong = <String>[];
    // 같은 함숫값이 있는 대응
    for (var t = 0; t < 60 && wrong.length < 6; t++) {
      final f = [for (var i = 0; i < n; i++) ys[r.nextInt(n)]];
      if (_kind(xs, ys, f) == 'neither' || _kind(xs, ys, f) == 'onto') {
        final s = arrows(f);
        if (!wrong.contains(s)) wrong.add(s);
      }
    }
    // 화살표 하나가 빠진 대응(함수가 아님)
    wrong.add([for (var i = 0; i < n - 1; i++) '${xs[i]}→${good[i]}'].join(', '));
    // 한 x에서 화살표가 둘
    wrong.add('${arrows(good)}, ${xs[0]}→${ys[(ys.indexOf(good[0]) + 1) % n]}');
    final f = good;
    if (!_check(_kind(xs, ys, f) == 'bij', true)) return null;
    return _it(
      r,
      'arrow',
      'pick',
      'X=${_set(xs)}에서 Y=${_set(ys)}로의 대응 중 일대일대응인 것은?',
      arrows(good),
      wrong,
      '함수, 일대일, 치역=공역',
      '모든 x에 화살표가 하나씩 있고 y가 서로 달라야 해. ${arrows(good)}만 공역의 원소가 모두 한 번씩 쓰여.',
    );
  }

  static CorrGenItem? _lastVal(Random r) {
    final n = 4;
    final xs = _pick(r, n, 1, 9);
    final numeric = r.nextBool();
    final List<Object> ys = numeric ? _pick(r, n, 1, 9) : ['a', 'b', 'c', 'd'];
    final f = [...ys]..shuffle(r);
    final hide = r.nextInt(n);
    final given = [
      for (var i = 0; i < n; i++)
        if (i != hide) 'f(${xs[i]})=${f[i]}',
    ].join(', ');
    return _it(
      r,
      'arrow',
      'last',
      'X=${_set(xs)}에서 Y=${_set(ys)}로의 함수 f가 일대일대응이다. $given일 때 f(${xs[hide]})의 값은?',
      '${f[hide]}',
      [for (final y in ys) if (y != f[hide]) '$y', '정할 수 없다'],
      '일대일대응이면 남는 원소 하나가 대응한다',
      '일대일대응이라 공역의 원소가 한 번씩만 쓰여. 남은 ${f[hide]}이 f(${xs[hide]})의 값이야.',
    );
  }

  static List<Object> _randYs(Random r, int n) {
    if (r.nextBool()) return _pick(r, n, 1, 9);
    final all = ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h']..shuffle(r);
    return (all.take(n).toList()..sort());
  }

  static CorrGenItem? _permFixed(Random r, String typeId, String mode) {
    final n = 4 + r.nextInt(2);
    final k = 1 + r.nextInt(2);
    final xs = _pick(r, n, 1, 9);
    final ys = _randYs(r, n);
    final cond = [for (var i = 0; i < k; i++) 'f(${xs[i]})=${ys[i]}'].join(', ');
    final ans = _fact(n - k);
    // 유한 집합에서 직접 센다.
    var brute = 0;
    void rec(int i, List<int> used) {
      if (i == n) {
        brute++;
        return;
      }
      for (var j = 0; j < n; j++) {
        if (used.contains(j)) continue;
        if (i < k && j != i) continue;
        rec(i + 1, [...used, j]);
      }
    }
    rec(0, []);
    if (!_check(brute == ans, true)) return null;
    return _num(
      r,
      typeId,
      mode,
      'X=${_set(xs)}에서 Y=${_set(ys)}로의 일대일대응 f 중 $cond인 것은 모두 몇 개인가?',
      ans,
      [_fact(n), _fact(n - 1), _fact(n - k) * k, _fact(n - k + 1), n - k],
      '남은 원소를 한 줄로 세운다',
      '$cond인 경우만 센다. 나머지 ${n - k}개를 일대일로 대응시키면 모두 ${n - k}!=$ans개야.',
    );
  }
  // ── 치역과 공역 ────────────────────────────────────────────
  static CorrGenItem? _rangeOf(Random r) {
    final n = 3;
    final xs = _pick(r, n, 1, 9);
    final ys = _pick(r, n + 1 + r.nextInt(2), 1, 9);
    final f = [...ys]..shuffle(r);
    final val = f.take(n).toList();
    final range = [...val]..sort();
    final others = <String>[];
    others.add(_set(ys));
    for (var t = 0; t < 30 && others.length < 8; t++) {
      final s = [...ys]..shuffle(r);
      final cut = s.take(n).toList()..sort();
      final txt = _set(cut);
      if (!others.contains(txt)) others.add(txt);
    }
    others.add(_set(xs));
    return _it(
      r,
      'range',
      'rangeOf',
      '정의역이 ${_set(xs)}, 공역이 ${_set(ys)}인 일대일함수 f가 '
          '${[for (var i = 0; i < n; i++) 'f(${xs[i]})=${val[i]}'].join(', ')}일 때, 치역은?',
      _set(range),
      others,
      '치역은 함숫값을 모은 집합',
      '함숫값을 모으면 ${_set(range)}이야. 공역 ${_set(ys)}과는 달라.',
    );
  }

  static CorrGenItem? _needCod(Random r) {
    final n = 3 + r.nextInt(2);
    final xs = _pick(r, n, 1, 9);
    final val = _pick(r, n, 1, 9);
    final shuffled = [...val]..shuffle(r);
    final wrongSets = <String>[];
    for (var t = 0; t < 40 && wrongSets.length < 6; t++) {
      final extra = 1 + r.nextInt(9);
      final s = {...val, extra}.toList()..sort();
      final txt = _set(s);
      if (txt != _set(val) && !wrongSets.contains(txt)) wrongSets.add(txt);
    }
    final dropped = [...val]..removeAt(r.nextInt(n));
    wrongSets.add(_set(dropped));
    wrongSets.add(_set(xs));
    return _it(
      r,
      'range',
      'needCod',
      '정의역이 ${_set(xs)}인 일대일함수 f의 함숫값이 '
          '${[for (var i = 0; i < n; i++) 'f(${xs[i]})=${shuffled[i]}'].join(', ')}이다. '
          'f가 일대일대응이 되도록 하는 공역은?',
      _set(val),
      wrongSets,
      '치역=공역',
      '일대일함수에서 공역을 치역과 같게 하면 일대일대응이야. 공역은 ${_set(val)}이야.',
    );
  }

  static CorrGenItem? _extra(Random r) {
    final n = 3 + r.nextInt(2);
    final xs = _pick(r, n, 1, 9);
    final ys = _pick(r, n + 1, 1, 9);
    final miss = ys[r.nextInt(ys.length)];
    final val = [...ys]..remove(miss);
    val.shuffle(r);
    return _it(
      r,
      'range',
      'extra',
      '정의역이 ${_set(xs)}, 공역이 ${_set(ys)}인 일대일함수 f가 '
          '${[for (var i = 0; i < n; i++) 'f(${xs[i]})=${val[i]}'].join(', ')}이다. '
          '공역의 원소 중 함숫값이 아닌 것은?',
      '$miss',
      [for (final y in ys) if (y != miss) '$y', for (final x in xs) if (!ys.contains(x)) '$x'],
      '공역에서 치역에 없는 원소',
      '함숫값은 ${val.join(', ')}이고 공역 ${_set(ys)}에서 빠진 원소는 $miss이야.',
    );
  }

  static CorrGenItem? _removeOne(Random r) {
    final n = 2 + r.nextInt(4);
    final d = 1 + r.nextInt(3);
    final m = n + d;
    return _num(
      r,
      'range',
      'removeOne',
      'n(X)=$n, n(Y)=$m이고 함수 f:X→Y가 일대일함수일 때, f가 일대일대응이 되도록 공역 Y에서 빼야 하는 원소의 개수는?',
      d,
      [d + 1, d - 1, n, m, n + d - 1, 2 * d],
      '공역의 원소 중 치역에 없는 원소',
      '치역의 원소는 $n개이고 공역의 원소는 $m개야. 공역에서 $m−$n=$d개를 빼야 해.',
    );
  }

  // ── 식 ────────────────────────────────────────────────────
  static bool _injGrid(double Function(double) f, double lo, double hi) {
    final seen = <int>{};
    for (var x = max(lo, -40.0); x <= min(hi, 40.0); x += 0.25) {
      if (!seen.add((f(x) * 1e6).round())) return false;
    }
    return true;
  }

  static List<double> _minMax(double Function(double) f, double lo, double hi) {
    var mn = double.infinity;
    var mx = -double.infinity;
    for (var x = lo; x <= hi + 1e-9; x += 0.25) {
      final y = f(x);
      mn = min(mn, y);
      mx = max(mx, y);
    }
    return [mn, mx];
  }

  static CorrGenItem? _pickLin(Random r) {
    final p = const [1, 2, 3, -1, -2][r.nextInt(5)];
    final k0 = r.nextInt(9) - 4;
    final q = -p * k0;
    final b = r.nextInt(9) - 4;
    final v = const ['k', 'a', 'm', 't'][r.nextInt(4)];
    final coef = q == 0 ? _lead(p, v) : (q > 0 ? '${_lead(p, v)}+$q' : '${_lead(p, v)}−${-q}');
    final fn = 'f(x)=${q == 0 ? coef : '($coef)'}x${b == 0 ? '' : (b > 0 ? '+$b' : '−${-b}')}';
    final good = '$v≠${_n(k0)}';
    final bad = r.nextBool();
    return _it(
      r,
      'expr',
      'pickLin',
      '$fn의 정의역과 공역이 모두 실수 전체일 때, f가 일대일대응이 ${bad ? '아니게' : '되도록'} 하는 $v의 조건은?',
      bad ? '$v=${_n(k0)}' : good,
      bad
          ? ['$v≠${_n(k0)}', '$v>${_n(k0)}', '$v<${_n(k0)}', '$v=${_n(-k0 == k0 ? k0 + 1 : -k0)}', '$v≠${_n(-k0 == k0 ? k0 + 1 : -k0)}']
          : ['$v=${_n(k0)}', '$v>${_n(k0)}', '$v<${_n(k0)}', '$v≠${_n(-k0 == k0 ? k0 + 1 : -k0)}', '$v=${_n(-k0 == k0 ? k0 + 1 : -k0)}'],
      '기울기≠0',
      '일차함수가 일대일대응이려면 기울기가 0이 아니어야 해. 기울기 $coef=0에서 $v=${_n(k0)}이야. ${bad ? '그래서 $v=${_n(k0)}일 때 기울기가 0이 돼.' : '그래서 $v≠${_n(k0)}이야.'}',
    );
  }
  static CorrGenItem? _interval(Random r) {
    final a = (r.nextBool() ? 1 : -1) * (1 + r.nextInt(3));
    final b = r.nextInt(7) - 3;
    final p = r.nextInt(5) - 3;
    final q = p + 1 + r.nextInt(3);
    double f(double x) => a * x + b;
    final mm = _minMax(f, p.toDouble(), q.toDouble());
    final lo = mm[0].round();
    final hi = mm[1].round();
    if (!_check(_injGrid(f, p.toDouble(), q.toDouble()), true)) return null;
    final fp = a * p + b;
    final fq = a * q + b;
    return _it(
      r,
      'expr',
      'interval',
      'f(x)=${_lin(a, b)}의 정의역이 ${_xr(p, q)}일 때, f가 일대일대응이 되도록 하는 공역은?',
      _yr(lo, hi),
      [
        _yr(lo, hi + 1),
        _yr(lo - 1, hi),
        _yr(p, q),
        _yr(min(b, fq), max(b, fq)),
        if (a < 0) _yr(fp, fq),
        '실수 전체',
        _yr(lo + 1, hi + 1),
      ],
      'f(${_n(p)}), f(${_n(q)})',
      'f(${_n(p)})=${_n(fp)}, f(${_n(q)})=${_n(fq)}이고 ${a > 0 ? '증가' : '감소'}하므로 치역은 ${_yr(lo, hi)}이야. 공역을 치역과 같게 해.',
    );
  }

  static CorrGenItem? _constLin(Random r) {
    final inc = r.nextBool();
    final a = 1 + r.nextInt(4);
    final b = r.nextInt(7) - 3;
    final p = 1 + r.nextInt(2);
    final q = p + 1 + r.nextInt(3);
    final aa = inc ? a : -a;
    int f(int x) => aa * x + b;
    final c = inc ? f(p) : f(q);
    final d = inc ? f(q) : f(p);
    double g(double x) => aa * x + b;
    final mm = _minMax(g, p.toDouble(), q.toDouble());
    if (!_check(mm[0].round() == c && mm[1].round() == d, true)) return null;
    final ans = aa + b;
    // 증가로만 풀었을 때의 값
    final wrongA = (d - c) ~/ (q - p);
    final wrongB = c - wrongA * p;
    return _num(
      r,
      'expr',
      'constLin',
      'f(x)=ax+b의 정의역이 ${_xr(p, q)}, 공역이 ${_yr(c, d)}인 일대일대응일 때, a+b의 값은? (단, ${inc ? 'a>0' : 'a<0'})',
      ans,
      [wrongA + wrongB, -aa + b, aa - b, a + b, c + d, b],
      '${inc ? 'f(${_n(p)})=$c, f(${_n(q)})=$d' : 'f(${_n(p)})=$d, f(${_n(q)})=$c'}',
      '${inc ? '증가' : '감소'}하므로 ${inc ? 'f(${_n(p)})=$c, f(${_n(q)})=$d' : 'f(${_n(p)})=$d, f(${_n(q)})=$c'}야. a=${_n(aa)}, b=${_n(b)}이므로 a+b=${_n(ans)}야.',
      allowNeg: true,
    );
  }

  static CorrGenItem? _constQuad(Random r) {
    final p = 1 + r.nextInt(4);
    final m = r.nextInt(9) - 4;
    final k = m + p * p;
    double f(double x) => x * x - 2 * p * x + k;
    final mm = _minMax(f, p.toDouble(), p + 20.0);
    if (!_check(mm[0].round() == m, true) ||
        !_check(_injGrid(f, p.toDouble(), p + 20.0), true)) {
      return null;
    }
    return _num(
      r,
      'expr',
      'constQuad',
      'f(x)=x²−${2 * p}x+k의 정의역이 {x|x≥$p}, 공역이 {y|y≥${_n(m)}}인 일대일대응일 때, 상수 k의 값은?',
      k,
      [m, k + p, k - p, m - p * p, m + p, p * p],
      '꼭짓점의 y좌표=치역의 최솟값',
      'f(x)=(x−$p)²${_add(k - p * p)}이고 x≥$p에서 증가해. 치역이 {y|y≥${_n(k - p * p)}}이므로 ${_n(k - p * p)}=${_n(m)}에서 k=${_n(k)}이야.',
      allowNeg: true,
    );
  }

  // ── 공역을 바꾼 경우 ────────────────────────────────────────
  static CorrGenItem? _which(Random r) {
    switch (r.nextInt(4)) {
      case 0:
        final a = (r.nextBool() ? 1 : -1) * (1 + r.nextInt(3));
        final b = r.nextInt(7) - 3;
        final p = r.nextInt(4) - 2;
        final q = p + 1 + r.nextInt(3);
        double f(double x) => a * x + b;
        final mm = _minMax(f, p.toDouble(), q.toDouble());
        final lo = mm[0].round();
        final hi = mm[1].round();
        return _it(
          r,
          'codomain',
          'which',
          'f(x)=${_lin(a, b)}의 정의역이 ${_xr(p, q)}일 때, f가 일대일대응이 되도록 하는 공역은?',
          _yr(lo, hi),
          [_yr(lo, hi + 2), _yr(lo - 1, hi), _yr(lo + 1, hi), _yr(p, q), '실수 전체'],
          '정의역에서의 치역',
          '정의역의 양 끝에서 f(${_n(p)})=${_n(a * p + b)}, f(${_n(q)})=${_n(a * q + b)}이야. 치역은 ${_yr(lo, hi)}이야.',
        );
      case 1:
        final p = r.nextInt(5) - 2;
        final q = r.nextInt(7) - 3;
        final right = r.nextBool();
        return _it(
          r,
          'codomain',
          'which',
          'f(x)=${_sq(p, q)}의 정의역이 {x|x${right ? '≥' : '≤'}$p}일 때, f가 일대일대응이 되도록 하는 공역은?',
          '{y|y≥${_n(q)}}',
          ['{y|y≤${_n(q)}}', '{y|y≥${_n(q + 1)}}', '{y|y≥${_n(q - 1)}}', '실수 전체', '{y|y≥${_n(p)}}'],
          '꼭짓점에서 시작하는 한쪽',
          '정의역이 축 x=$p의 한쪽이라 일대일이야. 최솟값이 ${_n(q)}이므로 치역은 {y|y≥${_n(q)}}이야.',
        );
      case 2:
        final p = r.nextInt(5) - 2;
        final q = r.nextInt(7) - 3;
        return _it(
          r,
          'codomain',
          'which',
          'f(x)=${_sq(p, q, neg: true)}의 정의역이 {x|x≥$p}일 때, f가 일대일대응이 되도록 하는 공역은?',
          '{y|y≤${_n(q)}}',
          ['{y|y≥${_n(q)}}', '{y|y≤${_n(q + 1)}}', '{y|y≤${_n(q - 1)}}', '실수 전체', '{y|y≤${_n(p)}}'],
          '위로 볼록한 포물선, 최댓값',
          '위로 볼록하므로 최댓값이 ${_n(q)}이고 x≥$p에서 감소해. 치역은 {y|y≤${_n(q)}}이야.',
        );
      default:
        final c = r.nextInt(5) - 2;
        final p = r.nextInt(4) - 3;
        return _it(
          r,
          'codomain',
          'which',
          'f(x)=|x${p >= 0 ? '+$p' : '−${-p}'}|${c == 0 ? '' : (c > 0 ? '+$c' : '−${-c}')}의 정의역이 {x|x≥${_n(-p)}}일 때, f가 일대일대응이 되도록 하는 공역은?',
          '{y|y≥${_n(c)}}',
          ['{y|y≤${_n(c)}}', '{y|y≥${_n(c + 1)}}', '{y|y≥${_n(c - 1)}}', '실수 전체', '{y|y≥${_n(-p)}}'],
          '꼭짓점에서 오른쪽',
          '정의역이 꼭짓점 x=${_n(-p)}에서 오른쪽이라 f(x)=x${p >= 0 ? '+$p' : '−${-p}'}${c == 0 ? '' : (c > 0 ? '+$c' : '−${-c}')}로 증가해. 치역은 {y|y≥${_n(c)}}이야.',
        );
    }
  }

  static CorrGenItem? _why(Random r) {
    final kind = r.nextInt(3);
    final String fn;
    final String dom;
    final String cod;
    final String want;
    if (kind == 0) {
      final c = r.nextInt(7) - 3;
      fn = _sq(0, c);
      dom = '실수 전체';
      cod = '실수 전체';
      want = 'neither';
    } else if (kind == 1) {
      final a = (r.nextBool() ? 1 : -1) * (1 + r.nextInt(3));
      final b = r.nextInt(7) - 3;
      final p = r.nextInt(3) - 1;
      final q = p + 1 + r.nextInt(3);
      fn = _lin(a, b);
      dom = _xr(p, q);
      cod = '실수 전체';
      want = 'inj';
    } else {
      final c = r.nextInt(5) - 2;
      fn = _sq(0, c);
      dom = '실수 전체';
      cod = '{y|y≥${_n(c)}}';
      want = 'onto';
    }
    return _it(
      r,
      'codomain',
      'why',
      'f(x)=$fn의 정의역이 $dom, 공역이 $cod일 때, 이 대응에 대한 설명으로 옳은 것은?',
      _clsText[want]!,
      [for (final e in _clsText.entries) if (e.key != want) e.value],
      '일대일, 치역=공역',
      switch (want) {
        'neither' => '서로 다른 두 x에서 같은 y가 나오고, 치역도 공역과 달라.',
        'inj' => '일대일이지만 정의역이 구간이라 치역도 구간이어서 공역과 달라.',
        _ => '치역은 공역과 같지만 f(1)=f(−1)이라 일대일이 아니야.',
      },
    );
  }

  static CorrGenItem? _valueK(Random r) {
    if (r.nextBool()) {
      final a = 1 + r.nextInt(3);
      final b = r.nextInt(7) - 3;
      final p = r.nextInt(3) - 1;
      final q = p + 1 + r.nextInt(3);
      final k = a * q + b;
      final c = a * p + b;
      double f(double x) => a * x + b;
      final mm = _minMax(f, p.toDouble(), q.toDouble());
      if (!_check(mm[0].round() == c && mm[1].round() == k, true)) return null;
      return _num(
        r,
        'codomain',
        'valueK',
        'f(x)=${_lin(a, b)}의 정의역이 ${_xr(p, q)}, 공역이 {y|${_n(c)}≤y≤k}인 일대일대응일 때, k의 값은?',
        k,
        [c, k + 1, k - 1, a * p + b + a, q, a * (q + 1) + b],
        '정의역 끝점의 함숫값',
        '증가하므로 최댓값은 f(${_n(q)})=${_n(k)}이야. k=${_n(k)}이야.',
        allowNeg: true,
      );
    }
    final a = 1 + r.nextInt(3);
    final b = r.nextInt(7) - 3;
    final p = r.nextInt(3) - 1;
    final q = p + 1 + r.nextInt(3);
    final m = -a * q + b;
    final k = -a * p + b;
    double f(double x) => -a * x + b;
    final mm = _minMax(f, p.toDouble(), q.toDouble());
    if (!_check(mm[0].round() == m && mm[1].round() == k, true)) return null;
    return _num(
      r,
      'codomain',
      'valueK',
      'f(x)=${_lin(-a, b)}의 정의역이 ${_xr(p, q)}, 공역이 {y|k≤y≤${_n(k)}}인 일대일대응일 때, k의 값은?',
      m,
      [k, m + 1, m - 1, -a * p + b - a, p, -a * (q + 1) + b],
      '정의역 끝점의 함숫값',
      '감소하므로 최솟값은 f(${_n(q)})=${_n(m)}이야. k=${_n(m)}이야.',
      allowNeg: true,
    );
  }

  static CorrGenItem? _pair(Random r) {
    final a = (r.nextBool() ? 1 : -1) * (1 + r.nextInt(3));
    final b = r.nextInt(7) - 3;
    final p = r.nextInt(3) - 1;
    final q = p + 1 + r.nextInt(2);
    double f(double x) => a * x + b;
    final mm = _minMax(f, p.toDouble(), q.toDouble());
    final lo = mm[0].round();
    final hi = mm[1].round();
    String t(String d, String c) => '정의역 $d, 공역 $c';
    final good = t(_xr(p, q), _yr(lo, hi));
    return _it(
      r,
      'codomain',
      'pair',
      'f(x)=${_lin(a, b)}가 일대일대응이 되도록 정의역과 공역을 짝지은 것은?',
      good,
      [
        t(_xr(p, q), _yr(lo, hi + 1)),
        t(_xr(p, q + 1), _yr(lo, hi)),
        t(_xr(p, q), '실수 전체'),
        t('실수 전체', _yr(lo, hi)),
        t(_xr(p, q), _yr(p, q)),
      ],
      '정의역의 치역=공역',
      '정의역 ${_xr(p, q)}에서의 치역이 ${_yr(lo, hi)}이야. 공역이 이것과 같아야 해.',
    );
  }

  // ── 원소 개수 ──────────────────────────────────────────────
  static CorrGenItem? _countAll(Random r) {
    final n = 3 + r.nextInt(3);
    final xs = _pick(r, n, 1, 9);
    final ys = _randYs(r, n);
    return _num(
      r,
      'count',
      'all',
      'X=${_set(xs)}에서 Y=${_set(ys)}로의 일대일대응은 모두 몇 개인가?',
      _fact(n),
      [n, n * n, _fact(n - 1), _fact(n) * 2, _fact(n + 1), n * (n - 1)],
      'n개를 한 줄로 세우는 방법',
      'f(${xs[0]})는 $n개, f(${xs[1]})는 ${n - 1}개, ...를 고를 수 있어. 모두 $n!=${_fact(n)}개야.',
    );
  }

  static CorrGenItem? _notBij(Random r) {
    final n = 2 + r.nextInt(2);
    final m = n + 1 + r.nextInt(2);
    var perm = 1;
    for (var i = 0; i < n; i++) {
      perm *= m - i;
    }
    final xs = _pick(r, n, 1, 9);
    final ys = _randYs(r, m);
    // 일대일함수는 모두 치역이 공역보다 작다. 대응이 아닌 일대일함수의 개수.
    return _num(
      r,
      'count',
      'notBij',
      'X=${_set(xs)}에서 Y=${_set(ys)}로의 일대일함수 중 일대일대응이 아닌 것은 모두 몇 개인가?',
      perm,
      [m * n, _fact(m), perm - _fact(n), _fact(n), perm + _fact(n), n * m * 2],
      'n(X)<n(Y)이면 일대일대응은 없다',
      '일대일함수는 $m×…를 $n번 곱한 $perm개이고, n(X)≠n(Y)라 일대일대응은 없어. 그래서 $perm개야.',
    );
  }

  static CorrGenItem? _neq(Random r) {
    final n = 3 + r.nextInt(2);
    final xs = _pick(r, n, 1, 9);
    // X에서 X로의 일대일대응 중 f(첫 원소)≠첫 원소인 것의 개수
    var brute = 0;
    void rec(int i, List<int> used) {
      if (i == n) {
        brute++;
        return;
      }
      for (var j = 0; j < n; j++) {
        if (used.contains(j)) continue;
        if (i == 0 && j == 0) continue;
        rec(i + 1, [...used, j]);
      }
    }
    rec(0, []);
    final ans = _fact(n) - _fact(n - 1);
    if (!_check(brute == ans, true)) return null;
    final x0 = xs.first;
    return _num(
      r,
      'count',
      'neq',
      'X=${_set(xs)}에서 X로의 일대일대응 f 중 f($x0)≠$x0인 것은 모두 몇 개인가?',
      ans,
      [_fact(n), _fact(n - 1), _fact(n) + _fact(n - 1), (n - 1) * (n - 1), _fact(n - 2)],
      '전체에서 f($x0)=$x0인 경우를 뺀다',
      '전체는 $n!=${_fact(n)}개이고 f($x0)=$x0인 것은 ${n - 1}!=${_fact(n - 1)}개야. 그래서 $ans개야.',
    );
  }
  // ── 치역과 공역이 같은지 ────────────────────────────────────
  static CorrGenItem? _rangeLin(Random r) {
    final a = (r.nextBool() ? 1 : -1) * (1 + r.nextInt(3));
    final b = r.nextInt(7) - 3;
    final p = r.nextInt(3) - 1;
    final q = p + 1 + r.nextInt(3);
    double f(double x) => a * x + b;
    final mm = _minMax(f, p.toDouble(), q.toDouble());
    final lo = mm[0].round();
    final hi = mm[1].round();
    final same = r.nextBool();
    final cLo = same ? lo : lo - 1;
    final cHi = same ? hi : hi + 1 + r.nextInt(2);
    String t(int x, int y, bool s) =>
        '치역은 ${_yr(x, y)}이고 공역과 ${s ? '같다' : '다르다'}';
    return _it(
      r,
      'bij_range_eq',
      'rangeLin',
      'f(x)=${_lin(a, b)}의 정의역이 ${_xr(p, q)}, 공역이 ${_yr(cLo, cHi)}일 때, 치역과 공역에 대한 설명으로 옳은 것은?',
      t(lo, hi, same),
      [t(lo, hi, !same), t(lo, hi + 1, same), t(lo - 1, hi, same), t(p, q, same), t(lo + 1, hi, !same)],
      '정의역 끝점의 함숫값으로 치역을 구한다',
      'f(${_n(p)})=${_n(a * p + b)}, f(${_n(q)})=${_n(a * q + b)}이므로 치역은 ${_yr(lo, hi)}이야. 공역 ${_yr(cLo, cHi)}과 ${same ? '같아' : '달라'}.',
    );
  }

  static CorrGenItem? _pickEq(Random r) {
    final q = r.nextInt(7) - 3;
    final p = r.nextInt(5) - 2;
    final up = r.nextBool();
    final good = up ? '{y|y≥${_n(q)}}' : '{y|y≤${_n(q)}}';
    final wrong = up
        ? ['{y|y≤${_n(q)}}', '{y|y≥${_n(q + 1)}}', '{y|y≥${_n(q - 1)}}', '실수 전체', '{y|y≥${_n(p)}}']
        : ['{y|y≥${_n(q)}}', '{y|y≤${_n(q + 1)}}', '{y|y≤${_n(q - 1)}}', '실수 전체', '{y|y≤${_n(p)}}'];
    return _it(
      r,
      'bij_range_eq',
      'pickEq',
      'f(x)=${_sq(p, q, neg: !up)}의 정의역이 실수 전체일 때, 치역과 공역이 같아지도록 하는 공역은?',
      good,
      wrong,
      '치역을 먼저 구한다',
      '${up ? '아래로 볼록해서 최솟값' : '위로 볼록해서 최댓값'}이 ${_n(q)}이므로 치역은 $good이야.',
    );
  }

  static CorrGenItem? _codEq(Random r) {
    final a = (r.nextBool() ? 1 : -1) * (2 + r.nextInt(3));
    final b = r.nextInt(7) - 3;
    final cands = [
      '치역이 실수 전체이므로 공역과 같다',
      '치역이 {y|y≥${_n(b)}}이므로 공역과 같다',
      '치역이 {y|y≠${_n(b)}}이므로 공역과 다르다',
      '${_n(a)}≠0이라 치역이 공역과 다르다',
      '정의역이 실수 전체이므로 치역과 공역이 다르다',
    ];
    return _it(
      r,
      'bij_range_eq',
      'codEq',
      'f(x)=${_lin(a, b)}의 정의역과 공역이 모두 실수 전체일 때, 치역과 공역에 대한 설명으로 옳은 것은?',
      cands[0],
      cands.sublist(1),
      '기울기≠0인 일차함수의 치역',
      '기울기가 ${_n(a)}로 0이 아니라 y를 어떤 실수로 잡아도 x=(y${_add(-b)})/${_n(a)}가 있어. 치역은 실수 전체야.',
    );
  }

  static CorrGenItem? _misc(Random r) {
    final n = 2 + r.nextInt(6);
    final eq = r.nextInt(3) == 0;
    final m = eq ? n : n + 1 + r.nextInt(3);
    final good = eq
        ? ['f가 일대일함수이면 일대일대응이다', 'f가 일대일함수이면 치역이 공역과 같다', '치역이 공역과 같으면 f는 일대일함수이다']
        : ['f는 일대일대응이 아니다', '치역이 공역과 같을 수 없다', '공역에는 함숫값이 아닌 원소가 있다'];
    final bad = eq
        ? ['f가 일대일함수여도 일대일대응이 아닐 수 있다', '치역이 공역보다 작다', '공역에 함숫값이 아닌 원소가 있다', 'f가 일대일대응이 되려면 공역을 줄여야 한다', '정의역의 원소가 공역의 원소보다 많다']
        : ['f는 일대일대응이다', '치역이 공역과 같다', '공역의 모든 원소가 함숫값이다', '정의역의 원소가 공역의 원소보다 많다', 'f가 일대일대응이 되려면 정의역을 줄여야 한다'];
    final c = good[r.nextInt(good.length)];
    return _it(
      r,
      'bij_range_eq',
      'misc',
      'n(X)=$n, n(Y)=$m이고 함수 f:X→Y가 일대일함수일 때, 옳은 것은?',
      c,
      bad,
      '일대일이라는 것과 치역=공역은 따로 본다',
      eq
          ? '일대일함수라 치역의 원소는 $n개이고 공역도 $m개야. 그래서 치역=공역이고 일대일대응이야.'
          : '일대일함수라 치역의 원소는 $n개이고 공역은 $m개야. 공역에 남는 원소가 있어 일대일대응이 아니야.',
    );
  }
  // ── 공역을 줄여 일대일대응 만들기 ────────────────────────────
  static CorrGenItem? _half(Random r) {
    final p = r.nextInt(5) - 2;
    final q = r.nextInt(7) - 3;
    final up = r.nextBool();
    final right = r.nextBool();
    final good = up ? '{y|y≥${_n(q)}}' : '{y|y≤${_n(q)}}';
    final wrong = up
        ? ['{y|y≤${_n(q)}}', '{y|y≥${_n(q + 1)}}', '{y|y≥${_n(q - 1)}}', '실수 전체', '{y|y≥${_n(p)}}']
        : ['{y|y≥${_n(q)}}', '{y|y≤${_n(q + 1)}}', '{y|y≤${_n(q - 1)}}', '실수 전체', '{y|y≤${_n(p)}}'];
    // 정의역이 축의 한쪽이면 일대일이고 치역이 한쪽 반직선이다.
    double f(double x) => (up ? 1 : -1) * (x - p) * (x - p) + q;
    final lo = right ? p.toDouble() : -30.0;
    final hi = right ? 30.0 : p.toDouble();
    if (!_check(_injGrid(f, lo, hi), true)) return null;
    final mm = _minMax(f, lo, hi);
    if (!_check(up ? mm[0].round() == q : mm[1].round() == q, true)) return null;
    return _it(
      r,
      'bij_shrink_codomain',
      'half',
      'f(x)=${_sq(p, q, neg: !up)}의 정의역이 {x|x${right ? '≥' : '≤'}$p}이고 공역이 실수 전체이다. '
          '공역을 줄여 f가 일대일대응이 되게 할 때, 줄인 공역은?',
      good,
      wrong,
      '일대일이므로 치역만 공역으로 둔다',
      '정의역이 축 x=$p의 한쪽이라 일대일이야. 치역이 $good이므로 공역을 $good로 줄여야 해.',
    );
  }

  static CorrGenItem? _finite(Random r) {
    final n = 3 + r.nextInt(2);
    final d = 1 + r.nextInt(2);
    final xs = _pick(r, n, 1, 9);
    final ys = _pick(r, n + d, 1, 9);
    final miss = [...ys]..shuffle(r);
    final dropped = miss.take(d).toList()..sort();
    final val = [for (final y in ys) if (!dropped.contains(y)) y]..shuffle(r);
    final sum = dropped.fold<int>(0, (s, v) => s + v);
    return _num(
      r,
      'bij_shrink_codomain',
      'finite',
      '정의역이 ${_set(xs)}, 공역이 ${_set(ys)}인 일대일함수 f가 '
          '${[for (var i = 0; i < n; i++) 'f(${xs[i]})=${val[i]}'].join(', ')}이다. '
          '공역에서 ${d == 1 ? '원소 한 개' : '원소 $d개'}를 빼서 f를 일대일대응으로 만들 때, 뺀 원소의 합은?',
      sum,
      [ys.fold<int>(0, (s, v) => s + v), val.fold<int>(0, (s, v) => s + v), sum + 1, sum - 1, sum + 2, dropped.first],
      '함숫값으로 쓰이지 않은 공역의 원소',
      '함숫값은 ${val.join(', ')}이고 공역에서 남는 원소는 ${dropped.join(', ')}이야. 이것을 빼면 돼. 합은 $sum이야.',
    );
  }

  static CorrGenItem? _linShrink(Random r) {
    final a = (r.nextBool() ? 1 : -1) * (1 + r.nextInt(3));
    final b = r.nextInt(7) - 3;
    final p = r.nextInt(3) - 1;
    final q = p + 1 + r.nextInt(3);
    double f(double x) => a * x + b;
    final mm = _minMax(f, p.toDouble(), q.toDouble());
    final lo = mm[0].round();
    final hi = mm[1].round();
    if (!_check(_injGrid(f, p.toDouble(), q.toDouble()), true)) return null;
    final s = lo + hi;
    return _num(
      r,
      'bij_shrink_codomain',
      'lin',
      'f(x)=${_lin(a, b)}의 정의역이 ${_xr(p, q)}이고 공역이 실수 전체이다. 공역을 {y|α≤y≤β}로 줄여 f를 일대일대응으로 만들 때, α+β의 값은?',
      s,
      [hi - lo, a * (p + q) + b, lo, hi, s + 1, s - 1, 2 * b + a * (p + q)],
      '정의역에서의 최솟값과 최댓값',
      '정의역 끝에서 f(${_n(p)})=${_n(a * p + b)}, f(${_n(q)})=${_n(a * q + b)}이야. α=${_n(lo)}, β=${_n(hi)}이므로 α+β=${_n(s)}이야.',
      allowNeg: true,
    );
  }

  static CorrGenItem? _vertex(Random r) {
    final p = 1 + r.nextInt(4);
    final m = r.nextInt(9) - 4;
    final rr = m + p * p;
    double f(double x) => x * x - 2 * p * x + rr;
    final mm = _minMax(f, p.toDouble(), p + 20.0);
    if (!_check(mm[0].round() == m, true)) return null;
    return _num(
      r,
      'bij_shrink_codomain',
      'vertex',
      'f(x)=x²−${2 * p}x${_add(rr)}의 정의역이 {x|x≥$p}이고 공역이 실수 전체이다. 공역을 {y|y≥k}로 줄여 f를 일대일대응으로 만들 때, k의 값은?',
      m,
      [rr, rr - p, rr + p, -m, m + p, m - p],
      '꼭짓점의 y좌표',
      'f(x)=(x−$p)²${_add(m)}이고 x≥$p에서 증가해. 치역이 {y|y≥${_n(m)}}이므로 k=${_n(m)}이야.',
      allowNeg: true,
    );
  }
}