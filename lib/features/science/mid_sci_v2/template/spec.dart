// ════════════════════════════════════════════════════════════════════
//  중등 과학 노드 분리형 단원 — 데이터 스펙 (UI 코드 없음)
//  새 단원 = lib/units/<단원>.dart 에 UnitSpec 하나 + catalog.dart 한 줄.
//  화면(template/*.dart)은 이 스펙만 읽어서 그린다.
// ════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';

import 'math_style.dart';

export 'math_style.dart';

typedef P = (double, double);

/// 과학 영역 테마 (포인트 색 + 심화에서 맛보는 고등 선택과목)
enum SciArea {
  physics('물리', Color(0xFF2F6FDE), '물리학'),
  chemistry('화학', Color(0xFF7B4FD1), '화학'),
  life('생명', Color(0xFF229B64), '생명과학'),
  earth('지구', Color(0xFF0E96A3), '지구과학'),
  integrated('통합', Color(0xFFD9822B), '통합과학');

  const SciArea(this.label, this.color, this.deepSubject);
  final String label;
  final Color color;
  final String deepSubject;
}

/// 학년별 색 하나(단원마다 다르지 않게 학년으로 묶는다). 단원 지도 · 노드 · 카드 · 과학 그림이 이 색을 쓴다.
/// 영역(물리 · 화학 · 생명 · 지구 · 통합)은 [SciArea.label] 글로만 구별한다.
enum SciGrade {
  g1('과학 1', Color(0xFF1E7F6E)),
  g2('과학 2', Color(0xFF5B4FCF)),
  g3('과학 3', Color(0xFFB4541C));

  const SciGrade(this.book, this.color);
  final String book;
  final Color color;

  static SciGrade ofBook(String book) => SciGrade.values.firstWhere((g) => book.startsWith(g.book), orElse: () => SciGrade.g1);
}

// ───────── 좌측 WebP 시각자료 (그림 속 글자 금지 — 설명은 캡션/우측에서) ─────────
class StudyImage {
  const StudyImage(this.asset, this.caption);
  final String asset; // assets/images/*.webp
  final String caption; // 그림 아래 한 줄 캡션(마크업)
}

// ───────── 자료(Material): 그래프 · 표 · 막대 ─────────
abstract class MaterialSpec {
  const MaterialSpec();

  /// 문제 그림 규칙: 강조·보조선·라벨 없음 (해설 그림에서만 허용)
  bool get isCleanForQuestion;
}

sealed class GShape {
  const GShape();
}

class GLine extends GShape {
  const GLine(this.pts, this.color, {this.w = 3.4, this.dashed = false, this.smooth = false});
  final List<P> pts;
  final Color color;
  final double w;
  final bool dashed; // 점선 = 보조선 (해설 전용)
  /// 점 사이를 매끄러운 단조 곡선으로(용해도 · 포화 수증기량처럼 실제로 휘는 양). 점은 그대로 지난다.
  final bool smooth;
}

class GDots extends GShape {
  const GDots(this.pts, this.color, {this.r = 6});
  final List<P> pts;
  final Color color;
  final double r;
}

class GLabel {
  const GLabel(this.t, this.v, this.text, {this.color = const Color(0xFF26252B), this.anchor = Alignment.center});
  final double t, v;
  final String text;
  final Color color;
  final Alignment anchor;
}

class GraphSpec extends MaterialSpec {
  const GraphSpec({required this.tMax, required this.vMax, this.tStep = 1, this.vStep = 1, this.xTitle = '', this.yTitle = '', this.shapes = const [], this.labels = const [], this.caption});
  final double tMax, vMax, tStep, vStep;
  final String xTitle, yTitle;
  final List<GShape> shapes;
  final List<GLabel> labels;
  final String? caption;
  @override
  bool get isCleanForQuestion => labels.isEmpty && shapes.every((s) => s is GDots || (s is GLine && !s.dashed));
}

class TableSpec extends MaterialSpec {
  const TableSpec(this.rows, {this.hiRows = const {}, this.caption});
  final List<List<String>> rows; // rows[0] = 머리줄
  final Map<int, Color> hiRows; // 강조 줄(자료 소통·해설 전용)
  final String? caption;
  @override
  bool get isCleanForQuestion => hiRows.isEmpty;
}

