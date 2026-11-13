import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';

final learnerGradeRepositoryProvider = Provider<LearnerGradeRepository>((ref) {
  return LearnerGradeRepository(ref.watch(sharedPreferencesProvider));
});

class LearnerGradeRepository {
  LearnerGradeRepository(this._prefs);

  final SharedPreferences _prefs;

  LearnerGradeChoice? load() {
    return LearnerGradeChoice.tryParse(
      _prefs.getString(StorageKeys.learnerSchoolGrade),
    );
  }

  Future<void> save(LearnerGradeChoice choice) async {
    await _prefs.setString(StorageKeys.learnerSchoolGrade, choice.id);
  }
}
