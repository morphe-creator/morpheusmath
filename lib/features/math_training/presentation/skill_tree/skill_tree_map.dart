import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/homework_play_session.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_levels.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/data/elementary_foundation_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_divisor_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_statistics_levels.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/equation_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band_theme.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';
import 'package:morpheusmath/features/math_training/domain/math_level_progression.dart';
import 'package:morpheusmath/features/math_training/domain/operation_category_l10n.dart';
import 'package:morpheusmath/features/math_training/data/concept_revised_ids.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/concept_revised_mark.dart';
import 'package:morpheusmath/features/math_training/presentation/skill_tree/level_detail_dialog.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

bool _mathLevelCleared(Map<String, int?> bestScores, String levelId) =>
    bestScores[levelId] != null;

bool _mathRowUnlocked({
  required List<SkillLevelDefinition> levels,
  required int index,
  required bool unlockAll,
  required Map<String, int?> bestScores,
  required Set<String> directUnlocks,
  List<List<SkillLevelDefinition>> legacySegments = const [],
}) {
  if (index < 0 || index >= levels.length || !levels[index].implemented) {
    return false;
  }
  if (index >= 0 &&
      index < levels.length &&
      directUnlocks.contains(levels[index].id)) {
    return true;
  }
  if (index >= 0 &&
      index < levels.length &&
      HomeworkPlaySession.allowsStage(levels[index].id)) {
    return true;
  }
  bool isCleared(String levelId) => _mathLevelCleared(bestScores, levelId);
  if (isMathLevelUnlocked(
    levels: levels,
    index: index,
    unlockAll: unlockAll,
    isCleared: isCleared,
  )) {
    return true;
  }
  // 줄을 합치거나 순서를 바꾸기 전 순서로 열려 있던 칸은 다시 잠그지 않는다.
  return legacySegments.isNotEmpty &&
      isMathLevelUnlockedByLegacyOrder(
        levelId: levels[index].id,
        legacySegments: legacySegments,
        isCleared: isCleared,
      );
}

Future<void> _mathNodeTap(
  BuildContext context, {
  required List<SkillLevelDefinition> levels,
  required int index,
  required bool unlockAll,
  required Map<String, int?> bestScores,
  required Set<String> directUnlocks,
  required int treeContentCount,
  List<List<SkillLevelDefinition>> legacySegments = const [],
}) {
  if (_mathRowUnlocked(
    levels: levels,
    index: index,
    unlockAll: unlockAll,
    bestScores: bestScores,
    directUnlocks: directUnlocks,
    legacySegments: legacySegments,
  )) {
    showLevelDetailDialog(context, levels[index]);
    return Future<void>.value();
  }

  final level = levels[index];
  if (!level.implemented) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(ContentProgression.lockedMessageKo)),
    );
    return Future<void>.value();
  }

  return _purchaseDirectMathLevel(
    context,
    level: level,
    treeContentCount: treeContentCount,
  );
}

Future<void> _purchaseDirectMathLevel(
  BuildContext context, {
  required SkillLevelDefinition level,
  required int treeContentCount,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final prefs = container.read(sharedPreferencesProvider);
  final wallet = container.read(gamificationRepositoryProvider);
  final cost = ContentProgression.directUnlockCost(
    wholeTreeCost: StarEconomy.mathTreePassRedCost,
    activeContentCount: treeContentCount,
  );
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('레벨 바로 열기'),
      content: Text(
        '순서대로 클리어하지 않아도 이 레벨을 바로 열 수 있어요.\n\n'
        '만능별 $cost개를 사용해 열까요?\n'
        '현재 보유: 만능별 ${wallet.redStars}개',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: wallet.redStars < cost
              ? null
              : () => Navigator.of(dialogContext).pop(true),
          child: Text('만능별 $cost개로 열기'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final spent = await wallet.spendStars(
    StarKind.red,
    cost,
    category: StarLedgerCategory.mathLesson,
    labelKo: '수학 레벨 바로 해금',
    contentId: level.id,
  );
  if (!spent) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('만능별이 부족해요.')));
    }
    return;
  }
  await ContentProgression.addDirectUnlock(prefs, level.id);
  container.read(cloudSyncServiceProvider).pushTreePasses().ignore();
  container.read(skillTreeRefreshProvider.notifier).refresh();
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${level.titleKo} 레벨을 바로 열었어요.')));
    showLevelDetailDialog(context, level);
  }
}

/// 학습 이름이 들어가는 줄은 칸을 조금 넓혀 이름이 칸 안에 들어가게 한다.
const _learningNameNodeScale = 1.45;

double _learningNameNodeWidth(List<SkillLevelDefinition> levels, double base) {
  if (levels.isNotEmpty && levels.every(skillTreeLearningName)) {
    return base * _learningNameNodeScale;
  }
  return base;
}

/// 4행(덧셈·뺄셈·곱셈·나눗셈) × 가로(Lv1→Lv2→…) 슬라이드 스킬트리
class SkillTreeMap extends StatefulWidget {
  const SkillTreeMap({
    super.key,
    required this.levels,
    required this.gradeBand,
    required this.onGradeBandTap,
    this.bestGrades = const {},
    this.bestScores = const {},
    this.bestAvgTimes = const {},
    this.showScoresOnNodes = false,
    this.onScoreCheckTap,
    this.categoryOrder,
    this.geometrySections,
    this.equationSections,
    this.lanes,
    this.wrongPoolCount = 0,
    this.onWrongPoolTap,
    this.unlockAll = false,
  });

  final List<SkillLevelDefinition> levels;
  final GradeBand gradeBand;
  final VoidCallback onGradeBandTap;
  final Map<String, MathGrade?> bestGrades;
  final Map<String, int?> bestScores;
  final Map<String, double?> bestAvgTimes;
  final bool showScoresOnNodes;
  final VoidCallback? onScoreCheckTap;
  final List<OperationCategory>? categoryOrder;
  final List<GeometrySkillTreeSection>? geometrySections;
  final List<EquationSkillTreeSection>? equationSections;

  /// 진도별 보기: 교과서 단원 한 줄씩. 있으면 개념 카테고리 행을 대체한다.
  final List<SkillTreeLane>? lanes;
  final int wrongPoolCount;
  final VoidCallback? onWrongPoolTap;

  /// 관리자/테스터 전체 해금. false면 행(레인) 내 순차 해금.
  final bool unlockAll;

  @override
  State<SkillTreeMap> createState() => _SkillTreeMapState();
}

class _SkillTreeMapState extends State<SkillTreeMap> {
  // 상대 크기 (디바이스 해상도 기준) - 오버플로우 방지
  double get _nodeGapX => scaled(context, 6);
  double get _connectorWidth => scaled(context, 14);
  double get _treeVerticalPadding => 2.0; // 트리 세로 공간 최대 확보 (고정 소량 유지)

  final _scrollController = ScrollController();

