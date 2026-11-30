/// 통합사회 단원 모델.
///
/// 개념 정리와 개념문제·연습문제·실전문제를 화면과 분리해 보관한다.
/// 12단원 본문은 social_integrated_unit12.dart에 있다.
enum SocialProblemLayer {
  concept,
  practice,
  exam;

  String get labelKo => switch (this) {
    SocialProblemLayer.concept => '개념문제',
    SocialProblemLayer.practice => '연습문제',
    SocialProblemLayer.exam => '실전문제',
  };

  static SocialProblemLayer? byName(String name) {
    for (final layer in SocialProblemLayer.values) {
      if (layer.name == name) return layer;
    }
    return null;
  }
}

class SocialConceptSection {
  const SocialConceptSection({
    required this.title,
    required this.body,
    this.points = '',
  });

  final String title;
  final String body;

  /// 주제 장의 왼쪽 핵심. 비어 있으면 이 단원은 한 장 스크롤로 보여 준다.
  final String points;

  bool get hasPoints => points.trim().isNotEmpty;
}

class SocialGlossaryItem {
  const SocialGlossaryItem({required this.term, required this.explanation});
  final String term;
  final String explanation;
}

class SocialQuestion {
  const SocialQuestion({
    required this.id,
    required this.group,
    required this.prompt,
    required this.choices,
    required this.answerIndex,
    required this.explanation,
    this.source,
    this.sourceTable = const [],
    this.type = '선택형',
  });

  final String id;
  final String group;
  final String prompt;
  final List<String> choices;
  final int answerIndex;
  final String explanation;
  final String? source;
  final List<List<String>> sourceTable;
  final String type;

  bool get hasSourceTable => sourceTable.isNotEmpty;
}

class SocialIntegratedUnit {
  const SocialIntegratedUnit({
    required this.id,
    required this.number,
    required this.areaTitle,
    required this.title,
    required this.subtitle,
    required this.overview,
    required this.sections,
    required this.glossary,
    required this.conceptQuestions,
    required this.practiceQuestions,
    required this.examQuestions,
    required this.thinkingSteps,
    required this.oneLineSummary,
    required this.examTrap,
    this.slotTitle = '',
  });

  final String id;

  /// 과정 목록의 표시 순서. 저장 키는 id를 사용한다.
  final int number;

  /// 2022 통합사회2의 다섯 영역 이름.
  final String areaTitle;

  final String title;

  /// 시중 16단원 자리 이름. 비어 있으면 [title]과 같다.
  final String slotTitle;

  final String subtitle;
  final String overview;
  final List<SocialConceptSection> sections;
  final List<SocialGlossaryItem> glossary;
  final List<SocialQuestion> conceptQuestions;
  final List<SocialQuestion> practiceQuestions;
  final List<SocialQuestion> examQuestions;
  final List<String> thinkingSteps;
  final String oneLineSummary;
  final String examTrap;

  String get curriculumTitle => slotTitle.isEmpty ? title : slotTitle;

  bool get hasQuestions =>
      conceptQuestions.isNotEmpty ||
      practiceQuestions.isNotEmpty ||
      examQuestions.isNotEmpty;

  bool get hasNotes =>
      sections.isNotEmpty ||
      glossary.isNotEmpty ||
      thinkingSteps.isNotEmpty ||
      oneLineSummary.trim().isNotEmpty ||
      examTrap.trim().isNotEmpty;

  /// 모든 절에 핵심이 있으면 주제마다 왼쪽 핵심 · 오른쪽 설명으로 넘긴다.
  bool get usesDualNotes =>
      sections.isNotEmpty && sections.every((section) => section.hasPoints);

  List<SocialQuestion> questionsFor(SocialProblemLayer layer) =>
      switch (layer) {
        SocialProblemLayer.concept => conceptQuestions,
        SocialProblemLayer.practice => practiceQuestions,
        SocialProblemLayer.exam => examQuestions,
      };
}
