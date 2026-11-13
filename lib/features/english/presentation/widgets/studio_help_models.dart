/// 학습실 「사용법」 안내 데이터.
///
/// 화면에 보이는 안내 문자열은 기능별 전용 파일에 모아 둔다.
/// - 영어: `english_studio_help_texts.dart`
/// - 국어(비문학): `korean_studio_help_texts.dart`
library;

/// 학습 순서 카드의 한 단계 (번호는 목록 순서대로 1부터 자동).
class StudioHelpStep {
  const StudioHelpStep({required this.title, required this.where});

  /// 짧은 단계 이름. 예: 지문 추출
  final String title;

  /// 실제 화면·버튼 이름으로 쓴 한 줄 설명.
  final String where;
}

/// 안내 카드 한 개 (제목 + 본문).
class StudioHelpSection {
  const StudioHelpSection({required this.heading, required this.body});

  final String heading;
  final String body;
}

/// 사용법 팝업 한 장의 내용.
class StudioHelpContent {
  const StudioHelpContent({
    required this.title,
    required this.sections,
    this.stepsHeading,
    this.steps = const [],
    this.currentSteps = const {},
  });

  final String title;
  final List<StudioHelpSection> sections;

  /// 맨 위 학습 순서 카드 제목 (없으면 카드 생략).
  final String? stepsHeading;
  final List<StudioHelpStep> steps;

  /// 지금 화면에 해당하는 단계 번호(1부터). 카드에서 강조 표시.
  final Set<int> currentSteps;
}