  List<OperationCategory> get _categories {
    OperationCategory displayCategoryFor(SkillLevelDefinition level) =>
        _displayCategory(level);

    // 초등 "수와 연산" 트리 전용 (사용자 요청): 3열
    // 1열: 덧셈과 뺄셈 (정수 기본 → 소수 → 분수)
    // 2열: 곱셈과 나눗셈 (정수 → 소수 → 분수)
    // 3열: 여러가지 수 (수의 개념 + 자리값 선두 + 백분율/패턴 등)
    if (widget.gradeBand == GradeBand.elementary && _isElementaryNumbersTree) {
      const desiredOrder = [
        OperationCategory.addition,
        OperationCategory.multiplication,
        OperationCategory.placeValue,
      ];
      final present = <OperationCategory>{};
      for (final level in widget.levels) {
        present.add(displayCategoryFor(level));
      }
      return desiredOrder.where(present.contains).toList();
    }

    if (widget.categoryOrder != null) {
      final seen = <OperationCategory>{};
      return widget.categoryOrder!
          .where(
            (cat) => widget.levels.any((l) => displayCategoryFor(l) == cat),
          )
          .where(seen.add)
          .toList();
    }
    final seen = <OperationCategory>{};
    final result = <OperationCategory>[];
    for (final level in widget.levels) {
      final category = displayCategoryFor(level);
      if (seen.add(category)) {
        result.add(category);
      }
    }
    return result;
  }

  OperationCategory _displayCategory(SkillLevelDefinition level) {
    if (widget.gradeBand == GradeBand.high &&
        level.tab == MathSkillTab.probability &&
        level.category == OperationCategory.permutation) {
      return OperationCategory.combination;
    }

    // 중등 수와 연산: 곱셈공식&인수분해는 약수·배수 행에 이어서
    if (widget.gradeBand == GradeBand.middle &&
        (level.category == OperationCategory.multiplicationFormulas ||
            level.category == OperationCategory.factorization)) {
      return OperationCategory.divisorMultiple;
    }

    if (widget.gradeBand != GradeBand.elementary || !_isElementaryNumbersTree) {
      return level.category;
    }

    // 1열: 덧셈과 뺄셈 (정수 기본 → 소수 → 분수)
    if (level.category == OperationCategory.addition ||
        level.category == OperationCategory.subtraction) {
      return OperationCategory.addition;
    }

    // 2열: 곱셈과 나눗셈 (구간마다 곱셈 → 나눗셈)
    if (level.category == OperationCategory.multiplication ||
        level.category == OperationCategory.division) {
      return OperationCategory.multiplication;
    }

    // 3열: 여러가지 수 (수의 개념 포함, 자리값 선두)
    if (level.category == OperationCategory.placeValue ||
        level.category == OperationCategory.negativeNumber ||
        level.category == OperationCategory.fractionConcept ||
        level.category == OperationCategory.percent ||
        level.category == OperationCategory.pattern ||
        level.category == OperationCategory.divisorMultiple ||
        level.category == OperationCategory.ratio) {
      return OperationCategory.placeValue;
    }

    return level.category;
  }

  String? _categoryLabelOverride(OperationCategory category) {
    if (widget.gradeBand == GradeBand.elementary && _isElementaryNumbersTree) {
      switch (category) {
        case OperationCategory.addition:
          return '덧셈과 뺄셈';
        case OperationCategory.multiplication:
          return '곱셈과 나눗셈';
        case OperationCategory.placeValue:
          return '여러가지 수';
        default:
          return null;
      }
    }
    if (widget.gradeBand == GradeBand.high &&
        category == OperationCategory.combination) {
      return '순열·조합';
    }
    if (widget.gradeBand == GradeBand.middle &&
        category == OperationCategory.expressionCalculation &&
        widget.levels.any((l) => l.id.startsWith('M-IRR-'))) {
      return '무리수';
    }
    if (widget.levels.any((l) => l.id.startsWith('PE-'))) {
      switch (category) {
        case OperationCategory.divisorMultiple:
          return '소인수분해';
        case OperationCategory.greatestCommonDivisor:
          return '최대공약수';
        case OperationCategory.leastCommonMultiple:
          return '최소공배수';
        case OperationCategory.polynomial:
          return '1단원 종합';
        default:
          return null;
      }
    }
    if (widget.gradeBand == GradeBand.middle &&
        category == OperationCategory.divisorMultiple &&
        widget.levels.any(
          (l) =>
              l.category == OperationCategory.multiplicationFormulas ||
              l.category == OperationCategory.factorization,
        )) {
      return '약수·배수 · 곱셈공식';
    }
    // 2022 공수2 vs 대수 — 함수 탭 줄기 라벨
    if (widget.gradeBand == GradeBand.high) {
      switch (category) {
        case OperationCategory.functionGeneral:
          return '공수2 · 함수의 일반';
        case OperationCategory.rationalFunction:
          return '공수2 · 유리함수';
        case OperationCategory.radicalFunction:
          return '공수2 · 무리함수';
        case OperationCategory.exponentialLog:
          return '대수 · 지수·로그';
        case OperationCategory.sets:
          return '공수2 · 집합';
        case OperationCategory.proposition:
          return '공수2 · 명제';
        case OperationCategory.planeCoordinate:
          return '공수2 · 평면좌표';
        case OperationCategory.lineEquation:
          return '공수2 · 직선의 방정식';
        case OperationCategory.circleGeometry:
          return '공수2 · 원의 방정식';
        case OperationCategory.figureMotion:
          return '공수2 · 도형의 이동';
        default:
          break;
      }
    }
    return null;
  }

  bool get _isElementaryNumbersTree {
    final order = widget.categoryOrder;
    if (order == null) return false;
    // 초등 "수와 연산" 탭 3열: 덧셈과 뺄셈 / 곱셈과 나눗셈 / 여러가지 수
    return order.contains(OperationCategory.placeValue) ||
        order.contains(OperationCategory.percent) ||
        order.contains(OperationCategory.pattern) ||
        order.contains(OperationCategory.additionSubtraction);
  }

  /// 덧셈·뺄셈 / 곱셈·나눗셈 열 구간 정렬 (레벨 id·문제 생성기는 그대로)
  List<SkillLevelDefinition> _getOrderedLevelsForDisplayCategory(
    List<SkillLevelDefinition> rawLevels,
    OperationCategory displayCategory,
  ) {
    if (displayCategory == OperationCategory.addition) {
      return orderElementaryAddSubLevels(rawLevels);
    }
    if (displayCategory == OperationCategory.multiplication) {
      return orderElementaryMulDivLevels(rawLevels);
    }
    if (displayCategory == OperationCategory.coordinatePlane ||
        displayCategory == OperationCategory.linearFunction ||
        displayCategory == OperationCategory.quadraticFunction) {
      return orderMiddleFunctionLevels(rawLevels, displayCategory);
    }
    if (widget.gradeBand == GradeBand.middle &&
        displayCategory == OperationCategory.divisorMultiple) {
      return orderMiddleDivisorThenFormulas(rawLevels);
    }
    if (widget.gradeBand == GradeBand.middle &&
        displayCategory == OperationCategory.additionSubtraction) {
      return orderMiddleAddSubLevels(rawLevels);
    }
    if (widget.gradeBand == GradeBand.middle &&
        displayCategory == OperationCategory.multiplicationDivision) {
      return orderMiddleMulDivLevels(rawLevels);
    }
    return rawLevels;
  }

  int get _rowCount {
    final lanes = widget.lanes;
    if (lanes != null && lanes.isNotEmpty) {
      return lanes.length.clamp(1, 8);
    }
    if (widget.equationSections != null) {
      return widget.equationSections!.length.clamp(1, 8);
    }
    if (widget.geometrySections != null) {
      return widget.geometrySections!.length.clamp(1, 8);
    }
    return _categories.length.clamp(1, 8);
  }

  Color _geometryBranchTint(GeometrySkillBranch branch) => switch (branch) {
    GeometrySkillBranch.pointLinePlane => const Color(0xFF4DD0E1),
    GeometrySkillBranch.triangle => const Color(0xFFFFCC80),
    GeometrySkillBranch.quadrilateral => const Color(0xFF90CAF9),
    GeometrySkillBranch.circle => const Color(0xFFCE93D8),
    GeometrySkillBranch.solid => const Color(0xFFA5D6A7),
  };

