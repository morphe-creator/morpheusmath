import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// 수학 대결 문항을 연산 풀이와 같은 좌우 칸에 둔다.
///
/// 객관식 도형·그래프는 오른쪽 칸이다. 보기는 왼쪽 발문 아래에 둔다.
/// 도형·그래프가 없으면 발문은 왼쪽, 보기는 오른쪽 정답란이다.
/// 키패드와 필기 입력은 대결에 두지 않는다.
class DuelMathLayout {
  const DuelMathLayout._();

  /// 디코드된 도형 또는 보이는 그래프가 있으면 오른쪽 칸에 그린다.
  static bool visualOnRight({
    required bool hasGeometry,
    required bool showGraph,
  }) => hasGeometry || showGraph;

  /// 저장 맵 기준. `showGraph`가 빠지면 그래프로 본다.
  static bool fromQuestion(DuelQuestion question) {
    final showGraph = question.function['showGraph'] != false;
    return visualOnRight(
      hasGeometry: question.hasGeometry,
      showGraph: question.hasFunctionGraph && showGraph,
    );
  }

  /// 휴대폰·중등 연산은 1:1. 고등 태블릿 연산은 왼쪽 2, 오른쪽 3.
  static int leftFlex({required bool highSchoolTablet}) =>
      highSchoolTablet ? 2 : 1;

  static int rightFlex({required bool highSchoolTablet}) =>
      highSchoolTablet ? 3 : 1;

  /// 고른 단원이 모두 고등일 때만 오른쪽을 넓힌다. 학년이 섞이면 1:1.
  static bool isHighSchoolTablet({
    required bool tablet,
    required Iterable<String> stageIds,
    required GradeBand? Function(String stageId) gradeOf,
  }) {
    if (!tablet) return false;
    final ids = stageIds.toList();
    if (ids.isEmpty) return false;
    for (final id in ids) {
      if (gradeOf(id) != GradeBand.high) return false;
    }
    return true;
  }
}
