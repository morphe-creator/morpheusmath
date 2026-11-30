import 'package:morpheusmath/l10n/app_localizations.dart';

enum EquationSkillBranch {
  elementaryBoxAddition,
  elementaryBoxSubtraction,
  elementaryBoxMulDiv,
  elementaryBoxBridge,
  elementaryExpressionCalculation,
  elementaryInequalityComparison,
  expressionAdditionSubtraction,
  expressionMultiplicationDivision,
  expressionExponents,
  expressionCalculation,
  linearEquation,
  systemEquation,
  linearInequality,
  quadraticEquation,
}

class EquationSkillTreeSection {
  const EquationSkillTreeSection({
    required this.branch,
    required this.levelIds,
    this.legacyLevelIdSegments = const [],
  });

  final EquationSkillBranch branch;
  final List<String> levelIds;

  /// 줄을 합치기 전 순서. 예전 순서로 열려 있던 칸은 잠그지 않는다.
  final List<List<String>> legacyLevelIdSegments;
}

extension EquationSkillBranchL10n on EquationSkillBranch {
  String label(AppLocalizations l10n) => switch (this) {
        EquationSkillBranch.elementaryBoxAddition => '네모와 덧셈·뺄셈',
        EquationSkillBranch.elementaryBoxSubtraction => '네모와 뺄셈',
        EquationSkillBranch.elementaryBoxMulDiv => '네모 곱·나눗·혼합',
        EquationSkillBranch.elementaryBoxBridge => '네모와 문자',
        EquationSkillBranch.elementaryExpressionCalculation => '식의 계산',
        EquationSkillBranch.elementaryInequalityComparison => '대소비교 부등식',
        EquationSkillBranch.expressionAdditionSubtraction => '덧셈과 뺄셈',
        EquationSkillBranch.expressionMultiplicationDivision => '곱셈과 나눗셈',
        EquationSkillBranch.expressionExponents => '지수법칙',
        EquationSkillBranch.expressionCalculation => '식의 계산',
        EquationSkillBranch.linearEquation => '일차방정식',
        EquationSkillBranch.systemEquation => '고등 방정식·부등식',
        EquationSkillBranch.linearInequality => '일차부등식',
        EquationSkillBranch.quadraticEquation => '이차방정식',
      };
}

String _levelId(String prefix, int n) =>
    '$prefix-${n.toString().padLeft(2, '0')}';

/// 중등 식의 계산(단항·다항·무리수) — 방정식 탭
final _middleExpressionCalcIds = <String>[
  for (var i = 1; i <= 8; i++) _levelId('M-MONO', i),
  for (var i = 1; i <= 11; i++) _levelId('M-POLY', i),
];

/// 초등 방정식 탭 — 네모(□) 입문 + 식의 계산 + 대소비교 부등식
/// 루프·padLeft로 만든 ID 목록은 `const`가 아닌 `final` + `<String>[]`로 선언합니다.
final _elementaryExpressionCalcIds = <String>[
  for (var i = 1; i <= 20; i++) _levelId('E-EX', i),
];

final _elementaryInequalityIds = <String>[
  for (var i = 1; i <= 7; i++) _levelId('E-INEQ', i),
];

/// 초등 방정식 탭은 5줄 이하로 둔다. 네모와 덧셈·뺄셈을 한 줄로 합쳤다.
final elementaryEquationSkillTreeSections = [
  const EquationSkillTreeSection(
    branch: EquationSkillBranch.elementaryBoxAddition,
    levelIds: [
      'E-EQ-01',
      'E-EQ-02',
      'E-EQ-10',
      'E-EQ-11',
      'E-EQ-13',
      'E-EQ-14',
    ],
    legacyLevelIdSegments: [
      ['E-EQ-01', 'E-EQ-10', 'E-EQ-13'],
      ['E-EQ-02', 'E-EQ-11', 'E-EQ-14'],
    ],
  ),
  const EquationSkillTreeSection(
    branch: EquationSkillBranch.elementaryBoxMulDiv,
    levelIds: [
      'E-EQ-03',
      'E-EQ-04',
      'E-EQ-05',
      'E-EQ-12',
      'E-EQ-15',
      'E-EQ-16',
      'E-EQ-17',
    ],
  ),
  const EquationSkillTreeSection(
    branch: EquationSkillBranch.elementaryBoxBridge,
    levelIds: ['E-EQ-06', 'E-EQ-07', 'E-EQ-08', 'E-EQ-09'],
  ),
  EquationSkillTreeSection(
    branch: EquationSkillBranch.elementaryExpressionCalculation,
    levelIds: _elementaryExpressionCalcIds,
  ),
  EquationSkillTreeSection(
    branch: EquationSkillBranch.elementaryInequalityComparison,
    levelIds: _elementaryInequalityIds,
  ),
];

