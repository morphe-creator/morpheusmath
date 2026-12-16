/// 초등 사회 학습소 모델 (초3~초6 학년별 트리).
///
/// 학년([ElemSocialCourse]) → 단원([ElemSocialUnit]) → 개념 5단계([ElemSocialStep])
/// → 연습 32문항([ElemSocialProblem], O/X 16 + 객관식 16) → 단원 끝 인터랙션
/// ([ElemSocInteraction] 4종 중 1종) 순서로 이어진다.
///
/// 초등 과학(`ElemScienceCourse`)과 같은 트리 구조다. 초5·초6은 2단계에서
/// 같은 형식의 `units`를 채워 [ElemSocialCourse.isOpen]만 켜면 학년 탭에 바로 열린다.
library;

/// 그림(WebP 폴백 CustomPaint) 장면 종류. 글자·정답 표시는 그리지 않는다.
enum ElemSocScene {
  town,
  townMap,
  compass,
  mountain,
  plain,
  coast,
  oldVillage,
  heritage,
  transport,
  communication,
  festival,
  oldTools,
  family,
  home,
  symbolMap,
  contour,
  museum,
  publicOffice,
  meeting,
  farmVillage,
  fishVillage,
  city,
  factory,
  market,
  bank,
  society,
  digital,
  koreaMap,
  worldMap,
  globe,
  dolmen,
  palace,
  printing,
  astronomy,
  crowd,
  assembly,
  court,
  desert,
  polar,
  energy,
}

/// 왼쪽 자료 카드의 덧붙임 종류.
enum ElemSocDataKind { none, table, timeline }

/// 그림 위 이모지 스티커(개념 그림 전용). [x]·[y]·[size]는 0~1 비율.
class ElemSocSticker {
  const ElemSocSticker(this.emoji, this.x, this.y, [this.size = 0.18]);

  final String emoji;
  final double x;
  final double y;
  final double size;
}

/// 그림 카드 하나. [slotId]의 WebP가 있으면 그것을, 없으면 [scene] 폴백 그림을 보여 준다.
class ElemSocArt {
  const ElemSocArt({
    required this.slotId,
    required this.scene,
    this.stickers = const [],
    this.seed = 0,
  });

  final String slotId;
  final ElemSocScene scene;
  final List<ElemSocSticker> stickers;

  /// 같은 장면이라도 집·나무 자리 등을 조금씩 바꾸는 값.
  final int seed;
}

/// 자료 카드(표·연표). 개념 화면 왼쪽 그림 아래에 붙는다.
class ElemSocData {
  const ElemSocData({
    required this.kind,
    required this.title,
    this.header = const [],
    this.rows = const [],
  });

  final ElemSocDataKind kind;
  final String title;

  /// 표의 머리줄(연표는 비워 둔다).
  final List<String> header;

  /// 표: 칸 목록, 연표: [때, 일] 두 칸.
  final List<List<String>> rows;
}

/// 개념 한 단계: 일상 장면(이야기) → 핵심 개념 → 쉬운 예시.
class ElemSocialStep {
  const ElemSocialStep({
    required this.id,
    required this.title,
    required this.story,
    required this.question,
    required this.point,
    required this.example,
    required this.art,
    this.data,
  });

  final String id;
  final String title;

  /// 왼쪽 「생활 이야기」 2~3줄.
  final List<String> story;

  /// 오른쪽 맨 위 핵심 질문.
  final String question;

  /// 핵심 개념 한두 줄.
  final String point;

  /// 쉬운 예시 한 줄.
  final String example;
  final ElemSocArt art;
  final ElemSocData? data;

  String get spokenText => [title, ...story, question, point, example].join(' ');
}

enum ElemSocKind { ox, choice }

/// 연습 문항. O/X는 `['O', 'X']`, 객관식은 보기 4개.
class ElemSocialProblem {
  const ElemSocialProblem({
    required this.id,
    required this.kind,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.explain,
    required this.art,
  });

  final String id;
  final ElemSocKind kind;
  final String prompt;
  final List<String> choices;
  final int answer;

  /// 채점 뒤 보여 주는 해요체 해설.
  final String explain;

  /// 문제 그림(중립 장면, 정답 단서 없음).
  final ElemSocArt art;

  bool get isOx => kind == ElemSocKind.ox;
  bool? get oxTrue => isOx ? answer == 0 : null;
  String get correctText => choices[answer];
}

