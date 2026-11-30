import 'dart:math';

import 'package:morpheusmath/features/english/domain/answer_balancer.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_builders.dart' show ProblemDifficulty;

/// 문법·어휘 5지선다 조립기 — 문장 DB 슬롯(원문 구 + 틀린/반대 변형)을 앱이 난수로 조립한다.
///
/// - 일반 (A)(B)(C) 자리별 고르기: 지문의 세 자리에 「[맞는 말 / 틀린 말]」을 놓고, 보기는 자리별 선택의 조합
///   (① (A) is (B) which (C) to see …). 자리마다 맞는 쪽이 하나뿐이라 정답 조합은 정확히 하나.
/// - 고난도 개수형: 밑줄 (a)~(g) 4~7개 중 틀린 것이 몇 개인지(보기 5개는 연속한 개수).
/// - 고난도 조합형: 밑줄 중 틀린 것을 모두 고른 조합(① a, b, d …). 오답 조합은 정답에서 1~2곳만 다른 것.
///
/// 틀린 변형은 문장 DB 검증(정답이 둘이 되는 교체 제거)을 이미 통과한 것만 쓴다. 정답 위치는 [AnswerBalancer]로 고르게 한다.
class ChoiceQuizBuilder {
  ChoiceQuizBuilder._();

  static const letters = ['a', 'b', 'c', 'd', 'e', 'f', 'g'];
  static const abLabels = ['A', 'B', 'C'];
  static const minUnderlines = 4;
  static const maxUnderlines = 7;
  static const grammar = 'grammar';
  static const vocab = 'vocab';

  /// 모드 이름 (문항 map의 'mode').
  static const modeAb = 'choice_ab';
  static const modeCount = 'choice_count';
  static const modeCombo = 'choice_combo';

  /// [kind]: grammar | vocab. [section]: 문장 DB 문법/어휘 섹션({slots:[…]}).
  /// 일반이면 (A)(B)(C) 자리별 고르기, 고난도면 개수형·조합형을 번갈아 낸다.
  /// 자료가 모자라 못 만들면 만들 수 있는 만큼만(없으면 빈 목록) 돌려준다.
  static List<Map<String, dynamic>> build({
    required String kind,
    required List<String> sentences,
    required Map<String, dynamic>? section,
    required ProblemDifficulty difficulty,
    required int count,
    int seed = 0,
  }) {
    if (count <= 0 || section == null) return const [];
    final picks = _picks(kind, sentences, section);
    final rnd = Random(seed);
    final positions = AnswerBalancer.positions(count, seed: seed + 7);
    final out = <Map<String, dynamic>>[];
    final used = <String>{};
    final startWithCount = rnd.nextBool();
    for (var qi = 0; qi < count; qi++) {
      Map<String, dynamic>? q;
      for (var tries = 0; tries < 40 && q == null; tries++) {
        if (difficulty == ProblemDifficulty.normal) {
          q = _ab(kind, sentences, picks, rnd, positions[qi], used);
        } else {
          final asCount = ((qi % 2 == 0) == startWithCount);
          q = asCount
              ? _count(kind, sentences, picks, rnd, positions[qi], used)
              : _combo(kind, sentences, picks, rnd, positions[qi], used);
        }
      }
      if (q == null) break;
      out.add(q);
    }
    return out;
  }

  /// 이 지문·섹션으로 [difficulty] 방식 문제를 만들 수 있는 재료가 있는가.
  static bool canBuild(String kind, List<String> sentences, Map<String, dynamic>? section, ProblemDifficulty difficulty) {
    if (section == null) return false;
    final n = _picks(kind, sentences, section).length;
    return difficulty == ProblemDifficulty.normal ? n >= 3 : n >= minUnderlines;
  }

  // ───────────────────────── 재료 ─────────────────────────