  Color _equationBranchTint(EquationSkillBranch branch) => switch (branch) {
    EquationSkillBranch.elementaryBoxAddition => const Color(0xFF81C784),
    EquationSkillBranch.elementaryBoxSubtraction => const Color(0xFF64B5F6),
    EquationSkillBranch.elementaryBoxMulDiv => const Color(0xFFFFB74D),
    EquationSkillBranch.elementaryBoxBridge => const Color(0xFFBA68C8),
    EquationSkillBranch.elementaryExpressionCalculation => const Color(
      0xFFFFA726,
    ),
    EquationSkillBranch.elementaryInequalityComparison => const Color(
      0xFF26A69A,
    ),
    EquationSkillBranch.expressionAdditionSubtraction => const Color(
      0xFF81C784,
    ),
    EquationSkillBranch.expressionMultiplicationDivision => const Color(
      0xFFFFB74D,
    ),
    EquationSkillBranch.expressionExponents => const Color(0xFF4DB6AC),
    EquationSkillBranch.expressionCalculation => const Color(0xFFFFA726),
    EquationSkillBranch.linearEquation => const Color(0xFF7986CB),
    EquationSkillBranch.systemEquation => const Color(0xFFF06292),
    EquationSkillBranch.linearInequality => const Color(0xFF4DB6AC),
    EquationSkillBranch.quadraticEquation => const Color(0xFF4FC3F7),
  };

  Color _categoryTint(OperationCategory category) => switch (category) {
    OperationCategory.addition => const Color(0xFF81C784),
    OperationCategory.subtraction => const Color(0xFF64B5F6),
    OperationCategory.multiplication => const Color(0xFFFFB74D),
    OperationCategory.division => const Color(0xFFBA68C8),
    OperationCategory.exponents => const Color(0xFF4DB6AC),
    OperationCategory.monomialCalculation => const Color(0xFF26A69A),
    OperationCategory.polynomialCalculation => const Color(0xFFFFA726),
    OperationCategory.basicEquation => const Color(0xFF7986CB),
    OperationCategory.distributiveEquation => const Color(0xFF9575CD),
    OperationCategory.fractionEquation => const Color(0xFF4FC3F7),
    OperationCategory.systemEquation => const Color(0xFFF06292),
    OperationCategory.linearInequality => const Color(0xFF4DB6AC),
    OperationCategory.quadraticEquation => const Color(0xFF4FC3F7),
    OperationCategory.countingPrinciple => const Color(0xFFCE93D8),
    OperationCategory.statistics => const Color(0xFF4DB6AC),
    OperationCategory.probability => const Color(0xFF66BB6A),
    OperationCategory.permutation => const Color(0xFFAB47BC),
    OperationCategory.combination => const Color(0xFFEC407A),
    OperationCategory.polynomial => const Color(0xFFFFB74D),
    OperationCategory.coordinatePlane => const Color(0xFF80DEEA),
    OperationCategory.linearFunction => const Color(0xFF90CAF9),
    OperationCategory.quadraticFunction => const Color(0xFF4FC3F7),
    OperationCategory.arithmeticSequence => const Color(0xFFAED581),
    OperationCategory.geometricSequence => const Color(0xFFFFCC80),
    OperationCategory.sigma => const Color(0xFF80CBC4),
    OperationCategory.lineSegmentRay => const Color(0xFF4DD0E1),
    OperationCategory.segmentDistance => const Color(0xFF81D4FA),
    OperationCategory.planeCoordinate => const Color(0xFF4FC3F7),
    OperationCategory.lineEquation => const Color(0xFF29B6F6),
    OperationCategory.figureMotion => const Color(0xFF26C6DA),
    OperationCategory.proposition => const Color(0xFFAB47BC),
    OperationCategory.verticalAngles => const Color(0xFFFFCC80),
    OperationCategory.pointLinePlane => const Color(0xFFCE93D8),
    OperationCategory.parallelAngles => const Color(0xFFA5D6A7),
    OperationCategory.triangleCongruence => const Color(0xFF90CAF9),
    OperationCategory.rightTriangleCongruence => const Color(0xFF81D4FA),
    OperationCategory.isoscelesTriangle => const Color(0xFFFFCC80),
    OperationCategory.circumcenterProof => const Color(0xFFCE93D8),
    OperationCategory.circumcenterAngle => const Color(0xFFBA68C8),
    OperationCategory.triangleCenters => const Color(0xFFAED581),
    OperationCategory.pythagoreanTheorem => const Color(0xFF4FC3F7),
    OperationCategory.specialRightTriangle => const Color(0xFF4DD0E1),
    OperationCategory.trigonometry => const Color(0xFFFFB74D),
    OperationCategory.triangleSimilarity => const Color(0xFF9575CD),
    // 초등 기초 (중학교 브릿지) 색상 - 차분하고 신뢰감 있는 톤
    OperationCategory.placeValue => const Color(0xFF90A4AE),
    OperationCategory.negativeNumber => const Color(0xFF78909C),
    OperationCategory.fractionConcept => const Color(0xFF7E57C2),
    OperationCategory.ratio => const Color(0xFF26A69A),
    OperationCategory.pattern => const Color(0xFF66BB6A),
    OperationCategory.measurement => const Color(0xFFFF8A65),
    OperationCategory.divisorMultiple => const Color(0xFF5C6BC0),
    OperationCategory.greatestCommonDivisor => const Color(0xFF3949AB),
    OperationCategory.leastCommonMultiple => const Color(0xFF7986CB),
    OperationCategory.elementaryTriangle => const Color(0xFFFFB74D),
    OperationCategory.additionSubtraction => const Color(0xFF81C784),
    OperationCategory.multiplicationDivision => const Color(0xFFFFB74D),
    OperationCategory.multiplicationFormulas => const Color(0xFFFFA726),
    OperationCategory.factorization => const Color(0xFFFF8A65),
    OperationCategory.expressionCalculation => const Color(0xFFFFA726),
    OperationCategory.sets => const Color(0xFF7E57C2),
    OperationCategory.percent => const Color(0xFF26A69A),
    OperationCategory.complexNumber => const Color(0xFF5C6BC0),
    OperationCategory.matrices => const Color(0xFF78909C),
    OperationCategory.functionGeneral => const Color(0xFF7986CB),
    OperationCategory.rationalExpression => const Color(0xFF9575CD),
    OperationCategory.rationalFunction => const Color(0xFF5E35B1),
    OperationCategory.radicalExpression => const Color(0xFF4DB6AC),
    OperationCategory.radicalFunction => const Color(0xFF00695C),
    OperationCategory.exponentialLog => const Color(0xFFE57373),
    OperationCategory.limit => const Color(0xFF42A5F5),
    OperationCategory.continuity => const Color(0xFF26A69A),
    OperationCategory.derivative => const Color(0xFFFFA726),
    OperationCategory.integral => const Color(0xFF66BB6A),
    _ => const Color(0xFFB0BEC5),
  };

