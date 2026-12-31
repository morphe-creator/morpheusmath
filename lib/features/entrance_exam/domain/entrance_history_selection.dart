import 'dart:math';

import 'package:morpheusmath/features/entrance_exam/domain/entrance_exam_models.dart';
import 'package:morpheusmath/features/entrance_exam/domain/entrance_session_item.dart';
import 'package:morpheusmath/features/history/data/history_catalog.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_exam.dart';
import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/history/data/history_world_exam.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 입학시험 역사 은행. HST3 세계사, HST2 중등 한국사, HST1 고등 한국사.
enum EntranceHistoryBank {
  world,
  middleKorean,
  highKorean;

  String get id => switch (this) {
        EntranceHistoryBank.world => 'HST3',
        EntranceHistoryBank.middleKorean => 'HST2',
        EntranceHistoryBank.highKorean => 'HST1',
      };

  String get titleKo => switch (this) {
        EntranceHistoryBank.world => '중2 세계사',
        EntranceHistoryBank.middleKorean => '중3 한국사',
        EntranceHistoryBank.highKorean => '고1 한국사',
      };
}

class EntranceHistoryScope {
  const EntranceHistoryScope({
    required this.bank,
    required this.contentGrade,
    required this.isExact,
    this.noteKo,
  });

  final EntranceHistoryBank bank;
  final LearnerGradeChoice contentGrade;
  final bool isExact;
  final String? noteKo;

  bool get isNearest => !isExact;

  String get labelKo =>
      isExact ? bank.titleKo : '${bank.titleKo} (가장 가까운 과정)';
}

/// 중2 세계사, 중3 한국사, 고1 한국사. 그 밖은 가장 가까운 과정.
/// 초등은 선택 화면에서 숨기므로 여기선 null.
EntranceHistoryScope? entranceHistoryScopeFor(LearnerGradeChoice grade) {
  return switch (grade) {
    LearnerGradeChoice.m2 => const EntranceHistoryScope(
        bank: EntranceHistoryBank.world,
        contentGrade: LearnerGradeChoice.m2,
        isExact: true,
      ),
    LearnerGradeChoice.m3 => const EntranceHistoryScope(
        bank: EntranceHistoryBank.middleKorean,
        contentGrade: LearnerGradeChoice.m3,
        isExact: true,
      ),
    LearnerGradeChoice.h1 => const EntranceHistoryScope(
        bank: EntranceHistoryBank.highKorean,
        contentGrade: LearnerGradeChoice.h1,
        isExact: true,
      ),
    LearnerGradeChoice.m1 => const EntranceHistoryScope(
        bank: EntranceHistoryBank.world,
        contentGrade: LearnerGradeChoice.m2,
        isExact: false,
        noteKo: '중1 과정에는 역사 은행이 없어, 가장 가까운 중2 세계사로 진단해요.',
      ),
    LearnerGradeChoice.h2 || LearnerGradeChoice.h3 => const EntranceHistoryScope(
        bank: EntranceHistoryBank.highKorean,
        contentGrade: LearnerGradeChoice.h1,
        isExact: false,
        noteKo: '고2·고3은 고1 한국사 기준으로 진단해요.',
      ),
    _ => null,
  };
}

/// 세계사 → 중등 한국사 → 고등 한국사. 고1 이상은 더 높은 범위가 없다.
LearnerGradeChoice? entranceHistoryPromotionGrade(LearnerGradeChoice grade) {
  final scope = entranceHistoryScopeFor(grade);
  if (scope == null) return null;
  return switch (scope.bank) {
    EntranceHistoryBank.world => LearnerGradeChoice.m3,
    EntranceHistoryBank.middleKorean => LearnerGradeChoice.h1,
    EntranceHistoryBank.highKorean => null,
  };
}

EntranceStartStep entranceHistoryStartStepFor(LearnerGradeChoice grade) {
  final scope = entranceHistoryScopeFor(grade);
  return EntranceStartStep(grade: scope?.contentGrade ?? grade);
}