  static List<_Pick> _picks(String kind, List<String> sentences, Map<String, dynamic> section) {
    final out = <_Pick>[];
    final taken = <int, List<(int, int)>>{};
    for (final s in (section['slots'] as List? ?? const []).whereType<Map>()) {
      final n = (s['n'] as num?)?.toInt() ?? -1;
      if (n < 1 || n > sentences.length) continue;
      final sentence = sentences[n - 1];
      final span = (s['span'] ?? '').toString().trim();
      final i = SentenceDb.indexOfSpan(sentence, span);
      if (span.isEmpty || i < 0) continue;
      final slotPicks = <_Pick>[];
      var note = (s['note'] ?? '').toString().trim();
      if (kind == grammar) {
        // 문법: 구 전체가 아니라 「실제로 달라지는 낱말」만 네모/밑줄로 보여 준다 (develop / develops).
        final seen = <String>{};
        for (final w in (s['wrong'] as List? ?? const []).whereType<Map>()) {
          final t = (w['text'] ?? '').toString().trim();
          if (t.isEmpty || SentenceDb.normText(t) == SentenceDb.normText(span)) continue;
          final win = _minimalWindow(sentence, i, span, t);
          if (win == null || !seen.add('${win.start}:${win.wrong}')) continue;
          slotPicks.add(_Pick(
            si: n - 1,
            start: win.start,
            span: win.right,
            wrongs: [win.wrong],
            alts: const [],
            note: note,
            gid: (s['gid'] ?? '').toString(),
          ));
        }
      } else {
        final a = s['antonym'];
        final t = (a is Map ? a['text'] : a ?? '').toString().trim();
        final alts = <String>[];
        for (final y in (s['synonyms'] as List? ?? const [])) {
          final t2 = (y is Map ? y['text'] : y ?? '').toString().trim();
          if (t2.isNotEmpty && SentenceDb.normText(t2) != SentenceDb.normText(span)) alts.add(t2);
        }
        if (note.isEmpty) note = '문맥상 원문 "$span"이 자연스럽다.';
        if (t.isNotEmpty && SentenceDb.normText(t) != SentenceDb.normText(span)) {
          slotPicks.add(_Pick(
            si: n - 1,
            start: i,
            span: span,
            wrongs: [t],
            alts: alts,
            note: note,
            gid: (s['gid'] ?? '').toString(),
          ));
        }
      }
      if (slotPicks.isEmpty) continue;
      // 다른 슬롯의 밑줄과 문장 안에서 겹치면 이 슬롯은 쓰지 않는다.
      final overlap = slotPicks.any((p) {
        final r = (p.start, p.start + p.span.length);
        return (taken[n] ?? const []).any((x) => r.$1 < x.$2 && x.$1 < r.$2);
      });
      if (overlap) continue;
      for (final p in slotPicks) {
        taken.putIfAbsent(n, () => []).add((p.start, p.start + p.span.length));
      }
      out.addAll(slotPicks);
    }
    out.sort((a, b) => a.si != b.si ? a.si.compareTo(b.si) : a.start.compareTo(b.start));
    return out;
  }

  /// [span](문장 [idx] 위치)과 [wrong]을 낱말 단위로 비교해 실제로 다른 구간만 뽑는다.
  /// 한쪽이 비면(낱말을 더하거나 뺀 경우) 이웃 낱말을 하나 포함시킨다. 못 뽑으면 null.
  static ({int start, String right, String wrong})? _minimalWindow(String sentence, int idx, String span, String wrong) {
    final sTok = sentence.substring(idx, idx + span.length).split(' ');
    final wTok = wrong.trim().split(RegExp(r'\s+'));
    var p = 0;
    while (p < sTok.length && p < wTok.length && sTok[p] == wTok[p]) {
      p++;
    }
    var s = 0;
    while (s < sTok.length - p && s < wTok.length - p && sTok[sTok.length - 1 - s] == wTok[wTok.length - 1 - s]) {
      s++;
    }
    while (sTok.length - p - s <= 0 || wTok.length - p - s <= 0) {
      if (p > 0) {
        p--;
      } else if (s > 0) {
        s--;
      } else {
        break;
      }
    }
    final a = sTok.sublist(p, sTok.length - s);
    final b = wTok.sublist(p, wTok.length - s);
    if (a.isEmpty || b.isEmpty) return null;
    final start = idx + (p == 0 ? 0 : sTok.sublist(0, p).join(' ').length + 1);
    final right = a.join(' ');
    if (start + right.length > sentence.length || sentence.substring(start, start + right.length) != right) return null;
    return (start: start, right: right, wrong: b.join(' '));
  }
  /// 서로 다른 문장에서(또는 한 문장 [perSentence]개까지) [k]개를 고른다. 지문 구간이 너무 넓지 않게 먼저 시도한다.
  static List<_Pick>? _choose(List<_Pick> all, int k, Random rnd, int perSentence, int maxWindow) {
    if (all.length < k) return null;
    for (var attempt = 0; attempt < 30; attempt++) {
      final order = List<_Pick>.from(all)..shuffle(rnd);
      final chosen = <_Pick>[];
      final per = <int, int>{};
      for (final p in order) {
        if ((per[p.si] ?? 0) >= perSentence) continue;
        if (attempt < 20 && chosen.isNotEmpty) {
          final lo = min(p.si, chosen.map((c) => c.si).reduce(min));
          final hi = max(p.si, chosen.map((c) => c.si).reduce(max));
          if (hi - lo + 1 > maxWindow) continue;
        }
        chosen.add(p);
        per[p.si] = (per[p.si] ?? 0) + 1;
        if (chosen.length == k) break;
      }
      if (chosen.length == k) {
        chosen.sort((a, b) => a.si != b.si ? a.si.compareTo(b.si) : a.start.compareTo(b.start));
        return chosen;
      }
    }
    return null;
  }

