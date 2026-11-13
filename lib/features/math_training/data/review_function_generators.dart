import 'dart:math';

import 'package:morpheusmath/features/math_training/data/compose_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

String _n(int v) => GenKit.n(v);
String _s(int v) => GenKit.signed(v);
int _rng(Random r, int lo, int hi) => GenKit.range(r, lo, hi);
int _nz(Random r, int lo, int hi) => GenKit.nonZero(r, lo, hi);
T _pick<T>(Random r, List<T> xs) => GenKit.pick(r, xs);
String _t(int c, String v) => GenKit.term(c, v);
String _ya(String s) => RegExp(r'[0-9]$').hasMatch(s) ? '$s이야' : '$s야';
String _sg(String term) => term.startsWith('−') ? term : '+$term';

/// H-FN-30 함수 일반 종합 파라미터 생성기. 정답은 만들 때마다 다시 계산해 확인한다.
abstract final class ReviewGenerators {
  static final check = GenCheck();

  static const modes = <String, List<String>>{
    'rev_judge_view': ['bij_view', 'count_fn', 'concept', 'dom_cod'],
    'rev_comp_inv': ['val', 'unk_a', 'commute_g', 'two_cond'],
    'rev_cond_count': ['lin_cond', 'bij_interval', 'incr_count', 'perm_cond'],
    'rev_inv_of_comp': ['val', 'expr', 'three', 'eq'],
    'rev_unknown': ['swap', 'exists', 'nokinv', 'chain'],
    'rev_meet_yx': ['fixed_pt', 'inv_meet', 'quad_sum', 'quad_count'],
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

  static GenItem? _make(String typeId, String mode, Random r) =>
      _fns['$typeId.$mode']?.call(r);

  static final Map<String, GenItem? Function(Random)> _fns = {
    'rev_judge_view.bij_view': _jBij,
    'rev_judge_view.count_fn': _jCount,
    'rev_judge_view.concept': _jConcept,
    'rev_judge_view.dom_cod': _jDomCod,
    'rev_comp_inv.val': _cVal,
    'rev_comp_inv.unk_a': _cUnkA,
    'rev_comp_inv.commute_g': _cCommute,
    'rev_comp_inv.two_cond': _cTwo,
    'rev_cond_count.lin_cond': _kLin,
    'rev_cond_count.bij_interval': _kBij,
    'rev_cond_count.incr_count': _kIncr,
    'rev_cond_count.perm_cond': _kPerm,
    'rev_inv_of_comp.val': _oVal,
    'rev_inv_of_comp.expr': _oExpr,
    'rev_inv_of_comp.three': _oThree,
    'rev_inv_of_comp.eq': _oEq,
    'rev_unknown.swap': _uSwap,
    'rev_unknown.exists': _uExists,
    'rev_unknown.nokinv': _uNoKinv,
    'rev_unknown.chain': _uChain,
    'rev_meet_yx.fixed_pt': _mFixed,
    'rev_meet_yx.inv_meet': _mInv,
    'rev_meet_yx.quad_sum': _mQuadSum,
    'rev_meet_yx.quad_count': _mQuadCount,
  };

  static int? _bruteInv(Lf f, int y) {
    for (var x = -500; x <= 500; x++) {
      if (f.at(x) == y) return x;
    }
    return null;
  }

  static Lf _lf(Random r, {List<int>? slopes, int bLo = -6, int bHi = 6}) =>
      Lf(_pick(r, slopes ?? [2, 3, 4, -2, -3]), _rng(r, bLo, bHi));

  static List<String> _comboOptions(String correct) => [
    for (final c in GenKit.allCombos)
      if (GenKit.combo(c) != correct) GenKit.combo(c),
  ];

  static bool _injectiveOnRay(List<int> c, int t, bool ge) {
    final seen = <double>{};
    for (var i = 0; i <= 80; i++) {
      final x = ge ? t + i * 0.5 : t - i * 0.5;
      final y = c[0] * x * x + c[1] * x + c[2];
      if (!seen.add((y * 1e6).roundToDouble())) return false;
    }
    return true;
  }

  // ── rev_judge_view ───────────────────────────────────────────
  static const _bijPool = <(String, bool, String)>[
    ('−x+2', true, '기울기가 0이 아닌 일차함수'),
    ('x²', false, 'x=1과 x=−1에서 값이 같음'),
    ('x', true, '항등함수'),
    ('2x−1', true, '기울기가 0이 아닌 일차함수'),
    ('x³', true, '증가하는 함수로 모든 실수를 채움'),
    ('|x|', false, 'x=1과 x=−1에서 값이 같음'),
    ('3', false, '상수함수라서 치역이 {3}'),
    ('x²+2x', false, 'x=0과 x=−2에서 값이 같음'),
    ('−3x', true, '기울기가 0이 아닌 일차함수'),
    ('x³−1', true, '증가하는 함수로 모든 실수를 채움'),
  ];

  static GenItem? _jBij(Random r) {
    final idx = List<int>.generate(_bijPool.length, (i) => i)..shuffle(r);
    final pick = idx.take(3).toList();
    final askTrue = r.nextInt(4) != 0;
    final good = <int>[
      for (var i = 0; i < 3; i++)
        if (_bijPool[pick[i]].$2 == askTrue) i,
    ];
    if (good.isEmpty) return null;
    final correct = GenKit.combo(good);
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    const fn = ['f', 'g', 'h'];
    final lines = [
      for (var i = 0; i < 3; i++) '${names[i]}. ${fn[i]}(x)=${_bijPool[pick[i]].$1}',
    ].join('\n');
    final why = [
      for (var i = 0; i < 3; i++)
        '${names[i]}은 ${_bijPool[pick[i]].$2 ? '일대일대응이야' : '일대일대응이 아니야'}. ${_bijPool[pick[i]].$3}.',
    ].join(' ');
    return GenKit.textItem(
      r,
      'rev_judge_view',
      'bij_view',
      '정의역과 공역이 모두 실수 전체인 다음 함수 중 일대일대응${askTrue ? '인' : '이 아닌'} 것만을 〈보기〉에서 있는 대로 고른 것은?\n〈보기〉\n$lines',
      correct,
      _comboOptions(correct),
      '일대일이고 치역이 실수 전체인지 확인',
      '$why 그러니까 ${askTrue ? '일대일대응인' : '일대일대응이 아닌'} 것은 $correct이야.',
    );
  }

  static int _perm(int m, int n) {
    var v = 1;
    for (var i = 0; i < n; i++) {
      v *= (m - i);
    }
    return v;
  }

  static GenItem? _jCount(Random r) {
    final kind = _pick(r, ['all', 'inj', 'bij', 'fixed']);
    var n = _rng(r, 2, 4);
    var m = _rng(r, 2, 5);
    if (kind == 'inj' || kind == 'fixed') {
      if (m < n) {
        final tmp = m;
        m = n;
        n = tmp;
      }
      if (kind == 'fixed' && n < 2) return null;
    }
    if (kind == 'bij') m = n;
    final xs = GenKit.labels(r, n);
    final ys = GenKit.labels(r, m);
    final total = GenKit.ipow(m, n);
    var brute = 0;
    final img = List<int>.filled(n, 0);
    for (var code = 0; code < total; code++) {
      var v = code;
      for (var i = 0; i < n; i++) {
        img[i] = v % m;
        v ~/= m;
      }
      final inj = img.toSet().length == n;
      final ok = switch (kind) {
        'all' => true,
        'inj' => inj,
        'bij' => inj && n == m,
        _ => inj && img[0] == 0,
      };
      if (ok) brute++;
    }
    final ans = switch (kind) {
      'all' => total,
      'inj' => _perm(m, n),
      'bij' => _perm(n, n),
      _ => _perm(m - 1, n - 1),
    };
    check.ok(ans == brute, true);
    final x0 = GenKit.labelStr(xs.first);
    final y0 = GenKit.labelStr(ys.first);
    final what = switch (kind) {
      'all' => '함수의 개수',
      'inj' => '일대일함수의 개수',
      'bij' => '일대일대응의 개수',
      _ => '일대일함수 f 중 f($x0)=$y0인 것의 개수',
    };
    final why = switch (kind) {
      'all' => '각 원소가 갈 수 있는 곳이 $m가지씩이라서 ${List.filled(n, '$m').join('×')}=$ans개야.',
      'inj' => '서로 다른 값으로 가야 해서 ${[for (var i = 0; i < n; i++) '${m - i}'].join('×')}=$ans개야.',
      'bij' => '${[for (var i = 0; i < n; i++) '${n - i}'].join('×')}=$ans개야.',
      _ => 'f($x0)=$y0으로 정해지면 나머지 ${n - 1}개는 남은 ${m - 1}개 중 서로 다른 값으로 가야 해. ${[for (var i = 0; i < n - 1; i++) '${m - 1 - i}'].join('×')}=$ans개야.',
    };
    final stem = kind == 'fixed'
        ? 'X=${GenKit.setLabels(xs)}에서 Y=${GenKit.setLabels(ys)}로의 $what는?'
        : 'X=${GenKit.setLabels(xs)}에서 ${kind == 'bij' ? 'X' : 'Y=${GenKit.setLabels(ys)}'}로의 $what는?';
    return GenKit.numItem(
      r,
      'rev_judge_view',
      'count_fn',
      stem,
      ans,
      [total, _perm(m, n < m ? n : m), ans + m, ans - 1, m * n, ans * 2],
      '정의역의 원소마다 갈 수 있는 곳을 셈',
      why,
      min: 0,
    );
  }

  static const _conceptPool = <(String, bool, String)>[
    ('일대일대응이면 일대일함수이다.', true, '일대일대응은 일대일이고 치역이 공역과 같은 함수야.'),
    ('일대일함수이면 일대일대응이다.', false, '치역이 공역보다 작을 수 있어.'),
    ('정의역의 원소가 2개 이상일 때, 상수함수는 일대일함수가 아니다.', true, '서로 다른 두 원소가 같은 값으로 가.'),
    ('항등함수는 일대일대응이다.', true, '모든 원소가 자기 자신으로 가서 일대일이고 치역이 공역과 같아.'),
    ('n(X)>n(Y)이면 X에서 Y로의 일대일함수가 존재한다.', false, '정의역의 원소가 더 많으면 같은 값으로 가는 원소가 생겨.'),
    ('n(X)=n(Y)인 유한집합에서 일대일함수는 일대일대응이다.', true, '원소 수가 같아서 치역이 공역을 모두 채워.'),
    ('치역이 공역과 같으면 일대일함수이다.', false, '치역이 공역과 같아도 같은 값으로 가는 원소가 있을 수 있어.'),
    ('상수함수의 치역의 원소는 1개이다.', true, '모든 원소가 같은 값으로 가.'),
    ('일대일대응인 함수는 역함수를 갖는다.', true, '일대일대응일 때 역함수가 있어.'),
    ('f∘g가 정의되려면 f와 g의 정의역이 같아야 한다.', false, 'g의 치역이 f의 정의역에 포함되면 돼.'),
  ];

  static GenItem? _jConcept(Random r) {
    final idx = List<int>.generate(_conceptPool.length, (i) => i)..shuffle(r);
    final pick = idx.take(3).toList();
    final askTrue = r.nextBool();
    final good = <int>[
      for (var i = 0; i < 3; i++)
        if (_conceptPool[pick[i]].$2 == askTrue) i,
    ];
    if (good.isEmpty) return null;
    final correct = GenKit.combo(good);
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    final lines = [
      for (var i = 0; i < 3; i++) '${names[i]}. ${_conceptPool[pick[i]].$1}',
    ].join('\n');
    final why = [
      for (var i = 0; i < 3; i++)
        '${names[i]}은 ${_conceptPool[pick[i]].$2 ? '옳아' : '옳지 않아'}. ${_conceptPool[pick[i]].$3}',
    ].join(' ');
    return GenKit.textItem(
      r,
      'rev_judge_view',
      'concept',
      '함수에 대한 설명으로 〈보기〉에서 ${askTrue ? '옳은' : '옳지 않은'} 것만을 있는 대로 고른 것은?\n〈보기〉\n$lines',
      correct,
      _comboOptions(correct),
      '각 문장을 정의와 대조',
      '$why 그러니까 ${askTrue ? '옳은' : '옳지 않은'} 것은 $correct이야.',
    );
  }

  static GenItem? _jDomCod(Random r) {
    final sq = r.nextBool();
    // 정의역: 0=실수 전체, 1=x≥d, 2=x≤e(제곱 함수만)
    final dKind = sq ? _pick(r, [0, 1, 1, 2]) : _pick(r, [0, 1, 1]);
    final d = sq ? (dKind == 2 ? -_rng(r, 0, 2) : _rng(r, 0, 2)) : _rng(r, -2, 2);
    final a = sq ? 1 : _pick(r, [1, 2, 3]);
    final b = sq ? 0 : _nz(r, -3, 3);
    // 치역의 하한(없으면 null = 실수 전체)
    int? lo;
    if (sq) {
      lo = dKind == 0 ? 0 : d * d;
    } else {
      lo = dKind == 0 ? null : a * d + b;
    }
    final cKind = _pick(r, [0, 1, 1, 1]);
    final int c = lo == null ? _rng(r, -2, 2) : lo + _pick<int>(r, [0, 0, -1, 1, -2]);
    final isFn = cKind == 0 ? true : (lo != null && lo >= c);
    final inj = sq ? dKind != 0 : true;
    final onto = cKind == 0 ? lo == null : (lo != null && lo == c);
    final cat = !isFn
        ? '함수가 아니다'
        : (inj && onto
              ? '일대일대응이다'
              : (inj ? '일대일함수이지만 일대일대응은 아니다' : '함수이지만 일대일함수가 아니다'));
    const all = [
      '일대일대응이다',
      '일대일함수이지만 일대일대응은 아니다',
      '함수이지만 일대일함수가 아니다',
      '함수가 아니다',
      '상수함수이다',
    ];
    final dom = dKind == 0 ? '실수 전체' : (dKind == 1 ? '{x|x≥${_n(d)}}' : '{x|x≤${_n(d)}}');
    final cod = cKind == 0 ? '실수 전체' : '{y|y≥${_n(c)}}';
    final fs = sq ? 'x²' : Lf(a, b).s;
    final rangeTxt = lo == null ? '실수 전체' : '{y|y≥${_n(lo)}}';
    final why = '치역을 구하면 $rangeTxt. ${isFn ? '치역이 공역 $cod에 들어가서 함수야.' : '치역이 공역 $cod에 들어가지 않는 값이 있어서 함수가 아니야.'}${isFn ? (inj ? ' 서로 다른 x는 서로 다른 값으로 가서 일대일이야.' : ' x=1과 x=−1처럼 다른 x가 같은 값으로 가서 일대일이 아니야.') : ''}${isFn ? (onto ? ' 치역과 공역이 같아.' : ' 치역과 공역이 달라.') : ''}';
    return GenKit.textItem(
      r,
      'rev_judge_view',
      'dom_cod',
      '정의역이 $dom, 공역이 $cod인 함수 f(x)=$fs에 대한 설명으로 옳은 것은?',
      cat,
      [for (final x in all) if (x != cat) x],
      '치역을 구해 공역과 비교하고 일대일인지 확인',
      '$why 그러니까 알맞은 설명은 「$cat」야.',
    );
  }
  // ── rev_comp_inv ─────────────────────────────────────────────
  static GenItem? _cVal(Random r) {
    final f = _lf(r, slopes: [2, 3, -1, -2, 4]);
    final g = _lf(r, slopes: [1, 2, 3, -1, -2]);
    final form = _pick(r, ['gf', 'finvg', 'ginvf']);
    final k = _rng(r, -3, 5);
    switch (form) {
      case 'gf':
        final ans = g.at(f.at(k));
        check.ok(g.after(f).at(k) == ans, true);
        return GenKit.numItem(
          r,
          'rev_comp_inv',
          'val',
          'f(x)=${f.s}, g(x)=${g.s}일 때, (g∘f)(${_n(k)})의 값은?',
          ans,
          [f.at(g.at(k)), f.at(k) + g.at(k), g.at(k), f.at(k), ans + 1],
          '안쪽 f부터 계산',
          'f(${_n(k)})=${_n(f.at(k))}이고 g(${_n(f.at(k))})=${_n(ans)}이야.',
        );
      case 'finvg':
        final y = g.at(k);
        final ans = f.inv(y);
        if (ans == null) return null;
        check.ok(_bruteInv(f, y) == ans, true);
        return GenKit.numItem(
          r,
          'rev_comp_inv',
          'val',
          'f(x)=${f.s}, g(x)=${g.s}일 때, (f⁻¹∘g)(${_n(k)})의 값은?',
          ans,
          [f.at(y), g.inv(f.at(k)) ?? ans + 2, y, ans + 1, ans - 1, -ans],
          'g를 먼저 적용하고 f⁻¹를 적용',
          'g(${_n(k)})=${_n(y)}이고 f⁻¹(${_n(y)})는 f(x)=${_n(y)}인 x라서 ${_n(ans)}이야.',
        );
      default:
        final y = f.at(k);
        final ans = g.inv(y);
        if (ans == null) return null;
        check.ok(_bruteInv(g, y) == ans, true);
        return GenKit.numItem(
          r,
          'rev_comp_inv',
          'val',
          'f(x)=${f.s}, g(x)=${g.s}일 때, (g⁻¹∘f)(${_n(k)})의 값은?',
          ans,
          [g.at(y), f.inv(g.at(k)) ?? ans + 2, y, ans + 1, ans - 1, -ans],
          'f를 먼저 적용하고 g⁻¹를 적용',
          'f(${_n(k)})=${_n(y)}이고 g⁻¹(${_n(y)})는 g(x)=${_n(y)}인 x라서 ${_n(ans)}이야.',
        );
    }
  }

  static GenItem? _cUnkA(Random r) {
    final pp = _pick(r, [2, 3, 4, 5, -2, -3]);
    final a = _nz(r, -5, 5);
    final k = _rng(r, -2, 4);
    final f = Lf(pp, a);
    final v = f.at(f.at(k));
    check.ok((v - pp * pp * k) % (pp + 1) == 0 && (v - pp * pp * k) ~/ (pp + 1) == a, true);
    return GenKit.numItem(
      r,
      'rev_comp_inv',
      'unk_a',
      'f(x)=${_t(pp, 'x')}+a에 대하여 (f∘f)(${_n(k)})=${_n(v)}일 때, 상수 a의 값은?',
      a,
      [-a, a + 1, a - 1, v - pp * k, f.at(k), pp * a],
      '(f∘f)(k)=f(f(k))를 a로 나타냄',
      'f(${_n(k)})=${_n(pp * k)}+a이고 f(f(${_n(k)}))=${_n(pp)}(${_n(pp * k)}+a)+a=${_n(pp * pp * k)}${_sg(_t(pp + 1, 'a'))}야. 이것이 ${_n(v)}이므로 ${_t(pp + 1, 'a')}=${_n(v - pp * pp * k)}에서 a=${_n(a)}이야.',
    );
  }

  static GenItem? _cCommute(Random r) {
    final p = _pick(r, [2, 3, 4, -2, -3]);
    final q = _nz(r, -5, 5);
    final a = _pick(r, [2, 3, 4, 5, -2, -3]);
    if ((q * (a - 1)) % (p - 1) != 0) return null;
    final b = q * (a - 1) ~/ (p - 1);
    final k = _pick(r, [1, 2, 3, -1]);
    final denom = k * (p - 1) + q;
    if (denom == 0) return null;
    final v = a * k + b;
    final num = v * (p - 1) + q;
    check.ok(num % denom == 0 && num ~/ denom == a, true);
    final f = Lf(p, q);
    check.ok(f.after(Lf(a, b)) == Lf(a, b).after(f), true);
    final t = _rng(r, -3, 5);
    final ans = a * t + b;
    return GenKit.numItem(
      r,
      'rev_comp_inv',
      'commute_g',
      'f(x)=${f.s}, g(x)=ax+b에 대하여 f∘g=g∘f이고 g($k)=${_n(v)}일 때, g(${_n(t)})의 값은?',
      ans,
      [f.at(t), ans + a, ans - 1, ans + 1, -ans, a * t],
      '상수항 조건과 g(k)=v를 연립해 g를 구함',
      '(f∘g)(x)=${_n(p)}(ax+b)${_s(q)}이고 (g∘f)(x)=a(${f.s})+b야. 상수항을 비교하면 ${_n(p)}b${_s(q)}=${_t(q, 'a')}+b이야. g($k)=${_t(k, 'a')}+b=${_n(v)}와 연립하면 a=${_n(a)}, b=${_n(b)}이야. 구한 식 g(x)=${Lf(a, b).s}에 대입하면 g(${_n(t)})=${_n(ans)}이야.',
    );
  }

  static GenItem? _cTwo(Random r) {
    final f = Lf(_rng(r, 1, 4), _rng(r, -5, 5));
    final m = _rng(r, -3, 3);
    final k = m + _nz(r, -3, 3);
    final u = f.at(m);
    final w = f.at(k);
    final a = (u - w) ~/ (m - k);
    check.ok(a == f.a, true);
    var t = _rng(r, -3, 5);
    if (t == m || t == k) t = m + k + 4;
    final ans = f.at(t);
    return GenKit.numItem(
      r,
      'rev_comp_inv',
      'two_cond',
      '일차함수 f(x)=ax+b (a>0)에 대하여 f(${_n(m)})=${_n(u)}이고 f⁻¹(${_n(w)})=${_n(k)}일 때, f(${_n(t)})의 값은?',
      ans,
      [f.at(t + 1), ans + f.a, ans - 1, -ans, u + w, f.inv(t) ?? ans + 3],
      'f⁻¹(c)=d는 f(d)=c',
      'f⁻¹(${_n(w)})=${_n(k)}에서 f(${_n(k)})=${_n(w)}이야. f(${_n(m)})=${_n(u)}와 연립하면 a=${_n(f.a)}, b=${_n(f.b)}이야. 구한 식 f(x)=${f.s}에 대입하면 f(${_n(t)})=${_n(ans)}이야.',
    );
  }

  // ── rev_cond_count ───────────────────────────────────────────
  static GenItem? _kLin(Random r) {
    final f = Lf(_nz(r, -4, 4), _rng(r, -6, 6));
    final p = _rng(r, -2, 3);
    final q = p + _nz(r, -3, 3);
    var t = _rng(r, -3, 5);
    if (t == p || t == q) t = q + 2;
    final ans = f.at(t);
    return GenKit.numItem(
      r,
      'rev_cond_count',
      'lin_cond',
      '일차함수 f(x)=ax+b에 대하여 f(${_n(p)})=${_n(f.at(p))}, f(${_n(q)})=${_n(f.at(q))}일 때, f(${_n(t)})의 값은?',
      ans,
      [f.at(t + 1), ans + f.a, ans - 1, -ans, f.at(p) + f.at(q), f.at(t - 1)],
      '두 조건으로 a, b를 구함',
      'f(${_n(p)})=${_n(f.at(p))}, f(${_n(q)})=${_n(f.at(q))}를 연립하면 a=${_n(f.a)}, b=${_n(f.b)}이야. 구한 식 f(x)=${f.s}에 대입하면 f(${_n(t)})=${_n(ans)}이야.',
    );
  }

  static GenItem? _kBij(Random r) {
    final dec = r.nextBool();
    final a = dec ? -_rng(r, 1, 4) : _rng(r, 1, 4);
    final b = _rng(r, -5, 6);
    final p = _rng(r, -2, 2);
    final q = p + _rng(r, 2, 4);
    final lowX = a * p + b;
    final highX = a * q + b;
    final lo = dec ? highX : lowX;
    final hi = dec ? lowX : highX;
    check.ok(lo < hi, true);
    final ask = _pick(r, ['a+b', 'ab', 'a−b']);
    final ans = ask == 'a+b' ? a + b : (ask == 'ab' ? a * b : a - b);
    final cands = [
      ask == 'a+b' ? a - b : a + b,
      ask == 'ab' ? a + b : a * b,
      -ans,
      ans + 1,
      ans - 1,
      -a + b,
    ];
    final why = dec
        ? 'a<0이면 f는 감소하니까 f(${_n(p)})=${_n(hi)}, f(${_n(q)})=${_n(lo)}이야. 연립하면 a=${_n(a)}, b=${_n(b)}이야.'
        : 'a>0이면 f는 증가하니까 f(${_n(p)})=${_n(lo)}, f(${_n(q)})=${_n(hi)}야. 연립하면 a=${_n(a)}, b=${_n(b)}이야.';
    return GenKit.numItem(
      r,
      'rev_cond_count',
      'bij_interval',
      '정의역이 {x|${_n(p)}≤x≤${_n(q)}}이고 공역이 {y|${_n(lo)}≤y≤${_n(hi)}}인 일차함수 f(x)=ax+b (a${dec ? '<' : '>'}0)가 일대일대응일 때, $ask의 값은?',
      ans,
      cands,
      '양 끝 값이 공역의 양 끝과 짝지어짐',
      '$why 그러니까 $ask=${_n(ans)}이야.',
    );
  }

  static int _choose(int n, int k) {
    if (k < 0 || k > n) return 0;
    var v = 1;
    for (var i = 1; i <= k; i++) {
      v = v * (n - k + i) ~/ i;
    }
    return v;
  }

  static GenItem? _kIncr(Random r) {
    final n = _pick(r, [2, 3, 3]);
    final m = _rng(r, n + 1, 6);
    final strict = r.nextInt(3) != 0;
    final xs = _pick(r, [
      [0, 1, 2],
      [1, 2, 3],
      [2, 3, 4],
    ]).take(n).toList();
    var brute = 0;
    final total = GenKit.ipow(m, n);
    final img = List<int>.filled(n, 0);
    for (var code = 0; code < total; code++) {
      var v = code;
      for (var i = 0; i < n; i++) {
        img[i] = v % m;
        v ~/= m;
      }
      var ok = true;
      for (var i = 0; i + 1 < n; i++) {
        if (strict ? img[i] >= img[i + 1] : img[i] > img[i + 1]) ok = false;
      }
      if (ok) brute++;
    }
    final ans = strict ? _choose(m, n) : _choose(m + n - 1, n);
    check.ok(ans == brute, true);
    final ys = List<int>.generate(m, (i) => i + (n == 2 ? 1 : 0));
    final op = strict ? '<' : '≤';
    final cond = [for (final x in xs) 'f($x)'].join(op);
    final why = strict
        ? 'f의 값이 순서대로 커져야 해서 Y에서 서로 다른 $n개를 고르면 크기 순서로 정해져. ${_choose(m, n)}개야.'
        : '값이 같아도 되니까 중복을 허락해서 고르는 경우의 수와 같아. $m개에서 중복을 허락해 $n개를 고르는 경우는 $ans가지야.';
    return GenKit.numItem(
      r,
      'rev_cond_count',
      'incr_count',
      'X={${xs.join(',')}}에서 Y={${ys.join(',')}}로의 함수 f 중 $cond인 것의 개수는?',
      ans,
      [total, _perm(m, n), ans + m, ans - 1, ans * 2, _choose(m, n) + 1],
      '값이 크기 순서로 놓이는 경우를 셈',
      why,
      min: 0,
    );
  }

  static GenItem? _kPerm(Random r) {
    final n = _pick(r, [3, 4, 4]);
    final labs = List<int>.generate(n, (i) => i + 1);
    final kind = _pick(r, ['lt', 'fix2', 'two']);
    final j = _rng(r, 2, n);
    var brute = 0;
    void rec(List<int> cur, List<bool> used) {
      if (cur.length == n) {
        final f = cur;
        final ok = switch (kind) {
          'lt' => f[0] < f[1],
          'fix2' => f[0] == j - 1 && f[j - 1] != 0,
          _ => f[0] != 0 && f[1] != 1,
        };
        if (ok) brute++;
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
    int fact(int x) => x <= 1 ? 1 : x * fact(x - 1);
    final ans = switch (kind) {
      'lt' => fact(n) ~/ 2,
      'fix2' => fact(n - 1) - fact(n - 2),
      _ => fact(n) - 2 * fact(n - 1) + fact(n - 2),
    };
    check.ok(ans == brute, true);
    final cond = switch (kind) {
      'lt' => 'f(1)<f(2)',
      'fix2' => 'f(1)=$j이고 f($j)≠1',
      _ => 'f(1)≠1이고 f(2)≠2',
    };
    final why = switch (kind) {
      'lt' => 'f(1)과 f(2)의 크기는 절반씩이라서 ${fact(n)}의 절반인 $ans개야.',
      'fix2' => 'f(1)=$j로 정하면 나머지 ${n - 1}개는 ${fact(n - 1)}가지야. 이 중 f($j)=1인 경우가 ${fact(n - 2)}가지라서 ${fact(n - 1)}−${fact(n - 2)}=$ans개야.',
      _ => '전체 ${fact(n)}개에서 f(1)=1인 ${fact(n - 1)}개와 f(2)=2인 ${fact(n - 1)}개를 빼고 둘 다 성립하는 ${fact(n - 2)}개를 더해. ${fact(n)}−${2 * fact(n - 1)}+${fact(n - 2)}=$ans개야.',
    };
    return GenKit.numItem(
      r,
      'rev_cond_count',
      'perm_cond',
      'X={${labs.join(',')}}에서 X로의 일대일대응 f 중 $cond인 것은 모두 몇 개인가?',
      ans,
      [fact(n), fact(n - 1), ans + 1, ans - 1, ans * 2, fact(n) ~/ 2],
      '조건에 맞게 값을 차례로 정함',
      why,
      min: 0,
    );
  }

  // ── rev_inv_of_comp ──────────────────────────────────────────
  static GenItem? _oVal(Random r) {
    final f = _lf(r, slopes: [1, 2, 3, -1, -2], bLo: -5, bHi: 5);
    final g = _lf(r, slopes: [2, 3, -1, -2, 4], bLo: -4, bHi: 4);
    final x0 = _rng(r, -3, 5);
    final comp = g.after(f);
    final v = comp.at(x0);
    check.ok(_bruteInv(comp, v) == x0, true);
    return GenKit.numItem(
      r,
      'rev_inv_of_comp',
      'val',
      'f(x)=${f.s}, g(x)=${g.s}일 때, (g∘f)⁻¹(${_n(v)})의 값은?',
      x0,
      [g.inv(f.at(v)) ?? x0 + 2, f.inv(g.at(v)) ?? x0 - 2, v, x0 + 1, -x0, comp.a],
      '(g∘f)⁻¹(v)는 (g∘f)(x)=v인 x',
      '(g∘f)(x)=g(f(x))=${_ya(comp.s)}. (g∘f)⁻¹(${_n(v)})는 (g∘f)(x)=${_n(v)}인 x라서 ${comp.s}=${_n(v)}에서 x=${_n(x0)}이야.',
    );
  }

  static GenItem? _oExpr(Random r) {
    final f = _lf(r, slopes: [1, 2, 3, -1, -2], bLo: -5, bHi: 5);
    final g = _lf(r, slopes: [2, 3, -1, -2, 4], bLo: -4, bHi: 4);
    final comp = g.after(f);
    for (final x in [-3, 2, 6]) {
      check.ok(comp.inv(comp.at(x)) == x, true);
    }
    final wrongs = <String>[
      f.after(g).invS,
      comp.s,
      Lf(comp.a, -comp.b).invS,
      Lf(comp.a, comp.b + 1).invS,
      Lf(-comp.a, comp.b).invS,
      Lf(comp.a, comp.b - 1).invS,
    ];
    return GenKit.textItem(
      r,
      'rev_inv_of_comp',
      'expr',
      '일대일대응 f(x)=${f.s}, g(x)=${g.s}에 대하여 (g∘f)⁻¹(x)는?',
      comp.invS,
      wrongs,
      '(g∘f)(x)를 구한 뒤 그 역함수를 구함',
      '(g∘f)(x)=g(f(x))=${_ya(comp.s)}. y=${comp.s}에서 x를 y로 나타내고 x와 y를 바꾸면 (g∘f)⁻¹(x)=${comp.invS}이야.',
    );
  }

  static GenItem? _oThree(Random r) {
    final f = _lf(r, slopes: [1, 2, -1], bLo: -4, bHi: 4);
    final g = _lf(r, slopes: [1, 2, -1, -2], bLo: -4, bHi: 4);
    final h = _lf(r, slopes: [2, 3, -1], bLo: -4, bHi: 4);
    final x0 = _rng(r, -3, 4);
    if (h == f || h == g) return null;
    final comp = h.after(g.after(f));
    final v = comp.at(x0);
    check.ok(_bruteInv(comp, v) == x0 && h.at(g.at(f.at(x0))) == v, true);
    return GenKit.numItem(
      r,
      'rev_inv_of_comp',
      'three',
      'f(x)=${f.s}, g(x)=${g.s}, h(x)=${h.s}일 때, (h∘g∘f)⁻¹(${_n(v)})의 값은?',
      x0,
      [x0 + 1, x0 - 1, -x0, v, comp.a, f.at(g.at(h.at(x0)))],
      '세 함수를 합성한 식으로 풀거나 거꾸로 되돌림',
      '(h∘g∘f)⁻¹(${_n(v)})는 h(g(f(x)))=${_n(v)}인 x야. h(y)=${_n(v)}에서 y=${_n(g.at(f.at(x0)))}이고 g(z)=${_n(g.at(f.at(x0)))}에서 z=${_n(f.at(x0))}이고 f(x)=${_n(f.at(x0))}에서 x=${_n(x0)}이야.',
    );
  }

  static GenItem? _oEq(Random r) {
    final f = _lf(r, slopes: [1, 2, 3, -1, -2], bLo: -5, bHi: 5);
    final g = _lf(r, slopes: [2, 3, -1, -2, 4], bLo: -4, bHi: 4);
    final t = _rng(r, -3, 5);
    final comp = g.after(f);
    final ans = comp.at(t);
    check.ok(_bruteInv(comp, ans) == t, true);
    return GenKit.numItem(
      r,
      'rev_inv_of_comp',
      'eq',
      'f(x)=${f.s}, g(x)=${g.s}에 대하여 (g∘f)⁻¹(a)=${_n(t)}일 때, a의 값은?',
      ans,
      [comp.inv(t) ?? ans + 2, t, -ans, ans + 1, ans - 1, f.at(g.at(t))],
      '(g∘f)⁻¹(a)=t이면 (g∘f)(t)=a',
      '(g∘f)⁻¹(a)=${_n(t)}이면 (g∘f)(${_n(t)})=a야. f(${_n(t)})=${_n(f.at(t))}이고 g(${_n(f.at(t))})=${_n(ans)}이니까 a=${_n(ans)}이야.',
    );
  }

  // ── rev_unknown ──────────────────────────────────────────────
  static GenItem? _uSwap(Random r) {
    final p = _rng(r, -3, 6);
    final q = p + _nz(r, -5, 5);
    final p2 = p + _nz(r, -4, 4);
    final q2 = q + _nz(r, -4, 4);
    if (q2 == q || p2 == p) return null;
    if (r.nextBool()) {
      return GenKit.numItem(
        r,
        'rev_unknown',
        'swap',
        'f가 역함수를 갖고 f(${_n(p)})=${_n(q)}일 때, f⁻¹(${_n(q)})의 값은?',
        p,
        [q, -p, p + 1, p - 1, p + q, -q],
        'f(a)=b이면 f⁻¹(b)=a',
        'f(${_n(p)})=${_n(q)}이면 f⁻¹(${_n(q)})=${_n(p)}이야.',
      );
    }
    return GenKit.numItem(
      r,
      'rev_unknown',
      'swap',
      'f가 역함수를 갖고 f(${_n(p)})=${_n(q)}, f(${_n(p2)})=${_n(q2)}일 때, f⁻¹(${_n(q)})+f⁻¹(${_n(q2)})의 값은?',
      p + p2,
      [q + q2, p - p2, p + p2 + 1, p + p2 - 1, -(p + p2), p2],
      'f(a)=b이면 f⁻¹(b)=a',
      'f(${_n(p)})=${_n(q)}이므로 f⁻¹(${_n(q)})=${_n(p)}이야. f(${_n(p2)})=${_n(q2)}이므로 f⁻¹(${_n(q2)})=${_n(p2)}이야. 합은 ${_n(p + p2)}이야.',
    );
  }

  static GenItem? _uExists(Random r) {
    final ge = r.nextBool();
    final m = _rng(r, -3, 4);
    final c = _rng(r, -4, 6);
    final ans = -2 * m;
    var best = ge ? 99 : -99;
    for (var b = -30; b <= 30; b++) {
      if (_injectiveOnRay([1, b, c], m, ge)) {
        if (ge && b < best) best = b;
        if (!ge && b > best) best = b;
      }
    }
    check.ok(best == ans, true);
    return GenKit.numItem(
      r,
      'rev_unknown',
      'exists',
      '정의역이 {x|x${ge ? '≥' : '≤'}${_n(m)}}인 함수 f(x)=x²+bx${c == 0 ? '' : _s(c)}가 일대일함수가 되도록 하는 상수 b의 ${ge ? '최솟값' : '최댓값'}은?',
      ans,
      [-ans, m, -m, ans + 1, ans - 1, 2 * m + 1],
      '꼭짓점의 x좌표가 정의역 밖에 있어야 일대일',
      'f(x)=(x+b/2)²+(나머지)라서 꼭짓점의 x좌표는 −b/2야. 정의역이 ${ge ? 'x≥' : 'x≤'}${_n(m)}일 때 꼭짓점이 ${_n(m)} ${ge ? '이하' : '이상'}이어야 일대일이야. −b/2${ge ? '≤' : '≥'}${_n(m)}에서 b${ge ? '≥' : '≤'}${_n(ans)}이야. 그러니까 ${ge ? '최솟값' : '최댓값'}은 ${_n(ans)}이야.',
    );
  }

  static GenItem? _uNoKinv(Random r) {
    final c = _nz(r, -5, 5);
    final d = _rng(r, -4, 4);
    final kind = _pick(r, ['lin', 'prod', 'sum']);
    if (kind == 'lin') {
      return GenKit.numItem(
        r,
        'rev_unknown',
        'nokinv',
        '정의역과 공역이 모두 실수 전체인 함수 f(x)=(k${_s(-c)})x${d == 0 ? '' : _s(d)}가 역함수를 갖지 않도록 하는 상수 k의 값은?',
        c,
        [-c, c + 1, c - 1, d, 0, 2 * c],
        '일차항의 계수가 0이면 상수함수',
        '일차함수가 역함수를 가지려면 x의 계수가 0이 아니어야 해. 계수가 0이면 상수함수가 돼. k${_s(-c)}=0에서 k=${_n(c)}이야.',
      );
    }
    final cc = c.abs();
    final fx = '(k²−${cc * cc})x${d == 0 ? '' : _s(d)}';
    if (kind == 'prod') {
      return GenKit.numItem(
        r,
        'rev_unknown',
        'nokinv',
        '정의역과 공역이 모두 실수 전체인 함수 f(x)=$fx가 역함수를 갖지 않도록 하는 모든 상수 k의 곱은?',
        -cc * cc,
        [cc * cc, 0, cc, -cc, -cc * cc + 1, 2 * cc],
        'x의 계수가 0이 되는 k를 모두 구함',
        '역함수가 없으려면 x의 계수가 0이어야 해. k²−${cc * cc}=0에서 k=${_n(cc)} 또는 k=${_n(-cc)}이야. 곱은 ${_n(-cc * cc)}이야.',
      );
    }
    return GenKit.numItem(
      r,
      'rev_unknown',
      'nokinv',
      '정의역과 공역이 모두 실수 전체인 함수 f(x)=$fx가 역함수를 갖지 않도록 하는 상수 k 중 가장 큰 값은?',
      cc,
      [-cc, 0, cc * cc, cc + 1, cc - 1, 2 * cc],
      'x의 계수가 0이 되는 k를 모두 구함',
      '역함수가 없으려면 x의 계수가 0이어야 해. k²−${cc * cc}=0에서 k=${_n(cc)} 또는 k=${_n(-cc)}이야. 가장 큰 값은 ${_n(cc)}이야.',
    );
  }

  static GenItem? _uChain(Random r) {
    final p = _rng(r, -3, 5);
    final q = p + _nz(r, -4, 4);
    final s = q + _nz(r, -4, 4);
    final inv = r.nextBool();
    final expr = inv ? '(f⁻¹∘g⁻¹)(${_n(s)})' : '(g∘f)⁻¹(${_n(s)})';
    return GenKit.numItem(
      r,
      'rev_unknown',
      'chain',
      '일대일대응 f, g에 대하여 f(${_n(p)})=${_n(q)}, g(${_n(q)})=${_n(s)}일 때, $expr의 값은?',
      p,
      [q, s, -p, p + 1, p - 1, p + q],
      '값을 거꾸로 되짚어 감',
      'g(${_n(q)})=${_n(s)}이므로 g⁻¹(${_n(s)})=${_n(q)}이야. f(${_n(p)})=${_n(q)}이므로 f⁻¹(${_n(q)})=${_n(p)}이야. 그러니까 $expr=${_n(p)}이야.',
    );
  }

  // ── rev_meet_yx ──────────────────────────────────────────────
  static GenItem? _mFixed(Random r) {
    final a = _pick(r, [2, 3, 4, -1, -2, -3]);
    final x0 = _nz(r, -5, 6);
    final b = x0 * (1 - a);
    if (b == 0 || b.abs() > 18) return null;
    final f = Lf(a, b);
    var cnt = 0;
    var hit = 0;
    for (var x = -200; x <= 200; x++) {
      if (f.at(x) == x) {
        cnt++;
        hit = x;
      }
    }
    check.ok(cnt == 1 && hit == x0, true);
    final ask = _pick(r, ['x', 'sum', 'y']);
    final ans = ask == 'sum' ? 2 * x0 : x0;
    final what = switch (ask) {
      'x' => 'x좌표',
      'y' => 'y좌표',
      _ => 'x좌표와 y좌표의 합',
    };
    return GenKit.numItem(
      r,
      'rev_meet_yx',
      'fixed_pt',
      'f(x)=${f.s}의 그래프와 직선 y=x의 교점의 $what${ask == 'sum' ? '은' : '는'}?',
      ans,
      [b, -ans, ans + 1, ans - 1, 2 * x0 + 1, a],
      '교점에서는 y=f(x)와 y=x가 같음',
      '교점은 f(x)=x인 점이야. ${f.s}=x에서 x=${_n(x0)}이야. 교점은 (${_n(x0)}, ${_n(x0)})야.${ask == 'sum' ? ' 그래서 합은 ${_n(ans)}이야.' : ''}',
    );
  }

  static GenItem? _mInv(Random r) {
    final a = _pick(r, [2, 3, 4]);
    final x0 = _nz(r, -4, 5);
    final b = x0 * (1 - a);
    if (b.abs() > 16) return null;
    final f = Lf(a, b);
    check.ok(f.at(f.at(x0)) == x0 && f.at(x0) == x0, true);
    return GenKit.numItem(
      r,
      'rev_meet_yx',
      'inv_meet',
      'f(x)=ax${_s(b)} (a>1)의 그래프와 역함수 y=f⁻¹(x)의 그래프가 한 점 (${_n(x0)}, ${_n(x0)})에서 만난다. 상수 a의 값은?',
      a,
      [a + 1, a - 1, -a, b, x0, 2 * a],
      '교점은 직선 y=x 위에 있음',
      '증가하는 함수와 그 역함수의 그래프는 직선 y=x 위에서 만나. 점 (${_n(x0)}, ${_n(x0)})가 f의 그래프 위에 있으니까 ${_t(x0, 'a')}${_s(b)}=${_n(x0)}이야. 그러니까 a=${_n(a)}이야.',
    );
  }

  static GenItem? _mQuadSum(Random r) {
    final b = _rng(r, -5, 5);
    final c = _rng(r, -6, 2);
    final dd = (b - 1) * (b - 1) - 4 * c;
    if (dd <= 0) return null;
    final prod = r.nextBool();
    final ans = prod ? c : 1 - b;
    return GenKit.numItem(
      r,
      'rev_meet_yx',
      'quad_sum',
      'f(x)=${GenKit.poly([1, b, c])}의 그래프와 직선 y=x가 서로 다른 두 점에서 만날 때, 두 교점의 x좌표의 ${prod ? '곱' : '합'}은?',
      ans,
      [prod ? 1 - b : c, -ans, ans + 1, ans - 1, b, b - 1],
      'f(x)=x의 두 근을 이용',
      'f(x)=x에서 ${GenKit.poly([1, b - 1, c])}=0이야. 서로 다른 두 실근이 교점의 x좌표라서 근과 계수의 관계로 ${prod ? '곱은 ${_n(c)}' : '합은 ${_n(1 - b)}'}이야.',
    );
  }

  static GenItem? _mQuadCount(Random r) {
    final b = _rng(r, -5, 5);
    final odd = (b - 1) % 2 == 0;
    final c = odd && r.nextInt(3) == 0 ? ((b - 1) ~/ 2) * ((b - 1) ~/ 2) : _rng(r, -4, 6);
    final dd = (b - 1) * (b - 1) - 4 * c;
    final ans = dd > 0 ? 2 : (dd == 0 ? 1 : 0);
    var brute = 0;
    for (var x = -40; x <= 40; x++) {
      if (x * x + b * x + c == x) brute++;
    }
    if (dd > 0 && dd == ((dd.toDouble().abs()).floor()) && _isSquare(dd)) {
      check.ok(brute == 2, true);
    }
    return GenKit.numItem(
      r,
      'rev_meet_yx',
      'quad_count',
      'f(x)=${GenKit.poly([1, b, c])}의 그래프와 직선 y=x의 교점의 개수는?',
      ans,
      [0, 1, 2, 3, 4],
      'f(x)=x의 실근의 개수를 판별식으로 구함',
      'f(x)=x에서 ${GenKit.poly([1, b - 1, c])}=0이야. 판별식은 (${_n(b - 1)})²−4×${c < 0 ? '(${_n(c)})' : '$c'}=${_n(dd)}이야. ${dd > 0 ? '0보다 크니까 서로 다른 두 실근이 있어' : dd == 0 ? '0이니까 중근이 하나 있어' : '0보다 작으니까 실근이 없어'}. 그래서 교점은 $ans개야.',
      min: 0,
    );
  }

  static bool _isSquare(int v) {
    final s = sqrt(v).round();
    return s * s == v;
  }
}
