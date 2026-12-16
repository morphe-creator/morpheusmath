// ════════════════════════════════════════════════════════════════════
//  4단계 학습 구조 — 단원 원고/데이터 스펙
//  새 단원은 이 스펙(UnitSpec)만 채우면 되고, UI 코드(template.dart)는 건드리지 않는다.
// ════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';

typedef P = (double, double);

/// 고등 사회 v2 과목 테마 (포인트 색 + 과목명)
///  · 사회 5과목: 통합사회 · 생활과 윤리 · 사회·문화 · 정치와 법 · 경제
///  · 역사 선택 2과목: 동아시아사(딥 앰버/청동) · 세계사(로열 퍼플/슬레이트)
///  · 한국사(적갈) · 한국지리(청록) · 세계지리(남색) — T-170, 2026-12-04 연결
enum SubjArea {
  tongsa('통합사회', Color(0xFFC8641A), '통합사회'),
  ethics('생활과 윤리', Color(0xFFC2336B), '생활과 윤리'),
  soccul('사회·문화', Color(0xFF2F6FDE), '사회·문화'),
  polilaw('정치와 법', Color(0xFF5B4FD1), '정치와 법'),
  econ('경제', Color(0xFF1F8F5F), '경제'),
  eastasia('동아시아사', Color(0xFFA0621C), '동아시아사'),
  worldhist('세계사', Color(0xFF6A3FA0), '세계사'),
  korhist('한국사', Color(0xFF9A3B32), '한국사'),
  korgeo('한국지리', Color(0xFF0F8C84), '한국지리'),
  worldgeo('세계지리', Color(0xFF3446A8), '세계지리');

  const SubjArea(this.label, this.color, this.deepSubject);
  final String label;
  final Color color;
  final String deepSubject;
}

// ───────── 그래프 스펙 ─────────
sealed class GShape {
  const GShape();
}

/// 색칠 면(채움) — 해설 그림에서만 허용
class GPoly extends GShape {
  const GPoly(this.pts, this.fill, {this.stroke, this.sw = 2.4});
  final List<P> pts;
  final Color fill;
  final Color? stroke;
  final double sw;
}

/// 자료 곡선/직선 (dashed=true 는 보조선 취급)
class GLine extends GShape {
  const GLine(this.pts, this.color, {this.w = 3.4, this.dashed = false});
  final List<P> pts;
  final Color color;
  final double w;
  final bool dashed;
}

class GDots extends GShape {
  const GDots(this.pts, this.color, {this.r = 6});
  final List<P> pts;
  final Color color;
  final double r;
}

/// 치수선(양쪽 화살표)
class GDim extends GShape {
  const GDim(this.a, this.b, this.color);
  final P a, b;
  final Color color;
}

class GLabel {
  const GLabel(this.t, this.v, this.text, {this.color = const Color(0xFF26252B), this.boxed = false, this.size = 20, this.anchor = Alignment.center, this.nudge = Offset.zero, this.bold = true});
  final double t, v;
  final String text; // 수식 마크업($..$) 사용 가능
  final Color color;
  final bool boxed, bold;
  final double size;
  final Alignment anchor;
  final Offset nudge; // 설계 px
}

/// 자료(Material): 그래프, 측정 표 등 — 화면 좌측에 쌓이는 단위
abstract class MaterialSpec {
  const MaterialSpec();
  int get flex;
  bool get isCleanForQuestion;
}

class GraphSpec extends MaterialSpec {
  const GraphSpec({
    required this.tMax,
    required this.vMax,
    this.tStep = 1,
    this.vStep = 1,
    this.grid = false,
    this.tTicks,
    this.vTicks,
    this.vTitle = 'v (m/s)',
    this.tTitle = 't (s)',
    this.shapes = const [],
    this.labels = const [],
    this.caption,
  });
  final double tMax, vMax, tStep, vStep;
  final bool grid;
  final List<double>? tTicks, vTicks;
  final String vTitle, tTitle;
  final List<GShape> shapes;
  final List<GLabel> labels;
  final String? caption;

  @override
  int get flex => 6;

