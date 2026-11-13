import 'package:shared_preferences/shared_preferences.dart';

/// 유치원 수학 놀이의 완료 활동과 난이도를 저장한다.
class EarlyMathProgressRepository {
  EarlyMathProgressRepository(this._prefs);

  final SharedPreferences _prefs;

  static Future<EarlyMathProgressRepository> create() async {
    return EarlyMathProgressRepository(await SharedPreferences.getInstance());
  }

  String _completedKey(String unitId, String activityId) =>
      'early_math_completed_${unitId}_$activityId';

  String _streakKey(String activityId) => 'early_math_streak_$activityId';

  bool isCompleted({required String unitId, required String activityId}) =>
      _prefs.getBool(_completedKey(unitId, activityId)) ?? false;

  Future<void> markCompleted({
    required String unitId,
    required String activityId,
  }) async {
    await _prefs.setBool(_completedKey(unitId, activityId), true);
  }

  int difficultyMax(String activityId) {
    final streak = _prefs.getInt(_streakKey(activityId)) ?? 0;
    return streak >= 5 ? 10 : 5;
  }

  Future<void> recordAnswer({
    required String activityId,
    required bool correct,
  }) async {
    final current = _prefs.getInt(_streakKey(activityId)) ?? 0;
    await _prefs.setInt(_streakKey(activityId), correct ? current + 1 : 0);
  }
}
