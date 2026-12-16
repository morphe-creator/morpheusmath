/// 초등 과학 새 학습소 모델.
///
/// 학년([ElemScienceCourse]) → 단원([ElemScienceUnit]) → 개념 탐색 단계
/// ([ElemScienceStep]) · 미니게임([ElemScienceMiniGame]) · 연습 트리
/// ([ElemScienceTree]) → 문항([ElemScienceProblem]) 순서로 이어진다.
/// 초2~초6도 같은 모델로 [ElemScienceCourses]에 코스 하나만 더하면 된다.
library;

/// 그림 배경 종류. 모두 `CustomPaint`로 그린다.
enum ElemSciBg {
  body,
  street,
  park,
  playground,
  kitchen,
  room,
  dark,
  classroom,
  spring,
  summer,
  autumn,
  winter,
  rain,
  windy,
  garden,
  pond,
  plant,
  tank,
  wall,
  sunrise,
  day,
  sunset,
  night,
}

/// 밤하늘 그림의 달 모양.
enum ElemSciMoon { crescent, half, full }

/// 그림 위에 붙이는 이모지 스티커. [x]·[y]는 0~1 비율, [size]는 그림 높이 비율.
class ElemSciSticker {
  const ElemSciSticker(this.emoji, this.x, this.y, [this.size = 0.16]);

  final String emoji;
  final double x;
  final double y;
  final double size;

  /// 그림자처럼 까맣게 칠한다(실루엣 문제).
  bool get isSilhouette => emoji.startsWith('#');
  String get glyph => isSilhouette ? emoji.substring(1) : emoji;
}

/// 관찰 그림. 글자 표시는 넣지 않는다(정답 단서 금지).
class ElemSciArt {
  const ElemSciArt(this.bg, {this.stickers = const [], this.moon});

  final ElemSciBg bg;
  final List<ElemSciSticker> stickers;
  final ElemSciMoon? moon;
}

/// 개념 탐색 한 화면: 일상 장면 → 짧은 대화 → 핵심 정리.
class ElemScienceStep {
  const ElemScienceStep({
    required this.id,
    required this.title,
    required this.lines,
    required this.point,
    required this.art,
    this.showLabels = false,
  });

  final String id;
  final String title;

  /// 호롱이가 말하는 2~3줄.
  final List<String> lines;

  /// 핵심 한 줄.
  final String point;
  final ElemSciArt art;

  /// 식물 그림 등에 이름표를 보여 줄지(개념 화면 전용).
  final bool showLabels;

  String get spokenText => [title, ...lines, '기억해요. $point'].join(' ');
}

enum ElemSciKind { ox, choice, sort }

/// 연습 문항.
class ElemScienceProblem {
  const ElemScienceProblem({
    required this.id,
    required this.kind,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.explain,
    this.art,
    this.item,
    this.mark,
  });

  final String id;
  final ElemSciKind kind;
  final String prompt;

  /// O/X는 `['O', 'X']`, 분류는 바구니 두 개.
  final List<String> choices;
  final int answer;

  /// 채점 뒤 보여 주는 한 줄 해설.
  final String explain;
  final ElemSciArt? art;

  /// 분류 문제에서 크게 보여 줄 물체(이모지 + 이름).
  final String? item;

  /// 채점 뒤 그림 위에만 띄우는 설명 표시.
  final String? mark;

  bool get isOx => kind == ElemSciKind.ox;
  bool? get oxTrue => isOx ? answer == 0 : null;
  String get correctText => choices[answer];

  ElemScienceProblem withChoices(List<String> next, int nextAnswer) =>
      ElemScienceProblem(
        id: id,
        kind: kind,
        prompt: prompt,
        choices: next,
        answer: nextAnswer,
        explain: explain,
        art: art,
        item: item,
        mark: mark,
      );
}

