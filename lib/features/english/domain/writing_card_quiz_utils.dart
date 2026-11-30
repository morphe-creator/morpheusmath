import 'dart:math';

import 'package:morpheusmath/features/english/domain/writing_card_rules.dart';

/// 어휘카드 작문 — AI 생성 문항 정규화·카드 셔플·정답 판별.
class WritingCardQuizUtils {
  WritingCardQuizUtils._();

  static const minDistractors = 2;
  static const maxDistractors = 3;
  static const minCorrectCards = 3;

  /// 앱 locale → AI 힌트 언어명.
  static String hintLanguageName(String languageCode) {
    return switch (languageCode) {
      'ko' => '한국어',
      'ja' => '日本語',
      'zh' => '中文',
      _ => 'English',
    };
  }

  /// 카드 토큰화 (구두점 제거, 공백 분리).
  static List<String> tokenize(String text) {
    return text
        .replaceAll(RegExp(r"[^\w\s'-]"), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.trim().isNotEmpty)
        .toList();
  }

  /// 정답 비교용 정규화.
  static String normalizeAnswer(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r"[^\w\s'-]"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool answersMatch(String built, String target) {
    return normalizeAnswer(built) == normalizeAnswer(target);
  }

  /// correct_cards가 없으면 target에서 토큰화.
  static List<String> resolveCorrectCards(Map<String, dynamic> item) {
    final raw = (item['correct_cards'] as List? ?? [])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (raw.length >= minCorrectCards) return raw;

    final target = (item['target'] ?? '').toString().trim();
    final fromTarget = tokenize(target);
    return fromTarget.length >= minCorrectCards ? fromTarget : raw;
  }

  static List<String> resolveDistractors(Map<String, dynamic> item) {
    return (item['distractors'] as List? ?? [])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// prompt_display가 없을 때 레거시 question·target으로 구성.
  static String resolvePromptDisplay(Map<String, dynamic> item) {
    final display = (item['prompt_display'] ?? '').toString().trim();
    if (display.isNotEmpty) return display;

    final hint = (item['localized_hint'] ?? '').toString().trim();
    final prefix = (item['prefix_en'] ?? '').toString().trim();
    final suffix = (item['suffix_en'] ?? '').toString().trim();
    if (hint.isNotEmpty && (prefix.isNotEmpty || suffix.isNotEmpty)) {
      final parts = <String>[];
      if (prefix.isNotEmpty) parts.add(prefix);
      parts.add(hint);
      if (suffix.isNotEmpty) parts.add(suffix);
      return parts.join(' ');
    }

    final question = (item['question'] ?? '').toString().trim();
    if (question.isNotEmpty) return question;

    final target = (item['target'] ?? '').toString().trim();
    return target.isNotEmpty ? '[$target] 부분을 영어로 작문하세요.' : '';
  }

  /// AI/DB 항목을 퀴즈용으로 정규화. 유효하지 않으면 null.
  static Map<String, dynamic>? normalizeItem(Map<String, dynamic> raw) {
    final item = Map<String, dynamic>.from(raw);
    final target = (item['target'] ?? '').toString().trim();
    if (target.isEmpty) return null;

    final correctCards = resolveCorrectCards(item);
    if (correctCards.length < minCorrectCards) return null;

    final distractors = resolveDistractors(item);
    final promptDisplay = resolvePromptDisplay(item);
    if (promptDisplay.isEmpty) return null;

    item['target'] = target;
    item['correct_cards'] = correctCards;
    item['distractors'] = distractors;
    item['prompt_display'] = promptDisplay;
    if ((item['source_sentence'] ?? '').toString().trim().isEmpty) {
      item['source_sentence'] = target;
    }
    return item;
  }

  static List<Map<String, dynamic>> normalizeItems(List<Map<String, dynamic>> raw) {
    final result = <Map<String, dynamic>>[];
    for (final e in raw) {
      final normalized = normalizeItem(e);
      if (normalized != null) result.add(normalized);
    }
    return result;
  }

  /// AI가 자유 형식으로 추가한 항목(DB 편집의 「AI 추가」)을 낱말 카드 규칙으로 걸러낸다.
  /// 정답 카드가 낱말 하나씩 6~15개가 아니거나 순서가 여럿일 수 있으면 null, 함정은 낱말 하나이면서
  /// 분명히 틀린 것(증명 가능한 문법 종류)만 남기고 하나도 없으면 null.
  static Map<String, dynamic>? validatePhraseItem(Map<String, dynamic> item) {
    final cards = resolveCorrectCards(item);
    if (WritingCardRules.wordCardsProblem(cards) != null) return null;
    if (WritingCardRules.orderProblem(cards) != null) return null;
    final sentence = (item['source_sentence'] ?? '').toString();
    final prefix = (item['prefix_en'] ?? '').toString();
    if (sentence.isEmpty) return null;
    final coreCards = [for (final c in cards) WritingCardRules.core(c)];
    final kept = <String>[];
    final seen = <String>{};
    for (final t in resolveDistractors(item)) {
      if (WritingCardRules.words(t).length != 1) continue;
      final key = WritingCardRules.core(t);
      if (key.isEmpty || coreCards.contains(key) || !seen.add(key)) continue;
      final ok = WritingCardRules.extractTrap(cards, t, '').any(
        (c) =>
            WritingCardRules.trapCheck(
              parts: cards,
              baseIdx: c.idx,
              trap: t,
              aiType: null,
              sentence: sentence,
              prefix: prefix,
            ).problem ==
            null,
      );
      if (ok) kept.add(t);
    }
    if (kept.length < WritingCardRules.minTraps) return null;
    return {
      ...item,
      'correct_cards': cards,
      'blank_count': cards.length,
      'distractors': kept.take(WritingCardRules.maxTraps).toList(),
    };
  }
  static bool isValidItem(Map<String, dynamic> item) =>
      normalizeItem(item) != null;

  /// 정답 카드 + 함정 카드를 셔플. [seed]로 문항별 고정 순서 보장.
  static List<String> shuffledCardPool(
    List<String> correctCards,
    List<String> distractors, {
    int? seed,
  }) {
    final pool = [...correctCards, ...distractors];
    final rnd = seed != null ? Random(seed) : Random();
    return List<String>.from(pool)..shuffle(rnd);
  }

  /// AI 프롬프트용 locale 힌트 지시문.
  static String hintLanguageInstruction(String languageCode) {
    final lang = hintLanguageName(languageCode);
    return 'localized_hint와 prompt_display 안의 빈칸 힌트는 반드시 $lang로 작성하세요.';
  }
}