/// 수학 소단원 개념 OX 퀴즈 공통 모델·구성기.
///
/// 흐름: 개념정리 → 개념 OX 퀴즈(이 모듈, 진도 키 `<treeId>/ox`) → 문제 유형 → 총괄평가.
/// 기존 `<treeId>/check`(개념 이해) 키는 건드리지 않는다.
/// 응용·고난도 유형의 선택 끝 OX도 같은 [ElemConceptOxItem] 구조를 쓴다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'elem_hard_relevel_progress.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

/// 소단원 개념 OX 또는 응용·고난도 유형 끝 OX 1문항.
class ElemConceptOxItem {
  const ElemConceptOxItem({
    required this.statement,
    required this.answer,
    required this.reason,
    required this.misconceptionTag,
  });

  final String statement;
  final bool answer;
  final String reason;
  final String misconceptionTag;

  ElemProblem toProblem() => ElemProblem(
        prompt: statement,
        answer: answer ? ElemProblem.oxO : ElemProblem.oxX,
        choices: ElemProblem.oxChoices,
        explanation: reason,
        ox: true,
        misconceptionTags: {
          (answer ? ElemProblem.oxX : ElemProblem.oxO): misconceptionTag,
          ElemProblem.oxUnsure: misconceptionTag,
        },
      );
}

abstract final class ElemConceptOx {
  static const String idSuffix = '/ox';
  static const String title = '개념 OX 퀴즈';
  static const double secondsPerQuestion = 25;

  /// 소단원 개념 OX 진도 키(`<treeId>/ox`).
  static String stageId(String treeId) => '$treeId$idSuffix';

  /// 응용·고난도 개별 유형 끝 OX 진도 키(`<baseTreeId>/adv<N>/type-<k>/ox`).
  static String advancedStageId(
    String baseTreeId,
    int levelNumber,
    int typeIndex,
  ) =>
      '${ElemHardRelevelProgress.resolve('${ElemAdvanced.stageId(baseTreeId, levelNumber)}/type-${typeIndex + 1}')}$idSuffix';

  /// 은행에서 중복 없이 한 회 분량을 뽑는다.
  /// [count]가 은행 길이보다 작으면 O와 X를 가급적 반반에 가깝게 고르게 뽑아 섞는다.
  static List<ElemProblem> buildSet(
    List<ElemConceptOxItem> bank,
    Random random, {
    int? count,
  }) {
    if (bank.isEmpty) return const [];
    final target = count == null ? bank.length : min(count, bank.length);
    if (target <= 0) return const [];
    if (target >= bank.length) {
      final copy = bank.toList()..shuffle(random);
      return [for (final item in copy) item.toProblem()];
    }
    final oItems = [for (final item in bank) if (item.answer) item]..shuffle(random);
    final xItems = [for (final item in bank) if (!item.answer) item]..shuffle(random);
    final wantO = target ~/ 2 + (target.isOdd && random.nextBool() ? 1 : 0);
    var takeO = min(wantO, oItems.length);
    var takeX = min(target - takeO, xItems.length);
    if (takeO + takeX < target) {
      takeO = min(target - takeX, oItems.length);
    }
    final picked = <ElemConceptOxItem>[
      ...oItems.take(takeO),
      ...xItems.take(takeX),
    ]..shuffle(random);
    return [for (final item in picked) item.toProblem()];
  }

  /// 소단원 개념 OX를 기존 [ElemPracticeScreen]에서 그대로 돌릴 수 있는 한 단계짜리 트리.
  static ElemTree treeFor(ElemTree base, List<ElemConceptOxItem> bank) {
    final id = stageId(base.id);
    return ElemTree(
      id: id,
      title: base.title,
      cycle: base.cycle,
      achievementCodes: base.achievementCodes,
      summary: '',
      screens: const [],
      stages: [
        ElemStage(
          id: id,
          kind: ElemStageKind.conceptCheck,
          title: title,
          seconds: secondsPerQuestion,
          typeId: id,
          gen: (random, index) => bank[index % bank.length].toProblem(),
        ),
      ],
    );
  }

  /// 응용·고난도 유형 완료 뒤 붙이는 선택 OX(2~5문항)용 한 단계짜리 트리.
  static ElemTree advancedTree({
    required ElemTree base,
    required ElemAdvancedStep step,
    required int typeIndex,
    required List<ElemConceptOxItem> items,
  }) {
    final id = advancedStageId(base.id, step.level.number, typeIndex);
    final label = '${step.typeTitles[typeIndex]} · 핵심 OX';
    return ElemTree(
      id: id,
      title: base.title,
      cycle: ElemCycle.applied,
      achievementCodes: const [],
      summary: '',
      screens: const [],
      stages: [
        ElemStage(
          id: id,
          kind: ElemStageKind.conceptCheck,
          title: label,
          seconds: secondsPerQuestion,
          typeId: id,
          gen: (random, index) => items[index % items.length].toProblem(),
        ),
      ],
    );
  }
}
