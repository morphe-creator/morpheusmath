import 'dart:math';

import 'package:morpheusmath/features/word_training/domain/word_models.dart';

String normalizeSpokenWord(String value) => value
    .trim()
    .toLowerCase()
    .replaceAll('’', "'")
    .replaceAll(RegExp(r'[.!?,]+$'), '')
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ');

/// Omit duplicate or ambiguous Korean-only prompts in the selected range.
List<WordEntry> buildWordSpeakingItems(
  Iterable<WordEntry> entries,
  int count, {
  Random? random,
}) {
  final buckets = <String, Map<String, WordEntry>>{};
  for (final word in entries) {
    final meaning = word.ko.trim().replaceAll(RegExp(r'\s+'), ' ');
    final en = normalizeSpokenWord(word.en);
    if (meaning.isEmpty || !RegExp(r"^[a-z]+(?:[' -][a-z]+)*$").hasMatch(en)) {
      continue;
    }
    (buckets[meaning] ??= {})[en] = word;
  }
  final uniqueAnswers = <String>{};
  final pool = [
    for (final bucket in buckets.values)
      if (bucket.length == 1 && uniqueAnswers.add(bucket.keys.single))
        bucket.values.single,
  ]..shuffle(random ?? Random());
  return pool.take(max(0, count)).toList(growable: false);
}
