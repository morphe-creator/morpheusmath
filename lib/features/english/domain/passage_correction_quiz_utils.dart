import 'dart:math';

import 'package:morpheusmath/features/english/domain/grammar_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/vocab_transform_quiz_utils.dart';

/// 어휘·문법 DB 기반 서술형 — 틀린 부분 a,b,c… 표시 후 고치기 (a→정답어).
class PassageCorrectionQuizUtils {
  PassageCorrectionQuizUtils._();

  static const wrongCount = 3;
  static const minParts = 5;
  static const maxParts = 7;
  static const labels = ['a', 'b', 'c', 'd', 'e', 'f', 'g'];

  static const defaultQuestion =
      '다음 지문에서 틀린 부분을 찾아 올바르게 고치시오. (예: a → shows)';

  static bool isDescriptiveQuestion(Map<String, dynamic> q) =>
      q['_isDescriptive'] == true ||
      q['_compositeType'] == 'grammar_descriptive' ||
      q['_compositeType'] == 'vocab_descriptive' ||
      q['questionType'] == 'passage_correction';

  static double maxPointsFor(Map<String, dynamic> q) {
    if (!isDescriptiveQuestion(q)) return 1;
    return (q['maxPoints'] as num?)?.toDouble() ?? wrongCount.toDouble();
  }

  /// 문법 pool에서 서술형 1문항 생성.
  static Map<String, dynamic>? buildFromGrammarPool(
    List<String> sentences,
    List<Map<String, dynamic>> pool, {
    Random? random,
  }) {
    if (pool.length < wrongCount || sentences.isEmpty) return null;
    final rnd = random ?? Random();

    final shuffled = List<Map<String, dynamic>>.from(pool)..shuffle(rnd);
    final wrongItems = <Map<String, dynamic>>[];
    final usedIndices = <int>{};

    for (final item in shuffled) {
      if (wrongItems.length >= wrongCount) break;
      final idx = item['sentenceIndex'] as int? ?? -1;
      final wrongSentence = (item['wrongSentence'] ?? '').toString().trim();
      if (idx < 0 || idx >= sentences.length || wrongSentence.isEmpty) continue;
      if (usedIndices.contains(idx)) continue;

      final original = sentences[idx];
      var errorPhrase = (item['errorPhrase'] ?? '').toString().trim();
      var correctPhrase = (item['correctPhrase'] ?? '').toString().trim();
      final diff = GrammarQuizUtils.diffPhrases(original, wrongSentence);
      if (errorPhrase.isEmpty && diff != null) errorPhrase = diff.$2;
      if (correctPhrase.isEmpty && diff != null) correctPhrase = diff.$1;
      if (errorPhrase.isEmpty || correctPhrase.isEmpty) continue;
      if (!wrongSentence.toLowerCase().contains(errorPhrase.toLowerCase())) continue;

      wrongItems.add({
        'sentenceIndex': idx,
        'sentence': wrongSentence,
        'word': errorPhrase,
        'correctWord': correctPhrase,
        'explanation': (item['explanation'] ?? '').toString().trim(),
      });
      usedIndices.add(idx);
    }

    if (wrongItems.length < wrongCount) return null;

    return _assembleQuestion(
      sentences: sentences,
      wrongParts: wrongItems,
      correctFillerBuilder: (exclude) =>
          _grammarCorrectFillers(sentences, pool, exclude, rnd),
      sourceType: 'grammar',
      typeLabel: '문법 서술형',
      rnd: rnd,
    );
  }

  static List<_FillerPart> _grammarCorrectFillers(
    List<String> sentences,
    List<Map<String, dynamic>> pool,
    Set<int> exclude,
    Random rnd,
  ) {
    final fillers = <_FillerPart>[];
    final shuffled = List<Map<String, dynamic>>.from(pool)..shuffle(rnd);
    for (final item in shuffled) {
      final idx = item['sentenceIndex'] as int? ?? -1;
      if (idx < 0 || idx >= sentences.length || exclude.contains(idx)) continue;
      final phrase = GrammarQuizUtils.correctPhraseForSentence(
        idx,
        sentences[idx],
        pool,
      );
      if (phrase.isEmpty || !sentences[idx].toLowerCase().contains(phrase.toLowerCase())) {
        continue;
      }
      fillers.add(_FillerPart(sentenceIndex: idx, sentence: sentences[idx], word: phrase));
      if (fillers.length >= maxParts - wrongCount) break;
    }
    return fillers;
  }

