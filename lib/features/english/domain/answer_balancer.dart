import 'dart:math';

/// 정답 위치·O/X 배열을 「앱이」 정하기 위한 균형 도구.
///
/// - 위치: 순열을 이어 붙여 문항 수가 적어도 한쪽으로 몰리지 않게 한다.
/// - O/X: O 비율 40~60%, 같은 답 4연속 금지, OXOX 같은 규칙적 배열 금지.
/// 모두 시드 고정이라 같은 지문·같은 유형이면 다시 내보내도 같은 배열이 나온다.
class AnswerBalancer {
  AnswerBalancer._();

  /// O 비율 허용 범위 (뱅크/문제지 한 벌 기준).
  static const minTrueRatio = 0.4;
  static const maxTrueRatio = 0.6;

  /// 문자열 → 항상 같은 시드.
  static int stableSeed(String s) {
    var h = 17;
    for (final u in s.codeUnits) {
      h = (h * 31 + u) & 0x7fffffff;
    }
    return h;
  }

  /// [count]개 문항의 정답 위치. [allowed]가 없으면 0..[slots]-1 전부.
  /// 순열을 반복해 이어 붙이므로 위치별 횟수 차이는 최대 1이고,
  /// 같은 위치가 [maxRun]번 넘게 이어지지 않는다.
  static List<int> positions(
    int count, {
    int slots = 5,
    int seed = 0,
    List<int>? allowed,
    int maxRun = 2,
  }) {
    if (count <= 0) return const [];
    final pool = (allowed == null || allowed.isEmpty)
        ? [for (var i = 0; i < slots; i++) i]
        : List<int>.from(allowed);
    if (pool.length == 1) return List<int>.filled(count, pool.first);
    final rnd = Random(seed);
    final out = <int>[];
    while (out.length < count) {
      final perm = List<int>.from(pool)..shuffle(rnd);
      // 경계에서 같은 값이 이어지면 앞/뒤를 돌려 끊는다.
      if (out.isNotEmpty && perm.first == out.last) {
        perm.add(perm.removeAt(0));
      }
      out.addAll(perm);
    }
    final res = out.take(count).toList();
    // maxRun 보정 (순열 경계 때문에 생길 수 있는 연속 반복)
    for (var i = maxRun; i < res.length; i++) {
      var same = true;
      for (var k = 1; k <= maxRun; k++) {
        if (res[i - k] != res[i]) {
          same = false;
          break;
        }
      }
      if (same) {
        final j = res.indexWhere(
          (v) => v != res[i] && (i + 1 >= res.length || v != res[i + 1]),
          i + 1,
        );
        if (j > i) {
          final t = res[i];
          res[i] = res[j];
          res[j] = t;
        }
      }
    }
    return res;
  }

  // ───────────────────────── O / X ─────────────────────────

  static int _maxRun(List<bool> s) {
    var best = 0, run = 0;
    bool? prev;
    for (final v in s) {
      run = (prev == v) ? run + 1 : 1;
      prev = v;
      if (run > best) best = run;
    }
    return best;
  }

  static bool _periodic(List<bool> s, int p) {
    if (s.length < p * 2) return false;
    for (var i = p; i < s.length; i++) {
      if (s[i] != s[i - p]) return false;
    }
    return true;
  }

  /// OXOX…, OOXOOX…, 한쪽으로 몰린 배열 같은 규칙적 패턴인가?
  static bool isRegularPattern(List<bool> s) {
    final n = s.length;
    if (n < 4) return false;
    if (_maxRun(s) > 3) return true;
    if (_periodic(s, 1)) return true;
    if (_periodic(s, 2)) return true; // OXOX / XOXO / OOXXOOXX 아님(2주기)
    if (n >= 8 && _periodic(s, 3)) return true;
    if (n >= 8 && _periodic(s, 4)) return true;
    // O가 앞에 몰린 정렬 배열 (OOOOXXXX / XXXXOOOO)
    var changes = 0;
    for (var i = 1; i < n; i++) {
      if (s[i] != s[i - 1]) changes++;
    }
    if (n >= 6 && changes <= 1) return true;
    return false;
  }

  /// 가능한 (O수, X수): 합계가 [maxTotal] 이하이고 O 비율이 40~60%가 되도록 최대 합계로 고른다.
  /// 비율을 만족할 수 없으면 가능한 한 가까운 값(합계 1~2 포함)을 돌려준다.
  static (int, int) tfPlan(int goods, int bads, {int maxTotal = 20}) {
    final cap = min(maxTotal, goods + bads);
    for (var n = cap; n >= 2; n--) {
      final lo = (n * minTrueRatio).ceil();
      final hi = (n * maxTrueRatio).floor();
      var best = -1;
      for (var o = lo; o <= hi; o++) {
        if (o > goods || n - o > bads) continue;
        if (best < 0 || (o * 2 - n).abs() < (best * 2 - n).abs()) best = o;
      }
      if (best >= 0) return (best, n - best);
    }
    if (goods > 0 && bads > 0) return (1, 1);
    if (goods > 0) return (1, 0);
    if (bads > 0) return (0, 1);
    return (0, 0);
  }

  /// O [nO]개, X [nX]개의 배열. 규칙적 패턴·4연속 동일을 피한다.
  static List<bool> tfSequence(int nO, int nX, {int seed = 0}) {
    final base = <bool>[
      for (var i = 0; i < nO; i++) true,
      for (var i = 0; i < nX; i++) false,
    ];
    if (base.length <= 2) return base..shuffle(Random(seed));
    List<bool>? fallback;
    var fallbackRun = 1 << 30;
    for (var attempt = 0; attempt < 400; attempt++) {
      final cand = List<bool>.from(base)..shuffle(Random(seed + attempt * 7919));
      if (!isRegularPattern(cand)) return cand;
      final run = _maxRun(cand);
      if (run < fallbackRun && !_periodic(cand, 1)) {
        fallbackRun = run;
        fallback = cand;
      }
    }
    return fallback ?? base;
  }

  /// [goods]/[bads]에서 O/X 문항을 골라 순서대로 돌려준다 (bool = O 여부).
  static List<(T, bool)> mixTf<T>(
    List<T> goods,
    List<T> bads, {
    int seed = 0,
    int maxTotal = 20,
  }) {
    final (nO, nX) = tfPlan(goods.length, bads.length, maxTotal: maxTotal);
    if (nO + nX == 0) return const [];
    final rnd = Random(seed);
    final g = List<T>.from(goods)..shuffle(rnd);
    final b = List<T>.from(bads)..shuffle(rnd);
    final seq = tfSequence(nO, nX, seed: seed);
    var gi = 0, bi = 0;
    return [
      for (final isO in seq) isO ? (g[gi++], true) : (b[bi++], false),
    ];
  }

  /// 시퀀스의 O 비율.
  static double trueRatio(Iterable<bool> seq) {
    final l = seq.toList();
    if (l.isEmpty) return 0;
    return l.where((e) => e).length / l.length;
  }
}