class BarItem {
  const BarItem(this.label, this.value);
  final String label;
  final double value;
}

class BarSpec extends MaterialSpec {
  const BarSpec(this.bars, {required this.yMax, required this.yStep, this.yTitle = '', this.hi = const {}, this.caption});
  final List<BarItem> bars;
  final double yMax, yStep;
  final String yTitle;
  final Set<int> hi; // 강조 막대(해설 전용)
  final String? caption;
  @override
  bool get isCleanForQuestion => hi.isEmpty;
}

// ───────── 노드 1 「개념학습」: 좌 WebP 고정 + 우 짧은 스텝을 한 줄씩 ─────────
enum StudyTag {
  example('일상 예시', Icons.wb_sunny_rounded),
  term('핵심 용어', Icons.bookmark_rounded),
  principle('원리', Icons.lightbulb_rounded);

  const StudyTag(this.label, this.icon);
  final String label;
  final IconData icon;
}

class StudyScreen {
  const StudyScreen({required this.image, required this.tag, required this.headline, required this.steps, this.terms = const []});
  final StudyImage image;
  final StudyTag tag;
  final String headline; // 호롱이 첫 마디
  final List<String> steps; // 짧은 스텝 (탭할 때마다 한 줄씩)
  final List<String> terms; // 이 화면의 핵심 용어 칩
}

// ───────── 노드 2 「개념대화」: 호롱이 질문 → 학생 선택 → 반응 ─────────
class DialogueTurn {
  const DialogueTurn({required this.image, required this.ask, required this.choices, required this.correct, required this.right, this.hints = const {}, this.wrong = '다시 한번 생각해 볼까요? 개념학습에서 본 내용을 떠올려 봐요.'});
  final StudyImage image;
  final String ask;
  final List<String> choices; // 2~4개 (수 보기는 오름차순)
  final int correct;
  final String right; // 정답 반응
  final Map<int, String> hints; // 오답별 도움말
  final String wrong; // 기본 오답 도움말
  String reactionFor(int pick) => pick == correct ? right : (hints[pick] ?? wrong);
}

// ───────── 노드 3~5 「Step」: ① 자료 소통 → ② 변형 풀이 ─────────
class DataTalk {
  const DataTalk({required this.materials, required this.ask, required this.choices, required this.correct, required this.explain, this.hints = const {}, this.keyPoint, this.lead});
  final List<MaterialSpec> materials; // 자료 소통 화면의 자료 (강조 허용)
  final String ask;
  final List<String> choices;
  final int correct;
  final String explain; // 정답 뒤 원리 납득 설명
  final Map<int, String> hints;
  final String? keyPoint; // 기억할 한 줄
  final String? lead; // 설명 우선: 질문 전에 호롱이가 자료 읽는 법 · 원리를 먼저 설명 (전 23단원 필수)
}

class SolStep {
  const SolStep(this.text);
  final String text;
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
    required this.solution,
    required this.trap,
  });
  final String stem;
  final List<MaterialSpec> questionMaterials, solutionMaterials;
  final num correct;
  final List<num> distractors; // 자주 하는 실수 값 (우선순위 순)
  final num fillStep; // 보기가 모자랄 때 채우는 간격
  final String unit;
  final List<SolStep> solution;
  final String trap; // 실수 주의
}

class ParamRange {
  const ParamRange(this.name, this.values);
  final String name;
  final List<int> values;
}

class VariantRule {
  const VariantRule({required this.params, required this.defaults, required this.valid, required this.build, required this.typeLabel});
  final List<ParamRange> params;
  final Map<String, int> defaults;
  final bool Function(Map<String, int>) valid;
  final PracticeInstance Function(Map<String, int>) build;
  final String typeLabel; // 예: 내신 기출형 · 표 해석

  /// 유효한 모든 매개변수 조합 (변형 문제 풀)
  List<Map<String, int>> all() {
    var acc = <Map<String, int>>[{}];
    for (final p in params) {
      acc = [for (final m in acc) for (final v in p.values) {...m, p.name: v}];
    }
    return acc.where(valid).toList();
  }
}

class StepSpec {
  const StepSpec({required this.title, required this.kind, required this.icon, required this.hint, required this.talks, required this.rule});
  final String title;
  final String kind; // 자료 종류 라벨
  final IconData icon;
  final String hint; // 단원 지도 안내
  final List<DataTalk> talks;
  final VariantRule rule;
}

