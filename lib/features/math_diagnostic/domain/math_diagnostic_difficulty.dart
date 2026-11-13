import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';

/// 레인 위치에서 난이도를 유도한다. 1=앞쪽, 2=중간, 3=뒤쪽.
/// 이차 이상 방정식을 쓰면 한 단계 올린다(최대 3).
int diagnosticDifficultyOf({
  required SkillLevelDefinition level,
  required List<String> laneLevelIds,
}) {
  var base = 2;
  final i = laneLevelIds.indexOf(level.id);
  final n = laneLevelIds.length;
  if (i >= 0 && n > 0) {
    if (n == 1) {
      base = 2;
    } else {
      final t = i / (n - 1);
      if (t <= 1 / 3) {
        base = 1;
      } else if (t <= 2 / 3) {
        base = 2;
      } else {
        base = 3;
      }
    }
  }
  if (level.usesQuadraticOrHigherEquation && base < 3) {
    base += 1;
  }
  return base;
}

/// 커리큘럼 트리 레인 한 줄. 테스트에서 주입한다.
class MathDiagnosticLane {
  const MathDiagnosticLane({
    required this.tab,
    required this.title,
    required this.levelIds,
  });

  final CurriculumProgressTab tab;
  final String title;
  final List<String> levelIds;
}

List<MathDiagnosticLane> mathDiagnosticLanesFromTree() {
  return [
    for (final tab in CurriculumProgressTab.values)
      for (final lane in CurriculumProgressTree.lanesFor(tab))
        MathDiagnosticLane(
          tab: tab,
          title: lane.title,
          levelIds: List<String>.from(lane.levelIds),
        ),
  ];
}
