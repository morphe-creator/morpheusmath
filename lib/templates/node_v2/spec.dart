// ════════════════════════════════════════════════════════════════════
//  4단계 학습 구조 — 단원 원고/데이터 스펙
//  새 단원은 이 스펙(UnitSpec)만 채우면 되고, UI 코드(template.dart)는 건드리지 않는다.
// ════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';

typedef P = (double, double);

/// 과학 영역 테마 (포인트 색 + 심화 선택과목)
enum SciArea {
  physics('물리', Color(0xFF2F6FDE), '물리Ⅰ'),
  chemistry('화학', Color(0xFF7B4FD1), '화학Ⅰ'),
  life('생명', Color(0xFF229B64), '생명과학Ⅰ'),
  earth('지구', Color(0xFF0E96A3), '지구과학Ⅰ'),
  /// 진로선택 「역학과 에너지」 — 물리 계열 남색 테마
  mechanics('역학', Color(0xFF3557D6), '역학과 에너지');

  const SciArea(this.label, this.color, this.deepSubject);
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
    this.vMin = 0,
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
  /// 세로축 아래 끝 (기본 0, 음수 가능: 막전위 · 편차 그래프)
  final double vMin;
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
  final Map<int, Color> hiRows; // 강조 줄(자료 소통 화면에서만)
  final String? caption;
  @override
  int get flex => 4;
  @override
  bool get isCleanForQuestion => hiRows.isEmpty;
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

/// 이해 확인 퀴즈 보기 하나: 보기 글자 + 골랐을 때 호롱이 피드백(정답이면 원리 정리, 오답이면 왜 틀렸는지)
class QuizOpt {
  const QuizOpt(this.text, this.why, {this.ok = false, this.short});
  final String text;
  final String why;
  final bool ok;
  final String? short; // 폰 가로용 압축 피드백
}

/// 설명 직후 확인 질문의 보기 + 보기별 피드백 (수치 보기는 오름차순).
/// selected 는 미리 고른 상태(렌더 검증·미리보기용). null 이면 아직 고르지 않음.
class QuizB extends Block {
  const QuizB(this.options, {this.selected, super.essential});
  final List<QuizOpt> options;
  final int? selected;
  int get answer => options.indexWhere((o) => o.ok);
  QuizB pick(int? i) => QuizB(options, selected: i, essential: essential);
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
  });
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
    this.guide,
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
  /// 호롱이 고난도 길잡이 (문제 앞 화면: ① 유형 → ② 첫 접근 → ③ 자료 해석). null 이면 바로 문제
  final MockGuide? guide;
  MockItem withGuide(MockGuide g) => MockItem(form: form, title: title, stem: stem, materials: materials, solutionMaterials: solutionMaterials, boxes: boxes, window: window, choices: choices, answer: answer, bubble: bubble, steps: steps, trap: trap, guide: g);
}

/// 호롱이 고난도 길잡이: 문제를 바로 던지지 않고 유형 → 접근 순서 → 자료 해석 포인트를 먼저 짚는다.
class MockGuide {
  const MockGuide({required this.type, required this.approach, required this.read, this.level = '내신 실전'});
  final String type; // ① 어떤 유형인지
  final String approach; // ② 어디서부터 손대는지
  final String read; // ③ 표 · 그래프 · 조건에서 읽어 낼 핵심 수치 / 변화량
  final String level; // '내신 실전' · '모의고사형 심화'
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
    this.lab,
  });
  final SciArea area; // 영역 테마(포인트 색·심화 과목)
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
  /// 중간 인터랙션 노드 (Step 1 과 Step 2 사이). null 이면 없음
  final LabSpec? lab;
  String get deepBadge => deepLabel ?? '${area.deepSubject} 미리보기';
  String get stepRange => steps.length == 1 ? 'Step 1' : 'Step 1~${steps.length}';
}

// ───────── 중간 인터랙션 노드 (직접 조작 · 즉시 계산 · 호롱이 피드백) ─────────
enum LabKind { torqueSeesaw, projectileLauncher }

class LabSpec {
  const LabSpec({required this.kind, required this.title, required this.hint, this.icon = Icons.sports_esports_rounded});
  final LabKind kind;
  final String title, hint;
  final IconData icon;
}
