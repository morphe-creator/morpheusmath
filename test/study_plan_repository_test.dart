import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_builder.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('학습 계획은 같은 키로 저장하고 다시 읽는다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = StudyPlanRepository(prefs);
    expect(repo.load(), isNull);

    final now = DateTime(2026, 11, 12, 20, 30);
    final plan = composeStudyPlan(
      id: 'math-1',
      subjectId: 'math',
      gradeBand: GradeBand.middle,
      dailyMinutes: 20,
      restWeekdays: {DateTime.saturday, DateTime.sunday},
      startDate: DateTime(2026, 11, 12),
      endDate: DateTime(2026, 11, 13),
      selectedUnitIds: const ['u1'],
      statuses: {
        'math|u1': StudyUnitStatus(
          subjectId: 'math',
          unitId: 'u1',
          strength: UnitStrength.weak,
          updatedAt: now,
          source: 'diagnostic',
        ),
      },
      clearedUnitIds: const {},
      now: now,
    );
    await repo.save(plan);
    expect(prefs.getString(StorageKeys.studyPlan), isNotEmpty);

    final loaded = repo.load();
    expect(loaded, isNotNull);
    expect(loaded!.id, 'math-1');
    expect(loaded.gradeBand, GradeBand.middle);
    expect(loaded.strengthOf('u1'), UnitStrength.weak);
    expect(loaded.days.length, 2);
    expect(jsonDecode(prefs.getString(StorageKeys.studyPlan)!), isA<Map>());
  });
}