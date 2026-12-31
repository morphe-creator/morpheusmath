import 'dart:math';

import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_map_tabs.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_banks.dart';
import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_session_item.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

/// 초저는 문법 생략(단어만). 초고~중1 뼈대, 중2~고1 수식어구, 고2–3 응용.
GrammarMapTab? entranceEnglishGrammarTabFor(LearnerGradeChoice grade) {
  return switch (grade) {
    LearnerGradeChoice.e1 ||
    LearnerGradeChoice.e2 ||
    LearnerGradeChoice.none =>
      null,
    LearnerGradeChoice.e3 ||
    LearnerGradeChoice.e4 ||
    LearnerGradeChoice.e5 ||
    LearnerGradeChoice.e6 ||
    LearnerGradeChoice.m1 =>
      GrammarMapTab.sentenceCore,
    LearnerGradeChoice.m2 ||
    LearnerGradeChoice.m3 ||
    LearnerGradeChoice.h1 =>
      GrammarMapTab.modifiers,
    LearnerGradeChoice.h2 || LearnerGradeChoice.h3 =>
      GrammarMapTab.applications,
  };
}

GradeBand entranceEnglishWordBandFor(LearnerGradeChoice grade) {
  if (grade.isElementary) return GradeBand.elementary;
  return switch (grade) {
    LearnerGradeChoice.m1 ||
    LearnerGradeChoice.m2 ||
    LearnerGradeChoice.m3 =>
      GradeBand.middle,
    _ => GradeBand.high,
  };
}

/// 더 높은 문법 구간 또는 단어 학교급이 있으면 그 학년을 돌려준다.
LearnerGradeChoice? entranceEnglishPromotionGrade(LearnerGradeChoice grade) {
  final tab = entranceEnglishGrammarTabFor(grade);
  final words = entranceEnglishWordBandFor(grade);
  var next = grade.nextGrade;
  while (next != null && next != LearnerGradeChoice.none) {
    final nextTab = entranceEnglishGrammarTabFor(next);
    final nextWords = entranceEnglishWordBandFor(next);
    if (nextTab != tab || nextWords != words) return next;
    next = next.nextGrade;
  }
  return null;
}

EntranceStartStep entranceEnglishStartStepFor(LearnerGradeChoice grade) =>
    EntranceStartStep(grade: grade);

EntranceStartStep entranceEnglishResolvedStartStep({
  required LearnerGradeChoice stampedGrade,
  required EntranceVerdict verdict,
}) {
  if (verdict == EntranceVerdict.below) {
    final prev = stampedGrade.previousGrade;
    if (prev != null && prev != LearnerGradeChoice.none) {
      return EntranceStartStep(grade: prev);
    }
  }
  return EntranceStartStep(grade: stampedGrade);
}

/// 연습 노드와 같은 가문의 이론 제목에서 문법 이름을 얻는다.
String entranceGrammarNameForPractice(
  GrammarLevel practice, {
  List<GrammarLevel>? allLevels,
}) {
  final all = allLevels ?? grammarBasicUnit1Levels;
  for (final level in all) {
    if (level.familyId == practice.familyId && level.isTheory) {
      return entranceGrammarNameFromTitle(level.titleKo);
    }
  }
  return entranceGrammarNameFromTitle(practice.titleKo);
}

typedef EntranceEnglishThemesLoader = Future<List<WordTheme>> Function(
  GradeBand band,
);
typedef EntranceGrammarBankFor = List<GrammarPracticeItem> Function(String id);

String entranceEnglishMeaning(String english, String korean) {
  if (english.trim().toLowerCase() == 'tell') return '말하다';
  return korean.trim();
}

bool isUsableEntranceEnglishMeaning(String meaning) {
  final value = meaning.trim();
  if (value.isEmpty) return false;
  return !RegExp(r'검색어|검색 결과|다듬기|구체화').hasMatch(value);
}

Future<List<EntranceSessionItem>> selectEntranceEnglishItems({
  required LearnerGradeChoice grade,
  required int questionCount,
  required Map<EntranceArea, int> areaCounts,
  required Random random,
  EntranceEnglishThemesLoader? themesLoader,
  List<GrammarLevel>? grammarLevels,
  EntranceGrammarBankFor? bankFor,
}) async {
  final cap = capEntranceQuestionCount(questionCount);
  final counts = scaleEntranceAreaCounts(
    {
      for (final e in areaCounts.entries)
        if (!e.key.isFutureSlot) e.key: e.value,
    },
    cap,
  );
  var wordN = counts[EntranceArea.englishVocab] ?? 0;
  var grammarN = counts[EntranceArea.englishGrammar] ?? 0;
  if (entranceEnglishGrammarTabFor(grade) == null) {
    wordN += grammarN;
    grammarN = 0;
  }

  final words = await _selectWords(
    grade: grade,
    count: wordN,
    random: random,
    themesLoader: themesLoader,
  );
  var grammar = _selectGrammar(
    grade: grade,
    count: grammarN,
    random: random,
    grammarLevels: grammarLevels,
    bankFor: bankFor,
  );

  var items = [...words, ...grammar];
  if (items.length < cap) {
    final deficit = cap - items.length;
    if (words.length < wordN + deficit) {
      final moreWords = await _selectWords(
        grade: grade,
        count: wordN + deficit,
        random: random,
        themesLoader: themesLoader,
      );
      items = [...moreWords, ...grammar];
    }
    if (items.length < cap && grammarN > 0) {
      grammar = _selectGrammar(
        grade: grade,
        count: grammarN + (cap - items.length),
        random: random,
        grammarLevels: grammarLevels,
        bankFor: bankFor,
      );
      items = [...words, ...grammar];
    }
  }
  if (items.length > cap) items = items.sublist(0, cap);
  return items;
}

