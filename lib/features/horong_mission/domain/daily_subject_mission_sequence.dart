import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reuses the published practice price, never the permanent pass price.
/// Entitlements are looked up against the same unit keys as the learning lab.
int subjectMissionAttemptCost(LearningPassAccess access) =>
    access.canOpen ? 0 : StarEconomy.practiceLessonCost;

class SubjectMissionCursor {
  SubjectMissionCursor(this.prefs);
  final SharedPreferences prefs;
  static const _done = '@complete';
  String _key(String lane) => 'horong_subject_mission_sequence_v1:' + lane;

  bool isFinished(String lane) => prefs.getString(_key(lane)) == _done;

  String? resume(String lane, List<String> available) {
    final saved = prefs.getString(_key(lane));
    return available.contains(saved) ? saved : null;
  }

  Future<void> didComplete(
    String lane,
    List<String> ordered,
    String current,
  ) async {
    final i = ordered.indexOf(current);
    if (i < 0) return;
    final next = i + 1 < ordered.length ? ordered[i + 1] : _done;
    await prefs.setString(_key(lane), next);
  }
}