/// 연습 세트(트리 한 칸). 한 세트는 O/X 4 + 객관식 4 = 8문항.
class ElemSocialSet {
  const ElemSocialSet({required this.id, required this.title, required this.problems});

  final String id;
  final String title;
  final List<ElemSocialProblem> problems;
}

/// 단원 끝 인터랙션 종류(4종 표준 모듈).
enum ElemSocInteractionKind { mapTap, timelineSort, classifyAttack, choiceSim }

/// 인터랙션 공통 부분.
sealed class ElemSocInteraction {
  const ElemSocInteraction({
    required this.id,
    required this.title,
    required this.intro,
    required this.wrapUp,
  });

  final String id;
  final String title;

  /// 시작 전 안내(해요체).
  final String intro;

  /// 끝난 뒤 되짚는 한 줄.
  final String wrapUp;

  ElemSocInteractionKind get kind;

  /// 인터랙션 배경 그림 WebP 슬롯.
  String get slotId => '$id-bg';
}

// ───────── ① 지도 찍기·탐험 ─────────

/// 지도 위 표시 자리. 이름(라벨)은 맞히기 전에는 보이지 않는다.
class ElemSocMapMarker {
  const ElemSocMapMarker(this.id, this.x, this.y, this.label);

  final String id;
  final double x;
  final double y;

  /// 맞힌 뒤에만 보여 주는 이름.
  final String label;
}

class ElemSocMapTask {
  const ElemSocMapTask({
    required this.prompt,
    required this.answer,
    required this.hint,
    required this.feedback,
  });

  /// 찾을 곳 설명(이름을 바로 말하지 않고 특징으로 설명).
  final String prompt;

  /// 정답 표시 id.
  final String answer;

  /// 틀렸을 때 보여 주는 도움말.
  final String hint;

  /// 맞혔을 때 칭찬과 설명.
  final String feedback;
}

class ElemSocMapTapSpec extends ElemSocInteraction {
  const ElemSocMapTapSpec({
    required super.id,
    required super.title,
    required super.intro,
    required super.wrapUp,
    required this.scene,
    required this.markers,
    required this.tasks,
  });

  final ElemSocScene scene;
  final List<ElemSocMapMarker> markers;
  final List<ElemSocMapTask> tasks;

  @override
  ElemSocInteractionKind get kind => ElemSocInteractionKind.mapTap;

  ElemSocMapMarker markerById(String id) => markers.firstWhere((m) => m.id == id);
}

// ───────── ② 연표 순서 맞추기 ─────────

class ElemSocTimelineCard {
  const ElemSocTimelineCard(this.id, this.emoji, this.text, this.when);

  final String id;
  final String emoji;
  final String text;

  /// 맞힌 뒤 보여 주는 때(예: 「아주 먼 옛날」, 「1970년대」).
  final String when;
}

class ElemSocTimelineRound {
  const ElemSocTimelineRound({
    required this.prompt,
    required this.cards,
    required this.shuffled,
    required this.hint,
    required this.feedback,
  });

  final String prompt;

  /// 바른 시간 순서(오래된 것 → 최근).
  final List<ElemSocTimelineCard> cards;

  /// 처음 늘어놓는 순서(카드 id). 바른 순서와 같지 않아야 한다.
  final List<String> shuffled;
  final String hint;
  final String feedback;
}

class ElemSocTimelineSpec extends ElemSocInteraction {
  const ElemSocTimelineSpec({
    required super.id,
    required super.title,
    required super.intro,
    required super.wrapUp,
    required this.rounds,
  });

  final List<ElemSocTimelineRound> rounds;

  @override
  ElemSocInteractionKind get kind => ElemSocInteractionKind.timelineSort;
}

// ───────── ③ 분류·매칭 타임어택 ─────────

class ElemSocClassifyItem {
  const ElemSocClassifyItem(this.emoji, this.text, this.bin, this.why);

  final String emoji;
  final String text;

  /// 정답 바구니 번호.
  final int bin;

  /// 맞힌 뒤 한 줄 이유.
  final String why;
}

/// 등급(S/A/B). [maxMs] 안에 끝내면 받는다.
class ElemSocGrade {
  const ElemSocGrade(this.letter, this.title, this.stars, this.maxMs);

