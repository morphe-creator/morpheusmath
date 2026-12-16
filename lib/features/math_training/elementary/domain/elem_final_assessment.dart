/// 소단원 총괄평가: 소단원([ElemTree])의 유형을 모두 통과하면 열리고,
/// 그 소단원 유형의 문항을 번갈아 섞어 한 회([ElemStage.questionCount])로 묻는다.
///
/// 새 문제 은행을 만들지 않고 기존 단계의 생성기([ElemStage.gen])를 그대로 쓴다.
/// 진도 키는 `elem_course_v1:stage:<트리id>/final` 하나만 새로 생기고,
/// 기존 단계·개념 키와 겹치지 않는다. 중등 학습소도 같은 [ElemTree] 틀이면 그대로 쓴다.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

abstract final class ElemFinalAssessment {
  static const String idSuffix = '/final';
  static const String title = '소단원 총괄평가';

  /// 1순환 소단원(유형이 있는 트리)에만 총괄평가가 있다. 2순환 응용·심화는 그 자체가 마무리다.
  static bool exists(ElemTree t) => t.cycle == ElemCycle.foundation && t.stages.isNotEmpty;

  static String stageId(ElemTree t) => '${t.id}$idSuffix';

  /// 소단원의 모든 유형(단계)을 통과했는지.
  static bool unlocked(ElemTree t, bool Function(String stageId) passed) =>
      exists(t) && t.stages.every((s) => passed(s.id));

  static int passedCount(ElemTree t, bool Function(String stageId) passed) =>
      t.stages.where((s) => passed(s.id)).length;

  /// 연습 화면에 그대로 넘길 한 단계짜리 트리(저장 id는 [stageId]).
  static ElemTree treeFor(ElemTree t) {
    final src = t.stages;
    final seconds = src.map((s) => s.seconds).reduce((a, b) => a + b) / src.length;
    final stage = ElemStage(
      id: stageId(t),
      kind: ElemStageKind.finalAssessment,
      title: title,
      seconds: seconds,
      typeId: stageId(t),
      gen: (random, index) => src[index % src.length].gen(random, index ~/ src.length),
    );
    return ElemTree(
      id: stageId(t),
      title: t.title,
      cycle: t.cycle,
      achievementCodes: t.achievementCodes,
      summary: '',
      screens: const [],
      stages: [stage],
    );
  }
}