  /// 문제 그림 규칙: 색칠·보조선·치수선·라벨·격자 금지 (축 + 눈금 + 자료 선/점만)
  @override
  bool get isCleanForQuestion => !grid && labels.isEmpty && shapes.every((s) => (s is GLine && !s.dashed) || s is GDots);
}

/// 측정 표 자료. rows[0] 이 머리줄, 각 줄의 첫 칸은 머리칸. 수식 마크업 사용 가능.
class TableSpec extends MaterialSpec {
  const TableSpec(this.rows, {this.hiRows = const {}, this.caption, this.colFlex, this.dense = false});
  final List<List<String>> rows;
  /// 열 너비 비율 (null = 머리칸 5 : 나머지 3). 문장이 긴 열은 크게 준다.
  final List<int>? colFlex;
  /// 문장형 표: 글자를 한 단계 작게 (선택과목 서술형 자료)
  final bool dense;
  final Map<int, Color> hiRows; // 강조 줄: 왼쪽 포인트 바(자료 소통·해설). 배경·글자색에는 쓰지 않음.
  final String? caption;
  @override
  int get flex => 4;
  @override
  bool get isCleanForQuestion => hiRows.isEmpty;
}

/// 지문 · 사례 · 사상가 대화 · 법 조항 자료. entries 의 각 줄 = (머리표, 본문). 머리표가 빈 문자열이면 본문만.
/// 예: [('갑', '...'), ('을', '...')] → 머리표 알약 + 본문. hi 는 해설용 강조(문제에서는 금지).
class PassageSpec extends MaterialSpec {
  const PassageSpec(this.entries, {this.kind = '지문', this.title, this.caption, this.hi = const {}});
  final List<(String, String)> entries;
  final String kind; // 탭 이름에 쓰는 자료 종류 (지문 · 대화 · 사례 · 조항 · 선택지)
  final String? title, caption;
  final Map<int, Color> hi;
  @override
  int get flex => 6;
  @override
  bool get isCleanForQuestion => hi.isEmpty;
}

/// 연습장(빈 격자 메모판) 자료 — 표 문제처럼 자료가 작을 때 학생이 직접 그려 보는 자리
class ScratchSpec extends MaterialSpec {
  const ScratchSpec(this.hint);
  final String hint;
  @override
  int get flex => 6;
  @override
  bool get isCleanForQuestion => true;
}

/// 막대그래프 자료
class BarItem {
  const BarItem(this.label, this.value, {this.color});
  final String label; // 마크업 가능
  final double value;
  final Color? color;
}

class BarSpec extends MaterialSpec {
  const BarSpec(this.bars, {required this.yMax, required this.yStep, this.yTitle = '', this.showValues = true, this.hi = const {}, this.caption, this.valueSuffix = ''});
  final List<BarItem> bars;
  final double yMax, yStep;
  final String yTitle, valueSuffix;
  final bool showValues;
  final Set<int> hi; // 해설용 강조
  final String? caption;
  @override
  int get flex => 6;
  @override
  bool get isCleanForQuestion => hi.isEmpty;
}

/// 도식(흐름/단계) 자료: 상자 → 화살표 → 상자
class FlowNode {
  const FlowNode(this.label, {this.sub, this.icon});
  final String label; // 마크업
  final String? sub;
  final IconData? icon;
}

class FlowSpec extends MaterialSpec {
  const FlowSpec(this.nodes, {this.edges = const [], this.hi = const {}, this.notes = const [], this.title, this.caption});
  final List<FlowNode> nodes;
  final List<String> edges; // 화살표 위 글자 (nodes.length-1 개, 빈 문자열 허용)
  final Set<int> hi; // 해설용 강조 상자
  final List<String> notes; // 해설용 풀이 메모
  final String? title, caption;
  @override
  int get flex => 5;
  @override
  bool get isCleanForQuestion => hi.isEmpty && notes.isEmpty;
}

/// 스펙트럼 자료 (흡수/방출 선)
class SpecRow {
  const SpecRow(this.label, this.lines);
  final String label;
  final List<double> lines; // nm (400~700)
}

