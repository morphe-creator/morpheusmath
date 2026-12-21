/// 제2외국어관 데이터 로더 및 자동 퀴즈 생성기.
///
/// `assets/second_language/manifest.json`에 등록된 JSON 파일을 읽어 단원을 구성한다.
/// 도토(Codex)가 새 JSON 파일을 추가하고 `manifest.json`에 등록하면 허브와 4기능 화면에 자동 반영된다.
library;

import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';

class SecondLanguageCatalog {
  const SecondLanguageCatalog({
    required this.kanaUnits,
    required this.kanjiUnits,
    required this.vocabUnits,
    required this.jlptTracks,
  });

  final List<KanaUnit> kanaUnits;
  final List<KanjiUnit> kanjiUnits;
  final List<VocabConversationUnit> vocabUnits;
  final List<JlptLevelTrack> jlptTracks;
}

class SecondLanguageRepository {
  SecondLanguageRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  static const manifestPath = 'assets/second_language/manifest.json';

  Future<SecondLanguageCatalog> loadCatalog() async {
    final manifestRaw = await _bundle.loadString(manifestPath);
    final manifest = jsonDecode(manifestRaw) as Map<String, dynamic>;

    final kanaUnits = <KanaUnit>[];
    for (final path in (manifest['kanaFiles'] as List<dynamic>? ?? const [])) {
      final data =
          jsonDecode(await _bundle.loadString('$path')) as Map<String, dynamic>;
      for (final raw in (data['units'] as List<dynamic>? ?? const [])) {
        if (raw is Map<String, dynamic>) {
          kanaUnits.add(KanaUnit.fromJson(raw));
        }
      }
    }

    final kanjiUnits = <KanjiUnit>[];
    for (final path in (manifest['kanjiFiles'] as List<dynamic>? ?? const [])) {
      final data =
          jsonDecode(await _bundle.loadString('$path')) as Map<String, dynamic>;
      for (final raw in (data['units'] as List<dynamic>? ?? const [])) {
        if (raw is Map<String, dynamic>) {
          kanjiUnits.add(KanjiUnit.fromJson(raw));
        }
      }
    }

    final jlptTracks = <JlptLevelTrack>[];
    for (final path in (manifest['jlptFiles'] as List<dynamic>? ?? const [])) {
      final data =
          jsonDecode(await _bundle.loadString('$path')) as Map<String, dynamic>;
      for (final raw in (data['tracks'] as List<dynamic>? ?? const [])) {
        if (raw is Map<String, dynamic>) {
          jlptTracks.add(JlptLevelTrack.fromJson(raw));
        }
      }
    }

    // 아직 작성 전인 후속 급수/회화 슬롯은 자동으로 뒤에 배치해 로드맵을 보여 준다.
    final mergedKana = _appendKanaRoadmapSlots(kanaUnits)
      ..sort((a, b) {
        final scriptOrder = a.script.index.compareTo(b.script.index);
        return scriptOrder != 0 ? scriptOrder : a.number.compareTo(b.number);
      });
    final mergedJlpt = _appendJlptRoadmapSlots(jlptTracks)
      ..sort((a, b) {
        final levelOrder = b.level.compareTo(a.level);
        return levelOrder != 0 ? levelOrder : a.number.compareTo(b.number);
      });
    final vocabById = {for (final unit in _defaultVocabSlots()) unit.id: unit};
    for (final path in (manifest['vocabFiles'] as List<dynamic>? ?? const [])) {
      final data =
          jsonDecode(await _bundle.loadString('$path')) as Map<String, dynamic>;
      for (final raw in (data['units'] as List<dynamic>? ?? const [])) {
        if (raw is Map<String, dynamic>) {
          final unit = VocabConversationUnit.fromJson(raw);
          if (unit.id.isNotEmpty) vocabById[unit.id] = unit;
        }
      }
    }
    final vocabUnits = vocabById.values.toList()
      ..sort((a, b) => a.number.compareTo(b.number));

    return SecondLanguageCatalog(
      kanaUnits: mergedKana,
      kanjiUnits: kanjiUnits,
      vocabUnits: vocabUnits,
      jlptTracks: mergedJlpt,
    );
  }

