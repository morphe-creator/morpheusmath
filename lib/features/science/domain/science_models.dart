import 'dart:math';

/// 과학학습소·실험소 맵 노드. 학습소는 개념 → 연습 → 심화, 실험은 실험소에서 연다.
enum ScienceNodeKind { theory, lab, practice, exam, advanced }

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
  bool get isExam => kind == ScienceNodeKind.exam;
  bool get isAdvanced => kind == ScienceNodeKind.advanced;
  bool get isQuiz => isPractice || isExam || isAdvanced;

  String get kindLabelKo => switch (kind) {
    ScienceNodeKind.theory => '개념',
    ScienceNodeKind.lab => '실험',
    ScienceNodeKind.practice => '연습',
    ScienceNodeKind.exam => '실전',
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
    this.columnFlex,
  });

  final List<String> headers;
  final List<List<String>> rows;
  final String caption;

  /// 열 너비 비율(왼쪽부터). null이면 모든 열을 같은 너비로 둔다.
  /// ㄱㄴㄷ 보기 표는 [boxColumnFlex](1:5)를 써서 보기 글자 칸을 넓힌다.
  final List<int>? columnFlex;

  /// ㄱ, ㄴ, ㄷ 표의 열 너비 비율: 이름 칸 : 내용 칸 = 1 : 5.
  static const List<int> boxColumnFlex = [1, 5];
}

/// 문제를 풀 때 보는 자료 한 덩어리(글 + 표). 문제 화면에서는 해설 칸의
/// 「자료」 탭에 둔다(자료가 둘 이상이면 「자료1」「자료2」).
class ScienceMaterial {
  const ScienceMaterial({this.text = '', this.table});

  final String text;
  final ScienceTheoryTable? table;

  bool get isEmpty => text.trim().isEmpty && table == null;
}

/// 그림 설명(범례) 한 줄 앞에 붙는 색·모양 표시. 그림 안의 색 약속과 같은 색을 쓴다.
/// 코랄 화살표 = 중력, 청록 화살표 = 부력, 파랑 화살표 = 물이 누르는 힘,
/// 보라 화살표 = 막대가 물을 미는 힘, 노랑 = 그 밖의 힘(줄·바닥·스프링)과 방향·강조 표시,
/// 연한 파랑 = 물, 청록빛 = 소금물.
enum ScienceFigureMark {
  coralDown(0xFFEC7063),
  tealUp(0xFF26A69A),
  goldArrow(0xFFFFC446),
  goldBox(0xFFFFC446),
  goldLine(0xFFFFC446),
  blueArrow(0xFF608CD6),
  purpleDown(0xFF9C70CC),
  coralDot(0xFFEC7063),
  blueDot(0xFF78AAE6),
  orangeDot(0xFFF6966E),
  waterBox(0xFF8BC9EC),
  saltBox(0xFF78CDD7),
  honeyBox(0xFFE8962C),
  dashed(0xFF564A62),
  inkBracket(0xFF564A62),
  object(0xFFBAB2A8);

  const ScienceFigureMark(this.argb);

  /// 0xAARRGGBB. 그림을 그린 색과 같은 값이다.
  final int argb;
}

/// 그림 아래 「그림 설명」 한 줄: 색·모양 표시 + 이름 + 뜻.
class ScienceFigureNote {
  const ScienceFigureNote(this.mark, this.label, this.text);

  final ScienceFigureMark mark;

  /// 짧은 이름(예: 「코랄 화살표」).
  final String label;

  /// 한 줄 뜻.
  final String text;
}

/// 개념 쪽 그림 한 장. 이야기 칸 제목 줄 오른쪽의 「그림1」「그림2」 버튼으로 연다.
/// [asset] 파일이 없으면 「[그림 자리: [placeholder]]」 설명 카드를 대신 보여 준다.
/// 경로 규칙: `assets/science/img/<단원 id>/<쪽 두 자리>_<번호>.webp`.
class ScienceFigure {
  const ScienceFigure({
    required this.asset,
    required this.placeholder,
    this.remotePath,
    this.caption = '',
    this.notes = const [],
    this.takeaway = '',
    this.canvasWidth,
    this.canvasHeight,
    this.labels = const [],
  });

