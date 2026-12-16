/// 학습소 유형(단계) 사이 이동 · 등급 기록 규칙(초등 · 중등 · 고등 수학학습소 공용).
///
/// - 순서를 건너뛰어 뒤 유형을 먼저 풀어도 그 회의 등급은 그대로 기록한다(최고 등급만 남김).
/// - 「다음 유형」은 바로 다음 칸이 아니라 **아직 통과하지 않은 다음 유형**이다.
///   뒤쪽이 모두 통과면 앞쪽에 남은 유형으로 돌아가고, 모두 통과면 복습 흐름(바로 다음 칸)을 쓴다.
/// - 결과 화면이 목록 화면에 이어서 열어 달라고 돌려주는 값([ElemGoFinal], [ElemGoNextLevel])도 여기 둔다.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';

/// 연습 결과 화면 → 목록 화면: 「이 소단원 총괄평가로 이어서」.
class ElemGoFinal {
  const ElemGoFinal();
}

/// 심화 결과 화면 → 목록 화면: 「다음 레벨(Lv [level])로 이어서」.
class ElemGoNextLevel {
  const ElemGoNextLevel(this.level);

  final int level;
}

abstract final class ElemStageFlow {
  /// [current] 유형을 끝낸 뒤 이어서 할 유형 번호.
  ///
  /// [currentPassed]: 방금 끝낸 회가 통과였는지(저장이 늦어도 바로 반영).
  /// 아직 통과하지 않은 유형을 뒤쪽 → 앞쪽 순으로 찾고, 모두 통과했으면 복습용으로 바로 다음 칸을,
  /// 그것도 없으면 null.
  static int? nextStage(
    List<ElemStage> stages,
    int current,
    bool Function(String stageId) passed, {
    bool currentPassed = false,
  }) {
    final pending = nextPending(stages, current, passed, currentPassed: currentPassed);
    if (pending != null) return pending;
    return current + 1 < stages.length ? current + 1 : null;
  }

  /// 아직 통과하지 않은 유형(방금 끝낸 [current] 제외)을 뒤쪽 → 앞쪽 순으로 찾는다. 없으면 null.
  static int? nextPending(
    List<ElemStage> stages,
    int current,
    bool Function(String stageId) passed, {
    bool currentPassed = false,
  }) {
    bool done(int i) => (i == current && currentPassed) || passed(stages[i].id);
    for (var i = current + 1; i < stages.length; i++) {
      if (!done(i)) return i;
    }
    for (var i = 0; i < current && i < stages.length; i++) {
      if (!done(i)) return i;
    }
    return null;
  }

  /// 방금 끝낸 회를 포함해 모든 유형을 통과했는지.
  static bool allPassed(
    List<ElemStage> stages,
    int current,
    bool Function(String stageId) passed, {
    bool currentPassed = false,
  }) {
    if (stages.isEmpty) return false;
    for (var i = 0; i < stages.length; i++) {
      if (!((i == current && currentPassed) || passed(stages[i].id))) return false;
    }
    return true;
  }

  /// 저장된 등급 글자(S·A·B·C·D) → 등급. 이상하면 null.
  static ElemGrade? gradeOf(String? label) {
    if (label == null) return null;
    for (final g in ElemGrade.values) {
      if (g.label == label) return g;
    }
    return null;
  }

  /// [next]가 [best]보다 좋은 등급인지(S가 가장 좋다). [best]가 없으면 true.
  static bool isBetter(ElemGrade next, ElemGrade? best) => best == null || next.index < best.index;
}
