import 'dart:math';

/// 과학학습소·실험소 맵 노드. 학습소는 개념 → 연습 → 심화, 실험은 실험소에서 연다.
enum ScienceNodeKind {
  theory,
  lab,
  practice,
  advanced,
}

/// 과학 콘텐츠를 학교급·과목별로 묶기 위한 공통 과정 메타데이터.
/// 기존 중등 노드는 기본값을 사용하므로 기존 데이터와 호환된다.
enum ScienceSchoolStage { middle, high }

enum ScienceCourse { middleScience, integratedScience1, integratedScience2 }

class ScienceLevel {
  const ScienceLevel({
    required this.id,
    required this.unitIndex,
    required this.kind,
    required this.titleKo,
    required this.subtitleKo,
    required this.goalKo,
    this.playable = false,
    this.schoolStage = ScienceSchoolStage.middle,
    this.course = ScienceCourse.middleScience,
    this.domainKo,
    this.unitTitleKo,
    this.achievementStandards = const [],
  });

  final String id;
  final int unitIndex;
  final ScienceNodeKind kind;
  final String titleKo;
  final String subtitleKo;
  final String goalKo;

  /// false면 맵에 잠금만 보이고 화면을 열지 않는다.
  final bool playable;

  final ScienceSchoolStage schoolStage;
  final ScienceCourse course;
  final String? domainKo;
  final String? unitTitleKo;
  final List<String> achievementStandards;

  bool get isHighSchool => schoolStage == ScienceSchoolStage.high;
  bool get isIntegratedScience2 => course == ScienceCourse.integratedScience2;

  bool get isTheory => kind == ScienceNodeKind.theory;
  bool get isLab => kind == ScienceNodeKind.lab;
  bool get isPractice => kind == ScienceNodeKind.practice;
  bool get isAdvanced => kind == ScienceNodeKind.advanced;
  bool get isQuiz => isPractice || isAdvanced;

  String get kindLabelKo => switch (kind) {
        ScienceNodeKind.theory => '개념',
        ScienceNodeKind.lab => '실험',
        ScienceNodeKind.practice => '연습',
        ScienceNodeKind.advanced => '심화',
      };
}

/// 개념 기본서 한 장 — 왼쪽 요점, 오른쪽 이야기(·용어정리·참고).
/// 칠판 안 비교표. 음운 짝·음절 짜임처럼 자리를 나란히 보여 줄 때 쓴다.
class ScienceTheoryTable {
  const ScienceTheoryTable({
    required this.headers,
    required this.rows,
    this.caption = '',
  });

  final List<String> headers;
  final List<List<String>> rows;
  final String caption;
}

class ScienceDualPage {
  const ScienceDualPage({
    required this.title,
    required this.points,
    required this.story,
    this.glossary,
    this.illustAsset,
    this.motionGraph,
    this.tables = const [],
    this.steps = const [],
  });

  final String title;
  final String points;
  final String story;

  /// 오른쪽 ‘용어정리’ 탭. 비어 있으면 탭을 두지 않는다.
  final String? glossary;

  /// DualPane 그림 탭. 은설·흑설은 귀 없는 SD만. `docs/science/illustration_principles.md`.
  final String? illustAsset;

  /// 가로수 실험과 같은 x-t / v-t. DualPane 그래프 탭.
  final ScienceMotionGraph? motionGraph;

  /// 왼쪽 요점 아래 칠판 표.
  final List<ScienceTheoryTable> tables;

  /// 제목 아래 판단 순서 칩.
  final List<String> steps;
}

/// DualPane에 가로수 실험 그래프를 다시 그린다. 새 실험이 아니다.
class ScienceMotionGraph {
  const ScienceMotionGraph({
    required this.kind,
    this.acceleration = 0,
    this.initialVelocity = 0,
    this.timeS = 10,
    this.maxTimeS = 10,
  });

  final ScienceMotionGraphKind kind;
  final double acceleration;
  final double initialVelocity;
  final double timeS;
  final double maxTimeS;
}

enum ScienceMotionGraphKind { xt, vt }

/// 개념 마지막 장 — 공식·예시·반드시 남을 말. 이야기 뒤에 붙인다.
class ScienceMemoryPack {
  const ScienceMemoryPack({
    required this.formulas,
    required this.examples,
    required this.mustRemember,
    this.quizzes = const [],
  });

  /// 공식·정의. 한 줄씩.
  final List<String> formulas;

  /// 숫자·장면 예시.
  final List<String> examples;

  /// 시험에서 헷갈리지 않게 남길 말.
  final List<String> mustRemember;

  /// 핵심을 다시 고르는 짧은 암기 퀴즈.
  final List<SciencePredictItem> quizzes;

  bool get isEmpty =>
      formulas.isEmpty && examples.isEmpty && mustRemember.isEmpty;
}

/// 예측 객관식 한 문항.
class SciencePredictItem {
  const SciencePredictItem({
    required this.id,
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.why,
    this.whyPoints,
    this.imageAsset,
    this.sceneAsset,
  });

  final String id;
  final String question;
  final List<String> choices;
  final int correctIndex;
  final String why;

  /// 해설 ‘기억할 요점’ 탭. 비어 있으면 해설을 한 덩어리로 둔다.
  final String? whyPoints;
  /// 그래프·도표.
  final String? imageAsset;
  /// 장면 삽화. 둘 다 있으면 연습에서 탭으로 고른다.
  final String? sceneAsset;

  SciencePredictItem shuffledChoices([Random? random]) {
    final entries = [
      for (var i = 0; i < choices.length; i++) MapEntry(i, choices[i]),
    ]..shuffle(random ?? Random());
    return SciencePredictItem(
      id: id,
      question: question,
      choices: [for (final entry in entries) entry.value],
      correctIndex: entries.indexWhere((entry) => entry.key == correctIndex),
      why: why,
      whyPoints: whyPoints,
      imageAsset: imageAsset,
      sceneAsset: sceneAsset,
    );
  }
}

/// 실험 화면 초기 칸 (맵 노드에서 들어올 때).
enum CartLabPane { concept, experiment, practice }
/// 맵 구역. 학년 칸막이가 아니라 숲의 자리.
class ScienceMapZone {
  const ScienceMapZone({
    required this.id,
    required this.titleKo,
    required this.subtitleKo,
    required this.accentValue,
    required this.levels,
  });

  final String id;
  final String titleKo;
  final String subtitleKo;
  final int accentValue;
  final List<ScienceLevel> levels;
}
