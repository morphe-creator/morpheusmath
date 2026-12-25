// 단계별 훈련 카탈로그. 생성 파일을 모은다.

import 'staged_reading_models.dart';
import 'staged_reading_first_field_units.dart';
import 'staged_reading_field_stage2_units.dart';
import 'staged_reading_science_pilot.dart';
import 'staged_reading_science_shadow.dart';
import 'staged_reading_science_magnet.dart';
import 'staged_reading_science_stage2.dart';
import 'staged_reading_science_bridge.dart';
import 'generated/staged_reading_philosophy_stage1.g.dart';
import 'generated/staged_reading_philosophy_stage2.g.dart';
import 'generated/staged_reading_philosophy_stage3.g.dart';
import 'generated/staged_reading_philosophy_stage4.g.dart';
import 'generated/staged_reading_philosophy_stage5.g.dart';
import 'generated/staged_reading_philosophy_stage6.g.dart';
import 'generated/staged_reading_philosophy_stage7.g.dart';
import 'generated/staged_reading_nonfiction_arts.g.dart';
import 'generated/staged_reading_nonfiction_people.g.dart';
import 'generated/staged_reading_nonfiction_science.g.dart';
import 'generated/staged_reading_nonfiction_social_science.g.dart';
import 'generated/staged_reading_nonfiction_technology.g.dart';

/// 단계별 훈련 전체 목록. 분야·단계로 걸러 쓴다.
class StagedReadingCatalog {
  StagedReadingCatalog._();

  static const List<StagedReadingField> fields = StagedReadingField.all;

  static const List<StagedReadingUnit> allUnits = [
    ...kStagedReadingPhilosophyStage1Units,
    ...kStagedReadingPhilosophyStage2Units,
    ...kStagedReadingPhilosophyStage3Units,
    ...kStagedReadingPhilosophyStage4Units,
    ...kStagedReadingPhilosophyStage5Units,
    ...kStagedReadingPhilosophyStage6Units,
    ...kStagedReadingPhilosophyStage7Units,
    kScienceReadingPilot,
    kScienceReadingShadow,
    kScienceReadingMagnet,
    ...kStagedReadingFirstFieldUnits,
    ...kStagedReadingFieldStage2Units,
    kScienceReadingDrying,
    kScienceReadingFaraday,
    kScienceReadingMoon,
    kScienceReadingMoonModel,
    kScienceReadingJupiterNotes,
    ...kStagedReadingNonfictionScienceUnits,
    ...kStagedReadingNonfictionPeopleUnits,
    ...kStagedReadingNonfictionArtsUnits,
    ...kStagedReadingNonfictionSocialScienceUnits,
    ...kStagedReadingNonfictionTechnologyUnits,
  ];

  static List<StagedReadingUnit> unitsFor({
    required String field,
    int? stage,
    bool includeExams = true,
  }) {
    return allUnits
        .where((unit) {
          if (unit.field != field) return false;
          if (stage != null && unit.stage != stage) return false;
          if (!includeExams && unit.isExam) return false;
          return true;
        })
        .toList(growable: false);
  }

  static List<StagedReadingUnit> regularUnits(String field, int stage) {
    return unitsFor(field: field, stage: stage, includeExams: false);
  }

  static List<StagedReadingUnit> exams(String field, int stage) {
    return unitsFor(
      field: field,
      stage: stage,
    ).where((unit) => unit.isExam).toList(growable: false);
  }

  /// 각 단계의 첫 번째 일반 지문인지 확인한다.
  static bool isFirstRegularUnit(StagedReadingUnit unit) {
    if (unit.isExam) return false;
    final regular = regularUnits(unit.field, unit.stage);
    return regular.isNotEmpty && regular.first.id == unit.id;
  }

  static StagedReadingUnit? byId(String id) {
    for (final unit in allUnits) {
      if (unit.id == id) return unit;
    }
    return null;
  }

  static List<int> stagesFor(String field) {
    final stages = <int>{};
    for (final unit in allUnits) {
      if (unit.field == field) stages.add(unit.stage);
    }
    final list = stages.toList()..sort();
    return list;
  }

  /// 입학시험 초등·중등 국어 비문학에 쓸 통합평가 문항.
  static List<StagedReadingQuestion> diagnosticQuestions({
    required String field,
    required Set<int> stages,
  }) {
    final out = <StagedReadingQuestion>[];
    for (final unit in allUnits) {
      if (unit.field != field || !unit.isExam) continue;
      if (!stages.contains(unit.stage)) continue;
      for (final question in unit.questions) {
        if (question.diagnosticEligible &&
            question.answerIndex >= 0 &&
            question.choices.length >= 2) {
          out.add(question);
        }
      }
    }
    return out;
  }

  static int get questionCount =>
      allUnits.fold<int>(0, (sum, unit) => sum + unit.questions.length);

  static int get unitCount => allUnits.where((unit) => !unit.isExam).length;

  static int get examCount => allUnits.where((unit) => unit.isExam).length;

  static StagedReadingUnit? unitOfQuestion(String questionOrUnitId) {
    final direct = byId(questionOrUnitId);
    if (direct != null) return direct;
    for (final unit in allUnits) {
      for (final question in unit.questions) {
        if (question.id == questionOrUnitId) return unit;
      }
    }
    return null;
  }

  /// 같은 분야·단계 안의 진도 번호. 단원 1~12, 통합 평가 A·B는 13·14.
  static int chapterNumber(StagedReadingUnit unit) {
    if (!unit.isExam) return unit.number < 1 ? 1 : unit.number;
    final regular = regularUnits(unit.field, unit.stage);
    final examList = exams(unit.field, unit.stage);
    final index = examList.indexWhere((item) => item.id == unit.id);
    return regular.length + (index < 0 ? 1 : index + 1);
  }

  static int chapterNumberForId(String unitId) {
    final unit = byId(unitId);
    return unit == null ? 1 : chapterNumber(unit);
  }

  static String chapterKeyForId(String unitId) {
    final unit = byId(unitId);
    if (unit == null) return unitId;
    return '${unit.field}|${unit.id}';
  }

  /// 같은 분야의 바로 앞 단원(또는 이전 단계의 마지막 평가).
  static StagedReadingUnit? previousOf(StagedReadingUnit unit) {
    final regular = regularUnits(unit.field, unit.stage);
    final examList = exams(unit.field, unit.stage);
    if (unit.isExam) {
      final index = examList.indexWhere((item) => item.id == unit.id);
      if (index > 0) return examList[index - 1];
      return regular.isEmpty ? _lastOfPreviousStage(unit) : regular.last;
    }
    final index = regular.indexWhere((item) => item.id == unit.id);
    if (index > 0) return regular[index - 1];
    return _lastOfPreviousStage(unit);
  }

  static StagedReadingUnit? _lastOfPreviousStage(StagedReadingUnit unit) {
    final stages = stagesFor(unit.field);
    final pos = stages.indexOf(unit.stage);
    if (pos <= 0) return null;
    final prev = stages[pos - 1];
    final examList = exams(unit.field, prev);
    if (examList.isNotEmpty) return examList.last;
    final regular = regularUnits(unit.field, prev);
    return regular.isEmpty ? null : regular.last;
  }
}