Future<List<EntranceSessionItem>> _selectWords({
  required LearnerGradeChoice grade,
  required int count,
  required Random random,
  EntranceEnglishThemesLoader? themesLoader,
}) async {
  if (count <= 0) return const [];
  final loader = themesLoader ?? wordRepository.themesForGrade;
  final themes = await loader(entranceEnglishWordBandFor(grade));
  final usable = [
    for (final theme in themes)
      if (theme.words.isNotEmpty) theme,
  ];
  if (usable.isEmpty) return const [];

  final pairs = <({WordTheme theme, WordEntry word})>[
    for (final theme in usable)
      for (final word in theme.words)
        if (word.en.trim().isNotEmpty &&
            isUsableEntranceEnglishMeaning(
              entranceEnglishMeaning(word.en, word.ko),
            ))
          (theme: theme, word: word),
  ];
  if (pairs.isEmpty) return const [];
  // A spelling may occur in several themes; one paper must not ask it twice.
  final seenWords = <String>{};
  final uniquePairs = [
    for (final p in pairs)
      if (seenWords.add(p.word.en.trim().toLowerCase())) p,
  ];
  final sampled = evenSampleByKey(
    uniquePairs,
    keyOf: (p) => p.theme.id,
    targetCount: count,
    random: random,
  );
  final allMeanings = [
    for (final p in pairs)
      entranceEnglishMeaning(p.word.en, p.word.ko),
  ];
  return [
    for (final p in sampled) _wordItem(p.theme, p.word, allMeanings, random),
  ];
}

EntranceSessionItem _wordItem(
  WordTheme theme,
  WordEntry word,
  List<String> meaningPool,
  Random random,
) {
  final correct = entranceEnglishMeaning(word.en, word.ko);
  final distractors = [
    for (final m in meaningPool)
      if (isUsableEntranceEnglishMeaning(m) && m != correct) m,
  ].toSet().toList()..shuffle(random);
  final choices = [correct, ...distractors.take(3)]..shuffle(random);
  return EntranceSessionItem(
    levelId: theme.id,
    openId: theme.id,
    titleKo: word.en,
    laneTitle: theme.nameKo,
    area: EntranceArea.englishVocab,
    kind: EntranceItemKind.mc,
    question: '「${word.en}」의 뜻으로 알맞은 것은?',
    choices: choices,
    correctIndex: choices.indexOf(correct),
    explanation: correct,
  );
}

List<EntranceSessionItem> _selectGrammar({
  required LearnerGradeChoice grade,
  required int count,
  required Random random,
  List<GrammarLevel>? grammarLevels,
  EntranceGrammarBankFor? bankFor,
}) {
  if (count <= 0) return const [];
  final tab = entranceEnglishGrammarTabFor(grade);
  if (tab == null) return const [];
  final all = grammarLevels ?? grammarBasicUnit1Levels;
  final lookup = bankFor ?? practiceBankFor;
  final nodes = [
    for (final level in tab.slice(all))
      if (level.isPractice)
        level,
  ];
  final pool = <EntranceSessionItem>[];
  for (final node in nodes) {
    final compose = [
      for (final item in lookup(node.id))
        if (item.kind == GrammarPracticeKind.compose) item,
    ];
    if (compose.isEmpty) continue;
    // 노드당 한 문항. 은행이 늘거나 빠져도 트리를 다시 읽는다.
    final item = compose[random.nextInt(compose.length)];
    pool.add(_composeItem(node, item, all, random));
  }
  if (pool.isEmpty) return const [];
  var sampled = evenSampleByKey(
    pool,
    keyOf: (e) => e.levelId,
    targetCount: count,
    random: random,
  );
  if (sampled.length < count) {
    // 같은 노드의 다른 작문 문항으로 채운다.
    final extras = <EntranceSessionItem>[];
    for (final node in nodes) {
      final compose = [
        for (final item in lookup(node.id))
          if (item.kind == GrammarPracticeKind.compose) item,
      ];
      for (final item in compose.skip(1)) {
        extras.add(_composeItem(node, item, all, random));
      }
    }
    extras.shuffle(random);
    sampled = [...sampled, ...extras.take(count - sampled.length)];
  }
  return sampled;
}

EntranceSessionItem _composeItem(
  GrammarLevel node,
  GrammarPracticeItem item,
  List<GrammarLevel> all,
  Random random,
) {
  final name = entranceGrammarNameForPractice(node, allLevels: all);
  final pool = [...item.poolWords];
  if (pool.length >= 2) {
    final order = item.shuffledPoolOrder(random);
    if (order.length == pool.length) {
      final shuffled = [for (final i in order) pool[i]];
      pool
        ..clear()
        ..addAll(shuffled);
    } else {
      pool.shuffle(random);
    }
  }
  return EntranceSessionItem(
    levelId: node.id,
    openId: node.id,
    titleKo: name,
    laneTitle: '문법',
    area: EntranceArea.englishGrammar,
    kind: EntranceItemKind.compose,
    question: item.koreanGloss,
    promptLabel: entranceGrammarComposePrompt(name),
    koreanGloss: item.koreanGloss,
    explanation: item.explanation,
    correctWords: item.correctWords,
    acceptedVariants: item.acceptedVariants,
    poolWords: pool,
  );
}