  final String asset;

  /// 원격 자산을 쓰는 그림의 Storage 경로. 번들 자산은 null이다.
  final String? remotePath;

  /// 그림에 담길 내용 설명(파일이 없을 때 카드에 그대로 보인다).
  final String placeholder;

  /// 그림 아래 한 줄 설명. 비어 있으면 그리지 않는다.
  final String caption;

  /// 그림 바로 아래 「그림 설명」 영역에 나오는 범례. 비어 있으면 영역을 그리지 않는다.
  final List<ScienceFigureNote> notes;

  /// 「그림 설명」 아래 강조 박스에 나오는 「그림이 말해 주는 것」 한두 문장. 비어 있으면 그리지 않는다.
  final String takeaway;

  /// 글자가 빠진 앱용 WebP 위에 올릴 라벨 기준 크기와 라벨.
  final double? canvasWidth;
  final double? canvasHeight;
  final List<ScienceFigureLabel> labels;
}

class ScienceFigureLabel {
  const ScienceFigureLabel({
    required this.text,
    required this.x,
    required this.y,
    required this.size,
    required this.colorValue,
    this.horizontalAlign = 'center',
    this.verticalAlign = 'center',
    this.bold = false,
  });

  final String text;
  final double x;
  final double y;
  final double size;
  final int colorValue;
  final String horizontalAlign;
  final String verticalAlign;
  final bool bold;
}

/// 개념 쪽 끝에서 직접 입력 없이 스스로 확인하는 짧은 점검.
class ScienceShortCheck {
  const ScienceShortCheck({
    required this.id,
    required this.question,
    required this.answer,
    required this.explanation,
  });

  final String id;
  final String question;
  final String answer;
  final String explanation;
}

class ScienceDualPage {
  const ScienceDualPage({
    required this.title,
    required this.points,
    required this.story,
    this.glossary,
    this.additionalExplanation,
    this.illustAsset,
    this.motionGraph,
    this.tables = const [],
    this.steps = const [],
    this.figures = const [],
    this.checkIds = const [],
    this.shortChecks = const [],
  });

  final String title;
  final String points;
  final String story;

  /// 오른쪽 ‘용어정리’ 탭. 비어 있으면 탭을 두지 않는다.
  final String? glossary;

  /// 오른쪽 ‘추가설명’ 탭. 본문만으로 이해하기 어려운 개념을 대화체 예시로 풀어 쓴다.
  final String? additionalExplanation;

  /// DualPane 그림 탭. 은설·흑설은 귀 없는 SD만. `docs/science/illustration_principles.md`.
  final String? illustAsset;

  /// 가로수 실험과 같은 x-t / v-t. DualPane 그래프 탭.
  final ScienceMotionGraph? motionGraph;

  /// 왼쪽 요점 아래 칠판 표.
  final List<ScienceTheoryTable> tables;

  /// 제목 아래 판단 순서 칩.
  final List<String> steps;

  /// 이야기 칸 제목 줄 오른쪽 끝에 「그림1」… 버튼으로 나오는 그림들. 없으면 버튼도 없다.
  final List<ScienceFigure> figures;

  /// 이 쪽을 읽은 뒤 이어서 푸는 「개념 문제」의 문항 id(연습 문항 재사용, 한 쪽에 1~2개).
  /// 비어 있으면 문제 없이 다음 쪽으로 넘어간다. 점수·별·진도에는 반영하지 않는다.
  final List<String> checkIds;