class SpectrumSpec extends MaterialSpec {
  const SpectrumSpec(this.rows, {this.absorption = true, this.hi = const {}, this.caption});
  final List<SpecRow> rows;
  final bool absorption;
  final Map<int, Color> hi; // 해설용: 행 강조
  final String? caption;
  @override
  int get flex => 6;
  @override
  bool get isCleanForQuestion => hi.isEmpty;
}

/// 원자 모형(보어 모형) 자료
class AtomDraw {
  const AtomDraw(this.symbol, this.shells, {this.caption, this.charge = ''});
  final String symbol;
  final List<int> shells; // 껍질별 전자 수
  final String? caption; // 마크업
  final String charge; // 예: '+', '2-'
}

class AtomSpec extends MaterialSpec {
  const AtomSpec(this.atoms, {this.arrows = const [], this.hiOuter = false, this.caption});
  final List<AtomDraw> atoms;
  final List<String> arrows; // 원자 사이 화살표 글자
  final bool hiOuter; // 해설용: 원자가 전자 강조
  final String? caption;
  @override
  int get flex => 6;
  @override
  bool get isCleanForQuestion => !hiOuter;
}

/// 주기율표(1~4주기, 1·2·13~18족) 자료
class PeriodicSpec extends MaterialSpec {
  const PeriodicSpec({this.showNumbers = true, this.marks = const {}, this.hi = const {}, this.hiGroup, this.caption});
  final bool showNumbers;
  final Map<int, String> marks; // 원자 번호 → 표시 글자(문제 대상 X 등)
  final Map<int, Color> hi; // 해설용 강조
  final int? hiGroup; // 해설용 족 강조
  final String? caption;
  @override
  int get flex => 6;
  @override
  bool get isCleanForQuestion => hi.isEmpty && hiGroup == null;
}

/// 일상 장면 타일 (개념 노드 '쉬운 예')
class IconSceneSpec extends MaterialSpec {
  const IconSceneSpec(this.tiles, {this.caption});
  final List<(IconData, String)> tiles;
  final String? caption;
  @override
  int get flex => 4;
  @override
  bool get isCleanForQuestion => true;
}

// ───────── 장면(일러스트) 스펙 : scenes.dart 의 레지스트리 키 ─────────
class SceneTag {
  const SceneTag(this.text, this.color, {this.top = true});
  final String text;
  final Color color;
  final bool top;
}

class SceneSpec {
  const SceneSpec(this.kind, {this.tags = const []});
  final String kind;
  final List<SceneTag> tags;
}

// ───────── 우측(호롱이 대화·문제) 블록 ─────────
sealed class Block {
  const Block({this.essential = true});
  final bool essential; // false 면 좁은 화면(폰 가로)에서 생략
}

class BubbleB extends Block {
  const BubbleB(this.paras, {this.short, super.essential});
  final List<String> paras;
  final List<String>? short; // 좁은 화면(폰 가로)용 압축 문장
}

class AnswerB extends Block {
  const AnswerB(this.text, {super.essential});
  final String text;
}

class LineS {
  const LineS(this.text, {this.size = 21, this.weight = FontWeight.w500, this.color = const Color(0xFF26252B), this.align = TextAlign.start});
  final String text;
  final double size;
  final FontWeight weight;
  final Color color;
  final TextAlign align;
}

class CardB extends Block {
  const CardB(this.lines, {this.tone, super.essential});
  final List<LineS> lines;
  final Color? tone; // null = 흰 카드
}

class TableB extends Block {
  const TableB(this.rows, {this.highlight, this.rowColors = const {}, super.essential});
  final List<List<String>> rows; // 0번 행 = 머리글
  final int? highlight;
  final Map<int, Color> rowColors;
}

class StepS {
  const StepS(this.n, this.text, this.color);
  final String n, text;
  final Color color;
}

class StepsB extends Block {
  const StepsB(this.steps, {super.essential});
  final List<StepS> steps;
}

/// 5지선다 문제 (보기는 템플릿이 오름차순으로 채움)
class ProblemB extends Block {
  const ProblemB(this.stem, this.options, {super.essential});
  final String stem;
  final List<String> options;
}