  /// 어휘 DB에서 서술형 1문항 생성.
  static Map<String, dynamic>? buildFromVocabBank(
    List<String> sentences,
    dynamic bank, {
    Random? random,
  }) {
    final variants = VocabTransformQuizUtils.sentenceVariantsFromBank(bank);
    if (variants.length < wrongCount || sentences.isEmpty) return null;
    final rnd = random ?? Random();

    final wrongCandidates = <Map<String, dynamic>>[];
    for (final entry in variants) {
      final idx = entry['sentenceIndex'] as int? ?? -1;
      if (idx < 0 || idx >= sentences.length) continue;
      final sanitized = VocabTransformQuizUtils.sanitizeSentenceEntry(
        entry,
        sentences[idx],
      );
      final targetWord = VocabTransformQuizUtils.targetWordForEntry(sanitized);
      if (targetWord.isEmpty) continue;

      final antonyms = (sanitized['variants'] as List? ?? [])
          .whereType<Map>()
          .where((v) => VocabTransformQuizUtils.isAntonymVariant(v, targetWord))
          .toList();
      if (antonyms.isEmpty) continue;
      final ant = Map<String, dynamic>.from(antonyms[rnd.nextInt(antonyms.length)]);
      final wrongWord = ant['replacementWord']?.toString() ?? '';
      final correctWord = ant['originalWord']?.toString() ?? targetWord;
      final variantSentence = ant['sentence']?.toString() ??
          (entry['original'] ?? sentences[idx]).toString();
      if (wrongWord.isEmpty || correctWord.isEmpty) continue;
      wrongCandidates.add({
        'sentenceIndex': idx,
        'sentence': variantSentence,
        'word': wrongWord,
        'correctWord': correctWord,
        'explanation':
            '밑줄 "$wrongWord"는 문맥상 부적절합니다. 올바른 표현: $correctWord',
      });
    }

    if (wrongCandidates.length < wrongCount) return null;
    wrongCandidates.shuffle(rnd);
    final wrongItems = wrongCandidates.take(wrongCount).toList();

    return _assembleQuestion(
      sentences: sentences,
      wrongParts: wrongItems,
      correctFillerBuilder: (exclude) =>
          _vocabCorrectFillers(sentences, variants, exclude, rnd),
      sourceType: 'vocab',
      typeLabel: '어휘 서술형',
      rnd: rnd,
    );
  }

  static List<_FillerPart> _vocabCorrectFillers(
    List<String> sentences,
    List<Map<String, dynamic>> variants,
    Set<int> exclude,
    Random rnd,
  ) {
    final fillers = <_FillerPart>[];
    final shuffled = List<Map<String, dynamic>>.from(variants)..shuffle(rnd);
    for (final entry in shuffled) {
      final idx = entry['sentenceIndex'] as int? ?? -1;
      if (idx < 0 || idx >= sentences.length || exclude.contains(idx)) continue;
      final original = (entry['original'] ?? sentences[idx]).toString();
      final targetWord = (entry['targetWord'] ?? '').toString();
      if (targetWord.isEmpty || !original.toLowerCase().contains(targetWord.toLowerCase())) {
        continue;
      }
      fillers.add(_FillerPart(sentenceIndex: idx, sentence: original, word: targetWord));
      if (fillers.length >= maxParts - wrongCount) break;
    }
    return fillers;
  }