  String _nodeLabel(SkillLevelDefinition level) {
    if (level.category == OperationCategory.multiplication &&
        level.id.startsWith('mul_')) {
      final table = int.tryParse(level.id.replaceFirst('mul_', ''));
      if (table != null) return '×$table';
    }
    if (level.category == OperationCategory.division &&
        level.id.startsWith('div_') &&
        !level.id.startsWith('div_adv_')) {
      final table = int.tryParse(level.id.replaceFirst('div_', ''));
      if (table != null) return '÷$table';
    }
    if (level.id.startsWith('div_adv_')) {
      return switch (level.id) {
        'div_adv_01' => '÷두자리',
        'div_adv_02' => '÷두자리R',
        'div_adv_03' => '÷세자리',
        'div_adv_04' => '÷세자리R',
        _ => '÷심화',
      };
    }

    // 덧셈·뺄셈 열: 줄 안 순번(1, 2, 3…)이 단조 증가.
    // E-ADD/E-SUB도 이 순번을 써야 하므로 E-XXX-NN 규칙보다 먼저 본다.
    if (_isElementaryNumbersTree &&
        _displayCategory(level) == OperationCategory.addition) {
      final seq = elementaryAddSubDisplayIndex(level.id);
      if (level.category == OperationCategory.addition) {
        return seq > 0 ? 'Lv$seq' : 'Lv${level.levelNumber}';
      }
      if (level.category == OperationCategory.subtraction) {
        return seq > 0 ? 'Lv$seq' : 'Lv${level.levelNumber}';
      }
    }

    // 초등 「네모와 덧셈·뺄셈」 합친 줄: ID 번호 대신 줄 안 순서대로 Lv1~6.
    if (level.id.startsWith('E-EQ-')) {
      final display = elementaryBoxAdditionDisplayLevel(level.id);
      if (display != null) return 'Lv$display';
    }

    // 중등 자료와 통계: 2022 학습 순서대로 Lv1~
    if (level.id.startsWith('M-ST-')) {
      final display = middleStatisticsDisplayLevel(level.id);
      if (display != null) return 'Lv$display';
    }

    // 초등 E-XXX-NN 계열: 약칭 대신 LvN 으로 통일 (소제목은 아래 줄)
    final eMatch = RegExp(r'^E-[A-Z]+-(\d+)$').firstMatch(level.id);
    if (eMatch != null) return 'Lv${int.parse(eMatch.group(1)!)}';

    // 분수·소수 곱셈·나눗셈 전용 짧은 명칭 (트리 표시용) - 통일 스타일
    if (level.id.startsWith('E-FM-')) {
      final num = level.id.substring(5);
      return '분수곱$num';
    }
    if (level.id.startsWith('E-FD-')) {
      final num = level.id.substring(5);
      return '분수나눗$num';
    }
    if (level.id.startsWith('E-DM-')) {
      final num = level.id.substring(5);
      return '소수곱$num';
    }
    if (level.id.startsWith('E-DD-')) {
      final num = level.id.substring(5);
      return '소수나눗$num';
    }

    // 비와 비율 / 백분율 보강 전용 짧은 명칭 (트리 표시용) - 통일 스타일
    if (level.id.startsWith('E-RT-')) {
      final num = level.id.substring(5);
      return '비율$num';
    }
    if (level.id.startsWith('E-PCT-')) {
      final num = level.id.substring(5);
      return '백분율$num';
    }

    // 식 만들기 + 대입 보강 전용 짧은 명칭 - 통일 스타일
    if (level.id.startsWith('E-EX-')) {
      final num = level.id.substring(5);
      return '식대입$num';
    }

    // 대소비교 부등식 전용 짧은 명칭
    if (level.id.startsWith('E-INEQ-')) {
      final num = level.id.substring(7);
      return switch (num) {
        '01' => '1의자리',
        '02' => '10의자리',
        '03' => '100의자리',
        '04' => '덧셈비교',
        '05' => '뺄셈비교',
        '06' => '곱셈비교',
        '07' => '나눗비교',
        _ => '부등식$num',
      };
    }

    // 곱셈·나눗셈 (E-MUL/E-DIV) 및 패턴(E-PAT) 전용 짧은 명칭 - lv1(약칭) 통일 스타일 (2열/3열)
    if (level.id.startsWith('E-MUL-')) {
      final num = level.id.substring(5);
      return '곱셈$num';
    }
    if (level.id.startsWith('E-DIV-')) {
      final num = level.id.substring(5);
      return '나눗셈$num';
    }
    if (level.id.startsWith('E-PAT-')) {
      final num = level.id.substring(5);
      return '규칙$num';
    }

    if (level.id.startsWith('E-QUAD-')) {
      final num = level.id.substring(6);
      return '사각$num';
    }
    if (level.id.startsWith('E-TRM-')) {
      final num = level.id.substring(5);
      return '삼각측$num';
    }
    if (level.id.startsWith('E-CIR-')) {
      final num = level.id.substring(5);
      return '원측$num';
    }
    if (level.id.startsWith('E-SOL-')) {
      final num = level.id.substring(5);
      return '입체$num';
    }
    if (level.id.startsWith('E-GEO-')) {
      final num = level.id.substring(5);
      return '삼각$num';
    }
    if (level.id.startsWith('E-SYM-')) {
      final num = level.id.substring(5);
      return '대칭$num';
    }
    if (level.id.startsWith('E-SHP-')) return '모양1';
    if (level.id.startsWith('E-CMP-')) return '비교1';

    // 식의 계산 (네모 방정식) 전용 짧은 명칭 (사용자 요청: 네모와 덧셈1, 네모와 덧셈문장1 등 lv1(약칭)(간단한명칭) 통일)
    if (level.id.startsWith('E-EQ-')) {
      final num = level.id.substring(5);
      if (num == '01') return '네모와 덧셈1';
      if (num == '02') return '네모와 뺄셈1';
      if (num == '03') return '네모와 곱셈1';
      if (num == '04') return '네모와 나눗셈1';
      if (num == '05') return '네모와 혼합1';
      if (num == '06') return '네모두개1';
      if (num == '07') return '네모문자1';
      if (num == '08') return '네모문자2';
      if (num == '09') return '네모혼합1';
      if (num == '10') return '네모와 덧셈2';
      if (num == '11') return '네모와 뺄셈2';
      if (num == '12') return '네모와 곱셈2';
      if (num == '13') return '네모와 덧셈문장1';
      if (num == '14') return '네모와 뺄셈문장1';
      if (num == '15') return '네모와 곱셈문장1';
      if (num == '16') return '네모와 나눗셈문장1';
      if (num == '17') return '네모와 혼합문장1';
      return '네모와 식$num';
    }

    // 중등 함수: 줄기별 Lv1부터 (M-FN ID는 유지)
    if (level.id.startsWith('M-FN-')) {
      final display = middleFunctionDisplayLevel(level.id);
      if (display != null) return 'Lv$display';
    }

    // 중등 도형: 줄기별(점·선·면 / 삼각형 / 사각형 / 원 / 입체) Lv1부터
    if (level.id.startsWith('M-GEO-')) {
      final display = middleGeometryDisplayLevel(level.id);
      if (display != null) return 'Lv$display';
    }

    // 고등 도형: 공수2 도형의 방정식 / 삼각함수 줄기별 Lv1부터
    if (level.id.startsWith('H-GEO-')) {
      final display = highGeometryDisplayLevel(level.id);
      if (display != null) return 'Lv$display';
    }

    // 고등 수열: 줄기별(등차 / 등비 / 시그마) Lv1부터
    if (level.id.startsWith('SEQ-') || level.id.startsWith('SIG-')) {
      final display = highSequenceDisplayLevel(level.id);
      if (display != null) return 'Lv$display';
    }

    // 중등 덧셈과 뺄셈: 표시 순서대로 Lv1~
    if (widget.gradeBand == GradeBand.middle &&
        level.category == OperationCategory.additionSubtraction) {
      final display = middleAddSubDisplayLevel(level.id);
      if (display != null) return 'Lv$display';
    }

    // 중등 곱셈과 나눗셈: 덧셈과 뺄셈처럼 표시 순서대로 Lv1~
    if (widget.gradeBand == GradeBand.middle &&
        level.category == OperationCategory.multiplicationDivision) {
      final display = middleMulDivDisplayLevel(level.id);
      if (display != null) return 'Lv$display';
    }

    // 중등 무리수 줄: 연산·응용 → 대소 비교 순서대로 Lv1~
    if (level.id.startsWith('M-IRR-')) {
      final display = middleIrrationalDisplayLevel(level.id);
      if (display != null) return 'Lv$display';
    }

    // 중등 일차부등식 줄: 절댓값·연립부등식이 13 다음에 오는 순서대로 Lv1~
    if (level.id.startsWith('M-INEQ-')) {
      final display = middleLinearInequalityDisplayLevel(level.id);
      if (display != null) return 'Lv$display';
    }

    // 중등 약수·배수 행에 이은 곱셈공식 (Lv와 구분)
    if (widget.gradeBand == GradeBand.middle &&
        (level.category == OperationCategory.multiplicationFormulas ||
            level.category == OperationCategory.factorization)) {
      return 'Lv${level.levelNumber}';
    }

    if (level.isAdvanced) return 'Lv${level.levelNumber} 심화';

    // 모든 트리(초/중/고)에서 Lv1 ~ LvN 으로 통일 표시
    return 'Lv${level.levelNumber}';
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final compact = deviceLayoutOf(context) == DeviceLayout.phone;
    final categories = _categories;
    final bandTheme = widget.gradeBand;
    // 상대 크기 사용 (디바이스 해상도 기준으로 오버플로우 방지)
    final screenWidth = MediaQuery.sizeOf(context).width;
    final labelWidth = screenWidth * (compact ? 0.12 : 0.10);
    final nodeWidth = screenWidth * (compact ? 0.13 : 0.11);
    final prefs = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(sharedPreferencesProvider);
    final directUnlocks = ContentProgression.directUnlockIds(prefs);
    final treeContentCount = widget.levels
        .where((level) => level.implemented && !level.isAdvanced)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: widget.levels.isEmpty
              ? Center(
                  child: Text(
                    l10n.tabComingSoon,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: compact ? 13 : 15,
                    ),
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: StarBurstFeedback(
                    haptic: false,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: bandTheme.zoneColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: bandTheme.accentColor.withValues(alpha: 0.25),
                        ),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final availableHeight =
                              (constraints.maxHeight - _treeVerticalPadding * 2)
                                  .clamp(1.0, double.infinity)
                                  .toDouble();
                          final rowHeight = availableHeight / _rowCount;
                          final nodeOuterPad = scaledSpacing(
                            context,
                            compact ? 3 : 5,
                          );
                          // 레벨 노드 버튼: 트리 창 세로의 최대 20%까지만 차지
                          // (행 높이가 커도 버튼이 비정상적으로 세로로 늘어나지 않도록)
                          const maxNodeHeightFraction = 0.20;
                          final maxNodeHeight =
                              (availableHeight * maxNodeHeightFraction).clamp(
                                0.0,
                                availableHeight,
                              );
                          // min ≤ max 보장 (창이 매우 낮을 때)
                          final minNodeHeight = maxNodeHeight <= 0
                              ? 0.0
                              : scaled(
                                  context,
                                  22,
                                ).clamp(12.0, maxNodeHeight).toDouble();
                          final preferredHeight = (rowHeight - nodeOuterPad)
                              .clamp(0.0, rowHeight);
                          final nodeHeight = preferredHeight
                              .clamp(minNodeHeight, maxNodeHeight)
                              .toDouble();

                          return SingleChildScrollView(
                            controller: _scrollController,
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.symmetric(
                              horizontal: scaled(context, 6),
                              vertical: _treeVerticalPadding,
                            ),
                            child:
                                widget.lanes != null && widget.lanes!.isNotEmpty
                                ? _ProgressLaneColumn(
                                    lanes: widget.lanes!,
                                    bestGrades: widget.bestGrades,
                                    bestScores: widget.bestScores,
                                    unlockAll: widget.unlockAll,
                                    bestAvgTimes: widget.bestAvgTimes,
                                    showScoresOnNodes: widget.showScoresOnNodes,
                                    availableHeight: availableHeight,
                                    rowHeight: rowHeight,
                                    labelWidth: labelWidth,
                                    nodeWidth: nodeWidth,
                                    nodeHeight: nodeHeight,
                                    nodeGapX: _nodeGapX,
                                    connectorWidth: _connectorWidth,
                                    compact: compact,
                                    locale: locale,
                                    l10n: l10n,
                                    nodeLabel: _nodeLabel,
                                    directUnlocks: directUnlocks,
                                    treeContentCount: treeContentCount,
                                  )
                                : widget.geometrySections != null
                                ? _GeometryTreeRow(
                                    sections: widget.geometrySections!,
                                    levels: widget.levels,
                                    bestGrades: widget.bestGrades,
                                    bestScores: widget.bestScores,
                                    unlockAll: widget.unlockAll,
                                    bestAvgTimes: widget.bestAvgTimes,
                                    showScoresOnNodes: widget.showScoresOnNodes,
                                    rowHeight: availableHeight,
                                    labelWidth: labelWidth,
                                    nodeWidth: nodeWidth,
                                    nodeHeight: nodeHeight,
                                    nodeGapX: _nodeGapX,
                                    connectorWidth: _connectorWidth,
                                    compact: compact,
                                    locale: locale,
                                    l10n: l10n,
                                    nodeLabel: _nodeLabel,
                                    branchTint: _geometryBranchTint,
                                    directUnlocks: directUnlocks,
                                    treeContentCount: treeContentCount,
                                  )
                                : widget.equationSections != null
                                ? _EquationTreeRow(
                                    sections: widget.equationSections!,
                                    levels: widget.levels,
                                    bestGrades: widget.bestGrades,
                                    bestScores: widget.bestScores,
                                    unlockAll: widget.unlockAll,
                                    bestAvgTimes: widget.bestAvgTimes,
                                    showScoresOnNodes: widget.showScoresOnNodes,
                                    rowHeight: availableHeight,
                                    labelWidth: labelWidth,
                                    nodeWidth: nodeWidth,
                                    nodeHeight: nodeHeight,
                                    nodeGapX: _nodeGapX,
                                    connectorWidth: _connectorWidth,
                                    compact: compact,
                                    locale: locale,
                                    l10n: l10n,
                                    nodeLabel: _nodeLabel,
                                    branchTint: _equationBranchTint,
                                    directUnlocks: directUnlocks,
                                    treeContentCount: treeContentCount,
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      for (
                                        var i = 0;
                                        i < categories.length;
                                        i++
                                      )
                                        _OperationRow(
                                          key: ValueKey(categories[i]),
                                          category: categories[i],
                                          levels:
                                              _getOrderedLevelsForDisplayCategory(
                                                widget.levels
                                                    .where(
                                                      (l) =>
                                                          _displayCategory(l) ==
                                                          categories[i],
                                                    )
                                                    .toList(),
                                                categories[i],
                                              ),
                                          bestGrades: widget.bestGrades,
                                          bestScores: widget.bestScores,
                                          unlockAll: widget.unlockAll,
                                          bestAvgTimes: widget.bestAvgTimes,
                                          showScoresOnNodes:
                                              widget.showScoresOnNodes,
                                          color: _categoryTint(categories[i]),
                                          rowHeight: i == categories.length - 1
                                              ? availableHeight -
                                                    rowHeight.floorToDouble() *
                                                        (categories.length - 1)
                                              : rowHeight.floorToDouble(),
                                          labelWidth: labelWidth,
                                          nodeWidth: nodeWidth,
                                          nodeHeight: nodeHeight,
                                          nodeGapX: _nodeGapX,
                                          connectorWidth: _connectorWidth,
                                          compact: compact,
                                          locale: locale,
                                          l10n: l10n,
                                          nodeLabel: _nodeLabel,
                                          labelOverride: _categoryLabelOverride(
                                            categories[i],
                                          ),
                                          directUnlocks: directUnlocks,
                                          treeContentCount: treeContentCount,
                                        ),
                                    ],
                                  ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// 진도별 보기 한 단원의 칸 번호(Lv1~N, 심화는 기본 칸 번호에 붙임).
String Function(SkillLevelDefinition level) _progressLaneLabeler(
  SkillTreeLane lane,
) {
  final labels = progressLaneLevelLabels(lane.levels);
  return (level) => labels[level.id] ?? 'Lv${level.levelNumber}';
}

class _ProgressLaneColumn extends StatelessWidget {
  const _ProgressLaneColumn({
    required this.lanes,
    required this.bestGrades,
    required this.bestScores,
    required this.unlockAll,
    required this.bestAvgTimes,
    required this.showScoresOnNodes,
    required this.availableHeight,
    required this.rowHeight,
    required this.labelWidth,
    required this.nodeWidth,
    required this.nodeHeight,
    required this.nodeGapX,
    required this.connectorWidth,
    required this.compact,
    required this.locale,
    required this.l10n,
    required this.nodeLabel,
    required this.directUnlocks,
    required this.treeContentCount,
  });

  final List<SkillTreeLane> lanes;
  final Map<String, MathGrade?> bestGrades;
  final Map<String, int?> bestScores;
  final bool unlockAll;
  final Map<String, double?> bestAvgTimes;
  final bool showScoresOnNodes;
  final double availableHeight;
  final double rowHeight;
  final double labelWidth;
  final double nodeWidth;
  final double nodeHeight;
  final double nodeGapX;
  final double connectorWidth;
  final bool compact;
  final String locale;
  final AppLocalizations l10n;
  final String Function(SkillLevelDefinition level) nodeLabel;
  final Set<String> directUnlocks;
  final int treeContentCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lanes.length; i++)
          _OperationRow(
            key: ValueKey(lanes[i].title),
            category: OperationCategory.addition,
            levels: lanes[i].levels,
            legacySegments: lanes[i].legacySegments,
            bestGrades: bestGrades,
            bestScores: bestScores,
            unlockAll: unlockAll,
            bestAvgTimes: bestAvgTimes,
            showScoresOnNodes: showScoresOnNodes,
            color: lanes[i].color,
            rowHeight: i == lanes.length - 1
                ? availableHeight -
                      rowHeight.floorToDouble() * (lanes.length - 1)
                : rowHeight.floorToDouble(),
            labelWidth: labelWidth,
            nodeWidth: nodeWidth,
            nodeHeight: nodeHeight,
            nodeGapX: nodeGapX,
            connectorWidth: connectorWidth,
            compact: compact,
            locale: locale,
            l10n: l10n,
            // 진도별 보기: 단원 안 순서대로 Lv1~N (ID·진도 기록은 그대로).
            nodeLabel: _progressLaneLabeler(lanes[i]),
            labelOverride: lanes[i].title,
            directUnlocks: directUnlocks,
            treeContentCount: treeContentCount,
          ),
      ],
    );
  }
}