  // ───────────────────────── 지문(밑줄) 조립 ─────────────────────────

  static Map<String, dynamic> _passage(List<String> sentences, List<_Pick> chosen, List<String> shown, String Function(int) label) {
    final lo = chosen.map((c) => c.si).reduce(min);
    final hi = chosen.map((c) => c.si).reduce(max);
    final spans = <Map<String, dynamic>>[];
    for (var si = lo; si <= hi; si++) {
      if (si > lo) spans.add({'t': '\n', 'u': false});
      final sent = sentences[si];
      var pos = 0;
      for (var i = 0; i < chosen.length; i++) {
        if (chosen[i].si != si) continue;
        final p = chosen[i];
        if (p.start > pos) spans.add({'t': sent.substring(pos, p.start), 'u': false});
        spans.add({'t': shown[i], 'u': true, 'm': '${label(i)} '});
        pos = p.start + p.span.length;
      }
      if (pos < sent.length) spans.add({'t': sent.substring(pos), 'u': false});
    }
    final plain = spans.map((e) => '${e['m'] ?? ''}${e['t']}').join();
    return {
      'passageSpans': spans,
      'displayPassage': plain,
      'windowStart': lo,
      'windowLength': hi - lo + 1,
    };
  }

  static String _key(String mode, List<_Pick> chosen, String extra) =>
      '$mode:${chosen.map((c) => '${c.si}.${c.start}').join(',')}:$extra';

  // ───────────────────────── 일반: (A)(B)(C) 자리별 고르기 ─────────────────────────

  static Map<String, dynamic>? _ab(
    String kind,
    List<String> sentences,
    List<_Pick> picks,
    Random rnd,
    int answerPos,
    Set<String> used,
  ) {
    final chosen = _choose(picks, 3, rnd, 1, 9);
    if (chosen == null) return null;
    final wrongWord = [for (final c in chosen) c.wrongs[rnd.nextInt(c.wrongs.length)]];
    final rightFirst = [for (var i = 0; i < 3; i++) rnd.nextBool()];
    // 보기: 자리마다 맞은 것(1)/틀린 것(0)을 고른 3비트 조합. 정답은 111 하나, 오답 4개는 나머지 7개 중에서.
    final others = [for (var b = 0; b < 7; b++) b]..shuffle(rnd); // 0..6 → 비트 000..110
    // 한 곳만 틀린 조합과 두 곳 틀린 조합을 섞어서 쓴다 (000은 마지막 후보).
    others.sort((a, b) => _bits(b).compareTo(_bits(a)));
    final decoys = <int>[];
    for (final b in others) {
      if (decoys.length == 4) break;
      decoys.add(b);
    }
    final patterns = <int>[...decoys]..shuffle(rnd);
    patterns.insert(answerPos, 7);
    final options = <String>[
      for (final pat in patterns)
        [
          for (var i = 0; i < 3; i++)
            '(${abLabels[i]}) ${(pat >> i) & 1 == 1 ? chosen[i].span : wrongWord[i]}',
        ].join('   '),
    ];
    final key = _key(modeAb, chosen, wrongWord.join('|') + rightFirst.join());
    if (!used.add(key)) return null;
    final shown = [
      for (var i = 0; i < 3; i++)
        rightFirst[i] ? '${chosen[i].span} / ${wrongWord[i]}' : '${wrongWord[i]} / ${chosen[i].span}',
    ];
    final passage = _passage(sentences, chosen, shown, (i) => '(${abLabels[i]})');
    final lines = <String>[
      '정답 ${SentenceDbMarkers.at(answerPos)}: ${[for (var i = 0; i < 3; i++) '(${abLabels[i]}) ${chosen[i].span}'].join(', ')}',
      for (var i = 0; i < 3; i++)
        kind == grammar
            ? '(${abLabels[i]}) "${chosen[i].span}"이(가) 맞다. "${wrongWord[i]}"은(는) 어법상 틀리다.${chosen[i].noteSuffix}'
            : '(${abLabels[i]}) "${chosen[i].span}"이(가) 문맥에 맞다. "${wrongWord[i]}"은(는) 문맥과 반대 뜻이라 어색하다.',
    ];
    return {
      'question': kind == grammar
          ? '다음 글의 (A), (B), (C)의 각 네모 안에서 어법에 맞는 표현을 골라 짝지은 것으로 가장 적절한 것은?'
          : '다음 글의 (A), (B), (C)의 각 네모 안에서 문맥에 맞는 낱말을 골라 짝지은 것으로 가장 적절한 것은?',
      ...passage,
      'options': options,
      'correctIndex': answerPos,
      'numericLabels': true,
      'explanation': lines.join('\n'),
      'mode': modeAb,
      'evidence': [for (final c in chosen) c.si + 1],
      'orderedSentenceIndices': [for (final c in chosen) c.si],
    };
  }

