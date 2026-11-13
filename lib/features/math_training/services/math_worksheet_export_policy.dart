import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

/// Word(.docx) 시험지 내보내기 지원 여부.
///
/// 앱 화면 캡처(PNG)로 도형([geometryExtras])은 넣을 수 있지만,
/// 아래 유형은 인쇄 품질·문항 의존성이 낮아 파일 생성 버튼을 숨긴다.
///
/// - **함수 탭** (`M-FN-*`, `H-FN-*`): 그래프 읽기·좌표 플롯 등
///   [functionExtras] / 특수 그래프 UI 의존. 함수 그래프 PNG 파이프라인 미비.
/// - **미적분 탭** (`H-LIM-*`, `H-CONT-*`, `H-DER-*`, `H-INT-*`):
///   극한·연속·미분·적분 그래프·특수 표기.
///
/// 기하 도형·대수·방정식 등 텍스트·geometryExtras 캡처로 충분한 레벨은 true.
bool supportsWordWorksheetExport(SkillLevelDefinition level) {
  if (!level.implemented) return false;

  final id = level.id;

  // 함수 탭 (중등·고등 함수 트리)
  if (level.tab == MathSkillTab.functions ||
      id.startsWith('M-FN-') ||
      id.startsWith('H-FN-')) {
    return false;
  }

  // 미적분 탭
  if (level.tab == MathSkillTab.calculus ||
      id.startsWith('H-LIM-') ||
      id.startsWith('H-CONT-') ||
      id.startsWith('H-DER-') ||
      id.startsWith('H-INT-')) {
    return false;
  }

  // 앱 터치 전용 (인쇄 시험지 부적합)
  if (id == 'M-GEO-15') return false;

  return true;
}