EntranceStartStep entranceHistoryResolvedStartStep({
  required LearnerGradeChoice stampedGrade,
  required EntranceVerdict verdict,
}) {
  if (verdict == EntranceVerdict.below) {
    final scope = entranceHistoryScopeFor(stampedGrade);
    if (scope != null) {
      final lower = switch (scope.bank) {
        EntranceHistoryBank.highKorean => LearnerGradeChoice.m3,
        EntranceHistoryBank.middleKorean => LearnerGradeChoice.m2,
        EntranceHistoryBank.world => null,
      };
      if (lower != null) return EntranceStartStep(grade: lower);
    }
    final prev = stampedGrade.previousGrade;
    if (prev != null && prev != LearnerGradeChoice.none) {
      return EntranceStartStep(grade: prev);
    }
  }
  return entranceHistoryStartStepFor(stampedGrade);
}

/// 문항 ID `HST1-111-01-P-1` → 연습 레벨 `HST1-111-01-P`.
String entranceHistoryPracticeLevelId(String itemId) {
  final cut = itemId.lastIndexOf('-P-');
  if (cut >= 0) return itemId.substring(0, cut + 2);
  if (itemId.endsWith('-P')) return itemId;
  return itemId;
}

List<EntranceSessionItem> selectEntranceHistoryItems({
  required LearnerGradeChoice grade,
  required int questionCount,
  required Random random,
  EntranceHistoryScope? scope,
  List<EntranceSessionItem>? poolOverride,
}) {
  final cap = capEntranceQuestionCount(questionCount);
  final resolved = scope ?? entranceHistoryScopeFor(grade);
  if (resolved == null) return const [];
  final pool = poolOverride ?? _poolFor(resolved.bank);
  if (pool.isEmpty) return const [];
  return evenSampleByKey(
    pool,
    keyOf: (item) => item.levelId,
    targetCount: cap,
    random: random,
  );
}

List<EntranceSessionItem> _poolFor(EntranceHistoryBank bank) {
  return switch (bank) {
    EntranceHistoryBank.world => _worldPool(),
    EntranceHistoryBank.middleKorean =>
      _koreanPool(HistoryTree.foundation),
    EntranceHistoryBank.highKorean => _koreanPool(HistoryTree.standard),
  };
}

List<EntranceSessionItem> _worldPool() {
  final out = <EntranceSessionItem>[];
  for (final area in historyWorldAreas) {
    for (final unit in area.units) {
      for (final question in unit.practiceQuestions) {
        if (question.id.isEmpty || question.choices.isEmpty) continue;
        out.add(
          _fromPredict(
            HistoryWorldExam.toPredictItem(question),
            levelId: unit.id,
            titleKo: unit.title,
            laneTitle: area.title,
            passage: question.source,
            shuffle: false,
          ),
        );
      }
    }
  }
  return out;
}

List<EntranceSessionItem> _koreanPool(HistoryTree tree) {
  final out = <EntranceSessionItem>[];
  for (final zone in HistoryExam.zonesOf(tree)) {
    final topics = <String>{};
    for (final level in zone.levels) {
      if (!level.isPractice) continue;
      topics.add(HistoryForest.topicIdOf(level.id));
    }
    for (final topic in topics) {
      for (final item in HistoryPractice.rawForTopic(topic)) {
        if (item.id.isEmpty || item.choices.isEmpty) continue;
        out.add(
          _fromPredict(
            item,
            levelId: entranceHistoryPracticeLevelId(item.id),
            titleKo: topic,
            laneTitle: zone.titleKo,
            shuffle: !item.keepChoiceOrder,
          ),
        );
      }
    }
  }
  return out;
}

EntranceSessionItem _fromPredict(
  SciencePredictItem item, {
  required String levelId,
  required String titleKo,
  required String laneTitle,
  required bool shuffle,
  String? passage,
  Random? random,
}) {
  var choices = List<String>.of(item.choices);
  var correct = item.correctIndex;
  if (shuffle && choices.length >= 2) {
    final rng = random ?? Random(item.id.hashCode);
    final order = List<int>.generate(choices.length, (i) => i)..shuffle(rng);
    choices = [for (final i in order) item.choices[i]];
    correct = order.indexOf(item.correctIndex);
    if (correct < 0) correct = item.correctIndex;
  }
  return EntranceSessionItem(
    levelId: levelId,
    openId: levelId,
    titleKo: titleKo,
    laneTitle: laneTitle,
    area: EntranceArea.history,
    kind: EntranceItemKind.mc,
    question: item.question,
    passage: passage,
    choices: choices,
    correctIndex: correct,
    explanation: item.why,
  );
}
