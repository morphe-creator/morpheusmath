/// 중등 사회 학습소 모델 (사회① / 사회② 과목 트리).
///
/// 과목([MidSocialCourse]) → 단원([MidSocialUnit]) → 개념 5단계([MidSocialStep])
/// → 연습 32문항([MidSocialProblem], O/X 16 + ①~⑤ 5지선다 16) → 단원 끝 인터랙션
/// ([MidSocInteraction] 표준 4종 중 1종) (+ 선택 보너스 인터랙션) 순서로 이어진다.
///
/// 초등 사회(`features/social/elementary`)와 같은 틀을 쓰지만 코드·저장 키(`mid_social_v1:`)는 완전히 분리돼 있다.
/// 2단계에서 사회②도 같은 형식으로 채워 두 과목(20단원)이 모두 열려 있다. 새 과목은 [MidSocialCourse.isOpen]으로 잠글 수 있다.
///
/// 인터랙션 확장: 새 종류(예: 2단계 「환율·시장 통합 거래 시뮬레이션」)는
/// ① [MidSocInteractionKind]에 값 추가 ② [MidSocInteraction]을 상속한 Spec 클래스 추가
/// ③ `interactions/mid_soc_interaction_screen.dart`의 `switch`에 화면 한 줄 연결
/// ④ `midSocInteractionKindName`에 이름 추가 — 네 곳만 고치면 된다(sealed class라 빠뜨리면 컴파일 오류로 알려 준다).
library;

import 'package:morpheusmath/core/widgets/study_template/causal/causal_specs.dart';

/// 그림(WebP 폴백 CustomPaint) 장면 종류. 글자·정답 표시는 그리지 않는다.
enum MidSocScene {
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
  // ── 중등 사회① 추가 장면 ──
  worldGrid,
  worldRelief,
  rainforest,
  savanna,
  mediterranean,
  tundra,
  highland,
  river,
  karst,
  volcano,
  quake,
  storm,
  pyramid,
  climateChart,
  // ── 중등 사회② 추가 장면 ──
  ballot,
  supplyDemand,
  econChart,
  tradePort,
}

/// 왼쪽 자료 카드의 덧붙임 종류.
enum MidSocDataKind { none, table, timeline }

/// 그림 위 이모지 스티커(개념 그림 전용). [x]·[y]·[size]는 0~1 비율.
class MidSocSticker {
  const MidSocSticker(this.emoji, this.x, this.y, [this.size = 0.18]);

  final String emoji;
  final double x;
  final double y;
  final double size;
}

/// 그림 카드 하나. [slotId]의 WebP가 있으면 그것을, 없으면 [scene] 폴백 그림을 보여 준다.
class MidSocArt {
  const MidSocArt({
    required this.slotId,
    required this.scene,
    this.stickers = const [],
    this.seed = 0,
  });

  final String slotId;
  final MidSocScene scene;
  final List<MidSocSticker> stickers;

  /// 같은 장면이라도 집·나무 자리 등을 조금씩 바꾸는 값.
  final int seed;
}

/// 자료 카드(표·연표). 개념 화면 왼쪽 그림 아래에 붙는다.
class MidSocData {
  const MidSocData({
    required this.kind,
    required this.title,
    this.header = const [],
    this.rows = const [],
  });

  final MidSocDataKind kind;
  final String title;

  /// 표의 머리줄(연표는 비워 둔다).
  final List<String> header;

  /// 표: 칸 목록, 연표: [때, 일] 두 칸.
  final List<List<String>> rows;
}

/// 개념 한 단계: 일상 장면(이야기) → 핵심 개념 → 쉬운 예시.
class MidSocialStep {
  const MidSocialStep({
    required this.id,
    required this.title,
    required this.story,
    required this.question,
    required this.point,
    required this.example,
    required this.art,
    this.data,
    this.check,
    this.chain,
    this.motions = const [],
  });

  final String id;
  final String title;