/// 초등 「네모와 덧셈·뺄셈」 줄 안 표시 레벨 (1부터). ID는 그대로 둔다.
int? elementaryBoxAdditionDisplayLevel(String levelId) {
  final ids = elementaryEquationSkillTreeSections
      .firstWhere((s) => s.branch == EquationSkillBranch.elementaryBoxAddition)
      .levelIds;
  final index = ids.indexOf(levelId);
  return index < 0 ? null : index + 1;
}

final equationSkillTreeSections = [
  EquationSkillTreeSection(
    branch: EquationSkillBranch.expressionCalculation,
    levelIds: _middleExpressionCalcIds,
  ),
  // 일차방정식: 기본 → 절댓값 → 연립(기본·가감·대입·괄호·분수)
  // → 검산·문장제·특수해·비례식
  EquationSkillTreeSection(
    branch: EquationSkillBranch.linearEquation,
    levelIds: [
      'M-EQ-01',
      'M-EQ-02',
      'M-EQ-04',
      'M-EQ-11',
      'M-EQ-03',
      'M-EQ-05',
      'M-EQ-06',
      'M-EQ-07',
      'M-EQ-18', // 절댓값 일차방정식
      'M-EQ-08', // 연립 기본
      'M-EQ-16', // 가감법
      'M-EQ-17', // 대입법
      'M-EQ-09',
      'M-EQ-10',
      'M-EQ-12',
      'M-EQ-13',
      'M-EQ-14',
      'M-EQ-15',
    ],
  ),
  // 고등 방정식·부등식. 중등 화면에서는 H-EQ만 있어 이 행이 숨는다.
  EquationSkillTreeSection(
    branch: EquationSkillBranch.systemEquation,
    levelIds: [
      'H-EQ-01',
      'H-EQ-02',
      'H-EQ-03',
      'H-EQ-04',
      'H-EQ-05',
      'H-EQ-06',
      'H-EQ-07',
      'H-EQ-08',
      'H-EQ-09',
      'H-EQ-10',
      'H-EQ-11',
      'H-EQ-12',
      'H-EQ-13',
      'H-EQ-14',
      'H-EQ-15',
      'H-EQ-16',
      'H-EQ-17',
      'H-EQ-18',
      'H-EQ-19',
      'H-EQ-20',
      'H-EQ-21',
      'H-EQ-22',
      'H-EQ-23',
    ],
  ),
  EquationSkillTreeSection(
    branch: EquationSkillBranch.linearInequality,
    levelIds: middleLinearInequalityLevelIds,
  ),
  EquationSkillTreeSection(
    branch: EquationSkillBranch.quadraticEquation,
    levelIds: middleQuadraticEquationLevelIds,
  ),
];

/// 중등 일차부등식 학습 순서. 개념별·진도별 보기가 함께 쓴다.
const middleLinearInequalityLevelIds = <String>[
  'M-INEQ-01',
  'M-INEQ-02',
  'M-INEQ-03',
  'M-INEQ-04',
  'M-INEQ-05',
  'M-INEQ-06',
  'M-INEQ-07',
  'M-INEQ-08',
  'M-INEQ-09',
  'M-INEQ-10',
  'M-INEQ-11',
  'M-INEQ-12',
  'M-INEQ-13',
  'M-INEQ-18', // 절댓값 부등식
  'M-INEQ-19', // 연립부등식
  'M-INEQ-14',
  'M-INEQ-15',
  'M-INEQ-16',
  'M-INEQ-17',
];

/// 일차부등식 줄 안 표시 레벨 (1부터). 없으면 null.
int? middleLinearInequalityDisplayLevel(String levelId) {
  final index = middleLinearInequalityLevelIds.indexOf(levelId);
  return index < 0 ? null : index + 1;
}

/// 중등 이차방정식 학습 순서. 개념별·진도별 보기가 함께 쓴다.
const middleQuadraticEquationLevelIds = <String>[
      'M-QUAD-01',
      'M-QUAD-02',
      'M-QUAD-03',
      'M-QUAD-27', // 합·곱 인수분해 드릴
      'M-QUAD-04',
      'M-QUAD-05',
      'M-QUAD-06',
      'M-QUAD-07',
      'M-QUAD-08',
      'M-QUAD-09',
      'M-QUAD-10',
      'M-QUAD-26',
      'M-QUAD-11',
      'M-QUAD-13',
      'M-QUAD-12',
      'M-QUAD-28', // 도구 적용 순서 종합
      'M-QUAD-14',
      'M-QUAD-15',
      'M-QUAD-16',
      'M-QUAD-17',
      'M-QUAD-18',
      'M-QUAD-19',
      'M-QUAD-20',
      'M-QUAD-21',
      'M-QUAD-22',
      'M-QUAD-23',
      'M-QUAD-24',
  'M-QUAD-25',
];