  final String letter;
  final String title;
  final int stars;
  final int maxMs;
}

class ElemSocClassifySpec extends ElemSocInteraction {
  const ElemSocClassifySpec({
    required super.id,
    required super.title,
    required super.intro,
    required super.wrapUp,
    required this.bins,
    required this.items,
    this.roundsPerPlay = 8,
    this.limitMs = 40000,
    this.balanceAnswers = true,
  });

  /// 바구니 이름(2~3개).
  final List<String> bins;
  final List<ElemSocClassifyItem> items;
  final int roundsPerPlay;
  final int limitMs;

  /// 바구니마다 정답 수를 고르게 하고 같은 바구니가 3번 이어지지 않게 뽑는다.
  final bool balanceAnswers;

  @override
  ElemSocInteractionKind get kind => ElemSocInteractionKind.classifyAttack;

  /// S: 제한의 40%, A: 70%, B: 100% 안.
  List<ElemSocGrade> get grades => [
        ElemSocGrade('S', '번개 분류왕', 3, limitMs * 2 ~/ 5),
        ElemSocGrade('A', '척척 분류사', 2, limitMs * 7 ~/ 10),
        ElemSocGrade('B', '꼼꼼 탐험가', 1, limitMs),
      ];

  ElemSocGrade? gradeFor(int ms) {
    for (final g in grades) {
      if (ms <= g.maxMs) return g;
    }
    return null;
  }
}

// ───────── ④ 짧은 선택형 체험 ─────────

class ElemSocSimOption {
  const ElemSocSimOption(this.text, this.feedback, {this.good, this.delta = 0});

  final String text;
  final String feedback;

  /// true = 바람직한 선택, false = 다시 생각해 볼 선택, null = 정답 없는 의견(투표 등).
  final bool? good;

  /// 계기판(예: 남은 용돈) 변화량.
  final int delta;
}

class ElemSocSimRound {
  const ElemSocSimRound({required this.emoji, required this.situation, required this.options});

  final String emoji;
  final String situation;
  final List<ElemSocSimOption> options;
}

class ElemSocChoiceSimSpec extends ElemSocInteraction {
  const ElemSocChoiceSimSpec({
    required super.id,
    required super.title,
    required super.intro,
    required super.wrapUp,
    required this.rounds,
    this.meterLabel,
    this.meterUnit = '',
    this.meterStart = 0,
  });

  final List<ElemSocSimRound> rounds;

  /// 계기판 이름(없으면 계기판을 숨긴다).
  final String? meterLabel;
  final String meterUnit;
  final int meterStart;

  @override
  ElemSocInteractionKind get kind => ElemSocInteractionKind.choiceSim;
}

// ───────── 단원·코스 ─────────

class ElemSocialUnit {
  const ElemSocialUnit({
    required this.id,
    required this.grade,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.accent,
    required this.steps,
    required this.ox,
    required this.choice,
    required this.interaction,
  });

  final String id;
  final int grade;
  final int number;
  final String title;
  final String subtitle;
  final String emoji;

  /// ARGB 색 값.
  final int accent;
  final List<ElemSocialStep> steps;
  final List<ElemSocialProblem> ox;
  final List<ElemSocialProblem> choice;
  final ElemSocInteraction interaction;

  List<ElemSocialProblem> get problems => [...ox, ...choice];

  /// 연습 세트 4개: 세트마다 O/X 4 + 객관식 4.
  List<ElemSocialSet> get sets => [
        for (var s = 0; s < 4; s++)
          ElemSocialSet(
            id: '$id-set${s + 1}',
            title: '연습 ${s + 1}',
            problems: [
              for (var i = 0; i < 4; i++) ...[
                if (s * 4 + i < ox.length) ox[s * 4 + i],
                if (s * 4 + i < choice.length) choice[s * 4 + i],
              ],
            ],
          ),
      ];
}

class ElemSocialCourse {
  const ElemSocialCourse({
    required this.grade,
    required this.title,
    required this.subtitle,
    required this.units,
    this.isOpen = true,
    this.lockedNote = '',
  });

  final int grade;
  final String title;
  final String subtitle;
  final List<ElemSocialUnit> units;

  /// 2단계부터 초3~초6이 모두 열려 있다. 새 학년을 준비할 때만 `false`로 둔다.
  final bool isOpen;
  final String lockedNote;
}
