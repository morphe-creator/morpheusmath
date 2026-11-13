/// 단어 객관식에서 **정답과 유의·동의에 가까운 영어**가 오답 보기로 나오지 않도록 필터링.
///
/// 제외 기준:
/// 1. groups 유의어 연결 성분 (though ↔ although ↔ even though 등)
/// 2. 같은 테마 내 한글 뜻이 동일·거의 동일 (thank / be grateful for)
/// 3. 구 확장 관계 (though ⊂ even though 토큰 포함)
class WordMcDistractorFilter {
  WordMcDistractorFilter();

  /// 소문자 lemma → 같은 유의어 클러스터 전체 (자기 자신 포함)
  final Map<String, Set<String>> _synonymCluster = {};

  void clear() => _synonymCluster.clear();

  /// 모든 테마의 groups에서 유의어 무향 그래프를 만들고 연결 성분으로 클러스터링.
  void rebuildFromGroups(
    Iterable<({String essentialEn, Iterable<String> synonymEns})> groups,
  ) {
    _synonymCluster.clear();
    final parent = <String, String>{};

    String find(String x) {
      parent.putIfAbsent(x, () => x);
      final p = parent[x]!;
      if (p != x) {
        parent[x] = find(p);
      }
      return parent[x]!;
    }

    void union(String a, String b) {
      final ra = find(a);
      final rb = find(b);
      if (ra != rb) parent[rb] = ra;
    }

    void touch(String raw) {
      final k = normEn(raw);
      if (k.isEmpty) return;
      parent.putIfAbsent(k, () => k);
    }

    for (final g in groups) {
      final members = <String>[
        normEn(g.essentialEn),
        ...g.synonymEns.map(normEn),
      ].where((e) => e.isNotEmpty).toList();
      if (members.isEmpty) continue;
      touch(members.first);
      for (var i = 1; i < members.length; i++) {
        touch(members[i]);
        union(members.first, members[i]);
      }
    }

    final clusters = <String, Set<String>>{};
    for (final k in parent.keys) {
      final root = find(k);
      (clusters[root] ??= <String>{}).add(k);
    }
    for (final set in clusters.values) {
      for (final m in set) {
        _synonymCluster[m] = set;
      }
    }
  }

  /// 정답 [correctEn]에 대해 오답으로 쓰면 안 되는 영어 lemma 집합 (소문자, 정답 제외).
  Set<String> bannedEnglish({
    required String correctEn,
    String? correctKo,
    Iterable<({String en, String ko})>? themeWords,
    Iterable<String>? extraSynonyms,
  }) {
    final key = normEn(correctEn);
    final banned = <String>{};

    final cluster = _synonymCluster[key];
    if (cluster != null) {
      banned.addAll(cluster);
    }
    if (extraSynonyms != null) {
      for (final s in extraSynonyms) {
        final sk = normEn(s);
        if (sk.isNotEmpty) banned.add(sk);
        final sc = _synonymCluster[sk];
        if (sc != null) banned.addAll(sc);
      }
    }

    if (themeWords != null) {
      final nk = normalizeKoMeaning(correctKo ?? '');
      for (final w in themeWords) {
        final ek = normEn(w.en);
        if (ek.isEmpty || ek == key) continue;
        if (isPhraseVariant(key, ek)) {
          banned.add(ek);
          continue;
        }
        if (nk.isNotEmpty &&
            normalizeKoMeaning(w.ko) == nk &&
            normalizeKoMeaning(w.ko).isNotEmpty) {
          banned.add(ek);
        }
      }
    }

    banned.remove(key);
    return banned;
  }

  /// 후보가 오답으로 허용되면 true.
  bool isAllowedDistractor({
    required String correctEn,
    required String candidateEn,
    String? correctKo,
    String? candidateKo,
    Iterable<String>? extraSynonyms,
  }) {
    final c = normEn(correctEn);
    final d = normEn(candidateEn);
    if (d.isEmpty || c == d) return false;
    if (bannedEnglish(
      correctEn: correctEn,
      correctKo: correctKo,
      themeWords: candidateKo == null
          ? null
          : [(en: candidateEn, ko: candidateKo)],
      extraSynonyms: extraSynonyms,
    ).contains(d)) {
      return false;
    }
    // 클러스터만 보고 themeWords 없이 호출된 경우 문구·뜻 추가 검사
    if (isPhraseVariant(c, d)) return false;
    if (correctKo != null &&
        candidateKo != null &&
        normalizeKoMeaning(correctKo).isNotEmpty &&
        normalizeKoMeaning(correctKo) == normalizeKoMeaning(candidateKo)) {
      return false;
    }
    final cluster = _synonymCluster[c];
    if (cluster != null && cluster.contains(d)) return false;
    return true;
  }

  static String normEn(String en) => en.toLowerCase().trim();

  /// 괄호·문장부호·공백을 제거한 뜻 비교용 키.
  static String normalizeKoMeaning(String ko) {
    var s = ko.trim();
    if (s.isEmpty) return '';
    s = s.replaceAll(RegExp(r'\([^)]*\)'), '');
    s = s.replaceAll(RegExp(r'（[^）]*）'), '');
    s = s.replaceAll(RegExp(r'[~\s·,./;:、，。!?？！\-—–]'), '');
    return s.toLowerCase();
  }

  /// 짧은 쪽 토큰이 긴 쪽에 모두 포함 (though ⊂ even though).
  static bool isPhraseVariant(String a, String b) {
    final ta = _tokens(a);
    final tb = _tokens(b);
    if (ta.isEmpty || tb.isEmpty) return false;
    if (ta.length == 1 && tb.length == 1) return false;
    final sa = ta.toSet();
    final sb = tb.toSet();
    if (sa.length <= sb.length && sa.every(sb.contains)) return true;
    if (sb.length <= sa.length && sb.every(sa.contains)) return true;
    return false;
  }

  static List<String> _tokens(String en) => normEn(en)
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList();
}