  static int _bits(int b) => (b & 1) + ((b >> 1) & 1) + ((b >> 2) & 1);

  // ───────────────────────── 고난도: 틀린 밑줄 개수 ─────────────────────────

  static Map<String, dynamic>? _count(
    String kind,
    List<String> sentences,
    List<_Pick> picks,
    Random rnd,
    int answerPos,
    Set<String> used,
  ) {
    final kMax = min(maxUnderlines, picks.length);
    if (kMax < minUnderlines) return null;
    final k = minUnderlines + rnd.nextInt(kMax - minUnderlines + 1);
    // 보기 5개는 연속한 개수 lo..lo+4 (0 ≤ lo, lo+4 ≤ k). 정답 개수 w = lo + 위치. 1 ≤ w ≤ k-1.
    int? w;
    var pos = answerPos;
    final rest = [for (var p = 0; p < 5; p++) if (p != answerPos) p]..shuffle(rnd);
    final tryPos = [answerPos, ...rest];
    for (final p in tryPos) {
      final lo = max(1, p);
      final hi = min(k - 1, k - 4 + p);
      if (lo <= hi) {
        w = lo + rnd.nextInt(hi - lo + 1);
        pos = p;
        break;
      }
    }
    if (w == null) return null;
    final first = w - pos;
    final chosen = _choose(picks, k, rnd, kind == vocab ? 2 : 1, 10);
    if (chosen == null) return null;
    final wrongIdx = (List<int>.generate(k, (i) => i)..shuffle(rnd)).take(w).toSet();
    final shown = <String>[];
    final shownWrong = <String>[];
    for (var i = 0; i < k; i++) {
      if (wrongIdx.contains(i)) {
        final t = chosen[i].wrongs[rnd.nextInt(chosen[i].wrongs.length)];
        shown.add(t);
        shownWrong.add(t);
      } else {
        shown.add(_rightShown(chosen[i], rnd));
        shownWrong.add('');
      }
    }
    final key = _key(modeCount, chosen, wrongIdx.toList().join(',') + shown.join('|'));
    if (!used.add(key)) return null;
    final passage = _passage(sentences, chosen, shown, (i) => '(${letters[i]})');
    final range = '(${letters.first})~(${letters[k - 1]})';
    return {
      'question': kind == grammar
          ? '다음 글의 밑줄 친 $range 중, 어법상 틀린 것의 개수는?'
          : '다음 글의 밑줄 친 $range 중, 문맥상 낱말의 쓰임이 적절하지 않은 것의 개수는?',
      ...passage,
      'options': [for (var i = 0; i < 5; i++) '${first + i}개'],
      'correctIndex': pos,
      'numericLabels': true,
      'explanation': _explain(kind, chosen, wrongIdx, shown, headline: '틀린 것은 ${(wrongIdx.toList()..sort()).map((i) => letters[i]).join(', ')} — 모두 $w개.'),
      'mode': modeCount,
      'evidence': [for (final i in wrongIdx) chosen[i].si + 1],
      'orderedSentenceIndices': [for (final c in chosen) c.si],
    };
  }

  // ───────────────────────── 고난도: 틀린 것 조합 고르기 ─────────────────────────

