import 'dart:convert';
import 'dart:math';

import 'package:morpheusmath/features/english/domain/answer_balancer.dart';
import 'package:morpheusmath/features/english/domain/vocab_underline_n_builder.dart';

/// 고등 모의고사 스타일 「어휘 변형」 문제 생성·DB·종합 출제 유틸.
///
/// 문장당: 핵심 어휘 + 유의어 1~2개 + 반의어 1개 (AI DB)
/// 출제: 지문 순서대로 5개 밑줄 — 4개는 원문/유의어(적절), 1개는 반의어(부적절·정답)
class VocabTransformQuizUtils {
  VocabTransformQuizUtils._();

  static const maxPassageWindow = 8;
  static const underlineCount = 5;

  /// 문장당 반의어 교체 가능 슬롯이 2~3개 있으므로 기본은 문장별 방식이다.
  /// 5문장 창을 만들 수 없는 아주 짧은 지문(이 문장 수 미만)에서만 「밑줄 N개」 형식으로 보충한다.
  static const perSentenceMinSentences = underlineCount;
  static const defaultQuizCount = 5;
  static const minWordsPerSentence = 6; // 5개 이하(제목 추정) 제외

  static const markers = ['①', '②', '③', '④', '⑤'];

  static const defaultQuestion =
      '다음 글의 밑줄 친 부분 중, 문맥상 낱말의 쓰임이 적절하지 않은 것은?';