/// 연습 트리(단계).
class ElemScienceTree {
  const ElemScienceTree({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.pool,
    this.oxPerSession = 4,
    this.otherPerSession = 4,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<ElemScienceProblem> pool;
  final int oxPerSession;
  final int otherPerSession;

  int get sessionSize => oxPerSession + otherPerSession;
}

enum ElemSciGameKind {
  // 초1
  senses,
  wardrobe,
  living,
  sinkFloat,
  shadow,
  daySky,
  // 초2
  magnet,
  pushPull,
  waterForms,
  plantCare,
  habitat,
  lifeCycle,
  // 초3
  springScale,
  animalAdapt,
  plantPlace,
  lifeOrder,
  matterState,
  soundPitch,
  // 초4
  magnetPole,
  waterState,
  landChange,
  microbe,
  moonPhase,
  foodChain,
  // 초5
  heatMove,
  planetOrder,
  solutionPart,
  condensation,
  speedRace,
  acidBase,
  // 초6
  moonCycle,
  gasType,
  plantOrgan,
  lightPath,
  circuitType,
  fireOut,
}

/// 미니게임 보기(감각 단추·바구니·하늘 등).
class ElemSciGameOption {
  const ElemSciGameOption(this.emoji, this.label);

  final String emoji;
  final String label;
}

/// 미니게임 한 판.
class ElemSciGameRound {
  const ElemSciGameRound({
    required this.id,
    required this.emoji,
    required this.label,
    required this.prompt,
    required this.answer,
    required this.why,
    this.options,
    this.target,
  });

  final String id;
  final String emoji;
  final String label;
  final String prompt;

  /// 정답 보기 번호(그림자 놀이는 쓰지 않는다).
  final int answer;

  /// 정답 뒤·오답 힌트로 읽어 주는 까닭.
  final String why;

  /// 판마다 다른 보기(계절 옷장). 없으면 게임 공통 보기.
  final List<ElemSciGameOption>? options;

  /// 그림자 놀이 목표 크기(배율).
  final double? target;
}

class ElemScienceMiniGame {
  const ElemScienceMiniGame({
    required this.id,
    required this.kind,
    required this.title,
    required this.intro,
    required this.rounds,
    this.options = const [],
    this.roundsPerPlay = 6,
    this.balanceAnswers = false,
  });

  final String id;
  final ElemSciGameKind kind;
  final String title;
  final String intro;
  final List<ElemSciGameOption> options;
  final List<ElemSciGameRound> rounds;
  final int roundsPerPlay;

  /// 보기가 셋 이상인 분류·선택형에서도 정답이 고르게 나뉘고 같은 답(같은 자리)이
  /// 3번 이어지지 않게 뽑는다. 보기가 둘인 공통 보기 게임은 이 값과 상관없이 늘 맞춘다.
  final bool balanceAnswers;

  List<ElemSciGameOption> optionsFor(ElemSciGameRound round) =>
      round.options ?? options;
}

class ElemScienceUnit {
  const ElemScienceUnit({
    required this.id,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.accent,
    required this.steps,
    required this.game,
    required this.trees,
  });

  final String id;
  final int number;
  final String title;
  final String subtitle;
  final String emoji;

  /// ARGB 색 값.
  final int accent;
  final List<ElemScienceStep> steps;
  final ElemScienceMiniGame game;
  final List<ElemScienceTree> trees;

  /// 단원 확인 평가: 모든 트리 문항에서 고른다.
  ElemScienceTree get checkTree => ElemScienceTree(
    id: '$id-check',
    title: '단원 확인 평가',
    subtitle: '$title 전체 복습',
    pool: [for (final t in trees) ...t.pool],
    oxPerSession: 4,
    otherPerSession: 6,
  );

  List<ElemScienceProblem> get allProblems => [
    for (final t in trees) ...t.pool,
  ];
}

class ElemScienceCourse {
  const ElemScienceCourse({
    required this.grade,
    required this.title,
    required this.subtitle,
    required this.units,
    this.open = true,
  });

  /// 1~6.
  final int grade;
  final String title;
  final String subtitle;
  final List<ElemScienceUnit> units;
  final bool open;

  String get gradeLabel => '초$grade';
}