  /// 가나 단원에서 읽기·듣기 퀴즈 문항을 자동 생성한다.
  /// (글자→발음, 발음→글자, 기초 단어 읽기)
  static List<ReadingQuizItem> buildKanaQuiz(KanaUnit unit) {
    final chars = unit.characters;
    if (chars.length < 2) return const [];
    final items = <ReadingQuizItem>[];

    // 1. 글자 → 발음 (최대 5문항)
    for (var i = 0; i < chars.length; i++) {
      final target = chars[i];
      final distractors = chars
          .where((c) => c.id != target.id)
          .map((c) => '${c.koreanPronunciation} (${c.romaji})')
          .take(3)
          .toList();
      final correctText = '${target.koreanPronunciation} (${target.romaji})';
      final choices = _placeChoice(
        correctText,
        distractors,
        i % (distractors.length + 1),
      );
      items.add(
        ReadingQuizItem(
          id: '${unit.id}_c2p_$i',
          badge: '${unit.script.labelKo} · 글자 → 발음',
          prompt: target.char,
          subPrompt: '이 글자의 알맞은 발음을 고르세요.',
          choices: choices,
          correctIndex: choices.indexOf(correctText),
          explanation:
              "'${target.char}'은(는) '${target.koreanPronunciation} (${target.romaji})'로 읽습니다.",
        ),
      );
    }

    // 2. 발음 → 글자 (최대 3문항)
    for (var i = 0; i < chars.length && i < 3; i++) {
      final target = chars[i];
      final distractors = chars
          .where((c) => c.id != target.id)
          .map((c) => c.char)
          .take(3)
          .toList();
      final choices = _placeChoice(
        target.char,
        distractors,
        (i + 1) % (distractors.length + 1),
      );
      items.add(
        ReadingQuizItem(
          id: '${unit.id}_p2c_$i',
          badge: '${unit.script.labelKo} · 발음 → 글자',
          prompt: '${target.koreanPronunciation} (${target.romaji})',
          subPrompt: '발음에 맞는 글자를 고르세요.',
          ttsText: target.char,
          choices: choices,
          correctIndex: choices.indexOf(target.char),
          explanation:
              "'${target.koreanPronunciation} (${target.romaji})'에 해당하는 글자는 '${target.char}'입니다.",
        ),
      );
    }

    // 3. 기초 단어 읽기 (예시가 있는 글자 중 최대 2문항)
    final allExamples = unit.reviewWords.isNotEmpty
        ? const <LanguageExampleWord>[]
        : <LanguageExampleWord>[for (final c in chars) ...c.examples];
    if (allExamples.length >= 4) {
      for (var i = 0; i < 2; i++) {
        final target = allExamples[i];
        final distractors = allExamples
            .where((w) => w.word != target.word)
            .map((w) => w.meaningKo)
            .toSet()
            .take(3)
            .toList();
        if (distractors.length < 3) continue;
        final choices = _placeChoice(
          target.meaningKo,
          distractors,
          (i + 2) % 4,
        );
        items.add(
          ReadingQuizItem(
            id: '${unit.id}_word_$i',
            badge: '${unit.script.labelKo} · 기초 단어',
            prompt: target.word,
            subPrompt: '단어를 읽고 알맞은 뜻을 고르세요.',
            ttsText: target.word,
            choices: choices,
            correctIndex: choices.indexOf(target.meaningKo),
            explanation:
                '${target.word} [${target.romaji}]의 뜻은 "${target.meaningKo}"입니다.',
          ),
        );
      }
    }

    return _balanceGenerated(items, unit.id);
  }

  /// 새로 배운 글자와 앞 행의 글자로 만든 낱말을 읽는 누적 복습.
  static List<ReadingQuizItem> buildKanaBossQuiz(KanaUnit unit) {
    final wordsByMeaning = <String, LanguageExampleWord>{};
    for (final word in unit.reviewWords) {
      if (word.word.isNotEmpty && word.meaningKo.isNotEmpty) {
        wordsByMeaning.putIfAbsent(word.meaningKo, () => word);
      }
    }
    final words = wordsByMeaning.values.toList(growable: false);
    if (words.length < 4) return const [];
    final items = <ReadingQuizItem>[];
    for (var i = 0; i < words.length && i < 6; i++) {
      final target = words[i];
      final distractors = words
          .where((w) => w.word != target.word)
          .map((w) => w.meaningKo)
          .take(3)
          .toList();
      if (distractors.length < 3) continue;
      final choices = _placeChoice(target.meaningKo, distractors, (i + 1) % 4);
      items.add(
        ReadingQuizItem(
          id: '${unit.id}_boss_$i',
          badge: '단어 읽기 미니 보스',
          prompt: target.word,
          subPrompt: '배운 글자로 읽고 알맞은 뜻을 고르세요.',
          ttsText: target.word,
          choices: choices,
          correctIndex: choices.indexOf(target.meaningKo),
          explanation:
              '${target.word} [${target.romaji}]의 뜻은 "${target.meaningKo}"입니다.',
        ),
      );
    }
    return _balanceGenerated(items, unit.id);
  }

