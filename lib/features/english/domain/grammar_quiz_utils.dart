import 'dart:convert';
import 'dart:math';

import 'package:morpheusmath/features/english/domain/answer_balancer.dart';

/// 고등 모의고사 스타일 「문법」 — 지문 5문장, 문장마다 ①~⑤ 밑줄, 오류 1개 선택.
class GrammarQuizUtils {
  GrammarQuizUtils._();

  static const maxPassageWindow = 5;
  static const optionCount = 5;
  static const selectSentenceCount = 5;
  static const variantsPerSentence = 2;
  static const targetPoolSize = 10;
  static const minPoolSize = 4;
  static const minWordsPerSentence = 5;

  static const defaultQuestion =
      '다음 글의 밑줄 친 부분 중, 문법상 옳지 않은 것은?';

  static const markers = ['①', '②', '③', '④', '⑤'];

  static int wordCount(String sentence) =>
      sentence.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).length;

  /// 지문 단어 수에 비례한 문법 문항 목표 수.
  /// base = max(1, words~/10)  // 10단어당 1개
  /// extra = 2 * (words~/5)    // 5단어당 2개 추가
  /// count = min(cap, base+extra), cap = min(24, max(4, 2*문장수))
  static int quizCountForPassage(List<String> sentences, {int? wordTotal}) {
    final words = wordTotal ??
        sentences.fold<int>(0, (a, s) => a + wordCount(s));
    // base=max(1,words~/10), extra=2*(words~/5), count=min(cap,base+extra)
    // (dart:math max/min 중첩은 num 추론이 나서 분기으로 계산)
    final base = words < 10 ? 1 : words ~/ 10;
    final extra = 2 * (words ~/ 5);
    var cap = 2 * (sentences.isEmpty ? 1 : sentences.length);
    if (cap < 4) cap = 4;
    if (cap > 24) cap = 24;
    final sum = base + extra;
    return sum < cap ? sum : cap;
  }

  /// 무의미·중복·옵션 붕괴 문항 제거.
  static bool isMeaningfulQuestion(Map<String, dynamic> q) {
    final options = (q['options'] as List?)?.map((e) => e.toString().trim()).toList() ?? const [];
    if (options.length < optionCount) return false;
    final uniq = options.toSet();
    if (uniq.length < 2) return false;
    if (uniq.any((o) => o.isEmpty)) return false;
    final stem = (q['question'] ?? q['prompt'] ?? '').toString().trim();
    if (stem.isEmpty) return false;
    final ci = (q['correctIndex'] as num?)?.toInt();
    if (ci == null || ci < 0 || ci >= options.length) return false;
    return true;
  }

  /// 문장 길이(단어 수) 기준 상위 [count]개 인덱스 (짧은 문장·제목 추정 제외).
  static List<int> selectSentencesByLength(
    List<String> sentences, {
    int count = selectSentenceCount,
  }) {
    final eligible = <(int index, int words)>[
      for (var i = 0; i < sentences.length; i++)
        if (wordCount(sentences[i]) >= minWordsPerSentence) (i, wordCount(sentences[i])),
    ];
    eligible.sort((a, b) => b.$2.compareTo(a.$2));
    final picked = eligible.take(count).map((e) => e.$1).toList()..sort();
    if (picked.length >= count) return picked;

    final all = <(int, int)>[
      for (var i = 0; i < sentences.length; i++) (i, wordCount(sentences[i])),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    final out = <int>{...picked};
    for (final e in all) {
      if (out.length >= count) break;
      out.add(e.$1);
    }
    return out.toList()..sort();
  }

  static List<Map<String, dynamic>> poolFromBank(dynamic bank) {
    if (bank is! Map) return [];
    final raw = bank['pool'] as List? ?? [];
    return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static List<int> selectedIndicesFromBank(dynamic bank, List<String> sentences) {
    if (bank is Map && bank['selectedIndices'] is List) {
      return (bank['selectedIndices'] as List)
          .map((e) => (e as num).toInt())
          .where((i) => i >= 0 && i < sentences.length)
          .toList();
    }
    final fromPool = poolFromBank(bank)
        .map((p) => (p['sentenceIndex'] as num?)?.toInt() ?? -1)
        .where((i) => i >= 0)
        .toSet()
        .toList()
      ..sort();
    if (fromPool.isNotEmpty) return fromPool;
    return selectSentencesByLength(sentences);
  }

  static List<Map<String, dynamic>> questionsFromBank(dynamic bank) {
    if (bank is List) {
      return bank
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (bank is! Map) return [];
    final cached = bank['questions'] as List?;
    if (cached != null && cached.isNotEmpty) {
      return cached.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return [];
  }

  static bool hasBankData(dynamic bank, List<String> sentences) {
    if (bank == null) return false;
    if (bank is List) return bank.isNotEmpty;
    if (questionsFromBank(bank).isNotEmpty) return true;
    return poolFromBank(bank).length >= minPoolSize;
  }

  static List<Map<String, dynamic>> parsePoolItems(String raw) {
    try {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start == -1 || end == -1) return [];
      var jsonStr = raw.substring(start, end + 1);
      jsonStr = jsonStr.replaceAll('```json', '').replaceAll('```', '').trim();
      final decoded = jsonDecode(jsonStr);
      if (decoded is! Map) return [];

      final list = decoded['items'] as List? ??
          decoded['pool'] as List? ??
          decoded['transformations'] as List? ??
          [];
      return list.whereType<Map>().map(_normalizePoolItem).whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  static Map<String, dynamic>? _normalizePoolItem(Map raw) {
    var idx = (raw['sentenceIndex'] as num?)?.toInt() ??
        (raw['sentence_index'] as num?)?.toInt() ??
        -1;
    if (idx >= 1) idx -= 1;
    final wrong = (raw['wrongSentence'] ??
            raw['wrong_sentence'] ??
            raw['bad_sentence'] ??
            raw['problem_sentence'] ??
            '')
        .toString()
        .trim();
    if (idx < 0 || wrong.isEmpty) return null;

    final original = (raw['originalSentence'] ?? raw['original'] ?? '').toString().trim();
    var correctPhrase = (raw['correctPhrase'] ??
            raw['correct_phrase'] ??
            raw['underlinePhrase'] ??
            '')
        .toString()
        .trim();
    var errorPhrase = (raw['errorPhrase'] ??
            raw['error_phrase'] ??
            raw['wrongPhrase'] ??
            '')
        .toString()
        .trim();

    if (correctPhrase.isEmpty || errorPhrase.isEmpty) {
      final diff = diffPhrases(
        original.isNotEmpty ? original : wrong,
        wrong,
      );
      if (diff != null) {
        correctPhrase = correctPhrase.isEmpty ? diff.$1 : correctPhrase;
        errorPhrase = errorPhrase.isEmpty ? diff.$2 : errorPhrase;
      }
    }

    return {
      'sentenceIndex': idx,
      'wrongSentence': wrong,
      if (correctPhrase.isNotEmpty) 'correctPhrase': correctPhrase,
      if (errorPhrase.isNotEmpty) 'errorPhrase': errorPhrase,
      'explanation': (raw['explanation'] ?? '').toString().trim(),
      if (raw['variantIndex'] != null) 'variantIndex': (raw['variantIndex'] as num).toInt(),
    };
  }

  static void mergePoolItems(
    List<Map<String, dynamic>> target,
    Iterable<Map<String, dynamic>> incoming,
  ) {
    final seenWrong = <String>{
      for (final p in target) (p['wrongSentence'] ?? '').toString().trim(),
    };
    final countByIndex = <int, int>{
      for (final p in target) p['sentenceIndex'] as int: 0,
    };
    for (final p in target) {
      final idx = p['sentenceIndex'] as int? ?? -1;
      if (idx >= 0) countByIndex[idx] = (countByIndex[idx] ?? 0) + 1;
    }

    for (final item in incoming) {
      final idx = item['sentenceIndex'] as int? ?? -1;
      final wrong = (item['wrongSentence'] ?? '').toString().trim();
      if (idx < 0 || wrong.isEmpty || seenWrong.contains(wrong)) continue;
      if ((countByIndex[idx] ?? 0) >= variantsPerSentence) continue;

      seenWrong.add(wrong);
      countByIndex[idx] = (countByIndex[idx] ?? 0) + 1;
      target.add(Map<String, dynamic>.from(item));
    }
  }

  static int poolCoverageCount(List<int> selected, List<Map<String, dynamic>> pool) {
    var ok = 0;
    for (final idx in selected) {
      final n = pool.where((p) => p['sentenceIndex'] == idx).length;
      if (n >= variantsPerSentence) ok++;
    }
    return ok;
  }

  static List<(int index, int need)> missingPoolSlots(
    List<int> selected,
    List<Map<String, dynamic>> pool,
  ) {
    final missing = <(int, int)>[];
    for (final idx in selected) {
      final have = pool.where((p) => p['sentenceIndex'] == idx).length;
      final need = variantsPerSentence - have;
      if (need > 0) missing.add((idx, need));
    }
    return missing;
  }

  /// 원문·오류문 비교로 밑줄 대상 어구 추출.
  static (String correct, String error)? diffPhrases(String original, String wrong) {
    if (original.isEmpty || wrong.isEmpty) return null;

    final oWords = original.split(RegExp(r'\s+'));
    final wWords = wrong.split(RegExp(r'\s+'));
    if (oWords.isEmpty || wWords.isEmpty) return null;

    var start = 0;
    while (start < oWords.length &&
        start < wWords.length &&
        _normToken(oWords[start]) == _normToken(wWords[start])) {
      start++;
    }

    var oEnd = oWords.length;
    var wEnd = wWords.length;
    while (oEnd > start &&
        wEnd > start &&
        _normToken(oWords[oEnd - 1]) == _normToken(wWords[wEnd - 1])) {
      oEnd--;
      wEnd--;
    }

    if (start >= oEnd && start >= wEnd) return null;

    final correct = oWords.sublist(start, oEnd).join(' ').trim();
    final error = wWords.sublist(start, wEnd).join(' ').trim();
    if (correct.isEmpty || error.isEmpty) return null;
    return (correct, error);
  }

  static String _normToken(String w) =>
      w.replaceAll(RegExp(r'[^\w]'), '').toLowerCase();

  static String correctPhraseForSentence(
    int sentenceIndex,
    String sentence,
    List<Map<String, dynamic>> pool,
  ) {
    for (final item in pool) {
      if (item['sentenceIndex'] != sentenceIndex) continue;
      final phrase = (item['correctPhrase'] ?? '').toString().trim();
      if (phrase.isNotEmpty && sentence.toLowerCase().contains(phrase.toLowerCase())) {
        return phrase;
      }
      final wrong = (item['wrongSentence'] ?? '').toString().trim();
      final diff = diffPhrases(sentence, wrong);
      if (diff != null && diff.$1.isNotEmpty) return diff.$1;
    }
    return _fallbackCheckPhrase(sentence);
  }

  static String _fallbackCheckPhrase(String sentence) {
    final words = sentence.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).toList();
    const stop = {'a', 'an', 'the', 'is', 'are', 'was', 'were', 'be', 'been', 'to', 'of', 'in', 'on', 'at', 'it', 'they', 'we', 'he', 'she'};
    String? best;
    var bestLen = 0;
    for (final w in words) {
      final core = w.replaceAll(RegExp(r'[^\w]'), '');
      if (core.length < 4 || stop.contains(core.toLowerCase())) continue;
      if (core.length > bestLen) {
        bestLen = core.length;
        best = w;
      }
    }
    return best ?? (words.isNotEmpty ? words[words.length ~/ 2] : sentence);
  }

  static String _normSentence(String s) =>
      s.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();

  /// 구두점·공백 차이를 무시하고 [needle]이 [hay]에 들어 있는지 확인.
  static bool _looseContains(String hay, String needle) {
    String n(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final h = n(hay);
    final nd = n(needle);
    return nd.isNotEmpty && h.contains(nd);
  }

  /// 저장된 문항의 원문 문장이 현재 지문과 같은지 확인한다.
  /// (지문을 고친 뒤 예전 문항이 그대로 출력되는 것을 막는다. 정보가 없는 옛 문항은 통과)
  static bool matchesCurrentSentences(Map<String, dynamic> q, List<String> sentences) {
    final idx = (q['trapSentenceIndex'] as num?)?.toInt();
    final original = (q['originalSentence'] ?? '').toString().trim();
    if (idx == null || original.isEmpty) return true;
    if (idx < 0 || idx >= sentences.length) return false;
    if (_normSentence(sentences[idx]) != _normSentence(original)) return false;
    final ordered = q['orderedSentenceIndices'];
    if (ordered is List) {
      for (final e in ordered) {
        final i = (e as num?)?.toInt() ?? -1;
        if (i < 0 || i >= sentences.length) return false;
      }
    }
    return true;
  }

  static List<Map<String, dynamic>> buildQuestions(
    List<String> sentences,
    dynamic bank, {
    int? maxCount,
    Random? random,
  }) {
    final limit = maxCount ?? quizCountForPassage(sentences);
    final cached = questionsFromBank(bank);
    final freshCached = cached
        .where((q) => isMarkedPassageQuestion(q) && matchesCurrentSentences(q, sentences))
        .toList();
    if (freshCached.isNotEmpty) return freshCached.take(limit).toList();

    final pool = poolFromBank(bank);
    if (pool.isEmpty) return [];

    final rnd = random ?? Random();
    // 정답 위치는 앱이 순열로 균형 있게 정한다 (AI·랜덤에 맡기지 않음).
    final wantedPos = AnswerBalancer.positions(limit, slots: optionCount, seed: rnd.nextInt(1 << 30));
    // 원문 오타 의심 문장(문장 DB의 suspicious)은 밑줄 창에도 넣지 않는다.
    final skipIdx = <int>{
      if (bank is Map)
        for (final e in (bank['skipSentences'] as List? ?? const []))
          if (e is num) e.toInt(),
    };
    final questions = <Map<String, dynamic>>[];
    final usedTraps = <String>{};
    final shuffledPool = List<Map<String, dynamic>>.from(pool)..shuffle(rnd);

    // 정답 위치(wantedPos)를 만들 수 있고 아직 안 쓴 문장의 항목부터 차례로 고른다.
    final orderedPool = <Map<String, dynamic>>[];
    final remaining = List<Map<String, dynamic>>.from(shuffledPool);
    final usedSentences = <int>{};
    for (var q = 0; q < limit && remaining.isNotEmpty; q++) {
      final w = wantedPos[q];
      bool feasible(Map<String, dynamic> it) {
        final ti = (it['sentenceIndex'] as num?)?.toInt() ?? -1;
        final s = ti - w;
        return ti >= 0 && s >= 0 && s + optionCount <= sentences.length;
      }
      bool fresh(Map<String, dynamic> it) =>
          !usedSentences.contains((it['sentenceIndex'] as num?)?.toInt() ?? -1);
      var idx = remaining.indexWhere((it) => feasible(it) && fresh(it));
      if (idx < 0) idx = remaining.indexWhere(feasible);
      if (idx < 0) idx = remaining.indexWhere(fresh);
      if (idx < 0) idx = 0;
      final picked = remaining.removeAt(idx);
      usedSentences.add((picked['sentenceIndex'] as num?)?.toInt() ?? -1);
      orderedPool.add(picked);
    }
    orderedPool.addAll(remaining);

    for (final item in orderedPool) {
      if (questions.length >= limit) break;

      final trapIndex = item['sentenceIndex'] as int? ?? -1;
      final wrongSentence = (item['wrongSentence'] ?? '').toString().trim();
      final explanation = (item['explanation'] ?? '').toString().trim();
      if (trapIndex < 0 || trapIndex >= sentences.length || wrongSentence.isEmpty) continue;

      final originalSentence = sentences[trapIndex];
      // AI가 원문을 그대로 돌려준 항목(변형 없음, 원문 오타를 "오류"로 취급)은 건너뛴다.
      if (_normSentence(wrongSentence) == _normSentence(originalSentence)) continue;
      var errorPhrase = (item['errorPhrase'] ?? '').toString().trim();
      var correctPhraseTrap = (item['correctPhrase'] ?? '').toString().trim();
      final diff = diffPhrases(originalSentence, wrongSentence);
      if (errorPhrase.isEmpty && diff != null) errorPhrase = diff.$2;
      if (correctPhraseTrap.isEmpty && diff != null) correctPhraseTrap = diff.$1;
      if (errorPhrase.isEmpty || correctPhraseTrap.isEmpty) continue;
      if (!wrongSentence.toLowerCase().contains(errorPhrase.toLowerCase())) continue;
      // 현재 원문과 맞지 않는 옛 풀 항목은 건너뛴다.
      if (!_looseContains(originalSentence, correctPhraseTrap)) continue;
      if ((wordCount(wrongSentence) - wordCount(originalSentence)).abs() > 4) continue;

      final trapKey = '$trapIndex::$wrongSentence';
      if (usedTraps.contains(trapKey)) continue;

      final minStart = max(0, trapIndex - optionCount + 1);
      final maxStart = min(trapIndex, sentences.length - optionCount);
      if (maxStart < minStart) continue;

      if (skipIdx.contains(trapIndex)) continue;
      final allStarts = <int>[
        for (var s = minStart; s <= maxStart; s++)
          if (![for (var k = 0; k < optionCount; k++) s + k].any(skipIdx.contains)) s,
      ]..shuffle(rnd);
      final wanted = wantedPos[questions.length < wantedPos.length ? questions.length : 0];
      final windowStarts = <int>[
        ...allStarts.where((s) => trapIndex - s == wanted),
        ...allStarts.where((s) => trapIndex - s != wanted),
      ];

      var built = false;
      for (final windowStart in windowStarts) {
        final trapPos = trapIndex - windowStart;
        final picked = [for (var i = 0; i < optionCount; i++) windowStart + i];
        final slots = <GrammarUnderlineSlot>[];

        for (var m = 0; m < optionCount; m++) {
          final si = picked[m];
          if (m == trapPos) {
            slots.add(GrammarUnderlineSlot(
              sentenceIndex: si,
              markerIndex: m,
              variantSentence: wrongSentence,
              underlinePhrase: errorPhrase,
              isTrap: true,
            ));
          } else {
            final phrase = correctPhraseForSentence(si, sentences[si], pool);
            if (!sentences[si].toLowerCase().contains(phrase.toLowerCase())) {
              slots.clear();
              break;
            }
            slots.add(GrammarUnderlineSlot(
              sentenceIndex: si,
              markerIndex: m,
              variantSentence: sentences[si],
              underlinePhrase: phrase,
              isTrap: false,
            ));
          }
        }

        if (slots.length < optionCount) continue;

        final spans = buildPassageSpans(
          sentences: sentences,
          windowStart: windowStart,
          windowLength: optionCount,
          slots: slots,
        );

        usedTraps.add(trapKey);
        questions.add({
          'question': defaultQuestion,
          'displayPassage': spansToPlainText(spans),
          'passageSpans': spans,
          'options': List<String>.from(markers),
          'correctIndex': trapPos,
          'explanation': explanation.isNotEmpty
              ? explanation
              : '밑줄 ${markers[trapPos]} "$errorPhrase"(올바른 표현: $correctPhraseTrap)에 '
                  '문법 오류가 있습니다. 나머지 ${markers.where((m) => m != markers[trapPos]).join(", ")}은 '
                  '문법적으로 올바르게 사용되었습니다.',
          'trapSentenceIndex': trapIndex,
          'windowStart': windowStart,
          'windowLength': optionCount,
          'wrongSentence': wrongSentence,
          'originalSentence': originalSentence,
          'errorPhrase': errorPhrase,
          'correctPhrase': correctPhraseTrap,
          'orderedSentenceIndices': picked,
        });
        built = true;
        break;
      }
      if (!built) continue;
    }

    final filtered = questions.where(isMeaningfulQuestion).toList();
    return filtered.take(limit).toList();
  }

  static List<Map<String, dynamic>> buildPassageSpans({
    required List<String> sentences,
    required int windowStart,
    required int windowLength,
    required List<GrammarUnderlineSlot> slots,
  }) {
    final spans = <Map<String, dynamic>>[];
    final slotBySentence = {for (final s in slots) s.sentenceIndex: s};
    final windowEnd = min(windowStart + windowLength, sentences.length);

    for (var si = windowStart; si < windowEnd; si++) {
      if (si > windowStart) spans.add({'t': '\n', 'u': false});

      final slot = slotBySentence[si];
      final text = slot?.variantSentence ?? sentences[si];

      if (slot != null && slot.underlinePhrase.isNotEmpty) {
        _appendWithUnderline(spans, text, slot.underlinePhrase, slot.markerIndex);
      } else {
        spans.add({'t': text, 'u': false});
      }
    }
    return spans;
  }

  static void _appendWithUnderline(
    List<Map<String, dynamic>> spans,
    String sentence,
    String underlinePhrase,
    int markerIndex,
  ) {
    final lower = sentence.toLowerCase();
    final target = underlinePhrase.toLowerCase();
    final idx = lower.indexOf(target);
    if (idx < 0) {
      spans.add({'t': sentence, 'u': false});
      return;
    }
    if (idx > 0) spans.add({'t': sentence.substring(0, idx), 'u': false});
    spans.add({
      't': sentence.substring(idx, idx + underlinePhrase.length),
      'u': true,
      'm': markers[markerIndex],
    });
    if (idx + underlinePhrase.length < sentence.length) {
      spans.add({'t': sentence.substring(idx + underlinePhrase.length), 'u': false});
    }
  }

  static String spansToPlainText(List<Map<String, dynamic>> spans) {
    final buf = StringBuffer();
    for (final s in spans) {
      final m = s['m'] as String?;
      if (m != null) buf.write(m);
      buf.write(s['t']);
    }
    return buf.toString();
  }

  static List<Map<String, dynamic>> generateCompositeMaps(
    List<String> sentences,
    dynamic bank, {
    int? maxCount,
    Random? random,
  }) {
    final qs = buildQuestions(sentences, bank, maxCount: maxCount, random: random);
    return [
      for (final q in qs)
        {
          ...q,
          '_compositeType': 'grammar',
          '_typeLabel': '문법 오류 찾기',
        },
    ];
  }

  /// 신형: 지문 5문장 + ①~⑤ 밑줄 + 보기 ①~⑤.
  static bool isMarkedPassageQuestion(Map<String, dynamic> q) {
    final opts = q['options'] as List?;
    final spans = q['passageSpans'] as List?;
    if (opts == null || opts.length != 5) return false;
    if (spans == null || spans.isEmpty) return false;
    return opts.every((o) => RegExp(r'^[①②③④⑤]$').hasMatch(o.toString().trim()));
  }

  /// 구형 (a)[...] 형식: 지문에 (a)~(e), 보기는 1~5번만.
  static bool isLegacyMarkedQuestion(Map<String, dynamic> q) {
    if (isMarkedPassageQuestion(q)) return false;
    final opts = q['options'] as List?;
    if (opts == null || opts.length != 5) return false;
    return opts.every((o) => RegExp(r'^[1-5]$').hasMatch(o.toString().trim()));
  }
}

class GrammarUnderlineSlot {
  const GrammarUnderlineSlot({
    required this.sentenceIndex,
    required this.markerIndex,
    required this.variantSentence,
    required this.underlinePhrase,
    required this.isTrap,
  });

  final int sentenceIndex;
  final int markerIndex;
  final String variantSentence;
  final String underlinePhrase;
  final bool isTrap;
}