class _GeometryTreeRow extends StatelessWidget {
  const _GeometryTreeRow({
    required this.sections,
    required this.levels,
    required this.bestGrades,
    required this.bestScores,
    required this.unlockAll,
    required this.bestAvgTimes,
    required this.showScoresOnNodes,
    required this.rowHeight,
    required this.labelWidth,
    required this.nodeWidth,
    required this.nodeHeight,
    required this.nodeGapX,
    required this.connectorWidth,
    required this.compact,
    required this.locale,
    required this.l10n,
    required this.nodeLabel,
    required this.branchTint,
    required this.directUnlocks,
    required this.treeContentCount,
  });

  final List<GeometrySkillTreeSection> sections;
  final List<SkillLevelDefinition> levels;
  final Map<String, MathGrade?> bestGrades;
  final Map<String, int?> bestScores;
  final bool unlockAll;
  final Map<String, double?> bestAvgTimes;
  final bool showScoresOnNodes;
  final double rowHeight;
  final double labelWidth;
  final double nodeWidth;
  final double nodeHeight;
  final double nodeGapX;
  final double connectorWidth;
  final bool compact;
  final String locale;
  final AppLocalizations l10n;
  final String Function(SkillLevelDefinition level) nodeLabel;
  final Color Function(GeometrySkillBranch branch) branchTint;
  final Set<String> directUnlocks;
  final int treeContentCount;