// ───────── 노드 6 「인터랙션 · 심화」 ─────────
sealed class InteractionSpec {
  const InteractionSpec({required this.title, required this.guide});
  final String title;
  final String guide; // 호롱이 안내
}

class Band {
  const Band(this.name, this.fromKm, this.toKm, this.state, this.color, this.note);
  final String name, state, note;
  final int fromKm, toKm;
  final Color color;
}

class Mission {
  const Mission(this.text, this.check);
  final String text;
  final bool Function(int depth, Set<String> visited) check;
}

/// 깊이 조절형: 슬라이더로 내려가며 층을 탐사
class DepthProbeSpec extends InteractionSpec {
  const DepthProbeSpec({required super.title, required super.guide, required this.bands, required this.missions, this.step = 100});
  final List<Band> bands;
  final List<Mission> missions;
  final int step;
  int get maxDepth => bands.last.toKm;
  Band bandAt(int d) => bands.firstWhere((b) => d < b.toKm, orElse: () => bands.last);
}

class SortItem {
  const SortItem(this.label, this.bin, this.why);
  final String label, why;
  final int bin;
}

/// 분류형: 카드를 골라 바구니에 넣기
class SortSpec extends InteractionSpec {
  const SortSpec({required super.title, required super.guide, required this.bins, required this.items});
  final List<String> bins;
  final List<SortItem> items;
}

/// 실험 조작형: 슬라이더로 조건(독립 변인)을 바꾸면 측정값(종속 변인)과 구간(상태)이 바뀐다
class LabZone {
  const LabZone(this.label, this.from, this.to, this.color, this.note);
  final String label, note;
  final double from, to; // [from, to)
  final Color color;
}

class LabReadout {
  const LabReadout(this.label, this.unit, this.f, this.max);
  final String label, unit;
  final double Function(double x) f;
  final double max; // 막대 최대값
}

class LabMission {
  const LabMission(this.text, this.check);
  final String text;
  final bool Function(double x, Set<String> seenZones) check;
}

class SliderLabSpec extends InteractionSpec {
  const SliderLabSpec({required super.title, required super.guide, required this.varLabel, required this.unit, required this.min, required this.max, required this.step, this.zones = const [], this.readouts = const [], this.missions = const []});
  final String varLabel, unit;
  final double min, max, step;
  final List<LabZone> zones;
  final List<LabReadout> readouts;
  final List<LabMission> missions;
  LabZone? zoneAt(double x) {
    for (final z in zones) {
      if (x >= z.from && x < z.to) return z;
    }
    return zones.isEmpty ? null : (x >= zones.last.to ? zones.last : zones.first);
  }
}

class DeepScreen {
  const DeepScreen({required this.image, required this.headline, required this.cards, this.ask, this.choices = const [], this.correct = 0, this.answerNote = ''});
  final StudyImage image;
  final String headline;
  final List<(String, String)> cards; // (제목, 설명)
  final String? ask;
  final List<String> choices;
  final int correct;
  final String answerNote;
}

// ───────── 단원 전체 ─────────
class UnitSpec {
  const UnitSpec({
    required this.area,
    required this.badge,
    required this.book,
    required this.title,
    required this.standards,
    required this.study,
    required this.dialogue,
    required this.steps,
    required this.interactions,
    required this.deepTitle,
    required this.deep,
    this.mathStyle,
  });
  final SciArea area;
  final String badge; // 예: 중과 (9)
  final String book; // 예: 과학 2 · 2022 개정
  final String title;
  final List<String> standards; // 성취기준 코드 (검수용)
  final List<StudyScreen> study; // 노드 1
  final List<DialogueTurn> dialogue; // 노드 2
  final List<StepSpec> steps; // 노드 3~5 (Step 1~3)
  final List<InteractionSpec> interactions; // 노드 6 앞부분
  final String deepTitle;
  final List<DeepScreen> deep; // 노드 6 뒷부분 (고등 맛보기)

  /// (선택) 수학학습소 흐름으로 다시 쓴 단원. 있으면 단원 지도가 이 노드 목록을 따른다(math_style.dart).
  final MathStyleSpec? mathStyle;

  /// 학년 색(단원 지도 · 노드 화면 강조색)
  Color get accent => SciGrade.ofBook(book).color;
}
