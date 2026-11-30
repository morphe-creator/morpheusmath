import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 과학학습소 모의시험. 현재 지도에 보이는 존의 연습·심화·시험 문항.
abstract final class ScienceExam {
  ScienceExam._();

  static List<CurriculumExamScope> scopesOf(List<ScienceMapZone> zones) => [
        for (final zone in zones)
          CurriculumExamScope(
            id: zone.id,
            titleKo: zone.titleKo,
            subtitleKo: zone.subtitleKo,
          ),
      ];

  static List<SciencePredictItem> practicePool({
    required List<ScienceMapZone> zones,
    required Iterable<String> zoneIds,
  }) {
    final allowed = zoneIds.toSet();
    final seen = <String>{};
    final out = <SciencePredictItem>[];
    for (final zone in zones) {
      if (!allowed.contains(zone.id)) continue;
      // 역학과 에너지: 대단원마다 그 대단원 통합 모의 보기 은행에서 낸다.
      if (MechEnergyCatalog.isEyZone(zone.id)) {
        for (final item in MechEnergyCatalog.examPool(zone.id)) {
          if (seen.add(item.id)) out.add(item);
        }
        continue;
      }
      for (final level in zone.levels) {
        if (!level.isQuiz) continue;
        for (final item in PhysicsCurriculumPractice.forLevelId(level.id)) {
          if (item.id.isEmpty || !seen.add(item.id)) continue;
          out.add(item);
        }
      }
    }
    return out;
  }

  static CurriculumExamSetupArgs setupArgs({
    required List<ScienceMapZone> zones,
    required Color accent,
  }) {
    return CurriculumExamSetupArgs(
      titleKo: '과학학습소 모의시험',
      subtitleKo: '현재 학습 지도의 대단원에서 출제합니다.',
      theme: CurriculumExamTheme.cosmic,
      accent: accent,
      scopes: scopesOf(zones),
      poolOf: (ids) => practicePool(zones: zones, zoneIds: ids),
      category: StarLedgerCategory.scienceLesson,
      actionLabel: '과학 모의시험',
      contentId: 'science-exam',
      mapRoute: AppRoutes.scienceTraining,
    );
  }
}