  SkillLevelDefinition? _levelById(String id) {
    for (final level in levels) {
      if (level.id == id) return level;
    }
    return null;
  }

  Widget _connector() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: connectorWidth,
          child: Center(child: Container(height: 2, color: Colors.white30)),
        ),
        SizedBox(width: nodeGapX),
      ],
    );
  }

  /// 고등 도형(H-GEO)이 보이면 분기 명칭을 평면도형 / 삼각비·삼각함수로 표시
  bool get _forHighGeometry {
    for (final section in sections) {
      for (final id in section.levelIds) {
        if (id.startsWith('H-GEO-') && _levelById(id) != null) return true;
      }
    }
    return false;
  }

  Widget _branchLabel(
    GeometrySkillBranch branch,
    Color color,
    double branchRowHeight,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: labelWidth,
          child: Center(
            child: _AutoFitSingleLineText(
              branch.label(l10n, forHighGeometry: _forHighGeometry),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 12 : 13,
                height: 1.1,
              ),
            ),
          ),
        ),
        Container(
          width: 1,
          height: branchRowHeight * 0.55,
          color: color.withValues(alpha: 0.35),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleSections = [
      for (final section in sections)
        if (section.levelIds.any((levelId) => _levelById(levelId) != null))
          section,
    ];
    final branchRowHeight =
        rowHeight / visibleSections.length.clamp(1, sections.length);
    final rows = <Widget>[];

    for (
      var sectionIndex = 0;
      sectionIndex < visibleSections.length;
      sectionIndex++
    ) {
      final section = visibleSections[sectionIndex];
      final sectionLevels = [
        for (final levelId in section.levelIds)
          if (_levelById(levelId) != null) _levelById(levelId)!,
      ];
      if (sectionLevels.isEmpty) continue;

      final children = <Widget>[];
      final color = branchTint(section.branch);
      children.add(_branchLabel(section.branch, color, branchRowHeight));

      for (var li = 0; li < sectionLevels.length; li++) {
        final level = sectionLevels[li];
        final unlocked = _mathRowUnlocked(
          levels: sectionLevels,
          index: li,
          unlockAll: unlockAll,
          bestScores: bestScores,
          directUnlocks: directUnlocks,
        );
        children.add(_connector());
        children.add(
          _LevelNode(
            label: nodeLabel(level),
            subtitle: skillTreeLearningSubtitle(level, locale),
            learningName: skillTreeLearningName(level),
            color: color,
            bestGrade: bestGrades[level.id],
            bestScore: bestScores[level.id],
            bestAvgMs: bestAvgTimes[level.id],
            showScore: showScoresOnNodes,
            compact: compact,
            width: nodeWidth,
            height: nodeHeight,
            implemented: level.implemented,
            conceptRevised: level.conceptRevised,
            levelId: level.id,
            unlocked: unlocked,
            onTap: () {
              unawaited(
                _mathNodeTap(
                  context,
                  levels: sectionLevels,
                  index: li,
                  unlockAll: unlockAll,
                  bestScores: bestScores,
                  directUnlocks: directUnlocks,
                  treeContentCount: treeContentCount,
                ),
              );
            },
          ),
        );
      }

      rows.add(
        SizedBox(
          height: sectionIndex == visibleSections.length - 1
              ? rowHeight -
                    branchRowHeight.floorToDouble() *
                        (visibleSections.length - 1)
              : branchRowHeight.floorToDouble(),
          child: ClipRect(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(width: 4),
                  ...children,
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: rowHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows,
      ),
    );
  }
}

class _EquationTreeRow extends StatelessWidget {
  const _EquationTreeRow({
    required this.sections,
    required this.levels,
    required this.bestGrades,
    required this.bestScores,
    required this.unlockAll,
    required this.bestAvgTimes,
    required this.showScoresOnNodes,
    required this.rowHeight,
    required this.labelWidth,
    required this.nodeWidth,
    required this.nodeHeight,
    required this.nodeGapX,
    required this.connectorWidth,
    required this.compact,
    required this.locale,
    required this.l10n,
    required this.nodeLabel,
    required this.branchTint,
    required this.directUnlocks,
    required this.treeContentCount,
  });

  final List<EquationSkillTreeSection> sections;
  final List<SkillLevelDefinition> levels;
  final Map<String, MathGrade?> bestGrades;
  final Map<String, int?> bestScores;
  final bool unlockAll;
  final Map<String, double?> bestAvgTimes;
  final bool showScoresOnNodes;
  final double rowHeight;
  final double labelWidth;
  final double nodeWidth;
  final double nodeHeight;
  final double nodeGapX;
  final double connectorWidth;
  final bool compact;
  final String locale;
  final AppLocalizations l10n;
  final String Function(SkillLevelDefinition level) nodeLabel;
  final Color Function(EquationSkillBranch branch) branchTint;
  final Set<String> directUnlocks;
  final int treeContentCount;

  SkillLevelDefinition? _levelById(String id) {
    for (final level in levels) {
      if (level.id == id) return level;
    }
    return null;
  }

  Widget _connector() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: connectorWidth,
        child: Center(child: Container(height: 2, color: Colors.white30)),
      ),
      SizedBox(width: nodeGapX),
    ],
  );

  Widget _branchLabel(
    EquationSkillBranch branch,
    Color color,
    double branchRowHeight,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: labelWidth,
          child: Center(
            child: _AutoFitSingleLineText(
              branch.label(l10n),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 12 : 13,
                height: 1.1,
              ),
            ),
          ),
        ),
        Container(
          width: 1,
          height: branchRowHeight * 0.55,
          color: color.withValues(alpha: 0.35),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleSections = [
      for (final section in sections)
        if (section.levelIds.any((levelId) => _levelById(levelId) != null))
          section,
    ];
    final branchRowHeight =
        rowHeight / visibleSections.length.clamp(1, sections.length);
    final rows = <Widget>[];

    for (
      var sectionIndex = 0;
      sectionIndex < visibleSections.length;
      sectionIndex++
    ) {
      final section = visibleSections[sectionIndex];
      final sectionLevels = [
        for (final levelId in section.levelIds)
          if (_levelById(levelId) != null) _levelById(levelId)!,
      ];
      if (sectionLevels.isEmpty) continue;

      final children = <Widget>[];
      final legacySegments = [
        for (final segment in section.legacyLevelIdSegments)
          [
            for (final levelId in segment)
              if (_levelById(levelId) != null) _levelById(levelId)!,
          ],
      ];
      final color = branchTint(section.branch);
      children.add(_branchLabel(section.branch, color, branchRowHeight));

      for (var li = 0; li < sectionLevels.length; li++) {
        final level = sectionLevels[li];
        final unlocked = _mathRowUnlocked(
          levels: sectionLevels,
          index: li,
          unlockAll: unlockAll,
          bestScores: bestScores,
          directUnlocks: directUnlocks,
          legacySegments: legacySegments,
        );
        children.add(_connector());
        children.add(
          _LevelNode(
            label: nodeLabel(level),
            subtitle: skillTreeLearningSubtitle(level, locale),
            learningName: skillTreeLearningName(level),
            color: color,
            bestGrade: bestGrades[level.id],
            bestScore: bestScores[level.id],
            bestAvgMs: bestAvgTimes[level.id],
            showScore: showScoresOnNodes,
            compact: compact,
            width: nodeWidth,
            height: nodeHeight,
            implemented: level.implemented,
            conceptRevised: level.conceptRevised,
            levelId: level.id,
            unlocked: unlocked,
            onTap: () {
              unawaited(
                _mathNodeTap(
                  context,
                  levels: sectionLevels,
                  index: li,
                  unlockAll: unlockAll,
                  bestScores: bestScores,
                  directUnlocks: directUnlocks,
                  treeContentCount: treeContentCount,
                  legacySegments: legacySegments,
                ),
              );
            },
          ),
        );
      }

      rows.add(
        SizedBox(
          height: sectionIndex == visibleSections.length - 1
              ? rowHeight -
                    branchRowHeight.floorToDouble() *
                        (visibleSections.length - 1)
              : branchRowHeight.floorToDouble(),
          child: ClipRect(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(width: 4),
                  ...children,
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: rowHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows,
      ),
    );
  }
}

class _OperationRow extends StatelessWidget {
  const _OperationRow({
    super.key,
    required this.category,
    required this.levels,
    required this.bestGrades,
    required this.bestScores,
    required this.unlockAll,
    required this.bestAvgTimes,
    required this.showScoresOnNodes,
    required this.color,
    required this.rowHeight,
    required this.labelWidth,
    required this.nodeWidth,
    required this.nodeHeight,
    required this.nodeGapX,
    required this.connectorWidth,
    required this.compact,
    required this.locale,
    required this.l10n,
    required this.nodeLabel,
    required this.directUnlocks,
    required this.treeContentCount,
    this.labelOverride,
    this.legacySegments = const [],
  });

  /// 줄을 합치거나 순서를 바꾸기 전 순서(예전에 열린 칸 유지용).
  final List<List<SkillLevelDefinition>> legacySegments;
  final OperationCategory category;
  final List<SkillLevelDefinition> levels;
  final Map<String, MathGrade?> bestGrades;
  final Map<String, int?> bestScores;
  final bool unlockAll;
  final Map<String, double?> bestAvgTimes;
  final bool showScoresOnNodes;
  final Color color;
  final double rowHeight;
  final double labelWidth;
  final double nodeWidth;
  final double nodeHeight;
  final double nodeGapX;
  final double connectorWidth;
  final bool compact;
  final String locale;
  final AppLocalizations l10n;
  final String Function(SkillLevelDefinition level) nodeLabel;
  final Set<String> directUnlocks;
  final int treeContentCount;
  final String? labelOverride;

  @override
  Widget build(BuildContext context) {
    final width = _learningNameNodeWidth(levels, nodeWidth);
    return SizedBox(
      height: rowHeight,
      child: ClipRect(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            border: Border(
              bottom: BorderSide(color: color.withValues(alpha: 0.2)),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: labelWidth,
                child: Center(
                  child: _AutoFitSingleLineText(
                    labelOverride ?? category.label(l10n),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 11 : 12,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
              Container(
                width: 1,
                height: rowHeight * 0.55,
                color: color.withValues(alpha: 0.35),
              ),
              const SizedBox(width: 4),
              for (var i = 0; i < levels.length; i++) ...[
                if (i > 0) ...[
                  SizedBox(
                    width: connectorWidth,
                    child: Center(
                      child: Container(height: 2, color: Colors.white30),
                    ),
                  ),
                  SizedBox(width: nodeGapX),
                ],
                _LevelNode(
                  label: nodeLabel(levels[i]),
                  subtitle: skillTreeLearningSubtitle(levels[i], locale),
                  learningName: skillTreeLearningName(levels[i]),
                  color: color,
                  bestGrade: bestGrades[levels[i].id],
                  bestScore: bestScores[levels[i].id],
                  bestAvgMs: bestAvgTimes[levels[i].id],
                  showScore: showScoresOnNodes,
                  compact: compact,
                  width: width,
                  height: nodeHeight,
                  implemented: levels[i].implemented,
                  conceptRevised: levels[i].conceptRevised,
                  levelId: levels[i].id,
                  unlocked: _mathRowUnlocked(
                    levels: levels,
                    index: i,
                    unlockAll: unlockAll,
                    bestScores: bestScores,
                    directUnlocks: directUnlocks,
                    legacySegments: legacySegments,
                  ),
                  onTap: () {
                    unawaited(
                      _mathNodeTap(
                        context,
                        levels: levels,
                        index: i,
                        unlockAll: unlockAll,
                        bestScores: bestScores,
                        directUnlocks: directUnlocks,
                        treeContentCount: treeContentCount,
                        legacySegments: legacySegments,
                      ),
                    );
                  },
                ),
                if (i < levels.length - 1) SizedBox(width: nodeGapX),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelNode extends ConsumerWidget {
  const _LevelNode({
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
    required this.width,
    required this.height,
    required this.implemented,
    this.conceptRevised = false,
    this.levelId = '',
    this.unlocked = true,
    this.bestGrade,
    this.bestScore,
    this.bestAvgMs,
    this.showScore = false,
    this.compact = false,
    this.learningName = false,
  });

  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final double width;
  final double height;
  final bool implemented;
  final bool conceptRevised;
  final String levelId;
  final bool unlocked;
  final MathGrade? bestGrade;
  final int? bestScore;
  final double? bestAvgMs;
  final bool showScore;
  final bool compact;

  /// 초등 수와 연산. 아래 줄에 학습 이름을 여러 줄로 맞춘다.
  final bool learningName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gradeBorder = bestGrade != null;
    final borderColor = gradeBorder
        ? bestGrade!.skillTreeBorderColor
        : color.withValues(alpha: implemented ? 0.9 : 0.5);
    final borderWidth = gradeBorder ? MathGrade.skillTreeBorderWidth : null;
    final scoreHighlight = showScore && bestScore != null;
    final hPad = compact ? 3.0 : 5.0;
    final vPad = compact ? 1.0 : 2.0;
    final fontScale = ref.watch(mathSkillTreeFontScaleProvider);
    final fillLearningName = learningName && !showScore;

    // 고정 크기로 감싸 행 높이(rowHeight)에 맞춰 세로로 늘어나지 않게 함
    final nodeButton = Opacity(
      opacity: !unlocked ? 0.42 : (implemented ? 1 : 0.55),
      child: StarBurstButton(
        scale: ButtonScale.small,
        expandWidth: true,
        showBurst: false,
        onPressed: onTap,
        backgroundColor: showScore
            ? (scoreHighlight
                  ? bestGrade?.skillTreeBorderColor.withValues(alpha: 0.22) ??
                        color.withValues(alpha: 0.45)
                  : color.withValues(alpha: implemented ? 0.4 : 0.22))
            : color.withValues(alpha: implemented ? 0.55 : 0.25),
        borderColor: borderColor,
        borderWidth: borderWidth,
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
        borderRadius: 10,
        child: showScore
            ? FittedBox(fit: BoxFit.scaleDown, child: _scoreModeContent())
            : fillLearningName
            ? _fitNodeContent(_learningNameContent(fontScale), hPad)
            : _fitNodeContent(_titleModeContent(fontScale), hPad),
      ),
    );
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          if (fillLearningName)
            Positioned.fill(child: nodeButton)
          else
            nodeButton,
          if (ConceptRevisedIds.showsFor(levelId, flag: conceptRevised))
            Positioned(
              top: 3,
              right: 4,
              child: ConceptRevisedMark(levelId: levelId),
            ),
        ],
      ),
    );
  }

  Widget _fitNodeContent(Widget child, double horizontalPadding) {
    final contentWidth = (width - horizontalPadding * 2)
        .clamp(1.0, double.infinity)
        .toDouble();
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.center,
      child: SizedBox(width: contentWidth, child: child),
    );
  }

  /// 레벨 번호 아래에 학습 이름을 칸 너비에 맞춰 보여 준다.
  Widget _learningNameContent(double fontScale) {
    final labelSize = (height * 0.26 * fontScale).clamp(8.0, 15.0);
    final subSize = (height * 0.16 * fontScale).clamp(7.0, 11.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final textWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : width;
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: textWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: labelSize,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: subSize, height: 1.05),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _titleModeContent(double fontScale) {
    final labelSize = (height * 0.32 * fontScale).clamp(8.0, 18.0);
    final subSize = (height * 0.22 * fontScale).clamp(6.0, 13.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: labelSize),
        ),
        const SizedBox(height: 1),
        Text(
          subtitle,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: subSize, height: 1.05),
        ),
      ],
    );
  }

  Widget _scoreModeContent() {
    final hasScore = bestScore != null;
    final scoreText = hasScore ? '${bestScore!}' : '—';
    final scoreColor = hasScore
        ? (bestGrade?.skillTreeBorderColor ?? Colors.white)
        : Colors.white38;

    final avgText = (bestAvgMs != null)
        ? '${(bestAvgMs! / 1000).toStringAsFixed(1)}s'
        : null;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (bestGrade != null)
          Text(
            bestGrade!.label,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: compact ? 14 : 16,
              color: bestGrade!.skillTreeBorderColor,
              height: 1.0,
            ),
          ),
        if (bestGrade != null) const SizedBox(height: 1),
        Text(
          scoreText,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: compact ? 15 : 17,
            color: scoreColor,
            height: 1.0,
          ),
        ),
        if (avgText != null) ...[
          const SizedBox(height: 1),
          Text(
            avgText,
            style: TextStyle(
              fontSize: compact ? 7 : 8,
              color: Colors.white.withValues(alpha: 0.7),
              height: 1.0,
            ),
          ),
        ],
      ],
    );
  }
}

class _AutoFitSingleLineText extends ConsumerWidget {
  const _AutoFitSingleLineText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(mathSkillTreeFontScaleProvider);
    final base = style.fontSize ?? 13;
    return Text(
      text,
      textAlign: TextAlign.center,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style.copyWith(fontSize: base * scale),
    );
  }
}