  static Map<String, dynamic>? _combo(
    String kind,
    List<String> sentences,
    List<_Pick> picks,
    Random rnd,
    int answerPos,
    Set<String> used,
  ) {
    final kMax = min(5, picks.length);
    if (kMax < minUnderlines) return null;
    final k = minUnderlines + rnd.nextInt(kMax - minUnderlines + 1);
    final chosen = _choose(picks, k, rnd, kind == vocab ? 2 : 1, 10);
    if (chosen == null) return null;
    final w = 2 + rnd.nextInt(2); // 2 또는 3개
    final wrongIdx = (List<int>.generate(k, (i) => i)..shuffle(rnd)).take(min(w, k - 1)).toSet();
    final answer = (wrongIdx.toList()..sort());
    // 오답 조합: 정답에서 1곳 더하기/빼기/바꾸기, 모두 서로 다르고 정답과도 다르며 비어 있지 않다.
    final cands = <String, List<int>>{};
    void addCand(Set<int> s) {
      if (s.isEmpty) return;
      final l = (s.toList()..sort());
      if (l.join(',') == answer.join(',')) return;
      cands[l.join(',')] = l;
    }
    for (var i = 0; i < k; i++) {
      final s = {...wrongIdx};
      if (!s.remove(i)) s.add(i);
      addCand(s);
    }
    for (final r in wrongIdx) {
      for (var a = 0; a < k; a++) {
        if (wrongIdx.contains(a)) continue;
        addCand({...wrongIdx}..remove(r)..add(a));
      }
    }
    if (cands.length < 4) return null;
    final decoys = cands.values.toList()..shuffle(rnd);
    final opts = <List<int>>[...decoys.take(4)];
    opts.insert(answerPos, answer);
    final texts = [for (final o in opts) o.map((i) => letters[i]).join(', ')];
    if (texts.toSet().length != 5) return null;
    final shown = <String>[
      for (var i = 0; i < k; i++)
        wrongIdx.contains(i) ? chosen[i].wrongs[rnd.nextInt(chosen[i].wrongs.length)] : _rightShown(chosen[i], rnd),
    ];
    final key = _key(modeCombo, chosen, answer.join(',') + shown.join('|'));
    if (!used.add(key)) return null;
    final passage = _passage(sentences, chosen, shown, (i) => '(${letters[i]})');
    final range = '(${letters.first})~(${letters[k - 1]})';
    return {
      'question': kind == grammar
          ? '다음 글의 밑줄 친 $range 중, 어법상 틀린 것을 모두 고른 것은?'
          : '다음 글의 밑줄 친 $range 중, 문맥상 낱말의 쓰임이 적절하지 않은 것을 모두 고른 것은?',
      ...passage,
      'options': texts,
      'correctIndex': answerPos,
      'numericLabels': true,
      'explanation': _explain(kind, chosen, wrongIdx, shown, headline: '틀린 것은 ${answer.map((i) => letters[i]).join(', ')}.'),
      'mode': modeCombo,
      'evidence': [for (final i in wrongIdx) chosen[i].si + 1],
      'orderedSentenceIndices': [for (final c in chosen) c.si],
    };
  }

  static String _rightShown(_Pick p, Random rnd) =>
      p.alts.isNotEmpty && rnd.nextBool() ? p.alts[rnd.nextInt(p.alts.length)] : p.span;

  /// 밑줄마다 맞음/틀림과 이유.
  static String _explain(String kind, List<_Pick> chosen, Set<int> wrongIdx, List<String> shown, {required String headline}) {
    final lines = <String>[headline];
    for (var i = 0; i < chosen.length; i++) {
      final p = chosen[i];
      final l = '(${letters[i]})';
      if (wrongIdx.contains(i)) {
        lines.add(kind == grammar
            ? '$l "${shown[i]}" → 틀림. 맞는 표현은 "${p.span}".${p.noteSuffix}'
            : '$l "${shown[i]}" → 틀림. 문맥상 "${p.span}"의 반대 뜻이라 어색하다. 맞는 낱말은 "${p.span}".');
      } else if (shown[i] == p.span) {
        lines.add(kind == grammar ? '$l "${shown[i]}" → 맞음. 어법에 맞는 표현이다.' : '$l "${shown[i]}" → 맞음. 문맥에 맞는 낱말이다.');
      } else {
        lines.add('$l "${shown[i]}" → 맞음. 원문 "${p.span}"과 뜻이 통하는 유의어라 문맥에 맞다.');
      }
    }
    return lines.join('\n');
  }
}

/// 보기 번호(①~⑤) — 해설에서 정답 번호를 보여 줄 때만 쓴다.
class SentenceDbMarkers {
  SentenceDbMarkers._();
  static const _m = ['①', '②', '③', '④', '⑤'];
  static String at(int i) => i >= 0 && i < _m.length ? _m[i] : '${i + 1}';
}

class _Pick {
  const _Pick({
    required this.si,
    required this.start,
    required this.span,
    required this.wrongs,
    required this.alts,
    required this.note,
    required this.gid,
  });

  final int si;
  final int start;
  final String span;
  final List<String> wrongs;
  final List<String> alts;
  final String note;
  final String gid;

  String get noteSuffix => note.isEmpty ? '' : ' ($note)';
}