  /// (선택) 원인 → 과정 → 결과 사슬. 개념 풀이 마디가 넘어갈 때 칸이 하나씩 열리고 개념이 끝날 때까지 왼쪽에 남는다.
  final CausalChainSpec? chain;

  /// (선택) 사슬과 함께 보여 줄 원리 움직임(사슬 칸이 [CausalMotionSpec.atReveal]만큼 열리면 그림 자리에 나온다).
  final List<CausalMotionSpec> motions;

  /// 왼쪽 「생활 이야기」 2~3줄.
  final List<String> story;

  /// 오른쪽 맨 위 핵심 질문.
  final String question;

  /// 핵심 개념 한두 줄.
  final String point;

  /// 쉬운 예시 한 줄.
  final String example;
  final MidSocArt art;
  final MidSocData? data;

  /// 호롱이 문답(생각해 보기) 질문. 대화형 개념 화면에서 쓴다.
  final MidSocCheck? check;

  String get spokenText => [title, ...story, question, point, example].join(' ');
}

/// 호롱이 문답: 3지 고르기. 틀린 단추는 잠기고 [hint]를 보여 준 뒤 정답을 고를 때까지 기다린다.
class MidSocCheck {
  const MidSocCheck({required this.ask, required this.choices, required this.answer, required this.hint});

  final String ask;
  final List<String> choices;
  final int answer;
  final String hint;
}

enum MidSocKind { ox, choice }

/// 연습 문항. O/X는 `['O', 'X']`, 객관식은 ①~⑤ 보기 5개(중등 5지선다).
class MidSocialProblem {
  const MidSocialProblem({
    required this.id,
    required this.kind,
    required this.prompt,
    required this.choices,
    required this.answer,
    required this.explain,
    required this.art,
  });

  final String id;
  final MidSocKind kind;
  final String prompt;
  final List<String> choices;
  final int answer;

  /// 채점 뒤 보여 주는 해요체 해설.
  final String explain;

  /// 문제 그림(중립 장면, 정답 단서 없음).
  final MidSocArt art;

  bool get isOx => kind == MidSocKind.ox;
  bool? get oxTrue => isOx ? answer == 0 : null;
  String get correctText => choices[answer];
}

/// 연습 세트(트리 한 칸). 한 세트는 O/X 4 + 5지선다 4 = 8문항.
class MidSocialSet {
  const MidSocialSet({required this.id, required this.title, required this.problems});

  final String id;
  final String title;
  final List<MidSocialProblem> problems;
}

/// 단원 끝 인터랙션 종류(4종 표준 모듈).
enum MidSocInteractionKind {
  mapTap,
  timelineSort,
  classifyAttack,
  choiceSim,

  /// 보너스: 호롱이의 기후별 가옥 짓기.
  houseBuild,
  // 「사회 통합 시뮬레이션룸」(거상 스타일 교역·환율·시장 통합 거래)은 `tradeSim` 같은 새 종류를 이 아래에 더한다.
}

