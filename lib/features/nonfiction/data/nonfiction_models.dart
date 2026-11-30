/// 비문학 훈련소 · 철학 계보 모델.
library;

enum NonfictionTradition {
  western,
  eastern;

  String get labelKo => switch (this) {
    NonfictionTradition.western => '서양철학',
    NonfictionTradition.eastern => '동양철학',
  };
}

enum NonfictionEra {
  ancient,
  medieval,
  modern,
  contemporary,
  overview;

  String get labelKo => switch (this) {
    NonfictionEra.ancient => '고대',
    NonfictionEra.medieval => '중세',
    NonfictionEra.modern => '근대',
    NonfictionEra.contemporary => '현대',
    NonfictionEra.overview => '총괄',
  };

  String get backdropAsset => switch (this) {
    NonfictionEra.ancient => 'assets/image/nonfiction/phil_tree_ancient.webp',
    NonfictionEra.medieval => 'assets/image/nonfiction/phil_tree_medieval.webp',
    NonfictionEra.modern => 'assets/image/nonfiction/phil_tree_modern.webp',
    NonfictionEra.contemporary =>
      'assets/image/nonfiction/phil_tree_contemporary.webp',
    NonfictionEra.overview => 'assets/image/nonfiction/phil_tree_overview.webp',
  };
}

enum NonfictionUnitKind { philosopher, summary, overview }

enum NonfictionLayer {
  check,
  passage;

  String get labelKo => switch (this) {
    NonfictionLayer.check => '확인 문제',
    NonfictionLayer.passage => '비문학 실전',
  };

  static NonfictionLayer? byName(String? name) {
    for (final layer in NonfictionLayer.values) {
      if (layer.name == name) return layer;
    }
    return null;
  }
}

class NonfictionLineage {
  const NonfictionLineage({
    required this.stem,
    required this.previous,
    required this.next,
  });

  final String stem;
  final String previous;
  final String next;
}

class NonfictionTable {
  const NonfictionTable({
    this.heading = '',
    required this.headers,
    required this.rows,
    this.note = '',
  });

  final String heading;
  final List<String> headers;
  final List<List<String>> rows;
  final String note;

  bool get isEmpty => headers.isEmpty && rows.isEmpty;
}

class NonfictionConfusedPair {
  const NonfictionConfusedPair({required this.title, required this.table});

  final String title;
  final NonfictionTable table;
}

/// 원고의 제목·본문·표 순서를 그대로 보존하는 범용 개념 섹션.
class NonfictionConceptSection {
  const NonfictionConceptSection({
    required this.heading,
    this.paragraphs = const [],
    this.table,
  });

  final String heading;
  final List<String> paragraphs;
  final NonfictionTable? table;
}

class NonfictionGlossaryItem {
  const NonfictionGlossaryItem({
    required this.term,
    required this.explanation,
    this.who,
  });

  final String term;
  final String explanation;
  final String? who;
}

/// 보기 하나 = 보기 글 + 그 보기의 해설 + 정답 여부.
class NonfictionChoice {
  const NonfictionChoice({
    required this.index,
    required this.text,
    required this.explanation,
    required this.isAnswer,
  });

  /// 원고(Word)의 보기 번호(0부터).
  final int index;
  final String text;

  /// 해설 속 번호는 `{④|는}` 같은 자리표로 들어 있다. 화면 번호로 바꿔 보여 준다.
  final String explanation;
  final bool isAnswer;
}

class NonfictionQuestion {
  const NonfictionQuestion({
    required this.no,
    required this.prompt,
    required this.choices,
    this.choiceExplanations = const [],
    required this.answerIndex,
    required this.explanation,
    this.wrongExplanation = '',
    this.reviewUnits = const [],
    this.passage = const [],
    this.bogi = '',
    this.points = 2,
    this.passageGroupId,
  });

  final int no;
  final String prompt;
  final List<String> choices;

  /// 보기별 해설(원고 보기 순서). 없으면 빈 목록이고 전체 해설만 쓴다.
  final List<String> choiceExplanations;
  final int answerIndex;
  final String explanation;
  final String wrongExplanation;
  final List<String> reviewUnits;

  /// 문항 전용 짧은 지문(확인 문제의 【지문】).
  final List<String> passage;
  final String bogi;
  final int points;
  final String? passageGroupId;

  bool get hasLocalPassage => passage.any((line) => line.trim().isNotEmpty);

  /// 원고 보기 [index]의 해설. 없으면 빈 문자열.
  String choiceExplanation(int index) =>
      index >= 0 && index < choiceExplanations.length
      ? choiceExplanations[index]
      : '';

  bool get hasChoiceExplanations =>
      choiceExplanations.any((text) => text.trim().isNotEmpty);

