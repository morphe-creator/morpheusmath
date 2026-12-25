/// 비문학 훈련소 · 단계별 훈련(단계별 독해) 모델.
/// 분야(field) 키로 철학 외 영역을 더 붙일 수 있다.
library;

/// 학생이 고르는 독립 읽기 분야.
class StagedReadingField {
  const StagedReadingField({required this.id, required this.labelKo});

  final String id;
  final String labelKo;

  static const philosophy = StagedReadingField(id: 'philosophy', labelKo: '철학');

  static const science = StagedReadingField(id: 'science', labelKo: '과학');

  static const people = StagedReadingField(id: 'people', labelKo: '인물');
  static const arts = StagedReadingField(id: 'arts', labelKo: '예술');
  static const socialScience = StagedReadingField(
    id: 'social_science',
    labelKo: '사회과학',
  );
  static const technology = StagedReadingField(
    id: 'technology',
    labelKo: '기술',
  );

  static const List<StagedReadingField> all = [
    philosophy,
    science,
    people,
    arts,
    socialScience,
    technology,
  ];

  static StagedReadingField? byId(String id) {
    for (final field in all) {
      if (field.id == id) return field;
    }
    return null;
  }
}

enum StagedReadingIntroPlacement { frontHint, afterStory, afterQuestions }

enum StagedReadingUnitKind { unit, exam }

class StagedReadingPhilosopher {
  const StagedReadingPhilosopher({
    required this.id,
    required this.nameKo,
    this.oneLine = '',
    this.nonfictionUnitId,
  });

  final String id;
  final String nameKo;
  final String oneLine;

  /// 비문학 훈련소 철학 계보 단원 id. 없으면 연결하지 않는다.
  final String? nonfictionUnitId;

  bool get hasLineageLink =>
      nonfictionUnitId != null && nonfictionUnitId!.trim().isNotEmpty;
}

class StagedReadingQuestion {
  const StagedReadingQuestion({
    required this.id,
    required this.no,
    required this.prompt,
    required this.choices,
    required this.answerIndex,
    required this.explanation,
    this.passageRef,
    this.passageTitle = '',
    this.passageParagraphs = const [],
    this.diagnosticEligible = false,
  });

  final String id;
  final int no;
  final String prompt;
  final List<String> choices;
  final int answerIndex;
  final String explanation;

  /// Cleans the explicit answer/reason/evidence export format for learners.
  String get learnerExplanation {
    const reasonMarker = '왜 정답일까요?';
    const evidenceMarker = '근거 찾기';
    final start = explanation.indexOf(reasonMarker);
    if (start < 0) return explanation;
    final reasonStart = start + reasonMarker.length;
    final end = explanation.indexOf(evidenceMarker, reasonStart);
    if (end < 0) return explanation;
    final reason = explanation.substring(reasonStart, end).trim();
    if (reason.isEmpty) return explanation;
    final evidence = explanation.substring(end + evidenceMarker.length)
        .trim()
        .replaceFirst(RegExp(r'^\|\s*'), '');
    return evidence.isEmpty ? reason : '$reason\n근거: $evidence';
  }


  /// 단원 문항: 'story' 또는 'explain'.
  final String? passageRef;
  final String passageTitle;
  final List<String> passageParagraphs;
  final bool diagnosticEligible;

  bool get hasAttachedPassage =>
      passageParagraphs.any((line) => line.trim().isNotEmpty);
}

class StagedReadingWriting {
  const StagedReadingWriting({
    required this.id,
    required this.prompt,
    this.starter = '내 생각:',
    this.sampleAnswer = '',
    this.selfCheckHint = '',
  });

  final String id;
  final String prompt;
  final String starter;
  final String sampleAnswer;
  final String selfCheckHint;
}

class StagedReadingUnit {
  const StagedReadingUnit({
    required this.id,
    required this.field,
    required this.fieldLabelKo,
    required this.stage,
    required this.number,
    required this.kind,
    required this.title,
    required this.storyParagraphs,
    required this.explainParagraphs,
    required this.questions,
    required this.introPlacement,
    this.philosophers = const [],
    this.frontHint = const [],
    this.afterStoryPhilosophers = const [],
    this.afterQuestionPhilosophers = const [],
    this.connect = const [],
    this.writings = const [],
    this.glossary = const {},
  });

  final String id;
  final String field;
  final String fieldLabelKo;
  final int stage;
  final int number;
  final StagedReadingUnitKind kind;
  final String title;
  final List<String> storyParagraphs;
  final List<String> explainParagraphs;
  final List<StagedReadingQuestion> questions;
  final StagedReadingIntroPlacement introPlacement;
  final List<StagedReadingPhilosopher> philosophers;
  final List<String> frontHint;
  final List<String> afterStoryPhilosophers;
  final List<String> afterQuestionPhilosophers;
  final List<String> connect;
  final List<StagedReadingWriting> writings;
  final Map<String, String> glossary;

  bool get isExam => kind == StagedReadingUnitKind.exam;

  String get displayTitle {
    if (isExam) {
      final setLabel = number == 101 ? 'A' : 'B';
      return '$stage단계 통합 평가 $setLabel';
    }
    return title;
  }

  String get stageLabelKo => '$stage단계';

  List<String> passageFor(StagedReadingQuestion question) {
    if (question.hasAttachedPassage) return question.passageParagraphs;
    if (question.passageRef == 'story') return storyParagraphs;
    if (question.passageRef == 'explain') return explainParagraphs;
    return const [];
  }
}
