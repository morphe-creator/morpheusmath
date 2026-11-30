/// 초등 개념·연습 진행 기록(기기 안 SharedPreferences).
///
/// 키: `elem_course_v1:stage:<stageId>` → `passed|best|avgSeconds`
///     `elem_course_v1:seen:<treeId>` → 개념을 끝까지 봤는지.
///     `elem_course_v1:count` → 한 회 문항 수(10·20·30).
///     `elem_course_v1:drill:<트리id 또는 단원id>` → 연산 연습 최고 기록 `count|correct|avgSeconds|totalSeconds`.
///     `elem_course_v1:grade_d:<대단원id>` → 결과 등급 D 누적 횟수(등급 기능에서 새로 쓰는 키).
///     `elem_course_v1:read_aloud` → 문제 읽어주기 켬/끔.
/// 새 키는 기존 진도·별·점수 키와 겹치지 않는다.
library;

import 'package:shared_preferences/shared_preferences.dart';

class ElemStageRecord {
  const ElemStageRecord({
    required this.passed,
    required this.bestCorrect,
    required this.bestAverageSeconds,
  });

  final bool passed;
  final int bestCorrect;
  final double bestAverageSeconds;

  String encode() => '${passed ? 1 : 0}|$bestCorrect|${bestAverageSeconds.toStringAsFixed(2)}';

  static ElemStageRecord? decode(String? raw) {
    if (raw == null) return null;
    final p = raw.split('|');
    if (p.length != 3) return null;
    return ElemStageRecord(
      passed: p[0] == '1',
      bestCorrect: int.tryParse(p[1]) ?? 0,
      bestAverageSeconds: double.tryParse(p[2]) ?? 0,
    );
  }
}

/// 연산 연습 한 회 기록: 문항 수, 맞힌 수, 한 문제 평균 초, 걸린 총 초.
class ElemDrillRecord {
  const ElemDrillRecord({
    required this.count,
    required this.correct,
    required this.averageSeconds,
    required this.totalSeconds,
  });

  final int count;
  final int correct;
  final double averageSeconds;
  final double totalSeconds;

  double get accuracy => count == 0 ? 0 : correct / count;

  /// 분당 맞힌 문제 수(속도).
  double get perMinute => totalSeconds <= 0 ? 0 : correct * 60 / totalSeconds;

  /// 정확도가 높은 쪽, 같으면 평균 시간이 짧은 쪽이 더 좋은 기록.
  bool isBetterThan(ElemDrillRecord? other) {
    if (other == null) return true;
    if (accuracy != other.accuracy) return accuracy > other.accuracy;
    return averageSeconds < other.averageSeconds;
  }

  String encode() =>
      '$count|$correct|${averageSeconds.toStringAsFixed(2)}|${totalSeconds.toStringAsFixed(2)}';

  static ElemDrillRecord? decode(String? raw) {
    if (raw == null) return null;
    final p = raw.split('|');
    if (p.length != 4) return null;
    final count = int.tryParse(p[0]);
    final correct = int.tryParse(p[1]);
    final avg = double.tryParse(p[2]);
    final total = double.tryParse(p[3]);
    if (count == null || correct == null || avg == null || total == null) return null;
    return ElemDrillRecord(count: count, correct: correct, averageSeconds: avg, totalSeconds: total);
  }
}
class ElemProgressStore {
  ElemProgressStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _prefix = 'elem_course_v1';

  static Future<ElemProgressStore> open() async =>
      ElemProgressStore(await SharedPreferences.getInstance());

  ElemStageRecord? stage(String stageId) =>
      ElemStageRecord.decode(_prefs.getString('$_prefix:stage:$stageId'));

  bool passed(String stageId) => stage(stageId)?.passed ?? false;

  bool conceptSeen(String treeId) =>
      _prefs.getBool('$_prefix:seen:$treeId') ?? false;

  Future<void> markConceptSeen(String treeId) =>
      _prefs.setBool('$_prefix:seen:$treeId', true);

  /// 연산 연습 최고 기록(없으면 null). [id]는 소단원(트리) id 또는 대단원 id.
  ElemDrillRecord? drill(String id) =>
      ElemDrillRecord.decode(_prefs.getString('$_prefix:drill:$id'));

  /// 한 회 결과를 저장한다. 이전 최고보다 좋을 때만 바꾸고, 새 최고면 true.
  Future<bool> saveDrill(String id, ElemDrillRecord run) async {
    if (!run.isBetterThan(drill(id))) return false;
    await _prefs.setString('$_prefix:drill:$id', run.encode());
    return true;
  }
  /// 같은 대단원에서 받은 D등급 누적 횟수.
  int gradeDCount(String unitId) => _prefs.getInt('$_prefix:grade_d:$unitId') ?? 0;

  /// D등급을 한 번 더하고 새 누적 횟수를 돌려준다.
  Future<int> addGradeD(String unitId) async {
    final n = gradeDCount(unitId) + 1;
    await _prefs.setInt('$_prefix:grade_d:$unitId', n);
    return n;
  }

  /// 문제 읽어주기(기본 끔).
  bool get readAloud => _prefs.getBool('$_prefix:read_aloud') ?? false;

  Future<void> setReadAloud(bool on) => _prefs.setBool('$_prefix:read_aloud', on);

  /// 한 회 문항 수(10·20·30). 저장값이 없거나 이상하면 10.
  int get questionCount {
    final v = _prefs.getInt('$_prefix:count');
    return const [10, 20, 30].contains(v) ? v! : 10;
  }

  Future<void> setQuestionCount(int count) async {
    if (!const [10, 20, 30].contains(count)) return;
    await _prefs.setInt('$_prefix:count', count);
  }

  /// 한 회 결과를 저장한다. 통과는 한 번 하면 유지하고, 최고 기록만 남긴다.
  Future<void> saveRun(
    String stageId, {
    required bool passed,
    required int correct,
    required double averageSeconds,
  }) async {
    final old = stage(stageId);
    final better = old == null ||
        correct > old.bestCorrect ||
        (correct == old.bestCorrect && averageSeconds < old.bestAverageSeconds);
    final rec = ElemStageRecord(
      passed: passed || (old?.passed ?? false),
      bestCorrect: (old == null || better) ? correct : old.bestCorrect,
      bestAverageSeconds: (old == null || better) ? averageSeconds : old.bestAverageSeconds,
    );
    await _prefs.setString('$_prefix:stage:$stageId', rec.encode());
  }
}