// ───────── 하단 버튼/칩 ─────────
enum Act { normal, selected, correct, muted, primary }

class ActionS {
  const ActionS(this.label, {this.kind = Act.normal, this.icon, this.flex = 1, this.size = 20});
  final String label;
  final Act kind;
  final IconData? icon;
  final int flex;
  final double size;
}

class ChipS {
  const ChipS(this.text, this.color, {this.filled = false, this.icon, this.gradient = false});
  final String text;
  final Color color;
  final bool filled, gradient;
  final IconData? icon;
}

class BannerS {
  const BannerS(this.text, this.icon);
  final String text;
  final IconData icon;
}

// ───────── 한 화면 (개념/자료 소통/심화 공통) ─────────
class ScreenSpec {
  const ScreenSpec({
    required this.materials,
    this.scene,
    this.leftBanner,
    this.chips = const [],
    this.blocks = const [],
    this.actions = const [],
    this.tab = 0,
  });
  final int tab; // 자료가 2개 이상일 때 처음 보여 줄 자료 탭 (설명 화면에서 호롱이가 짚는 자료)
  final List<MaterialSpec> materials; // 좌측에 위→아래로 쌓임
  final SceneSpec? scene;
  final BannerS? leftBanner;
  final List<ChipS> chips;
  final List<Block> blocks;
  final List<List<ActionS>> actions; // 각 행: 1개면 가로 꽉, 여러 개면 나란히
}

// ───────── 3단계: 수치 변형 규칙 ─────────
class ParamRange {
  const ParamRange(this.name, this.min, this.max, {this.step = 1});
  final String name;
  final int min, max, step;
}

class PracticeInstance {
  const PracticeInstance({
    required this.stem,
    required this.questionMaterials,
    required this.solutionMaterials,
    required this.correct,
    required this.distractors,
    required this.fillStep,
    required this.unit,
    required this.solutionBubble,
    required this.solutionSteps,
    required this.trapNote,
    this.choices,
    this.optMin = 1,
    this.optMax,
  });
  final String stem;
  final List<MaterialSpec> questionMaterials, solutionMaterials;
  /// 수치형: 정답 값. 선택형(choices != null): 정답 보기의 0-기준 위치.
  final int correct;
  /// 선택형 보기 (예: 'A, C') — 정해진 순서(가짓수 → 사전 순) 그대로 5개
  final List<String>? choices;
  /// 수치형 보기가 가질 수 있는 범위 (예: 비율 0~100 %, 원소 4가지 중 고르기 1~4)
  final int optMin;
  final int? optMax;
  final List<int> distractors; // 우선순위 순 (예: 한 구간 빠뜨린 값)
  final int fillStep; // 모자라는 보기를 채울 간격
  final String unit;
  final String solutionBubble;
  final List<StepS> solutionSteps;
  final String trapNote;
}

class VariantRule {
  const VariantRule({required this.params, required this.defaults, required this.valid, required this.build, required this.badgeText});
  final List<ParamRange> params;
  final Map<String, int> defaults;
  final bool Function(Map<String, int>) valid;
  final PracticeInstance Function(Map<String, int>) build;
  final String badgeText;
}

// ───────── Step 노드 하나: 자료 1개 → [자료 소통] → [수치 변형 풀이] ─────────
class StepSpec {
  const StepSpec({required this.title, required this.kind, required this.icon, required this.hint, required this.dialogue, required this.rule});
  final String title; // 예: 시간–속력 측정표
  final String kind; // 자료 종류 라벨: 그래프 / 측정 표 / 구간 그래프 / 비교 그래프 …
  final IconData icon;
  final String hint; // 단원 트리 안내 문구
  final List<ScreenSpec> dialogue; // 자료 소통 화면들
  final VariantRule rule; // 같은 자료의 수치 변형 풀이 생성기
}