  static Map<String, dynamic>? _assembleQuestion({
    required List<String> sentences,
    required List<Map<String, dynamic>> wrongParts,
    required List<_FillerPart> Function(Set<int> exclude) correctFillerBuilder,
    required String sourceType,
    required String typeLabel,
    required Random rnd,
  }) {
    final usedIndices = wrongParts.map((w) => w['sentenceIndex'] as int).toSet();
    var fillers = correctFillerBuilder(usedIndices);
    fillers.shuffle(rnd);

    final neededFillers = minParts - wrongParts.length;
    while (fillers.length < neededFillers && fillers.length < maxParts - wrongParts.length) {
      final extra = _fallbackFillers(sentences, usedIndices, rnd);
      if (extra.isEmpty) break;
      fillers.add(extra.first);
      usedIndices.add(extra.first.sentenceIndex);
    }
    fillers = fillers.take(maxParts - wrongParts.length).toList();

    final allSlots = <_PartSlot>[
      for (final w in wrongParts)
        _PartSlot(
          sentenceIndex: w['sentenceIndex'] as int,
          sentence: w['sentence'] as String,
          word: w['word'] as String,
          isWrong: true,
          correctWord: w['correctWord'] as String,
          explanation: w['explanation'] as String? ?? '',
        ),
      for (final f in fillers)
        _PartSlot(
          sentenceIndex: f.sentenceIndex,
          sentence: f.sentence,
          word: f.word,
          isWrong: false,
        ),
    ]..sort((a, b) => a.sentenceIndex.compareTo(b.sentenceIndex));

    final partCount = allSlots.length.clamp(minParts, maxParts);
    final slots = allSlots.take(partCount).toList();

    final labelsForSlots = labels.take(slots.length).toList();
    final parts = <Map<String, dynamic>>[];
    final corrections = <Map<String, dynamic>>[];
    final explanations = <String>[];

    for (var i = 0; i < slots.length; i++) {
      final slot = slots[i];
      final label = labelsForSlots[i];
      parts.add({
        'label': label,
        'word': slot.word,
        'isWrong': slot.isWrong,
        if (slot.isWrong) 'correctWord': slot.correctWord,
      });
      if (slot.isWrong) {
        corrections.add({'label': label, 'correctWord': slot.correctWord});
        if (slot.explanation != null && slot.explanation!.isNotEmpty) {
          explanations.add('${label}) ${slot.explanation}');
        } else {
          explanations.add(
            '${label}) "${slot.word}" → "${slot.correctWord}"',
          );
        }
      }
    }

    if (corrections.length < wrongCount) return null;

    final windowStart = slots.map((s) => s.sentenceIndex).reduce(min);
    final windowEnd = slots.map((s) => s.sentenceIndex).reduce(max) + 1;
    final spans = _buildSpans(
      sentences: sentences,
      windowStart: windowStart,
      windowEnd: windowEnd,
      slots: slots,
      labelsForSlots: labelsForSlots,
      wrongParts: wrongParts,
    );

    final compositeType =
        sourceType == 'grammar' ? 'grammar_descriptive' : 'vocab_descriptive';

    return {
      'question': defaultQuestion,
      'questionType': 'passage_correction',
      '_isDescriptive': true,
      '_compositeType': compositeType,
      '_typeLabel': typeLabel,
      '_sourceType': sourceType,
      'displayPassage': _spansToPlain(spans),
      'passageSpans': spans,
      'parts': parts,
      'corrections': corrections,
      'maxPoints': wrongCount,
      'explanation': explanations.join('\n'),
      'windowStart': windowStart,
      'windowEnd': windowEnd,
      'instruction':
          '틀린 부분 ${wrongCount}곳을 찾아 "표시 → 고친 말" 형식으로 작성하세요. (예: a → shows)',
    };
  }

  static List<_FillerPart> _fallbackFillers(
    List<String> sentences,
    Set<int> exclude,
    Random rnd,
  ) {
    final indices = <int>[
      for (var i = 0; i < sentences.length; i++)
        if (!exclude.contains(i) && GrammarQuizUtils.wordCount(sentences[i]) >= 5) i,
    ]..shuffle(rnd);
    for (final idx in indices) {
      final phrase = GrammarQuizUtils.correctPhraseForSentence(idx, sentences[idx], []);
      if (phrase.isNotEmpty) {
        return [_FillerPart(sentenceIndex: idx, sentence: sentences[idx], word: phrase)];
      }
    }
    return [];
  }

  static List<Map<String, dynamic>> _buildSpans({
    required List<String> sentences,
    required int windowStart,
    required int windowEnd,
    required List<_PartSlot> slots,
    required List<String> labelsForSlots,
    required List<Map<String, dynamic>> wrongParts,
  }) {
    final spans = <Map<String, dynamic>>[];
    final wrongByIndex = {
      for (final w in wrongParts) w['sentenceIndex'] as int: w,
    };
    final slotByIndex = <int, _PartSlot>{};
    final labelByIndex = <int, String>{};
    for (var i = 0; i < slots.length; i++) {
      slotByIndex[slots[i].sentenceIndex] = slots[i];
      labelByIndex[slots[i].sentenceIndex] = labelsForSlots[i];
    }

    for (var si = windowStart; si < windowEnd && si < sentences.length; si++) {
      if (si > windowStart) spans.add({'t': '\n', 'u': false});

      final wrong = wrongByIndex[si];
      final slot = slotByIndex[si];
      final text = wrong != null
          ? (wrong['sentence'] as String)
          : (slot?.sentence ?? sentences[si]);
      final word = slot?.word ?? '';
      final label = labelByIndex[si];

      if (word.isNotEmpty && label != null) {
        _appendLabeledUnderline(spans, text, word, label);
      } else {
        spans.add({'t': text, 'u': false});
      }
    }
    return spans;
  }

