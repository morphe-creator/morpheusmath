import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

class WordRepository {
  WordRepository({Random? random}) : _random = random ?? Random();

  final Random _random;
  List<WordTheme>? _cache;

  void clearCache() => _cache = null;

  GradeBand _parseGrade(String? raw) {
    for (final g in GradeBand.values) {
      if (g.name == raw) return g;
    }
    return GradeBand.elementary;
  }

  Future<List<WordTheme>> loadThemes() async {
    if (_cache != null) return _cache!;
    final raw =
        await rootBundle.loadString('assets/words/elementary_words.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final themes = (json['themes'] as List)
        .map((t) {
          final m = t as Map<String, dynamic>;
          return WordTheme(
            id: m['id'] as String,
            gradeBand: _parseGrade(m['grade'] as String?),
            nameKo: m['name_ko'] as String,
            nameEn: m['name_en'] as String,
            words: (m['words'] as List)
                .map(
                  (w) => WordEntry(
                    en: (w as Map)['en'] as String,
                    ko: w['ko'] as String,
                  ),
                )
                .toList(),
          );
        })
        .toList();
    _cache = themes;
    return themes;
  }

  Future<List<WordTheme>> themesForGrade(GradeBand grade) async {
    final themes = await loadThemes();
    return themes.where((t) => t.gradeBand == grade).toList();
  }

  Future<WordTheme?> themeById(String id) async {
    final themes = await loadThemes();
    for (final t in themes) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<List<String>> allEnglishChoices() async {
    final themes = await loadThemes();
    return themes.expand((t) => t.words.map((w) => w.en)).toSet().toList();
  }

  List<WordQuizQuestion> buildQuiz(WordTheme theme, int count) {
    if (theme.words.isEmpty) return [];

    final pool = List<WordEntry>.from(theme.words)..shuffle(_random);
    final selected = pool.take(count.clamp(1, pool.length)).toList();
    final uniqueEn = theme.words.map((w) => w.en).toSet().toList();

    return selected
        .map(
          (word) => _questionForWord(
            themeId: theme.id,
            word: word,
            distractorPool: uniqueEn,
          ),
        )
        .toList();
  }

  List<WordQuizQuestion> buildWrongPoolQuiz(
    List<WordWrongRecord> records,
    List<String> globalDistractorPool,
  ) {
    if (records.isEmpty) return [];

    final shuffled = List<WordWrongRecord>.from(records)..shuffle(_random);
    return shuffled
        .map(
          (r) => _questionForWord(
            themeId: r.themeId,
            word: WordEntry(en: r.en, ko: r.ko),
            distractorPool: globalDistractorPool,
          ),
        )
        .toList();
  }

  WordQuizQuestion _questionForWord({
    required String themeId,
    required WordEntry word,
    required List<String> distractorPool,
  }) {
    final others = distractorPool.where((en) => en != word.en).toList()
      ..shuffle(_random);
    final distractorCount = others.length < 3 ? others.length : 3;
    final distractors = others.take(distractorCount);
    final choices = [word.en, ...distractors]..shuffle(_random);
    return WordQuizQuestion(
      themeId: themeId,
      promptKo: word.ko,
      correctEn: word.en,
      choices: choices,
    );
  }

  int get totalWordCount =>
      _cache?.fold(0, (s, t) => s! + t.words.length) ?? 0;
}

final wordRepository = WordRepository();
