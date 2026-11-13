import 'dart:math';

/// H-FN-24 통과용 파라미터 생성기. 고정 문항과 섞어 회차마다 다른 문항을 만든다.
/// 정답은 만들 때마다 격자 점으로 다시 계산해 확인한다. 어긋나면 그 문항은 버린다.
class OneToOneGenItem {
  const OneToOneGenItem({
    required this.typeId,
    required this.mode,
    required this.stem,
    required this.correct,
    required this.wrong,
    required this.left,
    required this.right,
    this.sketch,
    this.sketchCaption,
  });

  final String typeId;

  /// 묻는 방식 이름. 한 회차에서 방식이 골고루 나오도록 쓴다.
  final String mode;
  final String stem;
  final String correct;
  final List<String> wrong;
  final String left;
  final String right;
  final String? sketch;
  final String? sketchCaption;
}

class _Dom {
  const _Dom(this.text, this.has);
  final String text;
  final bool Function(double) has;
}

class _Fx {
  const _Fx(this.text, this.f, this.kind);
  final String text;
  final double Function(double) f;
  final String kind;
}

class _Sk {
  const _Sk(this.key, this.caption, this.kind);
  final String key;
  final String caption;

  /// inj: 일대일함수, non: 함수이지만 일대일이 아님, nf: 함수가 아님
  final String kind;
}

abstract final class OneToOneGenerators {
  /// 격자 재계산과 식으로 구한 정답이 어긋난 횟수. 테스트에서 0이어야 한다.
  static int selfCheckFailures = 0;
  static final failSites = <String, int>{};

  static const modes = <String, List<String>>{
    'meaning': ['judge', 'count', 'counter', 'concept'],
    'arrow': ['table', 'pick', 'last', 'range'],
    'hline': ['sketch', 'count', 'value', 'expr'],
    'expr': ['pick', 'notPick', 'reason', 'boxed'],
    'domain': ['interval', 'choose', 'intMax', 'kRange'],
    'mono': ['shape', 'domainShape', 'pieces', 'pieceA'],
    'oto_mono': ['order', 'why', 'witness', 'cmin'],
    'oto_slope': ['cond', 'notCond', 'direction', 'square'],
  };

  static const _letters = ['a', 'b', 'c', 'd', 'e', 'f'];

