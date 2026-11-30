import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

SkillLevelDefinition _middleStat(int n, String ko, String en, double sTime) {
  return SkillLevelDefinition(
    tab: MathSkillTab.probability,
    id: 'M-ST-${n.toString().padLeft(2, '0')}',
    category: OperationCategory.statistics,
    levelNumber: n,
    titleKo: ko,
    titleEn: en,
    gradeBand: GradeBand.middle,
    sGradeSeconds: sTime,
    gradeStepSeconds: 0.8,
    horizontalLayout: true,
  );
}

/// 2022 학년별 통계 열 순서. 번호는 저장 진도용이라 바꾸지 않는다.
/// 중1: 자료 읽기 → 줄기와 잎 → 표·히스토그램·다각형 → 상대도수.
/// 중3: 대푯값(평균·중앙값·최빈값) → 분산·표준편차·비교 → 산점도.
const middle1StatisticsLevelIds = <String>[
  'M-ST-01',
  'M-ST-11',
  'M-ST-02',
  'M-ST-03',
  'M-ST-12',
  'M-ST-04',
];

const middle3StatisticsLevelIds = <String>[
  'M-ST-05',
  'M-ST-06',
  'M-ST-07',
  'M-ST-08',
  'M-ST-09',
  'M-ST-10',
];

const middleStatisticsLevelIds = <String>[
  ...middle1StatisticsLevelIds,
  ...middle3StatisticsLevelIds,
];

/// 개념별 「자료와 통계」 줄 안 표시 레벨 (1부터). 없으면 null.
int? middleStatisticsDisplayLevel(String levelId) {
  final index = middleStatisticsLevelIds.indexOf(levelId);
  return index < 0 ? null : index + 1;
}

final middleStatisticsSkillLevels = [
  _middleStat(1, '자료 읽기', 'Reading data', 5.0),
  _middleStat(11, '줄기와 잎 그림', 'Stem-and-leaf plot', 6.0),
  _middleStat(2, '도수분포표', 'Frequency tables', 5.5),
  _middleStat(3, '히스토그램', 'Histograms', 5.5),
  _middleStat(12, '도수분포다각형', 'Frequency polygon', 6.5),
  _middleStat(4, '상대도수', 'Relative frequency', 6.0),
  _middleStat(5, '평균', 'Mean', 6.0),
  _middleStat(6, '중앙값과 최빈값', 'Median and mode', 6.5),
  // 범위·사분위·상자그림은 두지 않는다. 흩어짐은 분산·표준편차.
  _middleStat(7, '분산', 'Variance', 7.5),
  _middleStat(8, '표준편차', 'Standard deviation', 8.0),
  _middleStat(9, '분산·표준편차 비교', 'Compare variance & SD', 8.0),
  _middleStat(10, '산점도와 상관관계', 'Scatter plots and correlation', 6.5),
];