  static void _appendLabeledUnderline(
    List<Map<String, dynamic>> spans,
    String sentence,
    String word,
    String label,
  ) {
    final lower = sentence.toLowerCase();
    final target = word.toLowerCase();
    final idx = lower.indexOf(target);
    if (idx < 0) {
      spans.add({'t': sentence, 'u': false});
      return;
    }
    if (idx > 0) spans.add({'t': sentence.substring(0, idx), 'u': false});
    spans.add({
      't': sentence.substring(idx, idx + word.length),
      'u': true,
      'm': '$label)',
    });
    if (idx + word.length < sentence.length) {
      spans.add({'t': sentence.substring(idx + word.length), 'u': false});
    }
  }

  static String _spansToPlain(List<Map<String, dynamic>> spans) {
    final buf = StringBuffer();
    for (final s in spans) {
      final m = s['m'] as String?;
      if (m != null) buf.write(m);
      buf.write(s['t']);
    }
    return buf.toString();
  }

  /// 사용자 답 채점. 각 correction: label+word 모두 맞으면 1점.
  static ({double earned, double max, bool isFullyCorrect, List<String> details})
      scoreAnswer(
    Map<String, dynamic> question,
    List<({String label, String word})> userEntries,
  ) {
    final expected = (question['corrections'] as List? ?? [])
        .whereType<Map>()
        .map((c) => (
              label: (c['label'] ?? '').toString().trim().toLowerCase(),
              word: _normWord((c['correctWord'] ?? '').toString()),
            ))
        .where((c) => c.label.isNotEmpty && c.word.isNotEmpty)
        .toList();

    final max = expected.length.toDouble();
    if (max == 0) return (earned: 0, max: 1, isFullyCorrect: false, details: []);

    final normalizedUser = userEntries
        .map((e) => (
              label: e.label.trim().toLowerCase(),
              word: _normWord(e.word),
            ))
        .where((e) => e.label.isNotEmpty && e.word.isNotEmpty)
        .toList();

    var earned = 0.0;
    final matched = <int>{};
    final details = <String>[];

    for (final exp in expected) {
      var found = false;
      for (var ui = 0; ui < normalizedUser.length; ui++) {
        if (matched.contains(ui)) continue;
        final user = normalizedUser[ui];
        if (user.label == exp.label && user.word == exp.word) {
          earned += 1;
          matched.add(ui);
          found = true;
          details.add('${exp.label}) 정답');
          break;
        }
      }
      if (!found) {
        details.add('${exp.label}) → ${exp.word} (미정답)');
      }
    }

    return (
      earned: earned,
      max: max,
      isFullyCorrect: earned == max,
      details: details,
    );
  }

  static String _normWord(String w) =>
      w.replaceAll(RegExp(r"[^\w\s'-]"), '').trim().toLowerCase();

  static List<Map<String, dynamic>> appendDescriptiveToGrammar(
    List<Map<String, dynamic>> mcQuestions,
    List<String> sentences,
    dynamic bank,
  ) {
    final pool = GrammarQuizUtils.poolFromBank(bank);
    final descriptive = buildFromGrammarPool(sentences, pool);
    if (descriptive == null) return mcQuestions;
    return [...mcQuestions, descriptive];
  }

  static List<Map<String, dynamic>> appendDescriptiveToVocab(
    List<Map<String, dynamic>> mcQuestions,
    List<String> sentences,
    dynamic bank,
  ) {
    final descriptive = buildFromVocabBank(sentences, bank);
    if (descriptive == null) return mcQuestions;
    return [...mcQuestions, descriptive];
  }
}

class _FillerPart {
  const _FillerPart({
    required this.sentenceIndex,
    required this.sentence,
    required this.word,
  });

  final int sentenceIndex;
  final String sentence;
  final String word;
}

class _PartSlot {
  const _PartSlot({
    required this.sentenceIndex,
    required this.sentence,
    required this.word,
    required this.isWrong,
    this.correctWord = '',
    this.explanation,
  });

  final int sentenceIndex;
  final String sentence;
  final String word;
  final bool isWrong;
  final String correctWord;
  final String? explanation;
}