  /// 한자 단원에서 음독·훈독·한국 훈음 매칭 퀴즈를 자동 생성한다.
  static List<ReadingQuizItem> buildKanjiQuiz(KanjiUnit unit) {
    final entries = unit.entries;
    if (entries.length < 2) return const [];
    final items = <ReadingQuizItem>[];

    for (var i = 0; i < entries.length; i++) {
      final target = entries[i];
      final distractors = entries
          .where((e) => e.id != target.id)
          .map((e) => e.koreanHunEum)
          .take(3)
          .toList();
      final choices = _placeChoice(
        target.koreanHunEum,
        distractors,
        i % (distractors.length + 1),
      );
      items.add(
        ReadingQuizItem(
          id: '${unit.id}_kr_$i',
          badge: '한자 · 훈음 확인',
          prompt: target.char,
          subPrompt: '이 한자의 뜻과 음(훈음)을 고르세요.',
          ttsText: target.kunyomi.isNotEmpty
              ? target.kunyomi.first
              : target.char,
          choices: choices,
          correctIndex: choices.indexOf(target.koreanHunEum),
          explanation: (() {
            final kun = target.kunyomi.where((s) => s.trim().isNotEmpty).toList();
            final on = target.onyomi.where((s) => s.trim().isNotEmpty).toList();
            final parts = <String>[
              if (kun.isNotEmpty) '훈독 ${kun.join(", ")}',
              if (on.isNotEmpty) '음독 ${on.join(", ")}',
            ];
            return parts.isEmpty
                ? '${target.char}은(는) "${target.koreanHunEum}"입니다.'
                : '${target.char}은(는) "${target.koreanHunEum}"이며 일본어 ${parts.join(", ")}로 읽습니다.';
          })(),
        ),
      );
    }

    for (var i = 0; i < entries.length && i < 3; i++) {
      final target = entries[i];
      if (target.kunyomi.isEmpty) continue;
      final answer = target.kunyomi.first;
      final distractors = entries
          .where((e) => e.id != target.id && e.kunyomi.isNotEmpty)
          .map((e) => e.kunyomi.first)
          .toSet()
          .where((k) => k != answer)
          .take(3)
          .toList();
      if (distractors.length < 2) continue;
      final choices = _placeChoice(
        answer,
        distractors,
        (i + 1) % (distractors.length + 1),
      );
      items.add(
        ReadingQuizItem(
          id: '${unit.id}_kun_$i',
          badge: '일본 한자 · 훈독',
          prompt: '${target.char} (${target.koreanHunEum})',
          subPrompt: '일본어 대표 훈독을 고르세요.',
          choices: choices,
          correctIndex: choices.indexOf(answer),
          explanation: '${target.char}의 대표 훈독은 "$answer"입니다.',
        ),
      );
    }

    return _balanceGenerated(items, unit.id);
  }

  /// Per-unit, stable but non-cyclic answer orders. Generate the quota once
  /// for each option count; do not shuffle on each widget rebuild.
  static List<ReadingQuizItem> _balanceGenerated(
    List<ReadingQuizItem> items,
    String unitId,
  ) {
    final seed = unitId.codeUnits.fold<int>(
      5381,
      (a, b) => (a * 33 + b) & 0x7fffffff,
    );
    final random = Random(seed);
    final grouped = <int, List<int>>{};
    for (var i = 0; i < items.length; i++) {
      grouped.putIfAbsent(items[i].choices.length, () => []).add(i);
    }
    final adjusted = List<ReadingQuizItem>.of(items);
    for (final entry in grouped.entries) {
      final width = entry.key;
      final positions = entry.value;
      if (width < 2) continue;
      final bucketOrder = List<int>.generate(width, (i) => i)..shuffle(random);
      final picks = List<int>.generate(
        positions.length,
        (i) => bucketOrder[i % width],
      );
      for (var attempt = 0; attempt < 100; attempt++) {
        picks.shuffle(random);
        if (!_hasPattern(picks, width)) break;
      }
      for (var i = 0; i < positions.length; i++) {
        final item = items[positions[i]];
        final choices = List<String>.of(item.choices);
        final answer = choices.removeAt(item.correctIndex);
        choices.shuffle(random);
        choices.insert(picks[i], answer);
        adjusted[positions[i]] = ReadingQuizItem(
          id: item.id,
          prompt: item.prompt,
          subPrompt: item.subPrompt,
          badge: item.badge,
          ttsText: item.ttsText,
          isListening: item.isListening,
          choices: choices,
          correctIndex: picks[i],
          explanation: item.explanation,
        );
      }
    }
    return adjusted;
  }

  static bool _hasPattern(List<int> values, int width) {
    for (var i = 0; i + 2 < values.length; i++) {
      if (values[i] == values[i + 1] && values[i] == values[i + 2]) return true;
      if (width == 4 && i + 3 < values.length) {
        final window = values.sublist(i, i + 4);
        for (final step in [1, 3]) {
          if (List<int>.generate(
            4,
            (j) => (window.first + step * j) % 4,
          ).asMap().entries.every((v) => window[v.key] == v.value)) {
            return true;
          }
        }
      }
    }
    return false;
  }