/// 인터랙션 공통 부분.
sealed class MidSocInteraction {
  const MidSocInteraction({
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

  MidSocInteractionKind get kind;

  /// 인터랙션 배경 그림 WebP 슬롯.
  String get slotId => '$id-bg';
}

// ───────── ① 지도 찍기·탐험 ─────────

/// 지도 위 표시 자리. 이름(라벨)은 맞히기 전에는 보이지 않는다.
class MidSocMapMarker {
  const MidSocMapMarker(this.id, this.x, this.y, this.label);

  final String id;
  final double x;
  final double y;

  /// 맞힌 뒤에만 보여 주는 이름.
  final String label;
}

class MidSocMapTask {
  const MidSocMapTask({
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

class MidSocMapTapSpec extends MidSocInteraction {
  const MidSocMapTapSpec({
    required super.id,
    required super.title,
    required super.intro,
    required super.wrapUp,
    required this.scene,
    required this.markers,
    required this.tasks,
  });

  final MidSocScene scene;
  final List<MidSocMapMarker> markers;
  final List<MidSocMapTask> tasks;

  @override
  MidSocInteractionKind get kind => MidSocInteractionKind.mapTap;

  MidSocMapMarker markerById(String id) => markers.firstWhere((m) => m.id == id);
}

// ───────── ② 연표 순서 맞추기 ─────────

class MidSocTimelineCard {
  const MidSocTimelineCard(this.id, this.emoji, this.text, this.when);

  final String id;
  final String emoji;
  final String text;

  /// 맞힌 뒤 보여 주는 때(예: 「아주 먼 옛날」, 「1970년대」).
  final String when;
}

class MidSocTimelineRound {
  const MidSocTimelineRound({
    required this.prompt,
    required this.cards,
    required this.shuffled,
    required this.hint,
    required this.feedback,
  });

  final String prompt;

  /// 바른 시간 순서(오래된 것 → 최근).
  final List<MidSocTimelineCard> cards;

  /// 처음 늘어놓는 순서(카드 id). 바른 순서와 같지 않아야 한다.
  final List<String> shuffled;
  final String hint;
  final String feedback;
}

class MidSocTimelineSpec extends MidSocInteraction {
  const MidSocTimelineSpec({
    required super.id,
    required super.title,
    required super.intro,
    required super.wrapUp,
    required this.rounds,
  });

  final List<MidSocTimelineRound> rounds;

  @override
  MidSocInteractionKind get kind => MidSocInteractionKind.timelineSort;
}

// ───────── ③ 분류·매칭 타임어택 ─────────

class MidSocClassifyItem {
  const MidSocClassifyItem(this.emoji, this.text, this.bin, this.why);

  final String emoji;
  final String text;

  /// 정답 바구니 번호.
  final int bin;

  /// 맞힌 뒤 한 줄 이유.
  final String why;
}

/// 등급(S/A/B). [maxMs] 안에 끝내면 받는다.
class MidSocGrade {
  const MidSocGrade(this.letter, this.title, this.stars, this.maxMs);

  final String letter;
  final String title;
  final int stars;
  final int maxMs;
}

class MidSocClassifySpec extends MidSocInteraction {
  const MidSocClassifySpec({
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

  /// 바구니 이름(2~5개). 놀이 화면에서는 세로로 쌓여 좁은 화면에서도 넘치지 않는다.
  final List<String> bins;
  final List<MidSocClassifyItem> items;
  final int roundsPerPlay;
  final int limitMs;

  /// 바구니마다 정답 수를 고르게 하고 같은 바구니가 3번 이어지지 않게 뽑는다.
  final bool balanceAnswers;

  @override
  MidSocInteractionKind get kind => MidSocInteractionKind.classifyAttack;

  /// S: 제한의 40%, A: 70%, B: 100% 안.
  List<MidSocGrade> get grades => [
        MidSocGrade('S', '번개 분류왕', 3, limitMs * 2 ~/ 5),
        MidSocGrade('A', '척척 분류사', 2, limitMs * 7 ~/ 10),
        MidSocGrade('B', '꼼꼼 탐험가', 1, limitMs),
      ];

  MidSocGrade? gradeFor(int ms) {
    for (final g in grades) {
      if (ms <= g.maxMs) return g;
    }
    return null;
  }
}

// ───────── ④ 짧은 선택형 체험 ─────────

class MidSocSimOption {
  const MidSocSimOption(this.text, this.feedback, {this.good, this.delta = 0});

  final String text;
  final String feedback;

  /// true = 바람직한 선택, false = 다시 생각해 볼 선택, null = 정답 없는 의견(투표 등).
  final bool? good;

  /// 계기판(예: 남은 용돈) 변화량.
  final int delta;
}

class MidSocSimRound {
  const MidSocSimRound({required this.emoji, required this.situation, required this.options});

  final String emoji;
  final String situation;
  final List<MidSocSimOption> options;
}

class MidSocChoiceSimSpec extends MidSocInteraction {
  const MidSocChoiceSimSpec({
    required super.id,
    required super.title,
    required super.intro,
    required super.wrapUp,
    required this.rounds,
    this.meterLabel,
    this.meterUnit = '',
    this.meterStart = 0,
  });

  final List<MidSocSimRound> rounds;

  /// 계기판 이름(없으면 계기판을 숨긴다).
  final String? meterLabel;
  final String meterUnit;
  final int meterStart;

  @override
  MidSocInteractionKind get kind => MidSocInteractionKind.choiceSim;
}

// ───────── ⑤ 보너스: 호롱이의 기후별 가옥 짓기 ─────────

/// 호롱이 표정. 고양이 귀·말풍선 없이 얼굴 표정만 바뀐다.
enum MidSocHorongMood {
  /// 기다리는 얼굴(고르기 전).
  calm,

  /// 기후에 맞는 집: 활짝 웃음.
  happy,

  /// 더워서 땀을 뻘뻘.
  hot,

  /// 추워서 덜덜 떨며 울먹.
  cold,

  /// 눅눅하고 비가 새서 울먹.
  soggy,

  /// 속상해서 울먹.
  sad,
}

class MidSocHouseOption {
  const MidSocHouseOption({
    required this.emoji,
    required this.text,
    required this.fits,
    required this.mood,
    required this.line,
    required this.why,
  });

  final String emoji;

  /// 가옥 구조 설명.
  final String text;

  /// 이 기후에 맞는 집인가.
  final bool fits;

  /// 지은 뒤 호롱이 표정.
  final MidSocHorongMood mood;

  /// 호롱이 대사.
  final String line;

  /// 맞는/안 맞는 까닭 한 줄.
  final String why;
}

class MidSocHouseRound {
  const MidSocHouseRound({
    required this.climate,
    required this.emoji,
    required this.scene,
    required this.condition,
    required this.options,
  });

  final String climate;
  final String emoji;
  final MidSocScene scene;

  /// 날씨·기후 조건.
  final String condition;
  final List<MidSocHouseOption> options;

  int get fitIndex => options.indexWhere((o) => o.fits);
}

class MidSocHouseBuildSpec extends MidSocInteraction {
  const MidSocHouseBuildSpec({
    required super.id,
    required super.title,
    required super.intro,
    required super.wrapUp,
    required this.rounds,
  });

  final List<MidSocHouseRound> rounds;

  @override
  MidSocInteractionKind get kind => MidSocInteractionKind.houseBuild;
}

// ───────── 단원·코스 ─────────

class MidSocialUnit {
  const MidSocialUnit({
    required this.id,
    required this.code,
    required this.course,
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
    this.bonus,
  });

  final String id;

  /// 화면에 보이는 단원 코드(예: 중사1-01).
  final String code;

  /// 1 = 사회①, 2 = 사회②.
  final int course;

  /// 학습 템플릿 배치용 학년 번호(중1 = 7).
  final int grade;
  final int number;
  final String title;
  final String subtitle;
  final String emoji;

  /// ARGB 색 값.
  final int accent;
  final List<MidSocialStep> steps;
  final List<MidSocialProblem> ox;
  final List<MidSocialProblem> choice;
  final MidSocInteraction interaction;

  /// 선택 보너스 인터랙션(예: 중사1-03 「호롱이의 기후별 가옥 짓기」). 없으면 null.
  final MidSocInteraction? bonus;

  List<MidSocialProblem> get problems => [...ox, ...choice];

  /// 연습 세트 4개: 세트마다 O/X 4 + 5지선다 4.
  List<MidSocialSet> get sets => [
        for (var s = 0; s < 4; s++)
          MidSocialSet(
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

class MidSocialCourse {
  const MidSocialCourse({
    required this.course,
    required this.grade,
    required this.title,
    required this.subtitle,
    required this.units,
    this.isOpen = true,
    this.lockedNote = '',
  });

  /// 1 = 사회①, 2 = 사회②.
  final int course;
  final int grade;
  final String title;
  final String subtitle;
  final List<MidSocialUnit> units;

  /// 2단계부터 사회①·② 모두 `true`. 준비 중인 과목을 더할 때만 `false`와 [lockedNote]를 쓴다.
  final bool isOpen;
  final String lockedNote;
}
