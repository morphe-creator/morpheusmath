import 'dart:math';

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_session_item.dart';
import 'package:morpheusmath/features/korean/data/annex_grade12_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/grade34_vocabulary.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_review.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_choice_text.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_grade.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';

/// 초1–2 별관, 초3–4 본관, 초5–6·중등 각 띠, 고1–3은 통합 은행.
enum EntranceKoreanVocabRange {
  annex12,
  grade34,
  elementary56,
  middle1,
  middle2,
  middle3,
  highIntegrated,
}

EntranceKoreanVocabRange? entranceKoreanVocabRangeFor(
  LearnerGradeChoice grade,
) {
  return switch (grade) {
    LearnerGradeChoice.e1 ||
    LearnerGradeChoice.e2 => EntranceKoreanVocabRange.annex12,
    LearnerGradeChoice.e3 ||
    LearnerGradeChoice.e4 => EntranceKoreanVocabRange.grade34,
    LearnerGradeChoice.e5 ||
    LearnerGradeChoice.e6 => EntranceKoreanVocabRange.elementary56,
    LearnerGradeChoice.m1 => EntranceKoreanVocabRange.middle1,
    LearnerGradeChoice.m2 => EntranceKoreanVocabRange.middle2,
    LearnerGradeChoice.m3 => EntranceKoreanVocabRange.middle3,
    LearnerGradeChoice.h1 ||
    LearnerGradeChoice.h2 ||
    LearnerGradeChoice.h3 => EntranceKoreanVocabRange.highIntegrated,
    LearnerGradeChoice.none => null,
  };
}

/// 같은 통합 은행을 쓰는 고등 안에서는 더 높은 범위가 없다.
LearnerGradeChoice? entranceKoreanPromotionGrade(LearnerGradeChoice grade) {
  final current = entranceKoreanVocabRangeFor(grade);
  if (current == null) return null;
  if (current == EntranceKoreanVocabRange.highIntegrated) return null;
  var next = grade.nextGrade;
  while (next != null && next != LearnerGradeChoice.none) {
    final range = entranceKoreanVocabRangeFor(next);
    if (range != null && range != current) return next;
    next = next.nextGrade;
  }
  return null;
}

EntranceStartStep entranceKoreanStartStepFor(LearnerGradeChoice grade) =>
    EntranceStartStep(grade: grade);