  static int wordCount(String sentence) =>
      sentence.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).length;

  /// 지문 단어 수 비례 어휘 문항 수 (문법과 동일 공식).
  /// base=max(1,words~/10), extra=2*(words~/5), count=min(cap,base+extra)
  static int quizCountForPassage(List<String> sentences, {int? wordTotal}) {
    final words = wordTotal ??
        sentences.fold<int>(0, (a, s) => a + wordCount(s));
    final base = words < 1 ? 1 : (words ~/ 10 < 1 ? 1 : words ~/ 10);
    final extra = 2 * (words ~/ 5);
    final cap = sentences.isEmpty ? 8 : (2 * sentences.length > 24 ? 24 : (2 * sentences.length < 4 ? 4 : 2 * sentences.length));
    final sum = base + extra;
    return sum < cap ? sum : cap;
  }

  static bool isMeaningfulQuestion(Map<String, dynamic> q) {
    final options = (q['options'] as List?)?.map((e) => e.toString().trim()).toList() ?? const [];
    if (options.length < 2) return false;
    if (options.toSet().length < 2) return false;
    if (options.any((o) => o.isEmpty)) return false;
    final stem = (q['question'] ?? q['prompt'] ?? '').toString().trim();
    if (stem.isEmpty) return false;
    final ci = (q['correctIndex'] as num?)?.toInt();
    if (ci == null || ci < 0 || ci >= options.length) return false;
    return true;
  }

  static bool isEligibleSentence(String sentence) =>
      wordCount(sentence) >= minWordsPerSentence;

  static List<int> eligibleIndices(List<String> sentences) {
    return [
      for (var i = 0; i < sentences.length; i++)
        if (isEligibleSentence(sentences[i])) i,
    ];
  }

  static List<Map<String, dynamic>> sentenceVariantsFromBank(dynamic bank) {
    if (bank is! Map) return [];
    final raw = bank['sentenceVariants'] as List? ?? [];
    return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static List<Map<String, dynamic>> questionsFromBank(dynamic bank) {
    if (bank is! Map) return [];
    final cached = bank['questions'] as List?;
    if (cached != null && cached.isNotEmpty) {
      return cached.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return [];
  }

  static bool hasBankData(dynamic bank, List<String> sentences) {
    if (bank is! Map) return false;
    if (questionsFromBank(bank).isNotEmpty) return true;
    final variants = sentenceVariantsFromBank(bank);
    return variants.any((s) {
      final idx = (s['sentenceIndex'] as int?) ?? -1;
      if (idx < 0 || idx >= sentences.length) return false;
      return _hasRequiredVariants(s, passageSentence: sentences[idx]);
    });
  }

  static List<Map<String, dynamic>> parseSentenceVariants(String raw) {
    try {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start == -1 || end == -1) return [];
      var jsonStr = raw.substring(start, end + 1);
      jsonStr = jsonStr.replaceAll('```json', '').replaceAll('```', '').trim();
      final decoded = jsonDecode(jsonStr);
      if (decoded is! Map) return [];

      final list = decoded['sentences'] as List? ?? decoded['sentenceVariants'] as List? ?? [];
      return list.whereType<Map>().map((e) {
        final idx = (e['sentenceIndex'] as num?)?.toInt() ?? -1;
        final original = (e['original'] ?? '').toString();
        final targetWord = (e['targetWord'] ?? '').toString();
        final entry = {
          'sentenceIndex': idx,
          'original': original,
          if (targetWord.isNotEmpty) 'targetWord': targetWord,
          'variants': (e['variants'] as List? ?? []).whereType<Map>().toList(),
        };
        final passageSentence = original.isNotEmpty ? original : '';
        entry['variants'] = _sanitizeVariants(
          entry,
          passageSentence,
        ).where((v) => (v['sentence'] as String).isNotEmpty).toList();
        return entry;
      }).where((s) => _hasRequiredVariants(s, passageSentence: (s['original'] ?? '').toString())).toList();
    } catch (_) {
      return [];
    }
  }

  static void mergeSentenceVariants(
    List<Map<String, dynamic>> target,
    Iterable<Map<String, dynamic>> incoming,
  ) {
    final byIndex = <int, Map<String, dynamic>>{
      for (final s in target) (s['sentenceIndex'] as int? ?? -1): s,
    };

    for (final item in incoming) {
      final idx = item['sentenceIndex'] as int? ?? -1;
      if (idx < 0) continue;
      final variants = (item['variants'] as List? ?? [])
          .whereType<Map>()
          .map((v) => Map<String, dynamic>.from(v))
          .toList();
      final passageSentence = (item['original'] ?? '').toString();
      final sanitized = _sanitizeVariants({...item, 'variants': variants}, passageSentence);
      if (!_hasRequiredVariants({...item, 'variants': sanitized}, passageSentence: passageSentence)) {
        continue;
      }

      if (byIndex.containsKey(idx)) {
        final existing = byIndex[idx]!;
        final seen = <String>{
          for (final v in (existing['variants'] as List? ?? []))
            _variantKey(v as Map),
        };
        final merged = [...(existing['variants'] as List? ?? []).whereType<Map>()];
        for (final v in sanitized) {
          final key = _variantKey(v);
          if (key.isEmpty || seen.contains(key)) continue;
          seen.add(key);
          merged.add(v);
        }
        existing['variants'] = merged;
        if ((existing['original'] ?? '').toString().isEmpty) {
          existing['original'] = item['original'];
        }
        final tw = (item['targetWord'] ?? '').toString();
        if (tw.isNotEmpty) existing['targetWord'] = tw;
      } else {
        final entry = Map<String, dynamic>.from(item);
        entry['variants'] = sanitized;
        byIndex[idx] = entry;
        target.add(entry);
      }
    }
  }

  static List<int> missingVariantIndices(
    List<String> sentences,
    List<Map<String, dynamic>> variants,
  ) {
    final eligible = eligibleIndices(sentences).toSet();
    final covered = <int>{
      for (final s in variants)
        if (_hasRequiredVariants(s, passageSentence: (s['original'] ?? '').toString()))
          (s['sentenceIndex'] as int? ?? -1),
    };
    return eligible.where((i) => !covered.contains(i)).toList();
  }

  static List<Map<String, dynamic>> buildQuestions(
    List<String> sentences,
    dynamic bank, {
    int? maxCount,
    Random? random,
  }) {
    final limit = maxCount ?? quizCountForPassage(sentences);
    final variantMaps = sentenceVariantsFromBank(bank);
    if (variantMaps.isEmpty) return [];

    // 같은 문장에 슬롯이 여러 개일 수 있다(문장당 2~3개). 문항마다 다른 슬롯을 돌려 쓴다.
    final variantByIndex = <int, List<Map<String, dynamic>>>{};
    for (final s in variantMaps) {
      final idx = s['sentenceIndex'] as int? ?? -1;
      if (idx < 0 || idx >= sentences.length) continue;

      final passageSentence = sentences[idx];
      final normalized = Map<String, dynamic>.from(s);
      normalized['original'] = (s['original'] ?? passageSentence).toString().trim().isNotEmpty
          ? (s['original'] ?? passageSentence).toString()
          : passageSentence;
      normalized['variants'] = _sanitizeVariants(normalized, passageSentence);

      if (_hasRequiredVariants(normalized, passageSentence: passageSentence)) {
        (variantByIndex[idx] ??= []).add(normalized);
      }
    }

    final rnd = random ?? Random();
    // 짧은 지문: 한 지문에서 단어 5개에 밑줄(「밑줄 N개」). 긴 지문은 문장당 1개 방식을 유지한다.
    if (bank is Map && bank['slots'] is List && sentences.length < perSentenceMinSentences) {
      final n = VocabUnderlineNBuilder.build(
        sentences,
        (bank['slots'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList(),
        count: limit < 4 ? limit : 4,
        seed: rnd.nextInt(1 << 30),
      );
      if (n.isNotEmpty) return n;
    }
    final wantedPos = AnswerBalancer.positions(limit, slots: underlineCount, seed: rnd.nextInt(1 << 30));
    final questions = <Map<String, dynamic>>[];
    final usedWindows = <String>{};

    for (var start = 0; start < sentences.length && questions.length < limit; start++) {
      final windowLen = min(maxPassageWindow, sentences.length - start);
      if (windowLen < underlineCount) continue;

      // 지문 순서(위→아래)대로 eligible 문장을 수집
      final windowEligible = <int>[
        for (var i = start; i < start + windowLen; i++)
          if (variantByIndex.containsKey(i) && isEligibleSentence(sentences[i])) i,
      ];

      if (windowEligible.length < underlineCount) continue;

      final windowKey = '$start-${windowEligible.take(underlineCount).join(",")}';
      if (usedWindows.contains(windowKey)) continue;
      usedWindows.add(windowKey);

      // 앞에서부터 5문장 — ①②③④⑤가 지문 등장 순서와 일치
      final picked = windowEligible.take(underlineCount).toList();
      final round = questions.length;
      final chosen = <int, Map<String, dynamic>>{
        for (final si in picked)
          si: variantByIndex[si]![round % variantByIndex[si]!.length],
      };

      // 반의어가 실제로 존재하는 위치만 정답(함정) 후보로 사용
      final trapCandidates = <int>[
        for (var m = 0; m < underlineCount; m++)
          if (_hasValidAntonym(
            chosen[picked[m]]!,
            _targetWord(
              chosen[picked[m]]!,
              (chosen[picked[m]]!['variants'] as List).whereType<Map>().toList(),
            ),
          ))
            m,
      ];
      if (trapCandidates.isEmpty) continue;

      final wanted = wantedPos[questions.length < wantedPos.length ? questions.length : 0];
      final trapPos = trapCandidates.contains(wanted)
          ? wanted
          : trapCandidates[rnd.nextInt(trapCandidates.length)];
      final slots = <VocabUnderlineSlot>[];

      for (var m = 0; m < underlineCount; m++) {
        final si = picked[m];
        final data = chosen[si]!;
        final slot = _buildSlot(
          sentenceIndex: si,
          markerIndex: m,
          passageSentence: sentences[si],
          entry: data,
          useAntonym: m == trapPos,
          rnd: rnd,
        );
        if (slot == null) break;
        slots.add(slot);
      }

      if (slots.length < underlineCount) continue;

      final spans = buildPassageSpans(
        sentences: sentences,
        windowStart: start,
        windowLength: windowLen,
        slots: slots,
      );

      final trap = slots[trapPos];
      questions.add({
        'question': defaultQuestion,
        'displayPassage': spansToPlainText(spans),
        'passageSpans': spans,
        'options': List<String>.from(markers),
        'correctIndex': trapPos,
        'explanation':
            '밑줄 ${markers[trapPos]} "${trap.replacementWord}"(원문: ${trap.originalWord})는 '
            '문맥상 적절하지 않습니다. 나머지 ${markers.where((m) => m != markers[trapPos]).join(", ")}은 '
            '원문 또는 유의어로 문맥에 맞게 사용되었습니다.',
        'windowStart': start,
        'windowLength': windowLen,
        'orderedSentenceIndices': picked,
      });
    }

    final filtered = questions.where(isMeaningfulQuestion).toList();
    if (filtered.isEmpty && bank is Map && bank['slots'] is List) {
      // 문장별 창을 만들 수 없을 때(문장 수 부족·적격 문장 부족) 「밑줄 N개」로 보충.
      return VocabUnderlineNBuilder.build(
        sentences,
        (bank['slots'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList(),
        count: limit < 4 ? limit : 4,
        seed: rnd.nextInt(1 << 30),
      );
    }
    return filtered.take(limit).toList();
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
          '_compositeType': 'vocab_transform',
          '_typeLabel': '어휘 변형 찾기',
        },
    ];
  }

  /// 외부 모듈(서술형 등)에서 동일한 분류·정규화 기준을 쓰기 위한 공개 API.
  static Map<String, dynamic> sanitizeSentenceEntry(
    Map<String, dynamic> entry,
    String passageSentence,
  ) {
    final normalized = Map<String, dynamic>.from(entry);
    final passage = passageSentence.trim().isNotEmpty
        ? passageSentence
        : (entry['original'] ?? '').toString();
    normalized['variants'] = _sanitizeVariants(normalized, passage);
    return normalized;
  }

  static String targetWordForEntry(Map<String, dynamic> entry) => _targetWord(
        entry,
        (entry['variants'] as List? ?? []).whereType<Map>().toList(),
      );

  static bool isAntonymVariant(Map v, String originalWord) =>
      _isAntonymVariant(v, originalWord);

  static bool isAppropriateVariant(Map v, String originalWord) =>
      _isAppropriateVariant(v, originalWord);

  /// 교체어·원어 비교용 (구두점 제거, 소문자).
  static String _normalizeWord(String word) =>
      word.replaceAll(RegExp(r'[^\w]'), '').toLowerCase();

  static bool _wordsEqual(String a, String b) {
    final na = _normalizeWord(a);
    final nb = _normalizeWord(b);
    return na.isNotEmpty && na == nb;
  }

  static String _targetWord(Map<String, dynamic> entry, List<Map> variants) {
    final tw = (entry['targetWord'] ?? '').toString().trim();
    if (tw.isNotEmpty) return tw;
    for (final v in variants) {
      final ow = v['originalWord']?.toString().trim() ?? '';
      if (ow.isNotEmpty) return ow;
    }
    return '';
  }

  static Map<String, dynamic> _sanitizeVariant(
    Map raw,
    String targetWord,
    String passageSentence,
  ) {
    final v = Map<String, dynamic>.from(raw);
    final ow = (v['originalWord'] ?? targetWord).toString().trim();
    var rw = (v['replacementWord'] ?? '').toString().trim();
    final type = (v['replacementType'] ?? 'synonym').toString().toLowerCase();
    final explicitAppropriate = v['contextuallyAppropriate'] == true || v['contextOk'] == true;
    final explicitInappropriate = v['contextuallyAppropriate'] == false;

    // 원문 핵심어와 동일한 교체어 → 항상 적절(원문 유지). 반의어로 오분류되는 버그 방지.
    if (_wordsEqual(rw, ow) || _wordsEqual(rw, targetWord)) {
      v['originalWord'] = ow.isNotEmpty ? ow : targetWord;
      v['replacementWord'] = v['originalWord'];
      v['replacementType'] = 'original';
      v['contextuallyAppropriate'] = true;
      v['sentence'] = passageSentence;
      return v;
    }

    v['originalWord'] = ow.isNotEmpty ? ow : targetWord;
    v['replacementWord'] = rw;

    if (type == 'antonym' || explicitInappropriate) {
      v['replacementType'] = 'antonym';
      v['contextuallyAppropriate'] = false;
    } else if (explicitAppropriate || type == 'synonym') {
      v['replacementType'] = 'synonym';
      v['contextuallyAppropriate'] = true;
    } else {
      // 플래그 누락 시 유의어로 간주 (null을 반의어로 처리하던 기존 버그 수정)
      v['replacementType'] = 'synonym';
      v['contextuallyAppropriate'] = true;
    }

    if ((v['sentence'] ?? '').toString().trim().isEmpty) {
      v['sentence'] = passageSentence;
    }
    return v;
  }

  static List<Map<String, dynamic>> _sanitizeVariants(
    Map<String, dynamic> entry,
    String passageSentence,
  ) {
    final targetWord = _targetWord(entry, (entry['variants'] as List? ?? []).whereType<Map>().toList());
    return [
      for (final raw in (entry['variants'] as List? ?? []).whereType<Map>())
        _sanitizeVariant(raw, targetWord, passageSentence),
    ];
  }

  static bool _hasRequiredVariants(
    Map<String, dynamic> entry, {
    String? passageSentence,
  }) {
    final original = (entry['original'] ?? passageSentence ?? '').toString();
    if (original.isEmpty && (passageSentence ?? '').isEmpty) return false;

    final target = _targetWord(
      entry,
      (entry['variants'] as List? ?? []).whereType<Map>().toList(),
    );
    if (target.isEmpty) return false;

    final variants = (entry['variants'] as List? ?? []).whereType<Map>().toList();
    final hasAppropriate = variants.any((v) => _isAppropriateVariant(v, target));
    final hasAntonym = variants.any((v) => _isAntonymVariant(v, target));
    return hasAppropriate && hasAntonym;
  }

  /// 적절: 원문 동일어, 명시적 유의어, original 타입.
  static bool _isAppropriateVariant(Map v, String originalWord) {
    final rw = (v['replacementWord'] ?? '').toString().trim();
    if (rw.isEmpty) return false;
    if (_wordsEqual(rw, originalWord)) return true;

    final type = (v['replacementType'] ?? '').toString().toLowerCase();
    if (type == 'antonym') return false;
    if (v['contextuallyAppropriate'] == false) return false;

    return v['contextuallyAppropriate'] == true ||
        type == 'synonym' ||
        type == 'original';
  }

  /// 부적절(정답 후보): 반의어이며 반드시 원문 핵심어와 다른 단어.
  static bool _isAntonymVariant(Map v, String originalWord) {
    final rw = (v['replacementWord'] ?? '').toString().trim();
    if (rw.isEmpty || _wordsEqual(rw, originalWord)) return false;

    final type = (v['replacementType'] ?? '').toString().toLowerCase();
    if (type == 'original') return false;
    if (v['contextuallyAppropriate'] == true && type != 'antonym') return false;

    return type == 'antonym' || v['contextuallyAppropriate'] == false;
  }

  static bool _hasValidAntonym(Map<String, dynamic> entry, String originalWord) {
    final variants = (entry['variants'] as List? ?? []).whereType<Map>().toList();
    return variants.any((v) => _isAntonymVariant(v, originalWord));
  }

  static String _variantKey(Map v) {
    final rw = v['replacementWord']?.toString() ?? '';
    final type = v['replacementType']?.toString() ?? '';
    return '$type::$rw';
  }

  static VocabUnderlineSlot? _buildSlot({
    required int sentenceIndex,
    required int markerIndex,
    required String passageSentence,
    required Map<String, dynamic> entry,
    required bool useAntonym,
    required Random rnd,
  }) {
    final variants = (entry['variants'] as List? ?? []).whereType<Map>().toList();
    final originalWord = _targetWord(entry, variants);
    if (originalWord.isEmpty) return null;

    if (useAntonym) {
      final antonyms = variants
          .where((v) => _isAntonymVariant(v, originalWord))
          .where((v) => _replacementAppearsInSentence(
                v['replacementWord']?.toString() ?? '',
                v['sentence']?.toString() ?? passageSentence,
              ))
          .toList();
      if (antonyms.isEmpty) return null;
      final antonym = Map<String, dynamic>.from(antonyms[rnd.nextInt(antonyms.length)]);
      final rw = antonym['replacementWord']?.toString() ?? '';
      return VocabUnderlineSlot(
        sentenceIndex: sentenceIndex,
        markerIndex: markerIndex,
        variantSentence: antonym['sentence']?.toString() ?? passageSentence,
        replacementWord: rw,
        originalWord: antonym['originalWord']?.toString() ?? originalWord,
        appropriate: false,
      );
    }

    // 적절: 지문 원문 단어 우선 (원문과 동일어는 항상 적절)
    final synonyms = variants
        .where((v) => _isAppropriateVariant(v, originalWord))
        .where((v) => !_wordsEqual(v['replacementWord']?.toString() ?? '', originalWord))
        .where((v) => _replacementAppearsInSentence(
              v['replacementWord']?.toString() ?? '',
              v['sentence']?.toString() ?? passageSentence,
            ))
        .toList();

    final usePassageOriginal = synonyms.isEmpty || rnd.nextBool();
    if (usePassageOriginal || !_wordAppearsInSentenceBool(originalWord, passageSentence)) {
      final rw = _wordAppearsInSentence(originalWord, passageSentence) ?? originalWord;
      return VocabUnderlineSlot(
        sentenceIndex: sentenceIndex,
        markerIndex: markerIndex,
        variantSentence: passageSentence,
        replacementWord: rw,
        originalWord: originalWord,
        appropriate: true,
      );
    }

    final syn = Map<String, dynamic>.from(synonyms[rnd.nextInt(synonyms.length)]);
    final rw = syn['replacementWord']?.toString() ?? '';
    return VocabUnderlineSlot(
      sentenceIndex: sentenceIndex,
      markerIndex: markerIndex,
      variantSentence: syn['sentence']?.toString() ?? passageSentence,
      replacementWord: rw,
      originalWord: syn['originalWord']?.toString() ?? originalWord,
      appropriate: true,
    );
  }

  static bool _replacementAppearsInSentence(String replacement, String sentence) {
    if (replacement.trim().isEmpty) return false;
    return _wordAppearsInSentence(replacement, sentence) != null;
  }

  /// 문장에서 해당 단어의 실제 표기(대소문자·구두점 포함) 반환.
  static String? _wordAppearsInSentence(String word, String sentence) {
    final core = _normalizeWord(word);
    if (core.isEmpty) return null;
    final re = RegExp(r'\b' + RegExp.escape(core) + r'\b', caseSensitive: false);
    final match = re.firstMatch(sentence);
    if (match == null) return null;
    return sentence.substring(match.start, match.end);
  }

  static bool _wordAppearsInSentenceBool(String word, String sentence) =>
      _wordAppearsInSentence(word, sentence) != null;

  static List<Map<String, dynamic>> buildPassageSpans({
    required List<String> sentences,
    required int windowStart,
    required int windowLength,
    required List<VocabUnderlineSlot> slots,
  }) {
    final spans = <Map<String, dynamic>>[];
    final slotBySentence = {for (final s in slots) s.sentenceIndex: s};
    final windowEnd = min(windowStart + windowLength, sentences.length);

    for (var si = windowStart; si < windowEnd; si++) {
      if (si > windowStart) spans.add({'t': '\n', 'u': false});

      final slot = slotBySentence[si];
      final text = slot?.variantSentence ?? sentences[si];

      if (slot != null && slot.replacementWord.isNotEmpty) {
        _appendWithUnderline(spans, text, slot.replacementWord, slot.markerIndex);
      } else {
        spans.add({'t': text, 'u': false});
      }
    }
    return spans;
  }

  static void _appendWithUnderline(
    List<Map<String, dynamic>> spans,
    String sentence,
    String replacementWord,
    int markerIndex,
  ) {
    final lower = sentence.toLowerCase();
    final target = replacementWord.toLowerCase();
    final idx = lower.indexOf(target);
    if (idx < 0) {
      spans.add({'t': sentence, 'u': false});
      return;
    }
    if (idx > 0) spans.add({'t': sentence.substring(0, idx), 'u': false});
    spans.add({
      't': sentence.substring(idx, idx + replacementWord.length),
      'u': true,
      'm': markers[markerIndex],
    });
    if (idx + replacementWord.length < sentence.length) {
      spans.add({'t': sentence.substring(idx + replacementWord.length), 'u': false});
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
}

class VocabUnderlineSlot {
  const VocabUnderlineSlot({
    required this.sentenceIndex,
    required this.markerIndex,
    required this.variantSentence,
    required this.replacementWord,
    required this.originalWord,
    required this.appropriate,
  });

  final int sentenceIndex;
  final int markerIndex;
  final String variantSentence;
  final String replacementWord;
  final String originalWord;
  final bool appropriate;
}