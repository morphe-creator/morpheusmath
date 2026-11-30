import 'dart:math';

import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_distractor_generator.dart';
import 'package:morpheusmath/features/word_training/domain/word_mc_distractor_filter.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';

/// 영단어 대결 문항.
///
/// 단어장 테스트의 기본(객관식, 기본 단어)과 같다.
/// 한국어 뜻을 보여주고 영어 단어 4개 중 하나를 고른다.
/// 작문·필기 칸은 쓰지 않는다. 보기 순서는 방 씨앗으로 다시 섞는다.
class DuelWordQuestionFactory {
  DuelWordQuestionFactory._();

  static final _englishParen = RegExp(r'\s*\([^)]*[A-Za-z][^)]*\)');
  static final _englishParenFull = RegExp(r'\s*（[^）]*[A-Za-z][^）]*）');

  static bool usable(WordTheme theme) => _entries(theme).isNotEmpty;

  static List<DuelQuestion> build({
    required String stageId,
    required Random rng,
    required List<WordTheme> themes,
  }) {
    WordTheme? theme;
    for (final item in themes) {
      if (item.id == stageId) {
        theme = item;
        break;
      }
    }
    if (theme == null) return const [];
    final entries = _entries(theme);
    if (entries.isEmpty) return const [];

    final filter = WordMcDistractorFilter()
      ..rebuildFromGroups(
        themes
            .expand((item) => item.groups)
            .map(
              (group) => (
                essentialEn: group.essentialEn,
                synonymEns: group.synonyms.map((item) => item.en),
              ),
            ),
      );
    final catalog = <WordEntry>[for (final item in themes) ..._catalogOf(item)];
    final koByEn = <String, String>{};
    for (final word in catalog) {
      final key = word.en.toLowerCase().trim();
      if (key.isEmpty) continue;
      koByEn.putIfAbsent(key, () => word.ko);
    }

    final out = <DuelQuestion>[];
    for (var i = 0; i < entries.length; i++) {
      final made = _one(
        theme: theme,
        word: entries[i],
        index: i,
        pool: entries,
        catalog: catalog,
        koByEn: koByEn,
        filter: filter,
        rng: rng,
      );
      if (made != null) out.add(made);
    }
    return out;
  }

  static List<WordEntry> _catalogOf(WordTheme theme) {
    if (theme.isClozeHandwriting && theme.groups.isNotEmpty) {
      return wordRepository.studyPoolFor(theme, WordVocabMode.basic);
    }
    return theme.words;
  }

  static List<WordEntry> _entries(WordTheme theme) {
    final seen = <String>{};
    final out = <WordEntry>[];
    for (final word in _catalogOf(theme)) {
      final en = word.en.trim();
      final ko = _meaning(word.ko);
      if (en.isEmpty || ko.isEmpty || _leaks(ko, en)) continue;
      if (!seen.add(en.toLowerCase())) continue;
      out.add(WordEntry(en: en, ko: ko, pos: word.pos));
    }
    return out;
  }

  static String _meaning(String raw) {
    var text = raw.trim();
    text = text.replaceAll(_englishParen, '');
    text = text.replaceAll(_englishParenFull, '');
    return text.trim();
  }

  static bool _leaks(String meaning, String en) {
    final needle = en.toLowerCase().trim();
    if (needle.isEmpty) return true;
    return meaning.toLowerCase().contains(needle);
  }

  static DuelQuestion? _one({
    required WordTheme theme,
    required WordEntry word,
    required int index,
    required List<WordEntry> pool,
    required List<WordEntry> catalog,
    required Map<String, String> koByEn,
    required WordMcDistractorFilter filter,
    required Random rng,
  }) {
    final correctKey = word.en.toLowerCase();
    final group = theme.groupFor(word.en);
    final extraSyns = <String>[
      if (group != null) ...[
        group.essentialEn,
        ...group.synonyms.map((item) => item.en),
      ],
    ];
    final seen = <String>{correctKey};
    final distractors = <String>[];

    void take(Iterable<WordEntry> source, {String? pos}) {
      if (distractors.length >= 3) return;
      final batch = <WordEntry>[];
      for (final item in source) {
        if (pos != null && item.pos != pos) continue;
        final key = item.en.toLowerCase().trim();
        if (key.isEmpty || seen.contains(key)) continue;
        if (!_allowed(
          filter: filter,
          correct: word,
          candidateEn: item.en,
          candidateKo: item.ko,
          extraSyns: extraSyns,
        )) {
          continue;
        }
        batch.add(item);
      }
      batch.shuffle(rng);
      for (final item in batch) {
        final key = item.en.toLowerCase().trim();
        if (!seen.add(key)) continue;
        distractors.add(item.en.trim());
        if (distractors.length == 3) return;
      }
    }

    if (word.pos != null && word.pos!.trim().isNotEmpty) {
      take(pool, pos: word.pos);
    }
    take(pool);
    take(catalog);

    if (distractors.length < 3) {
      final synthetic = WordDistractorGenerator(
        random: rng,
      ).englishChoices(word.en);
      for (final raw in synthetic) {
        final candidate = raw.trim();
        final key = candidate.toLowerCase();
        if (key.isEmpty || !seen.add(key)) continue;
        final ko = koByEn[key];
        if (!_allowed(
          filter: filter,
          correct: word,
          candidateEn: candidate,
          candidateKo: ko,
          extraSyns: extraSyns,
        )) {
          continue;
        }
        distractors.add(candidate);
        if (distractors.length == 3) break;
      }
    }
    if (distractors.length < 3) return null;

    return DuelQuestion(
      id: 'word:${theme.id}:$index',
      prompt: '영어 단어는?\n${word.ko}',
      sentence: '',
      options: [word.en, ...distractors],
      correctIndex: 0,
      // 필기 대결에서 같이 맞다고 보는 같은 뜻 낱말(객관식 오답에서 빠지는 낱말과 같다).
      accepted: _alternates(word.en, extraSyns),
    );
  }

  static List<String> _alternates(String answer, List<String> synonyms) {
    final key = answer.toLowerCase().trim();
    final seen = <String>{key};
    final out = <String>[];
    for (final raw in synonyms) {
      final t = raw.trim();
      if (t.isEmpty || !seen.add(t.toLowerCase())) continue;
      out.add(t);
    }
    return out;
  }

  static bool _allowed({
    required WordMcDistractorFilter filter,
    required WordEntry correct,
    required String candidateEn,
    required String? candidateKo,
    required List<String> extraSyns,
  }) {
    return filter.isAllowedDistractor(
      correctEn: correct.en,
      candidateEn: candidateEn,
      correctKo: correct.ko,
      candidateKo: candidateKo,
      extraSynonyms: extraSyns,
    );
  }
}