EntranceStartStep entranceKoreanResolvedStartStep({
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

List<KoreanVocabularyTrainingBand> entranceKoreanTrainingBandsFor(
  LearnerGradeChoice grade,
) {
  return switch (entranceKoreanVocabRangeFor(grade)) {
    EntranceKoreanVocabRange.elementary56 => const [
      KoreanVocabularyTrainingBand.elementary5to6,
    ],
    EntranceKoreanVocabRange.middle1 => const [
      KoreanVocabularyTrainingBand.middle1,
    ],
    EntranceKoreanVocabRange.middle2 => const [
      KoreanVocabularyTrainingBand.middle2,
    ],
    EntranceKoreanVocabRange.middle3 => const [
      KoreanVocabularyTrainingBand.middle3,
    ],
    EntranceKoreanVocabRange.highIntegrated => const [
      KoreanVocabularyTrainingBand.high1,
      KoreanVocabularyTrainingBand.high2,
      KoreanVocabularyTrainingBand.high3,
    ],
    _ => const [],
  };
}

typedef EntranceKoreanVocabLoader =
    Future<List<KoreanVocabularyTrainingEntry>> Function(
      List<KoreanVocabularyTrainingBand> bands,
    );

/// 비문학은 학년 태그가 없어 카탈로그 전체를 동적으로 표본한다.
/// 초저는 확인 문제, 그 위는 지문 문제를 우선한다.
Future<List<EntranceSessionItem>> selectEntranceKoreanItems({
  required LearnerGradeChoice grade,
  required int questionCount,
  required Map<EntranceArea, int> areaCounts,
  required Random random,
  EntranceKoreanVocabLoader? vocabLoader,
  List<AnnexGrade12VocabEntry>? annexEntries,
  List<Grade34VocabEntry>? grade34Entries,
  List<NonfictionUnit>? nonfictionUnits,
  Set<String>? excludeStagedQuestionIds,
}) async {
  final cap = capEntranceQuestionCount(questionCount);
  final counts = scaleEntranceAreaCounts(areaCounts, cap);
  final vocabN = counts[EntranceArea.koreanVocab] ?? 0;
  final nonficN = counts[EntranceArea.koreanNonfiction] ?? 0;

  final vocab = await _selectVocab(
    grade: grade,
    count: vocabN,
    random: random,
    vocabLoader: vocabLoader,
    annexEntries: annexEntries,
    grade34Entries: grade34Entries,
  );
  var nonfic = _selectNonfiction(
    grade: grade,
    count: nonficN,
    random: random,
    units: nonfictionUnits ?? NonfictionCatalog.diagnosticUnits,
    excludeStagedQuestionIds: excludeStagedQuestionIds ?? const {},
  );

  var items = [...vocab, ...nonfic];
  if (items.length < cap) {
    final deficit = cap - items.length;
    if (vocab.isNotEmpty && vocab.length < vocabN + deficit) {
      items = [
        ...await _selectVocab(
          grade: grade,
          count: vocabN + deficit,
          random: random,
          vocabLoader: vocabLoader,
          annexEntries: annexEntries,
          grade34Entries: grade34Entries,
        ),
        ...nonfic,
      ];
    } else if (nonfic.isNotEmpty) {
      nonfic = _selectNonfiction(
        grade: grade,
        count: nonficN + deficit,
        random: random,
        units: nonfictionUnits ?? NonfictionCatalog.diagnosticUnits,
        excludeStagedQuestionIds: excludeStagedQuestionIds ?? const {},
      );
      items = [...vocab, ...nonfic];
    }
  }
  if (items.length > cap) items = items.sublist(0, cap);
  return items;
}

Future<List<EntranceSessionItem>> _selectVocab({
  required LearnerGradeChoice grade,
  required int count,
  required Random random,
  EntranceKoreanVocabLoader? vocabLoader,
  List<AnnexGrade12VocabEntry>? annexEntries,
  List<Grade34VocabEntry>? grade34Entries,
}) async {
  if (count <= 0) return const [];
  final range = entranceKoreanVocabRangeFor(grade);
  if (range == EntranceKoreanVocabRange.annex12) {
    final pool =
        annexEntries ??
        [
          for (final level in AnnexGrade12Vocab.levels)
            ...level.questionEntries,
        ];
    return evenSampleByKey(
      pool,
      keyOf: (e) => e.levelId,
      targetCount: count,
      random: random,
    ).map((e) => _annexItem(e, pool, random)).toList();
  }
  if (range == EntranceKoreanVocabRange.grade34) {
    final pool =
        grade34Entries ??
        [for (final level in Grade34Vocab.levels) ...level.questionEntries];
    return evenSampleByKey(
      pool,
      keyOf: (e) => e.levelId,
      targetCount: count,
      random: random,
    ).map((e) => _grade34Item(e, pool, random)).toList();
  }
  final bands = entranceKoreanTrainingBandsFor(grade);
  if (bands.isEmpty) return const [];
  final loader = vocabLoader ?? _defaultVocabLoader;
  final entries = await loader(bands);
  final unique = KoreanVocabularyTrainingRepository.uniqueWords(entries);
  if (unique.isEmpty) return const [];
  return evenSampleByKey(
    unique,
    keyOf: (e) => e.id,
    targetCount: count,
    random: random,
  ).map((e) => _trainingItem(e, unique, random)).toList();
}

Future<List<KoreanVocabularyTrainingEntry>> _defaultVocabLoader(
  List<KoreanVocabularyTrainingBand> bands,
) async {
  final out = <KoreanVocabularyTrainingEntry>[];
  final seen = <String>{};
  for (final band in bands) {
    final list = await KoreanVocabularyTrainingRepository.forBand(band);
    for (final e in list) {
      if (seen.add(e.id)) out.add(e);
    }
  }
  return out;
}

EntranceSessionItem _annexItem(
  AnnexGrade12VocabEntry entry,
  List<AnnexGrade12VocabEntry> pool,
  Random random,
) {
  final correct = entry.childMeaning.trim();
  final distractors = [
    for (final e in pool)
      if (e.id != entry.id &&
          e.childMeaning.trim().isNotEmpty &&
          e.childMeaning.trim() != correct)
        e.childMeaning.trim(),
  ]..shuffle(random);
  final choices = [correct, ...distractors.take(3)]..shuffle(random);
  return EntranceSessionItem(
    levelId: entry.levelId,
    openId: entry.levelId,
    titleKo: entry.word,
    laneTitle: '어휘력',
    area: EntranceArea.koreanVocab,
    kind: EntranceItemKind.mc,
    question: '「${entry.word}」의 뜻으로 알맞은 것은?',
    choices: choices,
    correctIndex: choices.indexOf(correct),
    explanation: correct,
  );
}

EntranceSessionItem _grade34Item(
  Grade34VocabEntry entry,
  List<Grade34VocabEntry> pool,
  Random random,
) {
  final correct = entry.childMeaning.trim();
  final distractors = [
    for (final e in pool)
      if (e.id != entry.id &&
          e.childMeaning.trim().isNotEmpty &&
          e.childMeaning.trim() != correct)
        e.childMeaning.trim(),
  ]..shuffle(random);
  final choices = [correct, ...distractors.take(3)]..shuffle(random);
  return EntranceSessionItem(
    levelId: entry.levelId,
    openId: entry.levelId,
    titleKo: entry.word,
    laneTitle: '어휘력',
    area: EntranceArea.koreanVocab,
    kind: EntranceItemKind.mc,
    question: '「${entry.word}」의 뜻으로 알맞은 것은?',
    choices: choices,
    correctIndex: choices.indexOf(correct),
    explanation: correct,
  );
}

EntranceSessionItem _trainingItem(
  KoreanVocabularyTrainingEntry entry,
  List<KoreanVocabularyTrainingEntry> pool,
  Random random,
) {
  final choices = koreanVocabularyMeaningChoices(
    answer: entry,
    entries: pool,
    random: random,
  );
  final correct = entry.shortMeaning.trim();
  return EntranceSessionItem(
    levelId: entry.id,
    openId: entry.id,
    titleKo: entry.word,
    laneTitle: entry.band.title,
    area: EntranceArea.koreanVocab,
    kind: EntranceItemKind.mc,
    question: '「${entry.word}」의 뜻으로 알맞은 것은?',
    choices: choices,
    correctIndex: choices.indexOf(correct),
    explanation: correct,
  );
}

List<EntranceSessionItem> _selectNonfiction({
  required LearnerGradeChoice grade,
  required int count,
  required Random random,
  required List<NonfictionUnit> units,
  Set<String> excludeStagedQuestionIds = const {},
}) {
  if (count <= 0) return const [];
  if (grade.gradeBand != GradeBand.high &&
      grade != LearnerGradeChoice.none) {
    final staged = pickStagedNonfictionForEntrance(
      grade: grade,
      count: count,
      random: random,
      excludeIds: excludeStagedQuestionIds,
    );
    if (staged.items.isNotEmpty) return staged.items;
  }
  final early = grade.isEarlyElementary;
  final usable = [
    for (final unit in units)
      if ((early ? unit.checkQuestions : unit.passageQuestions).isNotEmpty ||
          unit.checkQuestions.isNotEmpty ||
          unit.passageQuestions.isNotEmpty)
        unit,
  ];
  if (usable.isEmpty) return const [];

  // 단원 사이를 고르게 돌며, 같은 지문에서 2~3문항을 묶을 수 있으면 묶는다.
  final unitOrder = [...usable]..shuffle(random);
  final items = <EntranceSessionItem>[];
  var unitIndex = 0;
  while (items.length < count && unitIndex < unitOrder.length * 4) {
    final unit = unitOrder[unitIndex % unitOrder.length];
    unitIndex++;
    final preferred = early ? unit.checkQuestions : unit.passageQuestions;
    final fallback = early ? unit.passageQuestions : unit.checkQuestions;
    final pool = preferred.isNotEmpty ? preferred : fallback;
    if (pool.isEmpty) continue;
    final clustered = <NonfictionQuestion>[];
    if (!early && pool.length >= 2) {
      final byGroup = <String, List<NonfictionQuestion>>{};
      for (final q in pool) {
        final key = q.passageGroupId ?? '_${q.no}';
        byGroup.putIfAbsent(key, () => []).add(q);
      }
      final groups = byGroup.values.toList()..shuffle(random);
      groups.sort((a, b) => b.length.compareTo(a.length));
      final group = groups.first;
      final take = count - items.length >= 3 && group.length >= 3
          ? 3
          : (group.length >= 2 ? 2 : 1);
      final picked = [...group]..shuffle(random);
      clustered.addAll(picked.take(take));
    }
    if (clustered.isEmpty) {
      clustered.add(pool[random.nextInt(pool.length)]);
    }
    for (final q in clustered) {
      if (items.length >= count) break;
      items.add(_nonfictionItem(unit, q, random));
    }
  }
  return items;
}

EntranceSessionItem _nonfictionItem(
  NonfictionUnit unit,
  NonfictionQuestion question,
  Random random,
) {
  final order = nonfictionShuffledOrder(question.choices.length, random);
  final choices = [for (final i in order) question.choices[i]];
  final explanations = [
    for (final i in order)
      nonfictionRenderChoiceRefs(question.choiceExplanation(i), order),
  ];
  final correctDisplay = order.indexOf(question.answerIndex);
  return EntranceSessionItem(
    levelId: unit.id,
    openId: unit.id,
    titleKo: unit.displayTitle,
    laneTitle: '비문학',
    area: EntranceArea.koreanNonfiction,
    kind: EntranceItemKind.mc,
    question: question.prompt,
    passage: _passageOf(unit, question),
    choices: choices,
    correctIndex: correctDisplay < 0 ? question.answerIndex : correctDisplay,
    choiceExplanations: explanations,
    explanation: nonfictionRenderChoiceRefs(question.explanation, order),
  );
}

String? _passageOf(NonfictionUnit unit, NonfictionQuestion question) {
  if (question.hasLocalPassage) {
    return question.passage.where((l) => l.trim().isNotEmpty).join('\n\n');
  }
  final group = unit.groupById(question.passageGroupId);
  if (group != null) {
    final buf = StringBuffer();
    if (group.intro.trim().isNotEmpty) buf.writeln(group.intro.trim());
    for (final part in group.parts) {
      if (part.tag.isNotEmpty) buf.writeln(part.tag);
      final body = part.paragraphs.where((l) => l.trim().isNotEmpty).join('\n');
      if (body.isNotEmpty) buf.writeln(body);
    }
    final text = buf.toString().trim();
    if (text.isNotEmpty) return text;
  }
  final shared = unit.sharedPassage
      .where((l) => l.trim().isNotEmpty)
      .join('\n\n');
  return shared.isEmpty ? null : shared;
}

class EntranceStagedNonfictionPick {
  const EntranceStagedNonfictionPick({
    required this.items,
    required this.requestedCount,
    required this.reusedCount,
    required this.availableUnusedCount,
  });

  final List<EntranceSessionItem> items;
  final int requestedCount;
  final int reusedCount;
  final int availableUnusedCount;

  bool get hadToReuse => reusedCount > 0;
}

/// 이미 나온 문항은 빼고, 모자라면 그 문항으로 채운다.
EntranceStagedNonfictionPick pickStagedNonfictionForEntrance({
  required LearnerGradeChoice grade,
  required int count,
  required Random random,
  Set<String> excludeIds = const {},
}) {
  if (count <= 0) {
    return const EntranceStagedNonfictionPick(
      items: [],
      requestedCount: 0,
      reusedCount: 0,
      availableUnusedCount: 0,
    );
  }
  final unusedPools = _stagedQuestionPools(grade, exclude: excludeIds);
  final unusedCount =
      unusedPools.values.fold<int>(0, (sum, pool) => sum + pool.length);
  var items = _fillStagedNonfiction(grade, unusedPools, count, random);
  var reused = 0;
  if (items.length < count) {
    final already = {for (final item in items) item.levelId};
    final usedPools = _stagedQuestionPools(
      grade,
      exclude: already,
      onlyIds: excludeIds,
    );
    final extra = _fillStagedNonfiction(
      grade,
      usedPools,
      count - items.length,
      random,
    );
    reused = extra.length;
    items = [...items, ...extra];
  }
  return EntranceStagedNonfictionPick(
    items: items,
    requestedCount: count,
    reusedCount: reused,
    availableUnusedCount: unusedCount,
  );
}

Map<String, List<StagedReadingQuestion>> _stagedQuestionPools(
  LearnerGradeChoice grade, {
  Set<String> exclude = const {},
  Set<String>? onlyIds,
}) {
  final stages = StagedReadingGrade.recommendedStages(grade);
  final units = <StagedReadingUnit>[
    for (final stage in stages)
      ...StagedReadingCatalog.exams('philosophy', stage),
  ];
  final byUnit = <String, List<StagedReadingQuestion>>{};
  for (final unit in units) {
    final pool = [
      for (final question in unit.questions)
        if (question.diagnosticEligible &&
            question.answerIndex >= 0 &&
            question.choices.length >= 2 &&
            !exclude.contains(question.id) &&
            (onlyIds == null || onlyIds.contains(question.id)))
          question,
    ];
    if (pool.isNotEmpty) byUnit[unit.id] = pool;
  }
  return byUnit;
}

List<EntranceSessionItem> _fillStagedNonfiction(
  LearnerGradeChoice grade,
  Map<String, List<StagedReadingQuestion>> byUnit,
  int count,
  Random random,
) {
  if (byUnit.isEmpty || count <= 0) return const [];

  final stages = StagedReadingGrade.recommendedStages(grade);
  final unitById = <String, StagedReadingUnit>{
    for (final stage in stages)
      for (final unit in StagedReadingCatalog.exams('philosophy', stage))
        unit.id: unit,
  };
  final pools = {
    for (final entry in byUnit.entries) entry.key: [...entry.value],
  };
  final unitOrder = pools.keys.toList()..shuffle(random);
  final items = <EntranceSessionItem>[];
  var unitIndex = 0;
  while (items.length < count && unitIndex < unitOrder.length * 4) {
    final unitId = unitOrder[unitIndex % unitOrder.length];
    unitIndex++;
    final pool = pools[unitId];
    final unit = unitById[unitId];
    if (pool == null || pool.isEmpty || unit == null) continue;
    final take = count - items.length >= 3 && pool.length >= 3
        ? 3
        : (count - items.length >= 2 && pool.length >= 2 ? 2 : 1);
    final picked = [...pool]..shuffle(random);
    final chosen = picked.take(take).toList();
    for (final question in chosen) {
      if (items.length >= count) break;
      items.add(_stagedNonfictionItem(unit, question, random));
      pool.remove(question);
    }
    if (pool.isEmpty) pools.remove(unitId);
  }
  return items;
}

EntranceSessionItem _stagedNonfictionItem(
  StagedReadingUnit unit,
  StagedReadingQuestion question,
  Random random,
) {
  final order = List<int>.generate(question.choices.length, (i) => i)
    ..shuffle(random);
  final choices = [for (final i in order) question.choices[i]];
  final correctDisplay = order.indexOf(question.answerIndex);
  final passageLines = unit.passageFor(question);
  final passage = passageLines
      .where((line) => line.trim().isNotEmpty)
      .join('\n\n');
  return EntranceSessionItem(
    levelId: question.id,
    openId: unit.id,
    titleKo: unit.displayTitle,
    laneTitle: '비문학',
    area: EntranceArea.koreanNonfiction,
    kind: EntranceItemKind.mc,
    question: question.prompt,
    passage: passage.isEmpty ? null : passage,
    choices: choices,
    correctIndex: correctDisplay < 0 ? question.answerIndex : correctDisplay,
    explanation: question.explanation,
  );
}
