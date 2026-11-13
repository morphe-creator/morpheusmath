import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

/// 중등 함수(일차·이차) 트리의 그래프 배치 정책.
///
/// - **주관식 + 그래프 필수**: 문제 **아래** ([functionGraphPrefersLeft])
///   정답 키패드가 오른쪽을 쓰므로 그래프를 왼쪽에 둔다.
/// - **객관식 + 그래프 필수**: 정답란 쪽 **그래프 탭** ([functionGraphShowsOnRightTab])
/// - **식·개념만 / 시각 데이터 없음**: 그래프 없음
/// - **좌표 찍기·영역**: 그래프가 입력 도구이므로 오른쪽
///
/// 이차 비교·그래프 선택·참고 포물면도 객관식이면 **오른 탭**.
bool functionGraphPrefersLeft(MathProblem problem) {
  final extras = problem.functionExtras;
  if (extras == null || !extras.showGraph) return false;
  final kind = extras.kind;

  // 객관식(번호 선택) → 오른쪽 탭
  if (multipleChoiceOptionCount(problem) != null) return false;
  // 기울기 순위: 전용 MC UI + 오른쪽 그래프 탭
  if (kind == FunctionQuizKind.slopeRank) return false;

  // 좌표 찍기·영역: 오른쪽에서 터치
  if (kind == FunctionQuizKind.plotPoint ||
      kind == FunctionQuizKind.planeRegion) {
    return false;
  }

  // 식·개념만 (시각 페이로드 없음이 기본)
  if (kind == FunctionQuizKind.linearIdentify ||
      kind == FunctionQuizKind.interceptFromEquation ||
      kind == FunctionQuizKind.quadraticIdentify ||
      kind == FunctionQuizKind.quadraticAFromPoint) {
    return false;
  }

  // 주관식 + 그래프 필수 (좌표읽기 격자점 포함)
  return functionQuizHasVisualGraphData(problem);
}

/// 시각 데이터가 있는지 (빈 탭 방지)
bool functionQuizHasVisualGraphData(MathProblem problem) {
  final extras = problem.functionExtras;
  if (extras == null || !extras.showGraph) return false;
  if (extras.parabolas.isNotEmpty) return true;
  if (extras.graphLines.isNotEmpty) return true;
  if (extras.graphPoint1 != null || extras.graphPoint2 != null) return true;
  if (extras.latticePoints.isNotEmpty) return true;
  if (extras.slopeNumerator != null) return true;
  if (extras.xIntercept != null) return true;
  final kind = extras.kind;
  return kind == FunctionQuizKind.plotPoint ||
      kind == FunctionQuizKind.planeRegion;
}

/// 오른쪽 그래프 탭에 함수 좌표 격자를 둘지.
bool functionGraphShowsOnRightTab(MathProblem problem) {
  final kind = problem.functionExtras?.kind;
  if (kind == null) return false;
  // 문제 아래에 이미 그리는 주관식 → 탭 중복 금지
  if (functionGraphPrefersLeft(problem)) return false;

  // 순수 개념 MC
  if (kind == FunctionQuizKind.linearIdentify ||
      kind == FunctionQuizKind.quadraticIdentify) {
    return false;
  }
  // 식만 절편 (그래프 의도 없음)
  if (kind == FunctionQuizKind.interceptFromEquation) {
    return false;
  }

  // 좌표 상호작용
  if (kind == FunctionQuizKind.plotPoint ||
      kind == FunctionQuizKind.planeRegion) {
    return true;
  }

  // 이차 점→a, 비교, 그래프 선택, 참고 포물선 등: 데이터가 있을 때만
  return functionQuizHasVisualGraphData(problem);
}