  static List<String> _placeChoice(
    String correct,
    List<String> distractors,
    int targetIdx,
  ) {
    final list = List<String>.from(distractors);
    final idx = targetIdx.clamp(0, list.length);
    list.insert(idx, correct);
    return list;
  }

  static List<KanaUnit> _appendKanaRoadmapSlots(List<KanaUnit> loaded) {
    final ids = loaded.map((u) => u.id).toSet();
    final out = List<KanaUnit>.from(loaded);
    const planned = [
      (
        id: 'hira_sa',
        number: 3,
        title: '히라가나 さ행 ~ わ행 · ん (확장 예정)',
        script: KanaScript.hiragana,
        summary: '도토 Phase 1 확장 슬롯 — さ·た·な·は·ま·や·ら·わ행 및 탁음·요음',
      ),
      (
        id: 'kata_ka',
        number: 4,
        title: '가타카나 カ행 ~ ワ행 · ン (확장 예정)',
        script: KanaScript.katakana,
        summary: '도토 Phase 2 확장 슬롯 — 나머지 가타카나 행 및 외래어 장음',
      ),
    ];
    for (final slot in planned) {
      if (!ids.contains(slot.id)) {
        out.add(
          KanaUnit(
            id: slot.id,
            number: slot.number,
            title: slot.title,
            script: slot.script,
            summary: slot.summary,
            characters: const [],
            isReady: false,
          ),
        );
      }
    }
    return out;
  }

  static List<JlptLevelTrack> _appendJlptRoadmapSlots(
    List<JlptLevelTrack> loaded,
  ) {
    final levels = loaded.map((t) => t.level).toSet();
    final out = List<JlptLevelTrack>.from(loaded);
    const planned = [
      (
        id: 'jlpt_n4',
        level: 'N4',
        number: 2,
        title: 'JLPT N4 기초 (확장 예정)',
        summary: '일상 기본 회화·문형·기초 한자 300자 대비',
      ),
      (
        id: 'jlpt_n3',
        level: 'N3',
        number: 3,
        title: 'JLPT N3 중급 (확장 예정)',
        summary: '중급 독해·문법·청해 실전 대비',
      ),
      (
        id: 'jlpt_n2',
        level: 'N2',
        number: 4,
        title: 'JLPT N2 중고급 (확장 예정)',
        summary: '실용 기사·비즈니스 표현·상용한자 1000자 대비',
      ),
      (
        id: 'jlpt_n1',
        level: 'N1',
        number: 5,
        title: 'JLPT N1 고급 (확장 예정)',
        summary: '고급 어휘·논설 독해·복합 문형 대비',
      ),
    ];
    for (final slot in planned) {
      if (!levels.contains(slot.level)) {
        out.add(
          JlptLevelTrack(
            id: slot.id,
            level: slot.level,
            number: slot.number,
            title: slot.title,
            summary: slot.summary,
            questions: const [],
            isReady: false,
          ),
        );
      }
    }
    return out;
  }

  static List<VocabConversationUnit> _defaultVocabSlots() => const [
    VocabConversationUnit(
      id: 'vocab_greetings',
      number: 1,
      title: '인사와 자기소개 (시범 · 확장 예정)',
      summary: 'おはよう, こんにちは, ありがとう 등 첫 회화 표현을 듣고 따라 말합니다.',
      isReady: true,
      words: [
        LanguageExampleWord(
          word: 'おはようございます',
          reading: '오하요- 고자이마스',
          romaji: 'ohayou gozaimasu',
          meaningKo: '안녕하세요 (아침 인사)',
        ),
        LanguageExampleWord(
          word: 'こんにちは',
          reading: '콘니치와',
          romaji: 'konnichiwa',
          meaningKo: '안녕하세요 (낮 인사)',
        ),
        LanguageExampleWord(
          word: 'ありがとうございます',
          reading: '아리가토- 고자이마스',
          romaji: 'arigatou gozaimasu',
          meaningKo: '감사합니다',
        ),
        LanguageExampleWord(
          word: 'すみません',
          reading: '스미마센',
          romaji: 'sumimasen',
          meaningKo: '죄송합니다 / 저기요',
        ),
      ],
    ),
    VocabConversationUnit(
      id: 'vocab_daily',
      number: 2,
      title: '숫자 · 요일 · 학교생활 (확장 예정)',
      summary: '기초 숫자, 날짜, 교실 표현 어휘·회화 확장 슬롯입니다.',
      isReady: false,
      words: [],
    ),
  ];
}
