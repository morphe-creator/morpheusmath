/// 초등 학습소·중등 수학학습소의 하늘 별 입장료와 트리 이용권 면제 규칙.
///
/// 이용권 구매·원장 카테고리·부족 안내는 기존 [LessonMasteryStore] /
/// [WalletStarGate] / [StarLedgerCategory.mathLesson] 을 그대로 쓴다.
/// 진도 키(`elem_course_v1`)는 바꾸지 않는다.
library;

import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

/// 학습소에서 별을 내는 입장 종류.
enum ElemLabEntryKind {
  /// 개념정리·유형 예제(개념 보기).
  concept,

  /// 유형 연습 단계.
  practice,

  /// 연산 연습(소단원·대단원).
  drill,

  /// 소단원 총괄평가.
  finalTest,
}

/// 학습소 하늘 별 입장료. 트리 이용권·관리자·이미 본/통과한 항목은 0.
abstract final class ElemLabStarPolicy {
  /// 학년 과정에서 별 없이 열어 주는 앞쪽 1순환 소단원 id.
  /// [StarEconomy.freeLessonChapterCount](2)와 같다.
  static List<String> firstFreeTreeIds(ElemGradeCourse course) {
    final ids = <String>[];
    for (final unit in [
      ...course.unitsForTerm(1),
      ...course.unitsForTerm(2),
    ]) {
      for (final tree in unit.trees) {
        ids.add(tree.id);
        if (ids.length >= StarEconomy.freeLessonChapterCount) return ids;
      }
    }
    return ids;
  }

  static bool isFirstFreeTree(ElemGradeCourse? course, String treeId) {
    if (course == null || treeId.isEmpty) return false;
    return firstFreeTreeIds(course).contains(treeId);
  }

  /// 입장료(하늘 별). 0이면 바로 통과.
  static int entryCost({
    required ElemLabEntryKind kind,
    required bool treeOwned,
    required bool adminBypass,
    required bool teacherTools,
    required bool alreadyOpened,
    required bool firstFree,
  }) {
    if (adminBypass || treeOwned || firstFree) return 0;
    if (teacherTools && alreadyOpened) return 0;
    switch (kind) {
      case ElemLabEntryKind.concept:
        if (alreadyOpened) return 0;
        return StarEconomy.elemLabConceptBlueCost;
      case ElemLabEntryKind.practice:
      case ElemLabEntryKind.finalTest:
        if (alreadyOpened) return 0;
        return StarEconomy.elemLabPracticeBlueCost;
      case ElemLabEntryKind.drill:
        return StarEconomy.elemLabPracticeBlueCost;
    }
  }
}
