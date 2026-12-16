/// 고등 선택과학 v2 · 학습 자유이용권 과목 (고등 단원 100 하늘별 · 전단원 = (6 − 1) × 100 = 500, 1단원 맛보기).
///
/// 과목 id: `high_sci_v2.<과목>` (physics1 · chemistry1 · life1 · earth1 · mech), 단원 id = 배지(예: `물리1-01`).
/// 앱 시작 때 [LearningPassSubjects.registerAll](`features/learning_pass/learning_pass_catalog.dart`)에 함께 등록된다.
library;

import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';

import 'high_sci_v2_subjects.dart';

final Map<String, LearningPassSubject> _cache = {};

LearningPassSubject highSciV2PassSubject(HighSciV2Subject s) => _cache.putIfAbsent(
      'high_sci_v2.${s.id}',
      () => LearningPassSubject(
        id: 'high_sci_v2.${s.id}',
        title: s.label,
        tier: LearningPassTier.high,
        unitIds: [for (final u in s.units) u.badge],
        unitTitles: {for (final u in s.units) u.badge: u.title},
        ledgerCategory: StarLedgerCategory.scienceLesson,
      ),
    );

/// 고등 선택과학 5과목 전체.
List<LearningPassSubject> highSciV2PassSubjects() => [for (final s in highSciV2Subjects) highSciV2PassSubject(s)];
