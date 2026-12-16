/// 초등 개념·연습 진행 기록(기기 안 SharedPreferences).
///
/// 키: `elem_course_v1:stage:<stageId>` → `passed|best|avgSeconds`
///     `elem_course_v1:seen:<treeId>` → 개념을 끝까지 봤는지.
///     `elem_course_v1:count` → 한 회 문항 수(10·20·30).
///     `elem_course_v1:drill:<트리id 또는 단원id>` → 연산 연습 최고 기록 `count|correct|avgSeconds|totalSeconds`.
///     `elem_course_v1:grade:<stageId>` → 그 유형에서 받은 최고 등급(S·A·B·C·D). 순서를 건너뛰어 푼 유형도 남는다.
///     `elem_course_v1:grade_d:<대단원id>` → 결과 등급 D 누적 횟수(등급 기능에서 새로 쓰는 키).
///     `elem_course_v1:read_aloud` → 문제 읽어주기 켬/끔.
///     `elem_ui_v1:last_lab_elem` / `elem_ui_v1:last_lab_mid` / `elem_ui_v1:last_lab_high` → 학습소 입구 「이어서 하기」 위치.
/// 새 키는 기존 진도·별·점수 키와 겹치지 않는다. 최근 위치는 진도 접두어를 쓰지 않는다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/elem_h1fn_migration.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_h2graph_migration.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_stage_flow.dart';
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
/// 학습소 입구의 최근 학습 위치. 저장 키는 `elem_ui_v1` 이라 진도 키와 겹치지 않는다.
class ElemLabRecent {
  const ElemLabRecent({
    required this.grade,
    this.unitId = '',
    this.treeId = '',
    this.activity = '',
  });

  /// 1~6 초등, 7~9 중1~중3, 10~12 고1~고3.
  final int grade;
  final String unitId;
  final String treeId;

  /// 개념정리, 유형 예제, 유형 연습, 연산 연습, 총괄평가 등.
  final String activity;

  /// 중등(중1~중3)인지. 고등은 [band]로 따로 본다.
  bool get middle => band == ElemLabBand.middle;

  ElemLabBand get band => ElemLabBand.of(grade);

  String get gradeLabel => elemGradeLabel(grade);

  static const String prefix = 'elem_ui_v1';

  /// 예전 호출(초등/중등). 고등은 [keyForBand].
  static String keyFor({required bool middle}) =>
      keyForBand(middle ? ElemLabBand.middle : ElemLabBand.elementary);

  /// 학교급별 최근 위치 키. 초등 · 중등 키는 예전 그대로다.
  static String keyForBand(ElemLabBand band) => '$prefix:last_lab_${band.keyPart}';

  /// `grade|unitId|treeId|activity`
  String encode() => '$grade|$unitId|$treeId|$activity';

  static ElemLabRecent? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final p = raw.split('|');
    if (p.isEmpty) return null;
    final grade = int.tryParse(p[0]);
    if (grade == null || grade < 1 || grade > 12) return null;
    return ElemLabRecent(
      grade: grade,
      unitId: p.length > 1 ? p[1] : '',
      treeId: p.length > 2 ? p[2] : '',
      activity: p.length > 3 ? p.sublist(3).join('|') : '',
    );
  }
}

class ElemProgressStore {
  ElemProgressStore(this._prefs) {
    // 고1 함수 개편(04~06 → 07~15): 예전 진도를 새 소단원으로 한 번만 복사한다(예전 기록은 지우지 않는다).
    ElemH1FnMigration.run(_prefs);
  }

  final SharedPreferences _prefs;

  static const String _prefix = 'elem_course_v1';

  static Future<ElemProgressStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    // 고2 지수 · 로그 / 삼각 그래프 개편(지수로-04 → 06~10, 삼각-03 → 06~10): 예전 진도를 새 소단원으로 한 번만 복사한다(예전 기록은 지우지 않는다).
    ElemH2GraphMigration.run(prefs);
    return ElemProgressStore(prefs);
  }

  ElemStageRecord? stage(String stageId) =>
      ElemStageRecord.decode(_prefs.getString('$_prefix:stage:$stageId'));

  bool passed(String stageId) => stage(stageId)?.passed ?? false;

  /// 한 번이라도 풀어 본 유형인지(통과 여부와 상관없이 기록이 있는지).
  bool attempted(String stageId) => stage(stageId) != null;

  /// 이 유형에서 받은 최고 등급. 기록이 없으면 null.
  ElemGrade? bestGrade(String stageId) =>
      ElemStageFlow.gradeOf(_prefs.getString('$_prefix:grade:$stageId'));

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
    ElemGrade? grade,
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
    // 등급은 순서와 상관없이 그 유형 키에 바로 남긴다(최고 등급만). 두 키를 같은 순간에 쓴다.
    final g = grade;
    await Future.wait([
      _prefs.setString('$_prefix:stage:$stageId', rec.encode()),
      if (g != null && ElemStageFlow.isBetter(g, bestGrade(stageId)))
        _prefs.setString('$_prefix:grade:$stageId', g.label),
    ]);
  }

  /// 이 학습소 입구의 최근 위치. 없으면 null. 진도 키는 읽지 않는다.
  ElemLabRecent? lastLab({bool middle = false, ElemLabBand? band}) {
    final b = band ?? (middle ? ElemLabBand.middle : ElemLabBand.elementary);
    final recent = ElemLabRecent.decode(_prefs.getString(ElemLabRecent.keyForBand(b)));
    return recent != null && recent.band == b ? recent : null;
  }

  /// 최근 위치를 저장한다. 초등 · 중등 · 고등은 키를 따로 쓴다.
  Future<void> saveLastLab(ElemLabRecent recent) => _prefs.setString(
        ElemLabRecent.keyForBand(recent.band),
        recent.encode(),
      );
}
