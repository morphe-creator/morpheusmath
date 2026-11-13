import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/study_plan/data/math_study_plan_adapter.dart';
import 'package:morpheusmath/features/study_plan/data/study_plan_repository.dart';
import 'package:morpheusmath/features/study_plan/domain/study_plan_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

StudyPlanDocument _doc(String subjectId, String id) {
  final day = DateTime(2026, 11, 13);
  return StudyPlanDocument(
    id: id,
    subjectId: subjectId,
    gradeBand: GradeBand.middle,
    dailyMinutes: 30,
    restWeekdays: const {},
    startDate: day,
    endDate: day,
    selectedUnitIds: const ['u1'],
    statuses: const {},
    days: const [],
    createdAt: day,
    updatedAt: day,
  );
}

void main() {
  test('saving a history plan does not overwrite the math plan', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.studyPlan: jsonEncode(_doc(MathStudyPlanAdapter.subject, 'math-old').toJson()),
    });
    final prefs = await SharedPreferences.getInstance();
    final repo = StudyPlanRepository(prefs);

    final existing = repo.load();
    expect(existing?.id, 'math-old');

    await repo.save(_doc('history.foundation', 'hist-1'));

    expect(repo.load()?.id, 'math-old');
    expect(repo.loadFor(MathStudyPlanAdapter.subject)?.id, 'math-old');
    expect(repo.loadFor('history.foundation')?.id, 'hist-1');
    expect(repo.loadAll().map((p) => p.id).toSet(), {'math-old', 'hist-1'});
  });
}