  List<NonfictionChoice> get choiceItems => [
    for (var i = 0; i < choices.length; i++)
      NonfictionChoice(
        index: i,
        text: choices[i],
        explanation: choiceExplanation(i),
        isAnswer: i == answerIndex,
      ),
  ];
}

class NonfictionPassagePart {
  const NonfictionPassagePart({required this.tag, required this.paragraphs});

  /// '(가)' · '(나)' 또는 빈 문자열.
  final String tag;
  final List<String> paragraphs;
}

class NonfictionPassageGroup {
  const NonfictionPassageGroup({
    required this.id,
    required this.intro,
    required this.questionNos,
    required this.parts,
  });

  final String id;
  final String intro;
  final List<int> questionNos;
  final List<NonfictionPassagePart> parts;

  bool get isComposite =>
      parts.length >= 2 && parts.any((part) => part.tag.isNotEmpty);
}

class NonfictionUnit {
  const NonfictionUnit({
    required this.id,
    this.tradition = NonfictionTradition.western,
    required this.era,
    required this.number,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.fullTitle,
    this.lineage,
    required this.start,
    required this.oneLine,
    this.overviewMeta = '',
    required this.explain,
    required this.examples,
    this.compare,
    required this.glossary,
    required this.checkQuestions,
    required this.sharedPassage,
    required this.passageQuestions,
    this.passageGroups = const [],
    this.flow,
    this.differenceTable,
    this.confusedIntro = '',
    this.confusedPairs = const [],
    this.conceptSections = const [],
  });

  final String id;
  final NonfictionTradition tradition;
  final NonfictionEra era;
  final int number;
  final NonfictionUnitKind kind;
  final String title;
  final String subtitle;
  final String fullTitle;
  final NonfictionLineage? lineage;
  final String start;
  final String oneLine;
  final String overviewMeta;
  final List<String> explain;
  final List<String> examples;
  final NonfictionTable? compare;
  final List<NonfictionGlossaryItem> glossary;
  final List<NonfictionQuestion> checkQuestions;
  final List<String> sharedPassage;
  final List<NonfictionQuestion> passageQuestions;
  final List<NonfictionPassageGroup> passageGroups;
  final NonfictionTable? flow;
  final NonfictionTable? differenceTable;
  final String confusedIntro;
  final List<NonfictionConfusedPair> confusedPairs;
  final List<NonfictionConceptSection> conceptSections;

  String get displayTitle => subtitle.isEmpty ? title : '$title: $subtitle';

  bool get hasNotes =>
      kind != NonfictionUnitKind.overview &&
      (start.trim().isNotEmpty ||
          oneLine.trim().isNotEmpty ||
          explain.isNotEmpty ||
          examples.isNotEmpty ||
          (compare != null && !compare!.isEmpty) ||
          glossary.isNotEmpty ||
          (flow != null && !flow!.isEmpty) ||
          (differenceTable != null && !differenceTable!.isEmpty) ||
          confusedPairs.isNotEmpty ||
          conceptSections.isNotEmpty);

  List<NonfictionQuestion> questionsFor(NonfictionLayer layer) =>
      switch (layer) {
        NonfictionLayer.check => checkQuestions,
        NonfictionLayer.passage => passageQuestions,
      };

  NonfictionPassageGroup? groupById(String? id) {
    if (id == null) return null;
    for (final group in passageGroups) {
      if (group.id == id) return group;
    }
    return null;
  }

  /// 철학자·총정리 ⑧용 기본 지문 그룹이 없을 때 공유 지문을 쓴다.
  List<NonfictionPassagePart> passagePartsFor(NonfictionQuestion question) {
    final group = groupById(question.passageGroupId);
    if (group != null && group.parts.isNotEmpty) return group.parts;
    if (question.hasLocalPassage) {
      return [NonfictionPassagePart(tag: '', paragraphs: question.passage)];
    }
    if (sharedPassage.isNotEmpty && passageQuestions.contains(question)) {
      return [NonfictionPassagePart(tag: '', paragraphs: sharedPassage)];
    }
    return const [];
  }

  /// 좌지문 우문항 배치를 쓸지. 확인 문제의 짧은 【지문】은 문항 쪽에 둔다.
  /// 철학자·총정리의 공유 지문은 ⑧ 비문학 실전에만 붙인다.
  bool usesLeftPassage(NonfictionQuestion question) {
    final group = groupById(question.passageGroupId);
    if (group != null && group.parts.isNotEmpty) return true;
    if (question.hasLocalPassage) return false;
    return sharedPassage.isNotEmpty && passageQuestions.contains(question);
  }

  String passageIntroFor(NonfictionQuestion question) {
    return groupById(question.passageGroupId)?.intro ?? '';
  }
}