// ───────── 실전(학력평가형) 문항 ─────────
/// <보기> 자료: 문제에서는 진술만, 해설에서는 참/거짓 표시(truths)
class BogiSpec extends MaterialSpec {
  const BogiSpec(this.items, {this.truths, this.title = '보기'});
  final List<String> items; // ㄱ, ㄴ, ㄷ 순서의 진술
  final List<bool>? truths;
  final String title;
  @override
  int get flex => 5;
  @override
  bool get isCleanForQuestion => truths == null;
}

class BogiItem {
  const BogiItem(this.text, this.truth, this.reason);
  final String text;
  final bool truth;
  final String reason; // 해설: 왜 옳은지/틀린지
}

enum MockForm {
  combo('합답형'),
  multi('자료 결합');

  const MockForm(this.label);
  final String label;
}

/// 학력평가형 문항 하나.
///  · combo: <보기> ㄱ·ㄴ·ㄷ 진술 → 보기는 고정 순서(ㄱ, ㄴ, ㄷ, ㄱ·ㄴ, ㄱ·ㄷ, ㄴ·ㄷ, ㄱ·ㄴ·ㄷ)의 연속 5개
///  · multi: 자료 2개 이상을 결합해 값 하나 고르기 — 보기 5개는 오름차순
class MockItem {
  const MockItem({
    required this.form,
    required this.title,
    required this.stem,
    required this.materials,
    required this.solutionMaterials,
    this.boxes = const [],
    this.window,
    this.choices = const [],
    this.answer = -1,
    required this.bubble,
    required this.steps,
    required this.trap,
  });
  final MockForm form;
  final String title; // 예: 표 + 그래프
  final String stem;
  final List<MaterialSpec> materials, solutionMaterials;
  final List<BogiItem> boxes; // combo 전용 (정확히 3개)
  final int? window; // combo 보기 창 시작 위치(0~2). null 이면 정답으로 자동 결정
  final List<String> choices; // multi 전용 (5개, 오름차순)
  final int answer; // multi 전용 정답 위치(0-기준)
  final String bubble;
  final List<String> steps;
  final String trap;
}

// ───────── 단원 전체: 개념 노드 → Step 노드들 → 심화 노드 ─────────
class UnitSpec {
  const UnitSpec({
    required this.area,
    required this.badge,
    required this.title,
    required this.conceptTitle,
    required this.conceptHint,
    required this.concept,
    required this.steps,
    required this.practiceTool,
    required this.deepTitle,
    required this.deepHint,
    required this.deep,
    this.mock = const [],
    this.deepLabel,
    this.game,
  });
  /// 중간 단원 인터랙션 게임 (없으면 null). 단원 지도에서 Step 뒤 · 실전 앞에 놓인다.
  final GameSpec? game;
  final SubjArea area; // 영역 테마(포인트 색·심화 과목)
  final String badge; // 예: 통과1-04
  final String title; // 상단 제목
  final String conceptTitle, conceptHint;
  final List<ScreenSpec> concept; // 개념 노드 화면들 (개념 설명만)
  final List<StepSpec> steps; // Step 1..N
  final List<ActionS> practiceTool; // 연습장 등 하단 도구
  final String deepTitle, deepHint;
  final List<ScreenSpec> deep; // 심화 노드 (선택과목 브릿지)
  final List<MockItem> mock; // 실전 노드 (학력평가형: 합답형·자료 결합)
  /// 심화 노드 띠 문구 (선택과목 단원: 예 '물리Ⅰ 확장'). null 이면 '<심화 과목> 미리보기'
  final String? deepLabel;
  String get deepBadge => deepLabel ?? '${area.deepSubject} 미리보기';
  String get stepRange => steps.length == 1 ? 'Step 1' : 'Step 1~${steps.length}';
}


// ───────── 인터랙션 게임 (중간 단원 흥미 유도) ─────────
//  세 엔진 중 하나로 데이터만 채운다: 슬라이더 조작(SliderGame) · 카드 분류(SortGame) · 상황 선택 시뮬레이션(ChoiceGame).
//  모든 게임 = 호롱이 설명 우선(intro 2문단) → 미션(조작) → 즉시 판정 · 호롱이 피드백 · 점수 → 마무리 정리(wrap).