  static List<OneToOneGenItem> generate({
    required String typeId,
    required int count,
    required Random random,
  }) {
    final ms = modes[typeId];
    if (ms == null || count <= 0) return const [];
    final seen = <String>{};
    final out = <OneToOneGenItem>[];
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

  static OneToOneGenItem? _make(String typeId, String mode, Random r) {
    switch (typeId) {
      case 'meaning':
        return switch (mode) {
          'judge' => _judge(r, 'meaning', mode, 'fvals'),
          'count' => _count(r),
          'counter' => _counter(r),
          _ => _concept(r),
        };
      case 'arrow':
        return switch (mode) {
          'table' => _judge(
            r,
            'arrow',
            mode,
            const ['table', 'arrow', 'pairs'][r.nextInt(3)],
          ),
          'pick' => _arrowPick(r),
          'last' => _arrowLast(r),
          _ => _arrowRange(r),
        };
      case 'hline':
        return switch (mode) {
          'sketch' => _sketch(r),
          'count' => _hCount(r),
          'value' => _hValue(r),
          _ => _hExpr(r),
        };
      case 'expr':
        return switch (mode) {
          'pick' => _exprPick(r, true),
          'notPick' => _exprPick(r, false),
          'reason' => _exprReason(r),
          _ => _exprBoxed(r),
        };
      case 'domain':
        return switch (mode) {
          'interval' => _domInterval(r),
          'choose' => _domChoose(r),
          'intMax' => _domIntMax(r),
          _ => _domK(r),
        };
      case 'mono':
        return switch (mode) {
          'shape' => _monoShape(r, restricted: false),
          'domainShape' => _monoShape(r, restricted: true),
          'pieces' => _pieces(r),
          _ => _pieceA(r),
        };
      case 'oto_mono':
        return switch (mode) {
          'order' => _otoOrder(r),
          'why' => _otoWhy(r),
          'witness' => _otoWitness(r),
          _ => _otoCmin(r),
        };
      case 'oto_slope':
        return switch (mode) {
          'cond' => _slopeCond(r, true),
          'notCond' => _slopeCond(r, false),
          'direction' => _slopeDirection(r),
          _ => _slopeSquare(r),
        };
    }
    return null;
  }

  // ── 공통 도우미 ───────────────────────────────────────────
  static String _n(int v) => v < 0 ? '−${-v}' : '$v';
  static String _t(int v) => v == 0 ? '' : (v > 0 ? '+$v' : '−${-v}');

  static String _lead(int a, String x) =>
      a == 1 ? x : (a == -1 ? '−$x' : '${_n(a)}$x');

  static String _lin(int a, int b) => '${_lead(a, 'x')}${_t(b)}';

  static String _sq(int p, int q, {bool neg = false}) {
    final base = p == 0 ? 'x²' : (p > 0 ? '(x−$p)²' : '(x+${-p})²');
    return '${neg ? '−' : ''}$base${_t(q)}';
  }

  static String _abs(int p, int q) {
    final inner = p == 0 ? 'x' : (p > 0 ? 'x−$p' : 'x+${-p}');
    return '|$inner|${_t(q)}';
  }

  static int _perm(int m, int n) {
    var v = 1;
    for (var i = 0; i < n; i++) {
      v *= m - i;
    }
    return v;
  }

  static int _comb(int m, int n) {
    var v = 1;
    for (var i = 0; i < n; i++) {
      v = v * (m - i) ~/ (i + 1);
    }
    return v;
  }

  static List<int> _distinct(Random r, int n, int lo, int hi) {
    final pool = [for (var v = lo; v <= hi; v++) v]..shuffle(r);
    return pool.take(n).toList();
  }

  static OneToOneGenItem? _it(
    Random r,
    String typeId,
    String mode,
    String stem,
    String correct,
    List<String> wrong,
    String left,
    String right, {
    String? sketch,
    String? caption,
  }) {
    final w = <String>[];
    for (final x in wrong) {
      if (x != correct && !w.contains(x)) w.add(x);
    }
    if (w.length < 4) return null;
    w.shuffle(r);
    return OneToOneGenItem(
      typeId: typeId,
      mode: mode,
      stem: stem,
      correct: correct,
      wrong: w.take(4).toList(),
      left: left,
      right: right,
      sketch: sketch,
      sketchCaption: caption,
    );
  }

  static OneToOneGenItem? _numItem(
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
      if (c != correct && (allowNeg || c >= 0) && !pool.contains(c)) pool.add(c);
    }
    var k = 1;
    while (pool.length < 4 && k < 30) {
      for (final c in [correct + k, correct - k]) {
        if (c != correct && (allowNeg || c >= 0) && !pool.contains(c)) {
          pool.add(c);
        }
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

  static bool _check(bool claimed, bool brute) {
    if (claimed != brute) {
      selfCheckFailures++;
      final site = StackTrace.current.toString().split('\n')[1].trim();
      failSites[site] = (failSites[site] ?? 0) + 1;
      return false;
    }
    return true;
  }

  static const _domAll = _Dom('실수 전체', _always);
  static bool _always(double x) => true;

  static _Dom _domGe(int c) => _Dom('x≥${_n(c)}', (x) => x >= c);
  static _Dom _domLe(int c) => _Dom('x≤${_n(c)}', (x) => x <= c);
  static _Dom _domClosed(int c, int d) =>
      _Dom('${_n(c)}≤x≤${_n(d)}', (x) => x >= c && x <= d);

  static Iterable<double> _grid() sync* {
    for (var i = -80; i <= 80; i++) {
      yield i / 4.0;
    }
  }

  /// 두 조각 y=s·x+b (왼쪽), y=t·x+e (오른쪽)이 경계 c에서 일대일인지 정확히 확인한다.
  /// 왼쪽 조각의 격자 점마다 같은 y를 갖는 오른쪽 점이 오른쪽 구간에 있는지 계산한다.
  static bool _pieceInj(
    num s,
    num b,
    num t,
    num e,
    int c,
    bool leftClosed,
  ) {
    for (final x in _grid()) {
      if (leftClosed ? x > c : x >= c) continue;
      final y = s * x + b;
      final x2 = (y - e) / t;
      if (leftClosed ? x2 > c + 1e-9 : x2 >= c - 1e-9) return false;
    }
    return true;
  }
  static bool _inj(double Function(double) f, _Dom d) {
    final seen = <int>{};
    for (final x in _grid()) {
      if (!d.has(x)) continue;
      if (!seen.add((f(x) * 1e6).round())) return false;
    }
    return true;
  }

  /// 격자 위 변화: inc, dec, const, valley(감소 뒤 증가), peak(증가 뒤 감소), mixed
  static String _shape(double Function(double) f, _Dom d) {
    final signs = <int>[];
    double? prevX;
    for (final x in _grid()) {
      if (!d.has(x)) continue;
      if (prevX != null) {
        final diff = f(x) - f(prevX);
        final s = diff > 1e-9 ? 1 : (diff < -1e-9 ? -1 : 0);
        if (signs.isEmpty || signs.last != s) signs.add(s);
      }
      prevX = x;
    }
    if (signs.length == 1) {
      return signs.first == 1 ? 'inc' : (signs.first == -1 ? 'dec' : 'const');
    }
    if (signs.length == 2 && signs[0] == -1 && signs[1] == 1) return 'valley';
    if (signs.length == 2 && signs[0] == 1 && signs[1] == -1) return 'peak';
    return 'mixed';
  }

  static _Fx _randFx(Random r, List<String> kinds) {
    final k = kinds[r.nextInt(kinds.length)];
    final p = r.nextInt(7) - 3;
    final q = r.nextInt(7) - 3;
    switch (k) {
      case 'lin+':
        final a = 1 + r.nextInt(4);
        final b = r.nextInt(11) - 5;
        return _Fx(_lin(a, b), (x) => a * x + b, k);
      case 'lin-':
        final a = -(1 + r.nextInt(4));
        final b = r.nextInt(11) - 5;
        return _Fx(_lin(a, b), (x) => a * x + b, k);
      case 'cu+':
        final c = r.nextInt(7) - 3;
        return _Fx('x³${_t(c)}', (x) => x * x * x + c, k);
      case 'cu-':
        final c = r.nextInt(7) - 3;
        return _Fx('−x³${_t(c)}', (x) => -x * x * x + c, k);
      case 'sq':
        return _Fx(_sq(p, q), (x) => (x - p) * (x - p) + q, k);
      case 'abs':
        return _Fx(_abs(p, q), (x) => (x - p).abs() + q, k);
      case 'nsq':
        return _Fx(
          _sq(p, q, neg: true),
          (x) => -(x - p) * (x - p) + q,
          k,
        );
      default:
        final c = r.nextInt(9) - 4;
        return _Fx(_n(c), (x) => c.toDouble(), 'const');
    }
  }

  static const _allKinds = [
    'lin+', 'lin-', 'cu+', 'cu-', 'sq', 'abs', 'nsq', 'const', //
  ];

  static _Dom _randDom(Random r, {bool allowAll = true}) {
    final roll = r.nextInt(allowAll ? 3 : 2);
    final c = r.nextInt(7) - 3;
    if (roll == 0 && allowAll) return _domAll;
    return roll == 1 || !allowAll ? _domGe(c) : _domLe(c);
  }

  // ── meaning · arrow: 표·화살표·순서쌍 판정 ───────────────────
  static OneToOneGenItem? _judge(
    Random r,
    String typeId,
    String mode,
    String form,
  ) {
    final n = 3 + r.nextInt(2);
    final canNotFunc = form == 'arrow' || form == 'pairs';
    final kind = r.nextInt(canNotFunc ? 3 : 2);
    final xs = _distinct(r, n, 1, 9)..sort();
    var ys = _distinct(r, n, 1, 9);
    var pairs = <(int, int)>[];
    String? dupText;
    String? nfText;
    if (kind == 1) {
      final base = _distinct(r, n - 1, 1, 9);
      final v = base[r.nextInt(n - 1)];
      ys = [...base, v]..shuffle(r);
      final at = [
        for (var i = 0; i < n; i++)
          if (ys[i] == v) i,
      ];
      dupText = 'f(${xs[at[0]]})=f(${xs[at[1]]})=$v';
    }
    pairs = [for (var i = 0; i < n; i++) (xs[i], ys[i])];
    if (kind == 2) {
      final i = r.nextInt(n);
      var other = 1 + r.nextInt(9);
      while (other == ys[i]) {
        other = 1 + r.nextInt(9);
      }
      pairs = [...pairs.sublist(0, i + 1), (xs[i], other), ...pairs.sublist(i + 1)];
      nfText = '${xs[i]}에 y값이 ${ys[i]}와 $other로 둘이다';
    }
    final String stem;
    switch (form) {
      case 'fvals':
        stem =
            '정의역이 {${xs.join(',')}}이고 ${pairs.map((p) => 'f(${p.$1})=${p.$2}').join(', ')}이다. '
            '이 대응에 대한 설명으로 옳은 것은?';
      case 'table':
        stem =
            '대응표에서 x가 ${xs.join(', ')}일 때 y는 ${ys.join(', ')}이다. '
            '이 대응에 대한 설명으로 옳은 것은?';
      case 'arrow':
        stem =
            '화살표가 ${pairs.map((p) => '${p.$1}→${p.$2}').join(', ')}일 때, '
            '이 대응에 대한 설명으로 옳은 것은?';
      default:
        stem =
            '순서쌍 ${pairs.map((p) => '(${p.$1},${p.$2})').join(', ')}으로 나타낸 대응에 대한 설명으로 옳은 것은?';
    }
    const injClaims = [
      '함수이고 일대일함수이다',
      '함수이고 일대일함수이다. 정의역의 원소가 모두 다르기 때문이다',
    ];
    const dupClaims = [
      '함수이지만 일대일함수는 아니다',
      '함수이지만 일대일함수는 아니다. 치역이 공역과 다르기 때문이다',
    ];
    const nfClaims = [
      '함수가 아니다',
      '함수가 아니다. y값이 같은 것이 있기 때문이다',
    ];
    const rev = '일대일함수이지만 함수는 아니다';
    final String correct;
    final List<String> wrong;
    final String right;
    switch (kind) {
      case 0:
        correct = '함수이고 y값이 모두 서로 달라 일대일함수이다';
        wrong = [...dupClaims, ...nfClaims, rev];
        right = '각 x에 y가 하나씩이고 y값이 모두 달라서 일대일함수야.';
      case 1:
        correct = '함수이지만 $dupText이므로 일대일함수는 아니다';
        wrong = [...injClaims, ...nfClaims, rev];
        right = '각 x에 y가 하나씩이라 함수야. $dupText인데 두 x가 달라서 일대일은 아니야.';
      default:
        correct = '한 x에 y값이 둘 이상이므로 함수가 아니다';
        wrong = [...injClaims, ...dupClaims, rev];
        right = '$nfText. 한 x에 y가 둘이라 함수가 아니야.';
    }
    return _it(
      r,
      typeId,
      mode,
      stem,
      correct,
      wrong,
      kind == 1 ? '같은 y값을 갖는 서로 다른 x가 있는지' : '각 x의 y값이 하나인지, y값이 모두 다른지',
      right,
    );
  }

  static OneToOneGenItem? _count(Random r) {
    final s = r.nextInt(5);
    final n = 2 + r.nextInt(3);
    var m = 2 + r.nextInt(5);
    final lettersY = (int k) => _letters.take(k).join(',');
    final numsY = (int k) => [for (var i = 1; i <= k; i++) i].join(',');
    final xs = (int k) => [for (var i = 1; i <= k; i++) i].join(',');
    if (s == 0) {
      if (m < n) m = n + r.nextInt(3);
      if (m > 6) m = 6;
      final v = _perm(m, n);
      return _numItem(
        r, 'meaning', 'count',
        'X={${xs(n)}}에서 Y={${lettersY(m)}}로의 일대일함수는 모두 몇 개인가?',
        v, [pow(m, n).toInt(), m * n, _perm(m - 1, n - 1), _perm(m, n - 1), _comb(m, n)],
        'X의 원소가 차례로 Y의 원소를 고른다',
        '${List.generate(n, (i) => m - i).join('×')}=$v개야.',
        suffix: '',
      );
    }
    if (s == 1) {
      if (n < 3) return null;
      final mm = 2 + r.nextInt(n - 2);
      return _numItem(
        r, 'meaning', 'count',
        'X={${xs(n)}}에서 Y={${lettersY(mm)}}로의 일대일함수는 모두 몇 개인가?',
        0, [pow(mm, n).toInt(), _perm(n, mm), n * mm, 1, _comb(n, mm)],
        'n(X)와 n(Y)의 크기 비교',
        'X의 원소가 $n개인데 Y의 원소는 $mm개뿐이라 서로 다른 값을 다 고를 수 없어. 일대일함수는 0개야.',
      );
    }
    if (m < n) m = n + 1;
    if (m > 6) m = 6;
    if (m < n) return null;
    if (s == 2) {
      final c = _letters[r.nextInt(m)];
      final v = _perm(m - 1, n - 1);
      return _numItem(
        r, 'meaning', 'count',
        'X={${xs(n)}}에서 Y={${lettersY(m)}}로의 일대일함수 f 중 f(1)=$c인 것은 모두 몇 개인가?',
        v, [_perm(m, n), pow(m, n - 1).toInt(), _perm(m, n - 1), _perm(m - 1, n), v * 2],
        'f(1)을 먼저 정한다',
        'f(1)=$c로 정하면 나머지 ${n - 1}개가 남은 ${m - 1}개에서 차례로 골라. ${List.generate(n - 1, (i) => m - 1 - i).join('×')}=$v개야.',
      );
    }
    if (s == 3) {
      final k = 2 + r.nextInt(2);
      if (m < k) return null;
      final v = _comb(m, k);
      final cond = List.generate(k, (i) => 'f(${i + 1})').join('<');
      return _numItem(
        r, 'meaning', 'count',
        'X={${xs(k)}}에서 Y={${numsY(m)}}로의 함수 f 중 $cond인 것은 모두 몇 개인가?',
        v, [_perm(m, k), pow(m, k).toInt(), v + 1, _comb(m, k - 1), v * 2],
        '서로 다른 값 $k개를 고르면 순서가 하나로 정해짐',
        'Y에서 서로 다른 $k개를 고르면 작은 것부터 차례로 놓는 방법이 하나뿐이야. 그래서 $m개 중 $k개를 고르는 방법의 수 $v개야.',
      );
    }
    final c = 1 + r.nextInt(m);
    final v = _perm(m, n) - _perm(m - 1, n - 1);
    return _numItem(
      r, 'meaning', 'count',
      'X={${xs(n)}}에서 Y={${numsY(m)}}로의 일대일함수 f 중 f(1)≠$c인 것은 모두 몇 개인가?',
      v, [_perm(m, n), _perm(m - 1, n - 1), _perm(m - 1, n), v + m, v - 1],
      '전체에서 f(1)=$c인 것을 뺀다',
      '전체는 ${_perm(m, n)}개이고 f(1)=$c인 것은 ${_perm(m - 1, n - 1)}개야. ${_perm(m, n)}−${_perm(m - 1, n - 1)}=$v개야.',
    );
  }

  static OneToOneGenItem? _counter(Random r) {
    final n = 4 + r.nextInt(2);
    final xs = _distinct(r, n, 1, 9)..sort();
    final base = _distinct(r, n - 1, 1, 9);
    final v = base[r.nextInt(n - 1)];
    final ys = [...base, v]..shuffle(r);
    final at = [
      for (var i = 0; i < n; i++)
        if (ys[i] == v) i,
    ];
    String pairText(int i, int j) => 'x=${xs[i]}, x=${xs[j]}';
    final correct = pairText(at[0], at[1]);
    final wrong = <String>[];
    for (var i = 0; i < n; i++) {
      for (var j = i + 1; j < n; j++) {
        if (ys[i] != ys[j]) wrong.add(pairText(i, j));
      }
    }
    return _it(
      r,
      'meaning',
      'counter',
      '정의역이 {${xs.join(',')}}인 함수 f에서 ${List.generate(n, (i) => 'f(${xs[i]})=${ys[i]}').join(', ')}이다. '
          '이 함수가 일대일함수가 아님을 보이는 서로 다른 두 x의 값은?',
      correct,
      wrong,
      '함숫값이 같은 두 x 찾기',
      'f(${xs[at[0]]})=f(${xs[at[1]]})=$v인데 두 x가 달라서 일대일이 아니야.',
    );
  }

  static OneToOneGenItem? _concept(Random r) {
    final n = 2 + r.nextInt(3);
    final m = n + 1 + r.nextInt(max(1, 6 - n));
    if (m > 6) return null;
    final numeric = r.nextBool();
    final xset = numeric ? '{${[for (var i = 1; i <= n; i++) i].join(',')}}' : null;
    final yset = numeric ? '{${_letters.take(m).join(',')}}' : null;
    final stem = numeric
        ? 'X=$xset, Y=$yset이고 함수 f:X→Y가 일대일함수일 때, 항상 옳은 것은?'
        : 'n(X)=$n, n(Y)=$m이고 함수 f:X→Y가 일대일함수일 때, 항상 옳은 것은?';
    final trues = [
      '치역의 원소의 개수는 $n이다',
      '서로 다른 두 x의 함숫값은 서로 다르다',
      'f(x₁)=f(x₂)이면 x₁=x₂이다',
    ];
    final falses = [
      '치역은 공역과 같다',
      '공역의 모든 원소가 선택된다',
      '치역의 원소의 개수는 $m이다',
      'f(x₁)=f(x₂)인 서로 다른 x₁, x₂가 존재한다',
      '함숫값 중 같은 것이 반드시 있다',
    ];
    return _it(
      r,
      'meaning',
      'concept',
      stem,
      trues[r.nextInt(trues.length)],
      falses,
      '일대일함수의 뜻과 치역의 원소 수',
      '일대일함수이면 X의 원소 $n개가 서로 다른 값을 골라서 치역의 원소가 $n개야. 공역에는 선택받지 못한 원소가 남아 있어(공역 ${m}개).',
    );
  }

  // ── arrow ─────────────────────────────────────────────────
  static OneToOneGenItem? _arrowPick(Random r) {
    final n = 3 + r.nextInt(2);
    final m = n + 1 + r.nextInt(2);
    final xs = _distinct(r, n, 1, 9)..sort();
    final ys = _letters.take(m).toList();
    String show(List<(int, String)> ps) =>
        ps.map((p) => '${p.$1}→${p.$2}').join(', ');
    final inj = _distinct(r, n, 0, m - 1);
    final good = [for (var i = 0; i < n; i++) (xs[i], ys[inj[i]])];
    final cands = <String>[];
    for (var t = 0; t < 20; t++) {
      final kind = t % 3;
      if (kind == 0) {
        final vals = [for (var i = 0; i < n; i++) ys[r.nextInt(m)]];
        if (vals.toSet().length == n) continue;
        cands.add(show([for (var i = 0; i < n; i++) (xs[i], vals[i])]));
      } else if (kind == 1) {
        final i = r.nextInt(n);
        final extra = ys[r.nextInt(m)];
        if (extra == good[i].$2) continue;
        final list = [...good.sublist(0, i + 1), (xs[i], extra), ...good.sublist(i + 1)];
        cands.add(show(list));
      } else {
        final skip = r.nextInt(n);
        cands.add(show([for (var i = 0; i < n; i++) if (i != skip) good[i]]));
      }
    }
    return _it(
      r,
      'arrow',
      'pick',
      'X={${xs.join(',')}}에서 Y={${ys.join(',')}}로의 대응 중 일대일함수인 것은?',
      show(good),
      cands,
      '함수인지, 같은 y를 두 번 고르는지',
      '${show(good)}는 모든 x가 y를 하나씩 고르고 서로 다른 y를 골라서 일대일함수야. 나머지는 같은 y를 두 번 고르거나, 한 x가 y를 둘 고르거나, 고르지 않은 x가 있어.',
    );
  }

  static OneToOneGenItem? _arrowLast(Random r) {
    final xs = _distinct(r, 4, 1, 9)..sort();
    final perm = _distinct(r, 4, 0, 3);
    final ask = r.nextInt(4);
    final given = [
      for (var i = 0; i < 4; i++)
        if (i != ask) 'f(${xs[i]})=${_letters[perm[i]]}',
    ];
    final answer = _letters[perm[ask]];
    return _it(
      r,
      'arrow',
      'last',
      'X={${xs.join(',')}}에서 Y={a,b,c,d}로의 함수 f가 일대일함수이다. ${given.join(', ')}일 때 f(${xs[ask]})의 값은?',
      answer,
      [for (final l in _letters.take(4)) if (l != answer) l, '정할 수 없다'],
      '이미 쓴 y를 빼고 남은 y 찾기',
      '일대일함수라서 서로 다른 x가 같은 y를 고를 수 없어. a, b, c, d 중 이미 쓴 것을 빼면 $answer만 남아.',
    );
  }

  static OneToOneGenItem? _arrowRange(Random r) {
    final n = 3 + r.nextInt(2);
    final xs = _distinct(r, n, 1, 9)..sort();
    final isInj = r.nextBool();
    List<int> ys;
    if (isInj) {
      ys = _distinct(r, n, 1, 9);
    } else {
      final base = _distinct(r, n - 1, 1, 9);
      ys = [...base, base[r.nextInt(n - 1)]]..shuffle(r);
    }
    final k = ys.toSet().length;
    String claim(int cnt, bool inj) =>
        '치역의 원소는 $cnt개이고 일대일함수${inj ? '이다' : '가 아니다'}';
    return _it(
      r,
      'arrow',
      'range',
      '표에서 x가 ${xs.join(', ')}일 때 y는 ${ys.join(', ')}이다. 치역의 원소의 개수와 일대일함수 여부를 옳게 말한 것은?',
      claim(k, isInj),
      [
        claim(n, !isInj),
        claim(k, !isInj),
        claim(n - 1, isInj),
        claim(n + 1, true),
        claim(n - 2, false),
      ].where((c) => c != claim(k, isInj)).toList(),
      '치역의 원소 수와 정의역의 원소 수 비교',
      '함숫값 ${ys.join(', ')}에서 서로 다른 값은 $k개야. 정의역의 원소는 $n개이므로 ${isInj ? '같고 일대일' : '다르고 일대일이 아니'}야.',
    );
  }

  // ── hline ────────────────────────────────────────────────
  static const _sketches = <_Sk>[
    _Sk('line', '기울어진 직선', 'inj'),
    _Sk('cubic', '세제곱 곡선', 'inj'),
    _Sk('sqrtRay', '제곱근 곡선', 'inj'),
    _Sk('rayLine', '끝점이 빈 반직선', 'inj'),
    _Sk('holeLine', '가운데가 빈 직선', 'inj'),
    _Sk('pointsOk', '세 점', 'inj'),
    _Sk('gapPoints', '떨어진 세 점', 'inj'),
    _Sk('onePoint', '점 하나', 'inj'),
    _Sk('upParabola', '위로 열린 포물선', 'non'),
    _Sk('absX', 'V자 그래프', 'non'),
    _Sk('hline', '가로선', 'non'),
    _Sk('zigZag', '꺾은선', 'non'),
    _Sk('step', '계단 모양', 'non'),
    _Sk('circle', '원', 'nf'),
    _Sk('ellipse', '타원', 'nf'),
    _Sk('vline', '세로선', 'nf'),
    _Sk('absY', '옆으로 누운 V', 'nf'),
    _Sk('twoPoints', 'y축 위의 두 점', 'nf'),
    _Sk('sideS', '옆으로 누운 S', 'nf'),
    _Sk('vsegment', '세로 선분', 'nf'),
    _Sk('sideParabola', '옆으로 누운 포물선', 'nf'),
    _Sk('twoParabolas', '위아래 두 포물선', 'nf'),
    _Sk('crossLines', '교차하는 두 직선', 'nf'),
    _Sk('twoRays', '위아래 두 반직선', 'nf'),
  ];

  static OneToOneGenItem? _sketch(Random r) {
    final s = _sketches[r.nextInt(_sketches.length)];
    const asks = [
      '다음 그래프에 대한 설명으로 옳은 것은?',
      '가로선과 세로선으로 다음 그래프를 판단한 결과로 옳은 것은?',
      '다음 그래프가 일대일함수의 그래프인지 판정한 것으로 옳은 것은?',
      '그림의 그래프를 y=k 꼴의 가로선으로 살펴본 설명으로 옳은 것은?',
    ];
    final ask = asks[r.nextInt(asks.length)];
    final String correct;
    final List<String> wrong;
    final String right;
    switch (s.kind) {
      case 'inj':
        correct = '모든 가로선과 많아야 한 번 만나므로 일대일함수이다';
        wrong = [
          '어떤 가로선과 두 번 이상 만나므로 일대일함수가 아니다',
          '어떤 세로선과 두 번 이상 만나므로 함수가 아니다',
          '같은 y값을 갖는 서로 다른 x가 있으므로 일대일함수가 아니다',
          'x가 커져도 y가 변하지 않으므로 일대일함수가 아니다',
          '치역과 공역이 같지 않으므로 일대일함수가 아니다',
        ];
        right = '어떤 가로선을 그어도 그래프와 많아야 한 번 만나. 같은 y값을 갖는 서로 다른 x가 없어서 일대일함수야.';
      case 'non':
        correct = '함수이지만 같은 y값을 갖는 서로 다른 x가 있어 일대일함수가 아니다';
        wrong = [
          '모든 가로선과 많아야 한 번 만나므로 일대일함수이다',
          '어떤 세로선과 두 번 이상 만나므로 함수가 아니다',
          'x가 커질수록 y도 계속 커지므로 일대일함수이다',
          '함수가 아니므로 일대일함수도 아니다',
          '일대일함수이지만 함수는 아니다',
        ];
        right = '세로선은 한 번씩만 만나서 함수야. 그런데 어떤 가로선은 두 번 이상 만나서 같은 y값을 갖는 서로 다른 x가 있어. 일대일은 아니야.';
      default:
        correct = '한 x에 y값이 둘 이상이므로 함수가 아니다';
        wrong = [
          '함수이지만 일대일함수는 아니다',
          '함수이고 일대일함수이다',
          '모든 세로선과 많아야 한 번 만나므로 함수이다',
          '함수이므로 일대일함수이다',
          '일대일함수이지만 함수는 아니다',
        ];
        right = '세로선이 그래프와 두 번 이상 만나는 곳이 있어서 함수가 아니야. 함수가 아니면 일대일함수도 아니야.';
    }
    return _it(
      r,
      'hline',
      'sketch',
      '$ask\n(그림: ${s.caption})',
      correct,
      wrong,
      '세로선으로 함수인지, 가로선으로 일대일인지',
      right,
      sketch: s.key,
      caption: s.caption,
    );
  }

  static OneToOneGenItem? _hCount(Random r) {
    final kind = r.nextInt(3);
    final p = r.nextInt(7) - 3;
    final q = r.nextInt(7) - 3;
    final String expr;
    final double Function(double) f;
    final int claimed;
    final int k;
    if (kind == 2) {
      final c = r.nextInt(7) - 3;
      k = r.nextInt(15) - 7;
      expr = 'x³${_t(c)}';
      f = (x) => x * x * x + c;
      claimed = 1;
      // x³+c=k 의 실근은 하나뿐이다. 격자로는 정수 해만 센다.
      return _hCountBuild(r, 'y=$expr', k, claimed, null, f, true);
    }
    final sqKind = kind == 0;
    final d = const [-4, -1, 0, 1, 4, 9][r.nextInt(6)] + (sqKind ? 0 : r.nextInt(3));
    k = q + d;
    expr = sqKind ? _sq(p, q) : _abs(p, q);
    f = sqKind ? (x) => (x - p) * (x - p) + q : (x) => (x - p).abs() + q;
    claimed = d > 0 ? 2 : (d == 0 ? 1 : 0);
    return _hCountBuild(r, 'y=$expr', k, claimed, d, f, false);
  }

  static OneToOneGenItem? _hCountBuild(
    Random r,
    String expr,
    int k,
    int claimed,
    int? d,
    double Function(double) f,
    bool cubic,
  ) {
    var brute = 0;
    for (final x in _grid()) {
      if ((f(x) - k).abs() < 1e-9) brute++;
    }
    if (!cubic && !_check(claimed == brute, true)) return null;
    final right = cubic
        ? '$expr는 계속 증가해서 어떤 가로선 y=$k와도 한 점에서만 만나.'
        : (claimed == 2
              ? '꼭짓점의 y값보다 가로선 y=$k가 위에 있어서 좌우 두 점에서 만나.'
              : (claimed == 1
                    ? '가로선 y=$k는 꼭짓점만 지나서 한 점에서 만나.'
                    : '가로선 y=$k가 꼭짓점보다 아래에 있어서 만나지 않아.'));
    return _it(
      r,
      'hline',
      'count',
      '그래프 $expr와 가로선 y=$k가 만나는 점의 개수는? (정의역은 실수 전체)',
      '$claimed개',
      ['0개', '1개', '2개', '3개', '4개'],
      '가로선과 그래프의 교점 세기',
      right,
    );
  }

  static OneToOneGenItem? _hValue(Random r) {
    final p = r.nextInt(9) - 4;
    final t = r.nextInt(11) - 5;
    final a = r.nextInt(12) - 5;
    final b = 2 * p - a;
    if (a == b) return null;
    final c = -2 * p;
    final text = 'x²${c == 0 ? '' : (c > 0 ? '+${c}x' : '−${-c}x')}${_t(t)}';
    double f(double x) => x * x + c * x + t;
    if (!_check((f(a.toDouble()) - f(b.toDouble())).abs() < 1e-9, true)) return null;
    return _numItem(
      r,
      'hline',
      'value',
      'f(x)=$text이고 f(${_n(a)})=f(b), b≠${_n(a)}일 때 b의 값은?',
      b,
      [a, -a, p, 2 * p + a, p - a, -b],
      '그래프의 축을 기준으로 같은 y값을 갖는 두 x',
      '축은 x=$p야. 같은 y값을 갖는 두 x는 축에서 같은 거리에 있어서 b=2×${_n(p)}−${_n(a)}=${_n(b)}야.',
      allowNeg: true,
    );
  }

  static OneToOneGenItem? _hExpr(Random r) {
    final fx = _randFx(r, ['lin+', 'lin-', 'cu+', 'cu-', 'sq', 'abs', 'nsq']);
    final inj = _inj(fx.f, _domAll);
    _check(inj, fx.kind.startsWith('lin') || fx.kind.startsWith('cu'));
    final String correct;
    final String right;
    if (inj) {
      correct = '모든 가로선과 정확히 한 점에서 만나므로 일대일함수이다';
      right = '${fx.text}은 계속 ${fx.kind.endsWith('+') ? '증가' : '감소'}해서 어떤 가로선과도 한 점에서 만나. 일대일함수야.';
    } else {
      correct = '어떤 가로선과 두 점에서 만나므로 일대일함수가 아니다';
      right = '꼭짓점 양쪽에서 같은 y값이 나와서 어떤 가로선은 그래프와 두 점에서 만나. 일대일이 아니야.';
    }
    return _it(
      r,
      'hline',
      'expr',
      '정의역이 실수 전체일 때, y=${fx.text}의 그래프를 가로선으로 판단한 설명으로 옳은 것은?',
      correct,
      inj
          ? [
              '어떤 가로선과 두 점에서 만나므로 일대일함수가 아니다',
              '세로선과 두 번 이상 만나는 곳이 있어 함수가 아니다',
              '모든 가로선과 겹치므로 일대일함수이다',
              '정의역이 실수 전체이면 항상 일대일함수가 아니다',
              '가로선과 만나지 않는 y값이 있어 일대일함수가 아니다',
            ]
          : [
              '모든 가로선과 정확히 한 점에서 만나므로 일대일함수이다',
              '세로선과 두 번 이상 만나는 곳이 있어 함수가 아니다',
              '모든 가로선과 겹치므로 일대일함수이다',
              '정의역이 실수 전체이면 항상 일대일함수이다',
              '그래프가 직선이므로 일대일함수이다',
            ],
      '가로선과 만나는 점의 개수',
      right,
    );
  }

  // ── expr ─────────────────────────────────────────────────
  static OneToOneGenItem? _exprPick(Random r, bool wantInj) {
    final dom = _randDom(r);
    final pool = <_Fx>[];
    final seen = <String>{};
    for (var i = 0; i < 40; i++) {
      final f = _randFx(r, _allKinds);
      if (seen.add(f.text)) pool.add(f);
    }
    final yes = [for (final f in pool) if (_inj(f.f, dom)) f];
    final no = [for (final f in pool) if (!_inj(f.f, dom)) f];
    final one = wantInj ? yes : no;
    final four = wantInj ? no : yes;
    if (one.isEmpty || four.length < 4) return null;
    final c = one[r.nextInt(one.length)];
    four.shuffle(r);
    final domText = dom.text == '실수 전체' ? '실수 전체에서' : '정의역이 ${dom.text}일 때,';
    final ask = wantInj ? '다음 중 일대일함수인 것은?' : '다음 중 일대일함수가 아닌 것은?';
    return _it(
      r,
      'expr',
      wantInj ? 'pick' : 'notPick',
      '$domText $ask',
      'f(x)=${c.text}',
      [for (final f in four.take(4)) 'f(x)=${f.text}'],
      '서로 다른 x의 함숫값이 같은 경우가 있는지',
      wantInj
          ? 'f(x)=${c.text}은 이 정의역에서 서로 다른 x의 함숫값이 모두 달라. 나머지는 같은 함숫값을 갖는 서로 다른 x가 있어.'
          : 'f(x)=${c.text}은 이 정의역에서 같은 함숫값을 갖는 서로 다른 x가 있어. 나머지는 모두 일대일이야.',
    );
  }

  static OneToOneGenItem? _exprReason(Random r) {
    final fx = _randFx(r, ['sq', 'abs', 'nsq']);
    final p = _axis(fx);
    final d = 1 + r.nextInt(4);
    final u = p - d;
    final v = p + d;
    if (!_check((fx.f(u.toDouble()) - fx.f(v.toDouble())).abs() < 1e-9, true)) {
      return null;
    }
    String claim(int a, int b) => 'f(${_n(a)})=f(${_n(b)})이므로 서로 다른 두 x의 함숫값이 같다';
    final wrong = <String>[];
    for (final (a, b) in [(u, v + 1), (u - 1, v), (u, v + 2), (u + 1, v), (u - 1, v + 1)]) {
      if (a == b) continue;
      if ((fx.f(a.toDouble()) - fx.f(b.toDouble())).abs() < 1e-9) continue;
      wrong.add(claim(a, b));
    }
    return _it(
      r,
      'expr',
      'reason',
      '정의역이 실수 전체일 때, f(x)=${fx.text}이 일대일함수가 아닌 이유로 옳은 것은?',
      claim(u, v),
      wrong,
      '축에서 같은 거리에 있는 두 x',
      '축은 x=${_n(p)}야. ${_n(u)}과 ${_n(v)}는 축에서 같은 거리라 함숫값이 같아.',
    );
  }

  static int _axis(_Fx fx) {
    // 텍스트에서 축을 다시 구하지 않고, 격자에서 최댓값·최솟값 위치로 구한다.
    double best = fx.f(-20);
    var at = -20.0;
    final valley = fx.kind != 'nsq';
    for (final x in _grid()) {
      final y = fx.f(x);
      if (valley ? y < best : y > best) {
        best = y;
        at = x;
      }
    }
    return at.round();
  }

  static OneToOneGenItem? _exprBoxed(Random r) {
    final labels = ['ㄱ', 'ㄴ', 'ㄷ'];
    final items = <(_Fx, _Dom)>[];
    final used = <String>{};
    while (items.length < 3) {
      final f = _randFx(r, _allKinds);
      final d = _randDom(r);
      if (!used.add('${f.text}|${d.text}')) continue;
      items.add((f, d));
    }
    final truth = [for (final it in items) _inj(it.$1.f, it.$2)];
    if (!truth.contains(true)) return null;
    String name(List<bool> m) => [
      for (var i = 0; i < 3; i++)
        if (m[i]) labels[i],
    ].join(', ');
    final all = <String>[];
    for (var mask = 1; mask < 8; mask++) {
      all.add(name([for (var i = 0; i < 3; i++) (mask >> i) & 1 == 1]));
    }
    final correct = name(truth);
    final lines = [
      for (var i = 0; i < 3; i++)
        '${labels[i]}. f(x)=${items[i].$1.text} (정의역은 ${items[i].$2.text == '실수 전체' ? '실수 전체' : items[i].$2.text})',
    ];
    return _it(
      r,
      'expr',
      'boxed',
      '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은?\n${lines.join('\n')}',
      correct,
      all,
      '보기마다 같은 함숫값이 나오는 서로 다른 x가 있는지',
      '일대일인 보기는 $correct야. 나머지는 같은 함숫값을 갖는 서로 다른 x가 정의역 안에 있어.',
    );
  }

  // ── domain ───────────────────────────────────────────────
  static OneToOneGenItem? _domInterval(Random r) {
    final kind = r.nextInt(3);
    final p = r.nextInt(7) - 3;
    final q = r.nextInt(7) - 3;
    final text = kind == 0 ? _sq(p, q) : (kind == 1 ? _sq(p, q, neg: true) : _abs(p, q));
    final sign = kind == 1 ? -1 : 1;
    double f(double x) => kind == 2 ? (x - p).abs() + q : sign * (x - p) * (x - p) + q;
    final roll = r.nextInt(3);
    late _Dom dom;
    late int t;
    late int u;
    late int v;
    final c = p + r.nextInt(7) - 3;
    if (roll == 0) {
      dom = _domGe(c);
      t = (p - c).abs();
    } else if (roll == 1) {
      dom = _domLe(c);
      t = (c - p).abs();
    } else {
      final d = c + 1 + r.nextInt(4);
      dom = _domClosed(c, d);
      t = min(p - c, d - p);
    }
    final claimed = roll == 0
        ? c >= p
        : (roll == 1 ? c <= p : (p <= c || p >= (dom.text.contains('≤x≤') ? _upper(dom) : 0)));
    final brute = _inj(f, dom);
    if (!_check(claimed, brute)) return null;
    u = p - t;
    v = p + t;
    final inj = brute;
    final String correct;
    final List<String> wrong;
    final String right;
    if (inj) {
      correct = '정의역이 ${kind == 2 ? '꼭짓점' : '축'} x=${_n(p)}의 한쪽에만 있으므로 일대일함수이다';
      wrong = [
        '이차함수이므로 정의역과 관계없이 일대일함수가 아니다',
        '함수가 아니다',
        '정의역이 구간이면 항상 일대일함수가 아니다',
        'x=${_n(p)}에서 함숫값이 하나뿐이므로 일대일함수가 아니다',
        '모든 함숫값이 같으므로 일대일함수가 아니다',
      ];
      right = '정의역이 ${dom.text}이라 ${kind == 2 ? '꼭짓점' : '축'} x=${_n(p)}의 한쪽만 남아. 한 방향으로만 변하니까 일대일함수야.';
    } else {
      correct =
          'f(${_n(u)})=f(${_n(v)})이고 ${_n(u)}≠${_n(v)}이므로 일대일함수가 아니다';
      wrong = [
        '정의역이 구간이므로 일대일함수이다',
        '${kind == 2 ? '꼭짓점' : '축'} x=${_n(p)}의 한쪽에만 있으므로 일대일함수이다',
        '함수이므로 항상 일대일함수이다',
        '이차함수는 정의역과 관계없이 항상 일대일함수이다',
        '함수가 아니다',
      ];
      right = '정의역 ${dom.text} 안에 ${_n(u)}과 ${_n(v)}가 모두 들어 있어. 축에서 같은 거리라 함숫값이 같아서 일대일이 아니야.';
    }
    return _it(
      r,
      'domain',
      'interval',
      'f(x)=$text의 정의역이 ${dom.text}일 때, 옳은 설명은?',
      correct,
      wrong,
      '정의역 안에 축의 양쪽이 모두 있는지',
      right,
    );
  }

  static int _upper(_Dom d) {
    for (var i = 80; i >= -80; i--) {
      if (d.has(i / 4.0)) return (i / 4.0).floor();
    }
    return 0;
  }

  static OneToOneGenItem? _domChoose(Random r) {
    final p = r.nextInt(7) - 3;
    final q = r.nextInt(7) - 3;
    final neg = r.nextBool();
    final f = neg
        ? (double x) => -(x - p) * (x - p) + q
        : (double x) => (x - p) * (x - p) + q;
    final s = r.nextInt(3);
    final cands = <_Dom>[
      _domGe(p + s),
      _domLe(p - s),
    ];
    final wrongs = <_Dom>[
      _domGe(p - 1 - r.nextInt(2)),
      _domLe(p + 1 + r.nextInt(2)),
      _domClosed(p - 1 - r.nextInt(2), p + 1 + r.nextInt(2)),
      _domGe(p - 2 - r.nextInt(2)),
      _domLe(p + 2 + r.nextInt(2)),
      _domAll,
    ];
    final good = cands[r.nextInt(2)];
    if (!_check(_inj(f, good), true)) return null;
    final bad = [for (final d in wrongs) if (!_inj(f, d)) d];
    return _it(
      r,
      'domain',
      'choose',
      'f(x)=${_sq(p, q, neg: neg)}이 일대일함수가 되도록 하는 정의역은?',
      good.text,
      [for (final d in bad) d.text],
      '축 x=${_n(p)}의 한쪽만 남는 정의역 찾기',
      '축은 x=${_n(p)}야. ${good.text}이면 축의 한쪽만 남아서 일대일함수야. 나머지는 축의 양쪽이 모두 들어 있어.',
    );
  }

  static OneToOneGenItem? _domIntMax(Random r) {
    final s = r.nextInt(4);
    final c = r.nextInt(9) - 4;
    final t = r.nextInt(7) - 3;
    final ge = r.nextBool();
    final coef = '2a${s == 0 ? '' : '−${2 * s}'}';
    final answer = c + s;
    double f(int a, double x) => x * x - (2 * a - 2 * s) * x + t;
    final dom = ge ? _domGe(c) : _domLe(c);
    final okA = answer;
    final badA = ge ? answer + 1 : answer - 1;
    if (!_check(true, _inj((x) => f(okA, x), dom)) ||
        !_check(true, !_inj((x) => f(badA, x), dom))) {
      return null;
    }
    return _numItem(
      r,
      'domain',
      'intMax',
      'f(x)=x²−($coef)x${_t(t)}의 정의역이 ${dom.text}일 때 일대일함수가 되도록 하는 정수 a의 ${ge ? '최댓값' : '최솟값'}은?',
      answer,
      [c, c - s, c + s + 1, c + s - 1, s, -answer],
      '축 x=a${s == 0 ? '' : '−$s'}가 정의역의 끝이거나 바깥에 있어야 함',
      '축은 x=a${s == 0 ? '' : '−$s'}야. ${ge ? 'a${s == 0 ? '' : '−$s'}≤${_n(c)}이므로 a≤${_n(answer)}' : 'a${s == 0 ? '' : '−$s'}≥${_n(c)}이므로 a≥${_n(answer)}'}이야. ${ge ? '최댓값' : '최솟값'}은 ${_n(answer)}야.',
      allowNeg: true,
    );
  }

  static OneToOneGenItem? _domK(Random r) {
    final p = r.nextInt(7) - 3;
    final q = r.nextInt(7) - 3;
    if (r.nextBool()) {
      final w = 1 + r.nextInt(4);
      f(double x) => (x - p) * (x - p) + q;
      // 구간 {x|k≤x≤k+w}가 일대일이 될 조건을 격자로 확인한다.
      var ok = true;
      for (var i = -40; i <= 40; i++) {
        final k = i / 4.0;
        final brute = _inj(f, _Dom('', (x) => x >= k && x <= k + w));
        final claim = k <= p - w || k >= p;
        if (brute != claim) ok = false;
      }
      if (!_check(ok, true)) return null;
      final correct = 'k≤${_n(p - w)} 또는 k≥${_n(p)}';
      return _it(
        r,
        'domain',
        'kRange',
        'f(x)=${_sq(p, q)}의 정의역이 {x|k≤x≤k+$w}일 때, 일대일함수가 되도록 하는 k의 범위는?',
        correct,
        [
          'k≥${_n(p)}',
          'k≤${_n(p - w)}',
          '${_n(p - w)}≤k≤${_n(p)}',
          'k<${_n(p - w)} 또는 k>${_n(p)}',
          'k≤${_n(p)}',
        ],
        '구간 전체가 축의 오른쪽이거나 왼쪽에 있는 경우',
        '축은 x=${_n(p)}야. 구간 전체가 축의 오른쪽이면 k≥${_n(p)}, 왼쪽이면 k+$w≤${_n(p)}에서 k≤${_n(p - w)}야. 축에 걸치는 끝점도 포함해.',
      );
    }
    final m = 1 + r.nextInt(4);
    if (p <= -m) return null;
    f(double x) => -(x - p) * (x - p) + q;
    var count = 0;
    for (var k = -m + 1; k <= 12; k++) {
      if (_inj(f, _Dom('', (x) => x >= -m && x <= k))) count++;
    }
    if (!_check(count == p + m, true)) return null;
    return _numItem(
      r,
      'domain',
      'kRange',
      'f(x)=${_sq(p, q, neg: true)}의 정의역이 {x|${_n(-m)}≤x≤k}일 때, 일대일함수가 되도록 하는 정수 k(k>${_n(-m)})의 개수는?',
      p + m,
      [p + m + 1, p + m - 1, p, m, p + m + 2],
      '축 x=${_n(p)}를 넘지 않는 k 세기',
      '축은 x=${_n(p)}야. 구간이 축의 왼쪽에 있으려면 k≤${_n(p)}이어야 해. ${_n(-m)}<k≤${_n(p)}인 정수는 ${p + m}개야.',
    );
  }

  // ── mono ─────────────────────────────────────────────────
  static const _shapeText = <String, String>{
    'inc': '계속 증가하므로 일대일함수이다',
    'dec': '계속 감소하므로 일대일함수이다',
    'const': '함숫값이 일정하므로 일대일함수가 아니다',
    'valley': '감소하다가 증가하므로 일대일함수가 아니다',
    'peak': '증가하다가 감소하므로 일대일함수가 아니다',
  };

  static OneToOneGenItem? _monoShape(Random r, {required bool restricted}) {
    final fx = _randFx(r, _allKinds);
    final dom = restricted ? _randDom(r, allowAll: false) : _domAll;
    final shape = _shape(fx.f, dom);
    final text = _shapeText[shape];
    if (text == null) return null;
    final inj = shape == 'inc' || shape == 'dec';
    if (!_check(inj, _inj(fx.f, dom))) return null;
    return _it(
      r,
      'mono',
      restricted ? 'domainShape' : 'shape',
      restricted
          ? 'f(x)=${fx.text}의 정의역이 ${dom.text}일 때, 변화와 일대일 여부를 옳게 설명한 것은?'
          : '실수 전체에서 f(x)=${fx.text}의 변화와 일대일 여부를 옳게 설명한 것은?',
      text,
      [for (final e in _shapeText.entries) if (e.key != shape) e.value],
      '증가·감소가 바뀌는지',
      '이 정의역에서 f(x)=${fx.text}은 ${_shapeName(shape)}. ${inj ? '한 방향으로만 변해서 일대일이야.' : '같은 함숫값이 다시 나와서 일대일이 아니야.'}',
    );
  }

  static String _shapeName(String s) => switch (s) {
    'inc' => '계속 증가해',
    'dec' => '계속 감소해',
    'const' => '값이 변하지 않아',
    'valley' => '감소하다가 증가해',
    _ => '증가하다가 감소해',
  };

  static const _pieceText = <String>[
    '기울기의 부호가 같고 경계에서 값이 어긋나지 않아 일대일함수이다',
    '기울기의 부호가 서로 달라 일대일함수가 아니다',
    '기울기의 부호는 같지만 경계에서 값이 어긋나 일대일함수가 아니다',
    '경계에서 두 식의 값이 달라 함수가 아니다',
    '기울기가 서로 다르면 항상 일대일함수가 아니다',
  ];

  static OneToOneGenItem? _pieces(Random r) {
    final s = (r.nextBool() ? 1 : -1) * (1 + r.nextInt(4));
    final t = (r.nextBool() ? 1 : -1) * (1 + r.nextInt(4));
    final c = r.nextInt(6) - 2;
    final b = r.nextInt(9) - 4;
    final e = r.nextInt(9) - 4;
    final leftClosed = r.nextBool();
    final left = s * c + b;
    final right = t * c + e;
    final int idx;
    if ((s > 0) != (t > 0)) {
      idx = 1;
    } else {
      final ok = s > 0 ? left <= right : left >= right;
      idx = ok ? 0 : 2;
    }
    if (!_check(idx == 0, _pieceInj(s, b, t, e, c, leftClosed))) return null;
    final lc = leftClosed ? '≤' : '<';
    final rc = leftClosed ? '>' : '≥';
    return _it(
      r,
      'mono',
      'pieces',
      'y=${_lin(s, b)} (x$lc${_n(c)}), y=${_lin(t, e)} (x$rc${_n(c)})이 일대일함수인지 판정한 것으로 옳은 것은? (정의역은 실수 전체)',
      _pieceText[idx],
      [for (var i = 0; i < 5; i++) if (i != idx) _pieceText[i]],
      '기울기의 부호, 경계에서의 값',
      '기울기는 ${_n(s)}, ${_n(t)}이고 경계 x=${_n(c)}에서 왼쪽 식의 값은 ${_n(left)}, 오른쪽 식의 값은 ${_n(right)}야. ${idx == 1 ? '부호가 달라서 같은 y값이 생겨.' : (idx == 0 ? '부호가 같고 값이 어긋나지 않아.' : '부호는 같아도 값이 어긋나서 겹쳐.')}',
    );
  }

  static OneToOneGenItem? _pieceA(Random r) {
    final inc = r.nextBool();
    final s = (inc ? 1 : -1) * (1 + r.nextInt(3));
    var t = (inc ? 1 : -1) * (1 + r.nextInt(4));
    if (t == s) t += inc ? 1 : -1;
    final c = r.nextInt(7) - 3;
    final e = r.nextInt(9) - 4;
    final bound = (t - s) * c + e;
    final answer = bound;
    final ok = _pieceInj(s, answer, t, e, c, false);
    final bad = _pieceInj(s, inc ? answer + 1 : answer - 1, t, e, c, false);
    if (!_check(ok && !bad, true)) return null;
    return _numItem(
      r,
      'mono',
      'pieceA',
      'y=${_lead(s, 'x')}+a (x<${_n(c)}), y=${_lin(t, e)} (x≥${_n(c)})이 일대일함수가 되도록 하는 정수 a의 ${inc ? '최댓값' : '최솟값'}은?',
      answer,
      [e, c, answer + 1, answer - 1, -answer, s + t],
      '경계에서 두 식의 값 비교',
      '기울기가 ${_n(s)}, ${_n(t)}이라 ${inc ? '증가' : '감소'}하는 두 조각이야. 경계 x=${_n(c)}에서 왼쪽은 ${_n(s * c)}+a, 오른쪽은 ${_n(t * c + e)}이고, ${inc ? '(왼쪽 값)≤(오른쪽 값)' : '(왼쪽 값)≥(오른쪽 값)'}이어야 해서 a${inc ? '≤' : '≥'}${_n(answer)}야.',
      allowNeg: true,
    );
  }

  // ── oto_mono ─────────────────────────────────────────────
  static OneToOneGenItem? _otoOrder(Random r) {
    final a = r.nextInt(9) - 4;
    final b = a + 1 + r.nextInt(5);
    final inc = r.nextBool();
    final fa = 'f(${_n(a)})';
    final fb = 'f(${_n(b)})';
    return _it(
      r,
      'oto_mono',
      'order',
      '함수 f가 정의역 전체에서 계속 ${inc ? '증가' : '감소'}한다. ${_n(a)}<${_n(b)}일 때 $fa와 $fb의 관계로 옳은 것은?',
      inc ? '$fa<$fb' : '$fa>$fb',
      [inc ? '$fa>$fb' : '$fa<$fb', '$fa=$fb', '$fa+$fb=0', '알 수 없다'],
      '증가·감소의 뜻',
      '계속 ${inc ? '증가' : '감소'}하면 x가 클수록 함숫값이 ${inc ? '커' : '작아'}. 그래서 서로 다른 두 x의 함숫값은 달라서 일대일함수야.',
    );
  }

  static OneToOneGenItem? _otoWhy(Random r) {
    final fx = _randFx(r, ['lin+', 'lin-', 'cu+', 'cu-']);
    final inc = fx.kind.endsWith('+');
    String claim(bool incr) =>
        '실수 전체에서 계속 ${incr ? '증가' : '감소'}하므로 서로 다른 x의 함숫값이 서로 다르다';
    if (!_check(_shape(fx.f, _domAll) == (inc ? 'inc' : 'dec'), true)) return null;
    return _it(
      r,
      'oto_mono',
      'why',
      '실수 전체에서 f(x)=${fx.text}이 일대일함수임을 증가·감소로 설명한 것으로 옳은 것은?',
      claim(inc),
      [
        claim(!inc),
        '증가하다가 감소하므로 서로 다른 x의 함숫값이 서로 다르다',
        '감소하다가 증가하므로 서로 다른 x의 함숫값이 서로 다르다',
        '함숫값이 일정하므로 서로 다른 x의 함숫값이 서로 다르다',
        '그래프가 곡선이므로 서로 다른 x의 함숫값이 같다',
      ],
      '증가·감소 방향이 바뀌는지',
      'f(x)=${fx.text}은 ${inc ? '계속 증가' : '계속 감소'}해. 한 방향으로만 변하면 같은 함숫값이 다시 나올 수 없어서 일대일이야.',
    );
  }

  static OneToOneGenItem? _otoWitness(Random r) {
    final p = r.nextInt(7) - 3;
    final q = r.nextInt(7) - 3;
    final neg = r.nextBool();
    double f(double x) => neg ? -(x - p) * (x - p) + q : (x - p) * (x - p) + q;
    final d = 1 + r.nextInt(4);
    final u = p - d;
    final v = p + d;
    String pair(int a, int b) => '(${_n(a)}, ${_n(b)})';
    final wrong = <String>[];
    for (final (a, b) in [(u, v + 1), (u - 1, v), (u, v + 2), (u + 1, v + 1), (u - 2, v)]) {
      if (a == b) continue;
      if ((f(a.toDouble()) - f(b.toDouble())).abs() < 1e-9) continue;
      wrong.add(pair(a, b));
    }
    if (!_check((f(u.toDouble()) - f(v.toDouble())).abs() < 1e-9, true)) return null;
    return _it(
      r,
      'oto_mono',
      'witness',
      '함수 f(x)=${_sq(p, q, neg: neg)}은 x=${_n(p)}를 기준으로 ${neg ? '증가하다가 감소' : '감소하다가 증가'}한다. 다음 중 f(a)=f(b), a≠b를 만족하는 (a, b)는?',
      pair(u, v),
      wrong,
      '방향이 바뀌는 곳에서 같은 거리에 있는 두 x',
      '방향이 바뀌는 곳이 x=${_n(p)}야. 이 점에서 같은 거리에 있는 ${_n(u)}과 ${_n(v)}의 함숫값이 같아서 일대일이 아니야.',
    );
  }

  static OneToOneGenItem? _otoCmin(Random r) {
    final p = r.nextInt(7) - 3;
    final t = r.nextInt(7) - 3;
    final neg = r.nextBool();
    final ge = r.nextBool();
    final c2 = neg ? 2 * p : -2 * p;
    final form =
        '${neg ? '−' : ''}x²${c2 == 0 ? '' : (neg ? (c2 > 0 ? '+${c2}x' : '−${-c2}x') : (c2 > 0 ? '+${c2}x' : '−${-c2}x'))}${_t(t)}';
    double f(double x) => neg ? -(x - p) * (x - p) + t : (x - p) * (x - p) + t;
    // 아래로 볼록: x≥c이면 증가, x≤c이면 감소. 위로 볼록은 반대.
    final inc = ge ? !neg : neg;
    final dom = ge ? _domGe : _domLe;
    final want = inc ? 'inc' : 'dec';
    if (!_check(_shape(f, dom(p)) == want, true)) return null;
    final badC = ge ? p - 1 : p + 1;
    if (!_check(_shape(f, dom(badC)) != want, true)) return null;
    return _numItem(
      r,
      'oto_mono',
      'cmin',
      'f(x)=$form의 정의역이 ${ge ? 'x≥c' : 'x≤c'}일 때 계속 ${inc ? '증가' : '감소'}하도록 하는 c의 ${ge ? '최솟값' : '최댓값'}은?',
      p,
      [-p, p + 1, p - 1, t, 2 * p],
      '축의 위치 찾기',
      '완전제곱식으로 쓰면 ${neg ? '−' : ''}(x−${_n(p)})²${_t(t)}이라 축은 x=${_n(p)}야. ${ge ? 'x≥c' : 'x≤c'}에서 한 방향으로만 변하려면 c가 축에서 시작해야 해서 c의 ${ge ? '최솟값' : '최댓값'}은 ${_n(p)}야.',
      allowNeg: true,
    );
  }

  // ── oto_slope ────────────────────────────────────────────
  static String _coef(String v, int m, int c) => '${_lead(m, v)}${_t(c)}';

  static OneToOneGenItem? _slopeCond(Random r, bool inj) {
    final v = const ['a', 'k', 'm', 'p', 't'][r.nextInt(5)];
    final m = 1 + r.nextInt(3);
    var root = 1 + r.nextInt(5);
    if (r.nextBool()) root = -root;
    final d = r.nextInt(11) - 5;
    final coef = _coef(v, m, -m * root);
    final fx = '($coef)x${_t(d)}';
    if (inj) {
      return _it(
        r,
        'oto_slope',
        'cond',
        'f(x)=$fx가 실수 전체에서 일대일함수가 되기 위한 $v의 조건은?',
        '$v≠${_n(root)}',
        ['$v=${_n(root)}', '$v>${_n(root)}', '$v<${_n(root)}', '$v≠${_n(-root)}', '$v=${_n(-root)}'],
        'x의 계수가 0이 아니어야 함',
        'x의 계수 $coef가 0이면 상수함수가 돼. $coef=0에서 $v=${_n(root)}이므로 $v≠${_n(root)}이어야 해.',
      );
    }
    return _it(
      r,
      'oto_slope',
      'notCond',
      'f(x)=$fx가 실수 전체에서 일대일함수가 아니게 하는 $v의 값은?',
      '$v=${_n(root)}',
      ['$v=${_n(-root)}', '$v=0', '$v=${_n(root + 1)}', '$v=${_n(root - 1)}', '$v=${_n(2 * root)}'],
      '일대일이 아니려면 x의 계수가 0',
      '일대일이 아니려면 x의 계수가 0이어야 해. $coef=0에서 $v=${_n(root)}이야.',
    );
  }

  static OneToOneGenItem? _slopeDirection(Random r) {
    final v = const ['a', 'k', 'm', 'p', 't'][r.nextInt(5)];
    final s = (r.nextBool() ? 1 : -1) * (1 + r.nextInt(2));
    var root = 1 + r.nextInt(5);
    if (r.nextBool()) root = -root;
    final d = r.nextInt(11) - 5;
    final inc = r.nextBool();
    final coef = _coef(v, s, -s * root);
    // 계수가 양수이면 증가. s>0이면 v>root, s<0이면 v<root.
    final bigger = inc == (s > 0);
    final strict = bigger ? '$v>${_n(root)}' : '$v<${_n(root)}';
    return _it(
      r,
      'oto_slope',
      'direction',
      'f(x)=($coef)x${_t(d)}이 실수 전체에서 계속 ${inc ? '증가' : '감소'}하도록 하는 $v의 조건은?',
      strict,
      [
        bigger ? '$v<${_n(root)}' : '$v>${_n(root)}',
        bigger ? '$v≥${_n(root)}' : '$v≤${_n(root)}',
        '$v≠${_n(root)}',
        '$v=${_n(root)}',
      ],
      'x의 계수의 부호',
      '계속 ${inc ? '증가' : '감소'}하려면 x의 계수 $coef가 ${inc ? '양수' : '음수'}여야 해. 그래서 $strict이고, 등호는 상수함수가 되어 제외해.',
    );
  }

  static OneToOneGenItem? _slopeSquare(Random r) {
    final v = const ['a', 'k', 'm', 'p', 't'][r.nextInt(5)];
    final d = r.nextInt(11) - 5;
    if (r.nextBool()) {
      final s = 2 + r.nextInt(4);
      return _it(
        r,
        'oto_slope',
        'square',
        'f(x)=($v²−${s * s})x${_t(d)}이 실수 전체에서 일대일함수가 아니게 하는 $v의 값은?',
        '$v=$s 또는 $v=−$s',
        ['$v=$s', '$v=−$s', '$v=0', '모든 실수 $v', '$v=${s * s}'],
        '$v²−${s * s}=0',
        '일대일이 아니려면 x의 계수 $v²−${s * s}가 0이어야 해. ($v−$s)($v+$s)=0이므로 $v=$s 또는 $v=−$s야.',
      );
    }
    final c = 1 + r.nextInt(5);
    return _it(
      r,
      'oto_slope',
      'square',
      'f(x)=($v²+$c)x${_t(d)}이 실수 전체에서 일대일함수인지 판단한 설명으로 옳은 것은?',
      '모든 실수 $v에 대하여 일대일함수이다',
      [
        '$v=0일 때만 일대일함수이다',
        '$v≠0일 때만 일대일함수이다',
        '$v²+$c=0일 수 있으므로 일대일함수가 아니다',
        '$v>0일 때만 일대일함수이다',
      ],
      '$v²+$c의 부호',
      '$v²≥0이므로 $v²+$c≥$c>0이야. x의 계수가 0이 되지 않아서 모든 실수 $v에서 일대일함수야.',
    );
  }
}