  /// 정답 보기 후 「맞았어요 / 다시 볼래요」로만 확인하는 주관식 점검.
  final List<ScienceShortCheck> shortChecks;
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
    this.tables = const [],
    this.materials = const [],
    this.wrongReasons,
    this.keepChoiceOrder = false,
    this.popupFigureAsset,
    this.popupFigureCaption = '',
    this.choiceImageAssets,
  });

  final String id;
  final String question;
  final List<String> choices;
  final int correctIndex;

  /// 보기 순서 자체가 뜻을 갖는 문항(〈보기〉 조합형 ㄱ, ㄴ · 마지막 칸 「없음」 ·
  /// 차례대로 놓인 숫자 등). true면 [shuffledChoices]가 순서를 바꾸지 않는다.
  final bool keepChoiceOrder;

  /// 정답 설명. [wrongReasons]가 있으면 틀린 보기 설명은 따로 붙는다.
  final String why;

  /// 문제에 딸린 표(헤더 + 행). 문제 영역에 표 위젯으로 그리고, 정답 확인 뒤 해설 영역의
  /// 「자료1」탭에서도 볼 수 있다. 지문에 표를 글자로 넣지 않는다.
  final List<ScienceTheoryTable> tables;

  /// 문제 풀이에 필요한 자료. 문제 칸이 아니라 해설 칸의 「자료」 탭에 둔다.
  /// 풀기 전에도 보이고(처음 열린 탭), 정답을 확인하면 해설 탭이 먼저 열린다.
  final List<ScienceMaterial> materials;

  /// [choices]와 같은 순서의 「틀린 이유」. 정답 자리는 null이다. null이면 보기별 설명이 없다.
  final List<String?>? wrongReasons;

  /// 틀린 보기마다 이유가 있는지.
  bool get hasWrongReasons =>
      wrongReasons != null &&
      wrongReasons!.any((r) => r != null && r.trim().isNotEmpty);

  /// 해설 ‘기억할 요점’ 탭. 비어 있으면 해설을 한 덩어리로 둔다.
  final String? whyPoints;

  /// 그래프·도표.
  final String? imageAsset;

  /// 장면 삽화. 둘 다 있으면 연습에서 탭으로 고른다.
  final String? sceneAsset;

  /// 팝업으로만 여는 문항 그림(도형). 본문에는 그리지 않고 문제 칸 머리글의
  /// [도형 보기] 버튼으로 연다. 비어 있으면 버튼이 없다. [imageAsset]과 따로 쓴다.
  final String? popupFigureAsset;

  /// [popupFigureAsset] 아래에 붙는 그림 설명(글자 표기).
  final String popupFigureCaption;

  bool get hasPopupFigure =>
      popupFigureAsset != null && popupFigureAsset!.trim().isNotEmpty;

  /// 보기가 그래프인 문항: [choices]와 같은 순서의 보기 그림. [choices]는 그림 설명으로 쓴다.
  /// [shuffledChoices]가 보기와 함께 섞는다.
  final List<String>? choiceImageAssets;

  bool get hasChoiceImages =>
      choiceImageAssets != null && choiceImageAssets!.length == choices.length;

  SciencePredictItem shuffledChoices([Random? random]) {
    if (keepChoiceOrder) return this;
    final entries = [
      for (var i = 0; i < choices.length; i++) MapEntry(i, choices[i]),
    ]..shuffle(random ?? Random());
    final reasons = wrongReasons;
    return SciencePredictItem(
      id: id,
      question: question,
      choices: [for (final entry in entries) entry.value],
      correctIndex: entries.indexWhere((entry) => entry.key == correctIndex),
      why: why,
      whyPoints: whyPoints,
      imageAsset: imageAsset,
      sceneAsset: sceneAsset,
      tables: tables,
      materials: materials,
      wrongReasons: reasons == null
          ? null
          : [for (final entry in entries) reasons[entry.key]],
      keepChoiceOrder: keepChoiceOrder,
      popupFigureAsset: popupFigureAsset,
      popupFigureCaption: popupFigureCaption,
      choiceImageAssets: hasChoiceImages
          ? [for (final entry in entries) choiceImageAssets![entry.key]]
          : choiceImageAssets,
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
