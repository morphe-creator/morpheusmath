/// 초등 과학 진도 저장. 기존 과학 진도와 섞이지 않게
/// 전용 키 [ElemScienceProgress.storageKey]에 JSON으로 둔다.
library;

import 'dart:convert';

import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ElemSciStage { concept, game, tree, check }

/// 학년 선택 화면의 「이어서 하기」에 쓰는 최근 위치.
class ElemScienceResume {
  const ElemScienceResume({required this.grade, required this.unitId});

  final int grade;
  final String unitId;

  ElemScienceCourse? get course => ElemScienceCourses.byGrade(grade);
  ElemScienceUnit? get unit => ElemScienceCourses.unitById(unitId);
}

class ElemScienceProgress {
  ElemScienceProgress(this._prefs) {
    _load();
  }

  static const storageKey = 'elem_science_progress_v1';

  /// 읽어주기를 초등 과학 첫 방문 때 한 번만 켰는지.
  static const readAloudSeedKey = 'elem_science_progress_v1:read_aloud_seeded';

  /// 마지막으로 연 학년·단원. 진도 JSON과 키를 섞지 않는다.
  static const lastKey = 'elem_science_progress_v1:last';

  final SharedPreferences _prefs;
  final Map<String, int> _stars = {};

  static String stageId(ElemScienceUnit unit, ElemSciStage stage, [String? treeId]) =>
      switch (stage) {
        ElemSciStage.concept => '${unit.id}:concept',
        ElemSciStage.game => '${unit.id}:game',
        ElemSciStage.tree => '${unit.id}:tree:$treeId',
        ElemSciStage.check => '${unit.id}:check',
      };

  void _load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final map = jsonDecode(raw);
      if (map is Map) {
        map.forEach((k, v) {
          if (k is String && v is num) _stars[k] = v.toInt().clamp(0, 3);
        });
      }
    } catch (_) {
      // 깨진 값은 무시하고 새로 시작한다.
    }
  }

  int starsFor(String id) => _stars[id] ?? 0;
  bool isDone(String id) => _stars.containsKey(id);

  /// 더 좋은 기록만 남긴다.
  Future<void> record(String id, int stars) async {
    final best = _stars[id];
    if (best != null && best >= stars) return;
    _stars[id] = stars.clamp(0, 3);
    await _prefs.setString(storageKey, jsonEncode(_stars));
  }

  Future<void> rememberLast(int grade, String unitId) async {
    await _prefs.setString(lastKey, jsonEncode({'grade': grade, 'unitId': unitId}));
  }

  ElemScienceResume? lastResume() {
    final raw = _prefs.getString(lastKey);
    if (raw == null || raw.isEmpty) return inferResume();
    try {
      final map = jsonDecode(raw);
      if (map is Map && map['grade'] is num && map['unitId'] is String) {
        final r = ElemScienceResume(grade: (map['grade'] as num).toInt(), unitId: map['unitId'] as String);
        if (r.unit != null) return r;
      }
    } catch (_) {}
    return inferResume();
  }

  /// 저장된 위치가 없으면, 손댄 단원 다음의 미완료 단원을 고른다.
  ElemScienceResume? inferResume() {
    ElemScienceResume? lastTouched;
    for (final c in ElemScienceCourses.all.where((c) => c.open)) {
      for (final u in c.units) {
        if (doneCount(u) == 0) {
          if (lastTouched != null) {
            return ElemScienceResume(grade: lastTouched.grade, unitId: u.id);
          }
          continue;
        }
        lastTouched = ElemScienceResume(grade: c.grade, unitId: u.id);
      }
    }
    return lastTouched;
  }

  /// 단원 안 단계 수(개념·게임·트리들·확인 평가).
  static int stageCount(ElemScienceUnit unit) => unit.trees.length + 3;

  int doneCount(ElemScienceUnit unit) {
    var n = 0;
    if (isDone(stageId(unit, ElemSciStage.concept))) n++;
    if (isDone(stageId(unit, ElemSciStage.game))) n++;
    for (final t in unit.trees) {
      if (isDone(stageId(unit, ElemSciStage.tree, t.id))) n++;
    }
    if (isDone(stageId(unit, ElemSciStage.check))) n++;
    return n;
  }

  (int done, int total) courseCounts(ElemScienceCourse course) {
    var d = 0;
    var t = 0;
    for (final u in course.units) {
      d += doneCount(u);
      t += stageCount(u);
    }
    return (d, t);
  }

  int unitStars(ElemScienceUnit unit) => starsFor(stageId(unit, ElemSciStage.check));

  bool hasProgress(ElemScienceCourse course) => course.units.any((u) => doneCount(u) > 0);
}