/// 슬라이더 하나 (정수 값, step 간격)
class GameSlider {
  const GameSlider(this.label, this.min, this.max, this.init, {this.step = 1, this.unit = ''});
  final String label, unit;
  final int min, max, init, step;
}

/// 실시간 지표 막대 (값 0 ~ max). goal 이 있으면 목표선 표시.
class GameMeter {
  const GameMeter(this.label, this.value, {this.max = 100, this.goal, this.unit = ''});
  final String label, unit;
  final int value, max;
  final int? goal;
}

/// 슬라이더 게임의 미션 하나: check(슬라이더 값) 이 참이면 성공. example = 성공하는 값의 예(테스트 · 미리보기).
class GameRound {
  const GameRound(this.prompt, this.check, {this.short, required this.success, required this.hint, required this.example});
  final String prompt;
  final String? short; // 폰 가로용 압축 미션
  final bool Function(List<int> v) check;
  final String success, hint;
  final List<int> example;
}

sealed class GameSpec {
  const GameSpec({required this.title, required this.kind, required this.icon, required this.hint, required this.intro, required this.introShort, required this.wrap});
  final String title; // 예: 지속가능 도시 균형 맞추기
  final String kind; // 예: 슬라이더 게임
  final IconData icon;
  final String hint; // 단원 지도 안내
  final List<String> intro; // 설명 우선: 배경 원리 · 조작 방법 (2문단)
  final String introShort; // 폰 가로용
  final String wrap; // 마무리 정리 (점수와 함께)
  int get total; // 만점
}

class SliderGame extends GameSpec {
  const SliderGame({
    required super.title,
    required super.icon,
    required super.hint,
    required super.intro,
    required super.introShort,
    required super.wrap,
    required this.sliders,
    required this.view,
    required this.meters,
    required this.rounds,
    super.kind = '슬라이더 게임',
  });
  final List<GameSlider> sliders;
  final MaterialSpec Function(List<int> v) view; // 좌측 자료 (값에 따라 실시간으로 바뀜)
  final List<GameMeter> Function(List<int> v) meters; // 좌측 하단 지표
  final List<GameRound> rounds;
  @override
  int get total => rounds.length;
}

/// 분류 카드: tag = 보드에 붙는 짧은 이름, text = 카드 본문, bin = 정답 칸, why = 해설
class SortCard {
  const SortCard(this.tag, this.text, this.bin, this.why, {this.retryHint});
  final String tag, text, why;
  final int bin;

  /// 오답에서 정답 칸을 공개하지 않고 다시 읽을 단서를 알려 준다.
  final String? retryHint;
}

class SortGame extends GameSpec {
  const SortGame({
    required super.title,
    required super.icon,
    required super.hint,
    required super.intro,
    required super.introShort,
    required super.wrap,
    required this.bins,
    required this.cards,
    this.scale = false,
    this.boardTitle = '분류 보드',
    super.kind = '카드 분류 게임',
  });
  final List<String> bins;
  final List<SortCard> cards;
  final bool scale; // true: 두 칸을 저울로 표시 (기울기 = 카드 수 차이)
  final String boardTitle;
  @override
  int get total => cards.length;
}

/// 선택지: ok = 단원 원리에 맞는 판단, effects = 지표 변화(지표 위치 → 증감)
class ChoiceOpt {
  const ChoiceOpt(this.label, this.ok, this.feedback, {this.effects = const {}});
  final String label, feedback;
  final bool ok;
  final Map<int, int> effects;
}

class ChoiceRound {
  const ChoiceRound(this.situation, this.prompt, this.options, {this.title = '상황'});
  final String title, situation, prompt;
  final List<ChoiceOpt> options;
}

class ChoiceGame extends GameSpec {
  const ChoiceGame({
    required super.title,
    required super.icon,
    required super.hint,
    required super.intro,
    required super.introShort,
    required super.wrap,
    required this.meters,
    required this.init,
    required this.rounds,
    super.kind = '선택 시뮬레이션',
  });
  final List<String> meters; // 지표 이름
  final List<int> init; // 지표 처음 값 (0 ~ 100)
  final List<ChoiceRound> rounds;
  @override
  int get total => rounds.length;
}
