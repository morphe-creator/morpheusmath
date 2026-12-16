// ════════════════════════════════════════════════════════════════════
//  공용 노드 템플릿 v2 (UI 고정) — UnitSpec 데이터만 받아 화면을 그린다.
//   · UnitTreeMapScreen      단원 트리 (개념 → Step 1·2·3·4 → 심화)
//   · ConceptNodeScreen      개념 노드 (개념 설명에만 집중)
//   · StepPracticeNodeScreen Step 노드 ([자료 소통] → [수치 변형 풀이: 문제 → 해설])
//   · DeepBridgeNodeScreen   심화 노드 (선택과목 미리보기)
// ════════════════════════════════════════════════════════════════════
import 'dart:math' as dm;
import 'package:flutter/material.dart';
import 'node_common.dart';
import 'node_graph.dart';
import 'flow_scope.dart';
import 'shell_tools.dart';
export 'flow_scope.dart';
export 'shell_tools.dart';
import 'scenes.dart';
import 'spec.dart';

String fmtNum(num x) => x == x.roundToDouble() ? x.toInt().toString() : x.toString();

/// 좌측 자료 패널의 간격·패딩·표 행 높이 — 한 곳에서만 조절한다.
/// 자료가 2개 이상이면 화면 크기와 무관하게 세그먼트 탭으로 전환한다.
/// compact(gS < 0.7: 800×360 등 폰 가로)에서는 세로 간격·글자를 촘촘하게 둔다.
abstract final class MatLayout {
  static bool get useTabs => true;
  static double get gap => u(compact ? 6 : (isTablet ? 14 : 10));
  static double get cardPad => compact ? 6 : (isTablet ? 14 : 10);
  static double get graphPad => compact ? 5 : 8;
  static double get tableRowMax => u(compact ? 42 : (isTablet ? 96 : 84));
  static double get denseRowMax => u(isTablet ? 100 : 84);
  static double get tableRowGap => u(compact ? 1 : 2);
  static double get tableLabelSize => compact ? 17 : 19;
  static double get tableValueSize => compact ? 20 : 23;
  static double get bogiGap => u(compact ? 4 : 8);

  static String tabLabel(MaterialSpec m, int i, List<MaterialSpec> all) {
    final kind = m is BogiSpec
        ? '보기'
        : m is TableSpec
            ? '표'
            : m is GraphSpec || m is BarSpec
                ? '그래프'
                : m is FlowSpec
                    ? '도식'
                    : m is SpectrumSpec
                        ? '스펙트럼'
                        : m is AtomSpec
                            ? '원자 모형'
                            : m is PeriodicSpec
                                ? '주기율표'
                                : m is IconSceneSpec
                                    ? '장면'
                                    : m is ScratchSpec
                                        ? '연습장'
                                        : '자료';
    return '자료 ${i + 1} · $kind';
  }
}


/// 보기 만들기: 정답 + 오답 후보(우선순위) + 간격 채우기 → 5개, 실수 오름차순.
/// 모든 보기는 [optMin, optMax] 안에서만 만든다 (예: 100 % 초과·가능한 가짓수 초과 보기 금지).
List<int> buildOptions(PracticeInstance inst) {
  final lo = inst.optMin, hi = inst.optMax;
  bool ok(int v) => v >= lo && (hi == null || v <= hi);
  final set = <int>[inst.correct];
  for (final d in inst.distractors) {
    if (ok(d) && !set.contains(d) && set.length < 5) set.add(d);
  }
  var k = 1;
  while (set.length < 5) {
    for (final v in [inst.correct + k * inst.fillStep, inst.correct - k * inst.fillStep]) {
      if (ok(v) && !set.contains(v) && set.length < 5) set.add(v);
    }
    k++;
    if (k > 400) throw StateError('보기 5개를 범위 [$lo, $hi] 안에서 만들 수 없습니다 (정답 ${inst.correct}).');
  }
  set.sort();
  return set;
}

/// 수치 보기 표시: 부호가 의미 있는 값(optMin < 0, 예: 산화수)은 +/− 를 붙인다.
String optLabel(int o, PracticeInstance inst) {
  final v = inst.optMin < 0 ? (o > 0 ? '+$o' : o < 0 ? '−${-o}' : '0') : '$o';
  return inst.unit.trim().isEmpty ? v : '$v ${inst.unit}';
}

/// 합답형 고정 순서 (기존 원고와 같은 순서)
const comboCanon = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄱ, ㄴ', 'ㄱ, ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'];

/// ㄱ·ㄴ·ㄷ 참/거짓 → 정답 조합 라벨
String comboAnswer(List<bool> truths) => [for (var i = 0; i < 3; i++) if (truths[i]) 'ㄱㄴㄷ'[i]].join(', ');

/// 합답형 보기: 고정 순서에서 연속한 5개 창(시작 0·1·2) — 기존 원고의 세 가지 보기 세트와 같다.
(List<String>, int) comboOptions(List<bool> truths, {int? window}) {
  final ans = comboAnswer(truths);
  final a = comboCanon.indexOf(ans);
  if (a < 0) throw StateError('<보기> 중 옳은 것이 하나 이상 있어야 합니다.');
  const auto = [0, 0, 1, 2, 0, 1, 2];
  final s = window ?? auto[a];
  if (s < 0 || s > 2 || a < s || a > s + 4) throw StateError('보기 창($s)에 정답 $ans 이 없습니다.');
  final opts = comboCanon.sublist(s, s + 5);
  return (opts, opts.indexOf(ans));
}

/// 실전 문항의 보기와 정답 위치
(List<String>, int) mockOptions(MockItem it) =>
    it.form == MockForm.combo ? comboOptions([for (final b in it.boxes) b.truth], window: it.window) : (it.choices, it.answer);

enum StepPhase { dialogue, question, solution }

// ───────────────────────── 공용 상단바 ─────────────────────────
class NodeShell extends StatelessWidget {
  const NodeShell({super.key, required this.badge, required this.title, required this.step, required this.total, required this.strip, required this.body, required this.accent});
  final Color accent;
  final String badge, title;
  final int step, total;
  final Widget strip;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Accent(color: accent, child: ScratchScope(key: ValueKey('scratch_$badge$title'), child: Scaffold(
      backgroundColor: kBg,
      body: Column(children: [
        Container(
          height: Responsive.topBar,
          padding: EdgeInsets.symmetric(horizontal: Responsive.pagePad),
          decoration: const BoxDecoration(color: kBg, border: Border(bottom: BorderSide(color: Color(0xFFEBDDD6), width: 1.5))),
          child: Row(children: [
            GestureDetector(
              key: const ValueKey('hsciBack'),
              onTap: () {
                final back = SciFlowScope.maybeOf(context)?.onBack;
                if (back != null) {
                  back();
                } else {
                  Navigator.of(context).maybePop();
                }
              },
              child: _circleBtn(Icons.arrow_back_ios_new_rounded),
            ),
            SizedBox(width: u(12)),
            Container(
              padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(5)),
              decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(u(20))),
              child: MT(badge, size: 17, color: Colors.white, weight: FontWeight.w800, height: 1.2),
            ),
            SizedBox(width: u(10)),
            // 긴 단원명 + 소리 토글이 태블릿 · 글자 130 % 에서 겹치지 않도록, 넘칠 때만 살짝 줄인다(잘림 대신)
            Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: MT(title, size: 21, weight: FontWeight.w800, height: 1.2))),
            for (var i = 0; i < total && total <= 12; i++)
              Container(
                width: i < step ? u(20) : u(8),
                height: u(8),
                margin: EdgeInsets.symmetric(horizontal: u(2.5)),
                decoration: BoxDecoration(color: i < step ? accent : const Color(0xFFE2DADA), borderRadius: BorderRadius.circular(8)),
              ),
            SizedBox(width: u(10)),
            Container(
              padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(6)),
              decoration: BoxDecoration(color: accent.withValues(alpha: .12), borderRadius: BorderRadius.circular(u(20))),
              child: MT('$step / $total', size: 18, weight: FontWeight.w800, height: 1.1),
            ),
            SizedBox(width: u(10)),
            Container(
              padding: EdgeInsets.symmetric(horizontal: u(10), vertical: u(4)),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(u(14)), border: Border.all(color: const Color(0xFFD9CFCF), width: 2)),
              child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                MT('가', size: 14, weight: FontWeight.w800, height: 1.1),
                MT('가', size: 24, weight: FontWeight.w800, height: 1.1),
              ]),
            ),
            SizedBox(width: u(8)),
            // 신규 중·고등 과목: 읽어주기(TTS) 없음 — 배경음악 · 효과음 토글만
            const SoundToggles(),
            SizedBox(width: u(8)),
            _circleBtn(Icons.settings_rounded, dark: true),
          ]),
        ),
        // 글자 130 % 에서도 알약(개념 · Step · 실전) 글자가 잘리지 않도록 띠 높이를 글자 배율만큼 늘린다
        Container(height: u(54) + u(24) * (gText - 1), padding: EdgeInsets.symmetric(horizontal: Responsive.pagePad, vertical: u(7)), child: strip),
        Expanded(child: Padding(padding: EdgeInsets.fromLTRB(Responsive.pagePad, u(2), Responsive.pagePad, u(isTablet ? 18 : 10)), child: body)),
      ]),
    )));
  }

  Widget _circleBtn(IconData i, {bool dark = false}) => Container(
        width: u(44),
        height: u(44),
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, border: Border.all(color: dark ? kInk : const Color(0xFFD9CFCF), width: 2)),
        child: Icon(i, size: u(22), color: kInk),
      );
}

Widget _nodePill(String t, Color c, {bool filled = true, IconData? icon}) => Container(
      padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(5)),
      decoration: BoxDecoration(
        color: filled ? c : c.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(u(30)),
        border: Border.all(color: c, width: 1.6),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: u(20), color: filled ? Colors.white : c), SizedBox(width: u(6))],
        MT(t, size: 19, color: filled ? Colors.white : c, weight: FontWeight.w800, height: 1.2),
      ]),
    );

const conceptPhases = ['쉬운 예', '개념학습', '개념대화'];

Widget _miniPhase(String t, {required bool cur, required bool done, required Color accent}) {
  final c = done ? kGreen : (cur ? accent : kGrey);
  return Container(
    padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(5)),
    decoration: BoxDecoration(color: cur ? accent : (done ? const Color(0xFFE5F6EC) : const Color(0xFFF3EFEF)), borderRadius: BorderRadius.circular(u(30))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (done) ...[Icon(Icons.check_circle_rounded, size: u(18), color: kGreen), SizedBox(width: u(4))],
      MT(t, size: 17, color: cur ? Colors.white : c, weight: FontWeight.w800, height: 1.2),
    ]),
  );
}

/// 좌(자료) : 우(대화) — 태블릿 55:45, 폰 가로 50:50 (Responsive.colFlex)
Widget _twoCol(Widget l, Widget r) {
  final (lf, rf) = Responsive.colFlex;
  return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Expanded(flex: lf, child: l),
    SizedBox(width: Responsive.colGap),
    Expanded(flex: rf, child: r),
  ]);
}

/// 개념 화면 i 의 단계: 첫 화면 = 쉬운 예, 마지막 = 개념대화, 그 사이(1개 이상) = 개념학습
int conceptPhaseOf(int i, int n) => i == 0 ? 0 : (i >= n - 1 ? 2 : 1);

// ───────────────────────── ① 개념 노드 ─────────────────────────
class ConceptNodeScreen extends StatelessWidget {
  const ConceptNodeScreen({super.key, required this.unit, this.stepIndex = 0});
  final UnitSpec unit;
  final int stepIndex;
  @override
  Widget build(BuildContext context) {
    final s = unit.concept[stepIndex];
    return NodeShell(
      accent: unit.area.color,
      badge: unit.badge,
      title: unit.title,
      step: stepIndex + 1,
      total: unit.concept.length,
      strip: Row(children: [
        _nodePill('개념', unit.area.color, icon: Icons.menu_book_rounded),
        SizedBox(width: u(12)),
        Expanded(child: MT(unit.conceptTitle, size: 22, weight: FontWeight.w800, height: 1.2)),
        for (var i = 0; i < conceptPhases.length; i++) ...[
          if (i > 0) Icon(Icons.chevron_right_rounded, size: u(20), color: kGrey),
          _miniPhase(conceptPhases[i], cur: i == conceptPhaseOf(stepIndex, unit.concept.length), done: i < conceptPhaseOf(stepIndex, unit.concept.length), accent: unit.area.color),
        ],
      ]),
      body: _twoCol(_Left(s), _Right(s)),
    );
  }
}

// ───────────────────────── ③ Step 노드 ─────────────────────────
class StepPracticeNodeScreen extends StatelessWidget {
  const StepPracticeNodeScreen({super.key, required this.unit, required this.stepIndex, this.phase = StepPhase.dialogue, this.dialogueIndex = 0, this.params, this.variantNo = 4, this.variantTotal = 10, this.quizPick});
  final UnitSpec unit;
  final int stepIndex; // 0 = Step 1
  final int? quizPick; // 확인 퀴즈를 미리 고른 상태 (렌더 검증 · 미리보기)
  final StepPhase phase;
  final int dialogueIndex;
  final Map<String, int>? params;
  final int variantNo, variantTotal;

  @override
  Widget build(BuildContext context) {
    final st = unit.steps[stepIndex];
    final inDialogue = phase == StepPhase.dialogue;
    final s = inDialogue ? quizPicked(st.dialogue[dialogueIndex], quizPick) : practiceScreen(unit, stepIndex, params ?? st.rule.defaults, solution: phase == StepPhase.solution, no: variantNo, total: variantTotal);
    Widget mini(String t, int idx) => _miniPhase(t, cur: (inDialogue ? 0 : 1) == idx, done: (inDialogue ? 0 : 1) > idx, accent: unit.area.color);

    return NodeShell(
      accent: unit.area.color,
      badge: unit.badge,
      title: unit.title,
      step: inDialogue ? dialogueIndex + 1 : variantNo,
      total: inDialogue ? st.dialogue.length : variantTotal,
      strip: Row(children: [
        _nodePill('Step ${stepIndex + 1}', unit.area.color),
        SizedBox(width: u(12)),
        Expanded(child: MT(st.title, size: 22, weight: FontWeight.w800, height: 1.2)),
        mini('① 자료 소통', 0),
        Icon(Icons.chevron_right_rounded, size: u(22), color: kGrey),
        mini('② 변형 풀이', 1),
      ]),
      body: _twoCol(_Left(s), _Right(s)),
    );
  }
}

/// Step 의 [수치 변형 풀이]: 규칙(rule)으로 문제 화면 / 해설 화면을 만든다.
ScreenSpec practiceScreen(UnitSpec unit, int stepIndex, Map<String, int> p, {required bool solution, required int no, required int total}) {
  final st = unit.steps[stepIndex];
  final inst = st.rule.build(p);
  assert(inst.questionMaterials.every((m) => m.isCleanForQuestion), '문제 자료에는 색칠·보조선·라벨·강조를 넣을 수 없습니다.');
  final ch = inst.choices;
  final labels = ch ?? [for (final o in buildOptions(inst)) optLabel(o, inst)];
  final idx = ch != null ? inst.correct : buildOptions(inst).indexOf(inst.correct);
  assert(idx >= 0 && idx < 5);
  const marks = ['①', '②', '③', '④', '⑤'];
  if (!solution) {
    return ScreenSpec(
      materials: inst.questionMaterials,
      leftBanner: BannerS('${st.rule.badgeText} (변형 $no / $total)', Icons.autorenew_rounded),
      blocks: [ProblemB(inst.stem, labels)],
      actions: [
        [...unit.practiceTool, const ActionS('답을 고르면 채점할 수 있어요', kind: Act.muted, flex: 2)],
      ],
    );
  }
  return ScreenSpec(
    materials: inst.solutionMaterials,
    chips: [ChipS('정답 ${marks[idx]} ${labels[idx]}', kGreen, filled: true, icon: Icons.check_circle_rounded), const ChipS('해설', kBlue)],
    blocks: [
      BubbleB([inst.solutionBubble]),
      StepsB(inst.solutionSteps),
      CardB([LineS(inst.trapNote, size: 19)], tone: kOrange, essential: false),
    ],
    actions: [
      [const ActionS('한 번 더 설명', icon: Icons.replay_rounded, size: 19), const ActionS('다음 변형 문제  ›', kind: Act.primary, flex: 2)],
    ],
  );
}

// ───────────────────────── ④ 심화 노드 ─────────────────────────
class DeepBridgeNodeScreen extends StatelessWidget {
  const DeepBridgeNodeScreen({super.key, required this.unit, this.stepIndex = 0});
  final UnitSpec unit;
  final int stepIndex;
  @override
  Widget build(BuildContext context) {
    final s = unit.deep[stepIndex];
    return NodeShell(
      accent: unit.area.color,
      badge: unit.badge,
      title: unit.title,
      step: stepIndex + 1,
      total: unit.deep.length,
      strip: Row(children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(5)),
          decoration: BoxDecoration(gradient: LinearGradient(colors: [unit.area.color, Color.lerp(unit.area.color, kPurple, .55)!]), borderRadius: BorderRadius.circular(u(30))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.rocket_launch_rounded, size: u(20), color: Colors.white),
            SizedBox(width: u(8)),
            MT('심화 · ${unit.deepBadge}', size: 19, color: Colors.white, weight: FontWeight.w800, height: 1.2),
          ]),
        ),
        SizedBox(width: u(12)),
        Expanded(child: MT(unit.deepTitle, size: 22, weight: FontWeight.w800, height: 1.2)),
        MT('${unit.stepRange} 를 마친 뒤 도전하는 선택 노드', size: 17, color: kGrey, weight: FontWeight.w700, height: 1.2),
      ]),
      body: _twoCol(_Left(s), _Right(s)),
    );
  }
}

// ───────────────────────── ⑤ 실전 노드 (학력평가형) ─────────────────────────
class MockExamNodeScreen extends StatelessWidget {
  const MockExamNodeScreen({super.key, required this.unit, required this.index, this.solution = false, this.guide = false});
  final UnitSpec unit;
  final int index;
  final bool solution;
  /// 호롱이 길잡이 화면 (문제 앞). 문항에 guide 가 없으면 문제 화면
  final bool guide;
  @override
  Widget build(BuildContext context) {
    final it = unit.mock[index];
    final showGuide = guide && it.guide != null && !solution;
    final s = showGuide ? mockGuideScreen(it) : mockScreen(it, solution: solution);
    return NodeShell(
      accent: unit.area.color,
      badge: unit.badge,
      title: unit.title,
      step: index + 1,
      total: unit.mock.length,
      strip: Row(children: [
        _nodePill('실전 ${index + 1}', unit.area.color, icon: Icons.assignment_rounded),
        SizedBox(width: u(10)),
        _nodePill(it.form.label, unit.area.color, filled: false),
        SizedBox(width: u(12)),
        Expanded(child: MT(it.title, size: 21, weight: FontWeight.w800, height: 1.2)),
        if (it.guide != null) ...[
          _miniPhase('길잡이', cur: showGuide, done: !showGuide, accent: unit.area.color),
          Icon(Icons.chevron_right_rounded, size: u(22), color: kGrey),
        ],
        _miniPhase('문제', cur: !solution && !showGuide, done: solution, accent: unit.area.color),
        Icon(Icons.chevron_right_rounded, size: u(22), color: kGrey),
        _miniPhase('해설', cur: solution, done: false, accent: unit.area.color),
      ]),
      body: _twoCol(_MockLeft(s.materials, s.leftBanner), _Right(s)),
    );
  }
}

/// 호롱이 고난도 길잡이 화면: 왼쪽 = 문제 자료 그대로(단서 없음), 오른쪽 = ① 유형 → ② 첫 접근 → ③ 자료 해석
ScreenSpec mockGuideScreen(MockItem it) {
  final g = it.guide!;
  final combo = it.form == MockForm.combo;
  final bogiQ = combo ? [BogiSpec([for (final b in it.boxes) b.text])] : const <MaterialSpec>[];
  return ScreenSpec(
    materials: [...it.materials, ...bogiQ],
    chips: [ChipS(g.level, g.level.contains('심화') ? kPurple : kBlue, filled: true, icon: Icons.explore_rounded)],
    blocks: [
      BubbleB(['**호롱이 길잡이** · 바로 풀기 전에 어떤 문제인지, 어디부터 볼지 같이 짚어 볼게요.'], essential: false),
      StepsB([
        StepS('1', '**유형** · ${g.type}', kBlue),
        StepS('2', '**첫 접근** · ${g.approach}', kOrange),
        StepS('3', '**자료 해석** · ${g.read}', kGreen),
      ]),
    ],
    actions: const [
      [ActionS('연습장', icon: Icons.edit_rounded, size: 19), ActionS('이제 문제 풀어 보기  ›', kind: Act.primary, flex: 2)],
    ],
  );
}

/// 실전 문항 → 화면 데이터 (문제 / 해설)
ScreenSpec mockScreen(MockItem it, {required bool solution}) {
  final (opts, idx) = mockOptions(it);
  const marks = ['①', '②', '③', '④', '⑤'];
  final combo = it.form == MockForm.combo;
  final bogiQ = combo ? [BogiSpec([for (final b in it.boxes) b.text])] : const <MaterialSpec>[];
  final bogiS = combo ? [BogiSpec([for (final b in it.boxes) b.text], truths: [for (final b in it.boxes) b.truth])] : const <MaterialSpec>[];
  if (!solution) {
    assert(it.materials.every((m) => m.isCleanForQuestion));
    return ScreenSpec(
      materials: [...it.materials, ...bogiQ],
      blocks: [ProblemB(it.stem, opts)],
      actions: const [
        [ActionS('연습장', icon: Icons.edit_rounded, size: 19), ActionS('답을 고르면 채점할 수 있어요', kind: Act.muted, flex: 2)],
      ],
    );
  }
  const cs = [kInk, kBlue, kOrange, kPurple];
  final steps = combo
      ? [for (var i = 0; i < 3; i++) StepS('ㄱㄴㄷ'[i], '${it.boxes[i].truth ? '<g>**옳음**</g>' : '<r>**틀림**</r>'} · ${it.boxes[i].reason}', it.boxes[i].truth ? kGreen : kRed)]
      : [for (var i = 0; i < it.steps.length; i++) StepS('${i + 1}', it.steps[i], i == it.steps.length - 1 ? kGreen : cs[i % cs.length])];
  return ScreenSpec(
    materials: [...it.solutionMaterials, ...bogiS],
    chips: [ChipS('정답 ${marks[idx]} ${opts[idx]}', kGreen, filled: true, icon: Icons.check_circle_rounded), const ChipS('해설', kBlue)],
    blocks: [
      BubbleB([it.guide != null ? '**자료 해석** · ${it.bubble}' : it.bubble]),
      StepsB(steps),
      CardB([LineS('**함정 확인**  ${it.trap}', size: 19)], tone: kOrange, essential: false),
    ],
    actions: const [
      [ActionS('한 번 더 설명', icon: Icons.replay_rounded, size: 19), ActionS('다음 실전 문항  ›', kind: Act.primary, flex: 2)],
    ],
  );
}

/// 실전 좌측: 자료가 2개 이상이고 <보기>가 있으면 자료를 가로로 나란히, <보기>는 아래
class _MockLeft extends StatelessWidget {
  const _MockLeft(this.mats, this.banner);
  final List<MaterialSpec> mats;
  final BannerS? banner;
  @override
  Widget build(BuildContext context) {
    final bogi = mats.whereType<BogiSpec>().toList();
    final data = mats.where((m) => m is! BogiSpec).toList();
    final wideSplit = !MatLayout.useTabs && bogi.isNotEmpty && data.length >= 2;
    return _MaterialsPane(mats, banner: banner, wideSplit: wideSplit);
  }
}

// ───────────────────────── 단원 트리(맵) ─────────────────────────
class UnitTreeMapScreen extends StatelessWidget {
  const UnitTreeMapScreen({super.key, required this.unit, this.done = 3});
  final UnitSpec unit;
  final int done; // 완료한 노드 수 (개념 포함). done 번째 노드가 현재 노드

  @override
  Widget build(BuildContext context) {
    final hasMock = unit.mock.isNotEmpty;
    final lab = unit.lab;
    final n = unit.steps.length + 2 + (hasMock ? 1 : 0) + (lab != null ? 1 : 0);
    final nodes = <_Node>[
      _Node('개념', unit.conceptTitle.replaceFirst('개념 · ', ''), '쉬운 예 → 개념학습', Icons.menu_book_rounded, unit.conceptHint, unit.area.color, concept: true),
      for (var i = 0; i < unit.steps.length; i++) ...[
        _Node('Step ${i + 1}', unit.steps[i].title, unit.steps[i].kind, unit.steps[i].icon, unit.steps[i].hint, unit.area.color),
        if (lab != null && i == 0) _Node('실험실', lab.title, '직접 조작', lab.icon, lab.hint, kOrange, mock: true),
      ],
      if (hasMock) _Node('실전', '학력평가형 ${unit.mock.length}문항', unit.mock.map((e) => e.form.label).toSet().join('·'), Icons.assignment_rounded, '합답형(ㄱ·ㄴ·ㄷ)과 자료 결합 문항으로 ${unit.stepRange} 를 한꺼번에 점검해요.', unit.area.color, mock: true),
      _Node('심화', unit.deepTitle, unit.deepBadge, Icons.rocket_launch_rounded, unit.deepHint, Color.lerp(unit.area.color, kPurple, .55)!, deep: true),
    ];
    final sel = done.clamp(0, n - 1);
    final cur = nodes[sel];
    final d = u(compact ? 62 : 100);
    return NodeShell(
      accent: unit.area.color,
      badge: unit.badge,
      title: unit.title,
      step: done,
      total: n,
      strip: Row(children: [
        _nodePill('단원 지도', kBlue, icon: Icons.map_rounded),
        SizedBox(width: u(12)),
        Expanded(child: MT('개념은 개념대로, 문제는 Step 마다 자료를 바꿔 가며 — 내 속도로 한 칸씩', size: 19, color: kGrey, weight: FontWeight.w700, height: 1.2)),
        // 학습지(Word · PDF) 만들기 — 앱에서 스코프에 onWorksheet 를 넣을 때만 보인다 (2026-12-04)
        if (SciFlowScope.maybeOf(context)?.onWorksheet case final ws?) ...[
          SizedBox(width: u(10)),
          GestureDetector(key: const ValueKey('hsciWorksheet'), onTap: ws, child: _nodePill('학습지', kGreen, filled: false, icon: Icons.description_outlined)),
        ],
      ]),
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!compact) ...[
          HoroBubble(children: [MT(done == 0 ? '새 단원이에요! **개념**부터 차근차근 시작해 볼까요?' : '지금까지 **${nodes.take(done).map((e) => e.label).join('·')}** 를 마쳤어요! 다음은 **${cur.label}** — ${cur.hint}', size: 21)]),
          SizedBox(height: u(10)),
        ],
        Expanded(
          child: LayoutBuilder(builder: (c, box) {
            final w = box.maxWidth / n;
            final wave = u(compact ? 14 : 52); // 홀수 노드는 아래로 → 굽이치는 길
            final nodeH = d + u(compact ? 40 : 128);
            final total = nodeH + wave;
            return Center(
              child: SizedBox(
                height: total,
                child: Stack(children: [
                  Positioned.fill(child: CustomPaint(painter: _PathPainter(n, d / 2 + u(6), wave, done))),
                  for (var i = 0; i < n; i++)
                    Positioned(
                      left: w * i,
                      width: w,
                      top: i.isOdd ? wave : 0,
                      child: _tapNode(context, i, _nodeView(nodes[i], i < done ? 0 : (i == done ? 1 : 2), i == sel, d)),
                    ),
                ]),
              ),
            );
          }),
        ),
        _tapNode(context, sel, _detail(cur, sel, nodes.length), key: 'hsciNodeStart'),
      ]),
    );
  }

  /// 지도 노드 누름: 마친 노드와 현재 노드만 열린다.
  Widget _tapNode(BuildContext context, int i, Widget child, {String? key}) {
    final scope = SciFlowScope.maybeOf(context);
    if (scope?.onOpenNode == null || i > (scope!.unlocked ?? done)) return child;
    return GestureDetector(key: ValueKey(key ?? 'hsciNode$i'), behavior: HitTestBehavior.opaque, onTap: () => scope.onOpenNode!(i), child: child);
  }

  Widget _nodeView(_Node nd, int status, bool selected, double d) {
    // status 0 완료, 1 현재, 2 잠김
    final base = nd.color;
    final fill = status == 2 ? const Color(0xFFEDE9EA) : (status == 0 ? Colors.white : base);
    final border = status == 2 ? const Color(0xFFD5CFD2) : (status == 0 ? kGreen : base);
    final iconC = status == 2 ? kGrey : (status == 0 ? base : Colors.white);
    return Padding(
      padding: EdgeInsets.only(top: u(6)),
      child: Column(children: [
        Stack(clipBehavior: Clip.none, children: [
          Container(
            width: d,
            height: d,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: Border.all(color: border, width: status == 1 ? 5 : 3.5),
              boxShadow: status == 1 ? [BoxShadow(color: base.withValues(alpha: .35), blurRadius: u(16), spreadRadius: u(4))] : null,
            ),
            child: Icon(nd.icon, size: d * .46, color: iconC),
          ),
          Positioned(
            right: -u(4),
            bottom: -u(2),
            child: Container(
              width: u(compact ? 20 : 30),
              height: u(compact ? 20 : 30),
              decoration: BoxDecoration(shape: BoxShape.circle, color: status == 0 ? kGreen : (status == 1 ? Colors.white : const Color(0xFFB9B3B7)), border: Border.all(color: Colors.white, width: 2)),
              child: Icon(status == 0 ? Icons.check_rounded : (status == 1 ? Icons.play_arrow_rounded : Icons.lock_rounded), size: u(compact ? 14 : 20), color: status == 1 ? base : Colors.white),
            ),
          ),
        ]),
        SizedBox(height: u(8)),
        MT(nd.label, size: 25, color: status == 2 ? kGrey : (selected ? base : kInk), weight: FontWeight.w800, height: 1.2),
        if (!compact) ...[
          SizedBox(height: u(4)),
          Padding(padding: EdgeInsets.symmetric(horizontal: u(6)), child: MT(nd.title, size: 19, color: status == 2 ? kGrey : kInk, weight: FontWeight.w600, height: 1.25, align: TextAlign.center)),
          SizedBox(height: u(6)),
          Container(
            padding: EdgeInsets.symmetric(horizontal: u(10), vertical: u(3)),
            decoration: BoxDecoration(color: (status == 2 ? kGrey : nd.color).withValues(alpha: .10), borderRadius: BorderRadius.circular(u(20))),
            child: MT(nd.kind, size: 15, color: status == 2 ? kGrey : nd.color, weight: FontWeight.w800, height: 1.2),
          ),
        ],
      ]),
    );
  }

  Widget _detail(_Node nd, int idx, int total) {
    final isStep = !nd.concept && !nd.deep && !nd.mock;
    return CardBox(
      pad: compact ? 8 : 16,
      line: nd.color.withValues(alpha: .5),
      color: nd.color.withValues(alpha: .05),
      child: Row(children: [
        Container(
          width: u(compact ? 40 : 64),
          height: u(compact ? 40 : 64),
          decoration: BoxDecoration(color: nd.color, shape: BoxShape.circle),
          child: Icon(nd.icon, size: u(compact ? 22 : 34), color: Colors.white),
        ),
        SizedBox(width: u(14)),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            MT('${nd.label} · ${nd.title}', size: 23, weight: FontWeight.w800, height: 1.25),
            SizedBox(height: u(4)),
            MT(nd.hint, size: 19, color: kGrey, weight: FontWeight.w600, height: 1.35),
            if (isStep && !compact) ...[
              SizedBox(height: u(8)),
              Row(children: [
                _nodePill('① 자료 소통', kBlue, filled: false),
                Icon(Icons.chevron_right_rounded, size: u(22), color: kGrey),
                _nodePill('② 수치 변형 풀이', nd.color, filled: false),
                SizedBox(width: u(10)),
                MT('문제는 매번 숫자가 바뀌어요', size: 17, color: kGrey, weight: FontWeight.w700),
              ]),
            ],
          ]),
        ),
        SizedBox(width: u(12)),
        Container(
          padding: EdgeInsets.symmetric(horizontal: u(26), vertical: u(compact ? 8 : 14)),
          decoration: BoxDecoration(color: nd.color, borderRadius: BorderRadius.circular(u(18))),
          child: MT('${nd.label} 시작하기  ›', size: 21, color: Colors.white, weight: FontWeight.w800, height: 1.2),
        ),
      ]),
    );
  }
}

class _Node {
  _Node(this.label, this.title, this.kind, this.icon, this.hint, this.color, {this.concept = false, this.deep = false, this.mock = false});
  final String label, title, kind, hint;
  final IconData icon;
  final Color color;
  final bool concept, deep, mock;
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.n, this.y, this.wave, this.done);
  final int n;
  final double y, wave;
  final int done;
  @override
  void paint(Canvas c, Size s) {
    final w = s.width / n;
    Offset pt(int i) => Offset(w * (i + .5), y + (i.isOdd ? wave : 0));
    for (var i = 0; i < n - 1; i++) {
      final a = pt(i), b = pt(i + 1);
      final isDone = i < done;
      final p = Paint()
        ..color = isDone ? kGreen : const Color(0xFFCFC8CC)
        ..strokeWidth = u(6)
        ..strokeCap = StrokeCap.round;
      if (isDone) {
        c.drawLine(a, b, p);
      } else {
        final len = (b - a).distance;
        final dir = (b - a) / len;
        for (var t = 0.0; t < len; t += u(24)) {
          c.drawLine(a + dir * t, a + dir * (t + u(13)).clamp(0, len), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}

// ───────────────────────── 좌측: 장면 + 자료(그래프/표) ─────────────────────────
class _Left extends StatelessWidget {
  const _Left(this.s);
  final ScreenSpec s;
  @override
  Widget build(BuildContext context) => _MaterialsPane(s.materials, banner: s.leftBanner, scene: s.scene);
}

/// 좌측 자료 패널: 자료 2개 이상은 화면 크기와 무관하게 상단 탭으로 전환하고, 1개이면 탭 없이 표시한다.
class _MaterialsPane extends StatefulWidget {
  const _MaterialsPane(this.mats, {this.banner, this.scene, this.wideSplit = false});
  final List<MaterialSpec> mats;
  final BannerS? banner;
  final SceneSpec? scene;
  final bool wideSplit;
  @override
  State<_MaterialsPane> createState() => _MaterialsPaneState();
}

class _MaterialsPaneState extends State<_MaterialsPane> {
  int tab = 0;

  /// 「연습장」을 켜면 자료 대신 필기판을 보여 준다 (자료 탭 상태는 그대로 유지)
  @override
  Widget build(BuildContext context) {
    final sc = ScratchScope.of(context);
    if (sc == null) return _mats(context);
    return ValueListenableBuilder<bool>(valueListenable: sc, builder: (c, on, _) => on ? const ScratchPad() : _mats(c));
  }

  Widget _mats(BuildContext context) {
    final mats = widget.mats;
    if (tab >= mats.length) tab = 0;
    final useTabs = mats.length >= 2;
    Widget body;
    if (useTabs) {
      final cur = mats[tab];
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _matTabs(context, mats, tab, (i) => setState(() => tab = i)),
        SizedBox(height: MatLayout.gap),
        _fittedCard(cur, key: ValueKey('matPane_$tab')),
        if (widget.banner != null) ...[SizedBox(height: MatLayout.gap), _leftBanner(widget.banner!)],
      ]);
    } else if (widget.wideSplit) {
      final bogi = mats.whereType<BogiSpec>().toList();
      final data = mats.where((m) => m is! BogiSpec).toList();
      body = Column(children: [
        Expanded(
          flex: 6,
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < data.length; i++) ...[
              if (i > 0) SizedBox(width: MatLayout.gap),
              Expanded(flex: data[i].flex, child: MaterialCard(data[i])),
            ],
          ]),
        ),
        SizedBox(height: MatLayout.gap),
        Expanded(flex: 4, child: MaterialCard(bogi.first)),
        if (widget.banner != null) ...[SizedBox(height: MatLayout.gap), _leftBanner(widget.banner!)],
      ]);
    } else {
      body = Column(children: [
        for (var i = 0; i < mats.length; i++) ...[
          if (i > 0) SizedBox(height: MatLayout.gap),
          _fittedCard(mats[i]),
        ],
        if (widget.banner != null) ...[SizedBox(height: u(compact ? 6 : 8)), _leftBanner(widget.banner!)],
      ]);
    }
    if (widget.scene == null) return body;
    return Column(children: [
      Expanded(flex: 4, child: CardBox(pad: 0, child: ClipRRect(borderRadius: BorderRadius.circular(u(18)), child: SceneCard(widget.scene!)))),
      SizedBox(height: MatLayout.gap),
      Expanded(flex: 6, child: body),
    ]);
  }
}

/// 그래프·막대는 16:9 카드 안에서 가로:세로 5:4 를 넘지 않게 가운데 두고,
/// 표·보기는 패널을 채우되 행 높이는 tableRowMax 를 넘기지 않는다.
Widget _fittedCard(MaterialSpec m, {Key? key}) {
  final graphish = m is GraphSpec || m is BarSpec;
  if (graphish) {
    return Expanded(
      child: LayoutBuilder(builder: (c, box) {
        const ar = 5 / 4;
        var w = box.maxWidth;
        var h = w / ar;
        if (h > box.maxHeight) {
          h = box.maxHeight;
          w = (h * ar).clamp(0.0, box.maxWidth);
        }
        return Center(child: SizedBox(width: w, height: h, child: MaterialCard(m, key: key)));
      }),
    );
  }
  return Expanded(child: MaterialCard(m, key: key));
}

Widget _matTabs(BuildContext context, List<MaterialSpec> mats, int sel, ValueChanged<int> onSel) {
  final accent = accentOf(context);
  return Container(
    key: const ValueKey('leftMatTabs'),
    height: u(compact ? 34 : 38),
    padding: EdgeInsets.all(u(3)),
    decoration: BoxDecoration(color: accent.withValues(alpha: .10), borderRadius: BorderRadius.circular(u(12))),
    child: Row(children: [
      for (var i = 0; i < mats.length; i++)
        Expanded(
          child: GestureDetector(
            key: ValueKey('matTab_$i'),
            onTap: () => onSel(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: i == sel ? accent : Colors.transparent, borderRadius: BorderRadius.circular(u(9))),
              child: MT(MatLayout.tabLabel(mats[i], i, mats), size: compact ? 14 : 16, color: i == sel ? Colors.white : accent, weight: FontWeight.w800, height: 1.1, align: TextAlign.center),
            ),
          ),
        ),
    ]),
  );
}

Widget _leftBanner(BannerS b) => Container(
      padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(compact ? 5 : 8)),
      decoration: BoxDecoration(color: const Color(0xFFFFF3DC), borderRadius: BorderRadius.circular(u(16)), border: Border.all(color: kOrange.withValues(alpha: .6), width: 2)),
      child: Row(children: [
        Icon(b.icon, size: u(26), color: const Color(0xFFC96A00)),
        SizedBox(width: u(8)),
        Expanded(child: MT(b.text, size: 17, color: const Color(0xFF8A4A00), weight: FontWeight.w800, height: 1.25)),
      ]),
    );

class MaterialCard extends StatelessWidget {
  const MaterialCard(this.m, {super.key, this.hug = false});
  final MaterialSpec m;
  final bool hug; // 탭 모드: 표·<보기>는 내용 높이에 맞춰 붙인다
  @override
  Widget build(BuildContext context) {
    final m = this.m;
    if (m is GraphSpec) {
      return CardBox(
        pad: MatLayout.graphPad,
        child: Column(children: [
          Expanded(child: GraphView(m)),
          if (m.caption != null) Padding(padding: EdgeInsets.only(top: u(compact ? 2 : 4)), child: MT(m.caption!, size: compact ? 14 : 16, color: kTableMuted, weight: FontWeight.w700)),
        ]),
      );
    }
    if (m is BarSpec) return CardBox(pad: MatLayout.cardPad, child: _BarView(m));
    if (m is FlowSpec) return CardBox(pad: MatLayout.cardPad, child: _FlowView(m));
    if (m is SpectrumSpec) return CardBox(pad: MatLayout.cardPad, child: _SpectrumView(m));
    if (m is AtomSpec) return CardBox(pad: MatLayout.cardPad, child: _AtomView(m));
    if (m is PeriodicSpec) return CardBox(pad: MatLayout.cardPad, child: _PeriodicView(m));
    if (m is IconSceneSpec) return CardBox(pad: MatLayout.cardPad, child: _IconSceneView(m));
    if (m is BogiSpec) return CardBox(pad: MatLayout.cardPad, child: _BogiView(m));
    if (m is ScratchSpec) {
      return CardBox(
        pad: 0,
        color: const Color(0xFFFFFEFA),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(u(18)),
          child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _GridPaperPainter())),
            Positioned(
              left: u(14),
              top: u(10),
              child: Row(children: [Icon(Icons.edit_rounded, size: u(22), color: kGrey), SizedBox(width: u(6)), MT(m.hint, size: 18, color: kGrey, weight: FontWeight.w700, height: 1.2)]),
            ),
          ]),
        ),
      );
    }
    // 표 스타일: 칸 배경은 흰 바탕(헤더는 #F8FAFC), 글자는 고대비 진한 잉크.
    // 과목 테마색은 외곽 테두리·셀 구분선·헤더 하단 강조선에만 쓴다. 강조 줄은 왼쪽 포인트 바만.
    final t = m as TableSpec;
    final accent = accentOf(context);
    const ink = Color(0xFF1A2332);
    const headerBg = Color(0xFFF8FAFC);
    final grid = accent.withValues(alpha: .45);
    const outerW = 2.0;
    Widget rows(double rh) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(u(12)),
            border: Border.all(color: accent, width: outerW),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var r = 0; r < t.rows.length; r++)
              SizedBox(
                height: rh,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: r == 0 ? headerBg : Colors.white,
                    border: Border(
                      bottom: r == t.rows.length - 1
                          ? BorderSide.none
                          : BorderSide(color: r == 0 ? accent : grid, width: r == 0 ? 1.5 : 1),
                    ),
                  ),
                  child: Row(children: [
                    if (t.hiRows[r] != null) Container(width: u(4), color: t.hiRows[r]),
                    for (var c = 0; c < t.rows[r].length; c++)
                      Expanded(
                        flex: t.colFlex != null && c < t.colFlex!.length ? t.colFlex![c] : (c == 0 ? 5 : 3),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(left: BorderSide(color: c == 0 ? Colors.transparent : grid, width: c == 0 ? 0 : 1)),
                          ),
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: u(4)),
                              child: MT(t.rows[r][c],
                                  size: (c == 0 ? MatLayout.tableLabelSize : MatLayout.tableValueSize) * (t.dense ? (c == 0 ? 0.95 : 0.82) : 1),
                                  color: ink,
                                  weight: (r == 0 || c == 0 || t.hiRows[r] != null) ? FontWeight.w800 : FontWeight.w600,
                                  height: 1.2,
                                  align: TextAlign.center),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
          ]),
        );
    final cap = t.caption == null ? const SizedBox.shrink() : Padding(padding: EdgeInsets.only(top: u(compact ? 2 : 4)), child: MT(t.caption!, size: compact ? 14 : 16, color: kTableMuted, weight: FontWeight.w700));
    if (hug) {
      return CardBox(pad: MatLayout.cardPad, child: Column(mainAxisSize: MainAxisSize.min, children: [rows(t.dense ? MatLayout.denseRowMax : MatLayout.tableRowMax), cap]));
    }
    return CardBox(
      pad: MatLayout.cardPad,
      child: Column(children: [
        Expanded(
          child: LayoutBuilder(builder: (c, box) {
            // 문장형 표는 작은 화면에서도 두 줄이 들어갈 높이를 준다. 외곽선 두께는 행 높이에서 뺀다.
            final rh = ((box.maxHeight - outerW * 2) / t.rows.length).clamp(0.0, t.dense ? MatLayout.denseRowMax : MatLayout.tableRowMax) - 0.01;
            return Center(child: rows(rh));
          }),
        ),
        cap,
      ]),
    );
  }
}

class GraphView extends StatelessWidget {
  const GraphView(this.g, {super.key});
  final GraphSpec g;
  @override
  Widget build(BuildContext context) {
    final layers = <Layer>[];
    for (final sh in g.shapes) {
      switch (sh) {
        case GPoly():
          layers.add(fillPoly(sh.pts, sh.fill, stroke: sh.stroke, sw: sh.sw));
        case GLine():
          layers.add(strokeLine(sh.pts, sh.color, w: sh.w, dashed: sh.dashed));
        case GDots():
          layers.add(dotsLayer(sh.pts, sh.color, r: sh.r));
        case GDim():
          layers.add(dimLine(sh.a, sh.b, sh.color));
      }
    }
    return PlotArea(
      tMax: g.tMax,
      vMax: g.vMax,
      vMin: g.vMin,
      tStep: g.tStep,
      vStep: g.vStep,
      grid: g.grid,
      tTicks: g.tTicks,
      vTicks: g.vTicks,
      vTitle: g.vTitle,
      tTitle: g.tTitle,
      layers: layers,
      overlays: (m, plot) => [
        for (final l in g.labels)
          at(
            m(l.t, l.v) + Offset(u(l.nudge.dx), u(l.nudge.dy)),
            l.boxed ? tag(l.text, l.color, size: l.size) : MT(l.text, size: compact ? l.size * 0.9 : l.size, color: l.color, weight: l.bold ? FontWeight.w800 : FontWeight.w500, height: 1.2),
            a: l.anchor,
          ),
      ],
    );
  }
}

// ───────────────────────── 우측: 칩 + 블록 + 하단 버튼 ─────────────────────────
class _Right extends StatelessWidget {
  const _Right(this.s);
  final ScreenSpec s;
  @override
  Widget build(BuildContext context) {
    final blocks = [for (final b in s.blocks) if (b.essential || !compact) b];
    final gap = u(compact ? 6 : 10);
    // 핵심 정리(마지막 CardB)를 버튼 바로 위에 붙여, 16:9에서 본문과 버튼 사이가 붕 뜨지 않게 한다.
    final pinLast = blocks.length >= 2 && blocks.last is CardB;
    final firstPrimary = s.actions.expand((r) => r).where((a) => a.kind == Act.primary).firstOrNull;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (s.chips.isNotEmpty) ...[
        Row(children: [for (final c in s.chips) Padding(padding: EdgeInsets.only(right: u(8)), child: _chip(c))]),
        SizedBox(height: gap),
      ],
      Expanded(
        child: LayoutBuilder(builder: (c, box) {
          final col = pinLast
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (var i = 0; i < blocks.length - 1; i++) ...[
                      _block(context, blocks[i]),
                      SizedBox(height: gap),
                    ],
                  ]),
                  _block(context, blocks.last),
                ])
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = 0; i < blocks.length; i++) ...[
                    _block(context, blocks[i]),
                    if (i < blocks.length - 1) SizedBox(height: gap),
                  ],
                ]);
          return SingleChildScrollView(
            key: const ValueKey('rightScroll'),
            physics: gText > 1.0 ? const ClampingScrollPhysics() : const NeverScrollableScrollPhysics(), // 글자 130 % 에서는 긴 해설을 스크롤로 본다
            child: ConstrainedBox(constraints: BoxConstraints(minHeight: box.maxHeight), child: col),
          );
        }),
      ),
      SizedBox(height: u(8)),
      for (var r = 0; r < s.actions.length; r++) ...[
        if (r > 0) SizedBox(height: u(8)),
        Row(children: [
          for (var i = 0; i < s.actions[r].length; i++) ...[
            if (i > 0) SizedBox(width: u(8)),
            Expanded(flex: s.actions[r][i].flex, child: _tapAction(context, s.actions[r][i], identical(s.actions[r][i], firstPrimary) ? 'hsciPrimary' : 'hsciAct${r}_$i')),
          ],
        ]),
      ],
    ]);
  }

  Widget _chip(ChipS c) {
    if (c.gradient) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(6)),
        decoration: BoxDecoration(gradient: LinearGradient(colors: [c.color, const Color(0xFF4F7BE8)]), borderRadius: BorderRadius.circular(u(30))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (c.icon != null) ...[Icon(c.icon, size: u(20), color: Colors.white), SizedBox(width: u(8))],
          MT(c.text, size: 18, color: Colors.white, weight: FontWeight.w800, height: 1.2),
        ]),
      );
    }
    return Chip2(c.text, color: c.color, filled: c.filled, icon: c.icon);
  }

  Widget _tapAction(BuildContext context, ActionS a, String key) {
    final scope = SciFlowScope.maybeOf(context);
    final child = _action(a);
    // 연습장 버튼은 화면 안에서 스스로 켜고 끈다.
    if (scope?.onAction == null || a.kind == Act.muted || a.label == '연습장') return child;
    return GestureDetector(key: ValueKey(key), behavior: HitTestBehavior.opaque, onTap: () => scope!.onAction!(a), child: child);
  }

  Widget _action(ActionS a) {
    if (a.label == '연습장') {
      return Builder(builder: (c) {
        final sc = ScratchScope.of(c);
        if (sc == null) return OptBtn(a.label, icon: a.icon, size: a.size);
        return ValueListenableBuilder<bool>(
          valueListenable: sc,
          builder: (c, on, _) => GestureDetector(
            key: const ValueKey('scratchToggle'),
            onTap: () => sc.value = !sc.value,
            child: OptBtn(on ? '연습장 닫기' : '연습장', state: on ? OptState.selected : OptState.normal, icon: on ? Icons.close_rounded : a.icon, size: a.size),
          ),
        );
      });
    }
    final st = switch (a.kind) {
      Act.selected => OptState.selected,
      Act.correct => OptState.correct,
      Act.muted => OptState.muted,
      _ => OptState.normal,
    };
    return OptBtn(a.label, state: st, primary: a.kind == Act.primary, icon: a.icon, size: a.size);
  }

  Widget _block(BuildContext context, Block b) {
    switch (b) {
      case BubbleB():
        return HoroBubble(children: [
          for (var i = 0; i < (compact && b.short != null ? b.short! : b.paras).length; i++) ...[
            if (i > 0) SizedBox(height: u(compact ? 4 : 8)),
            MT((compact && b.short != null ? b.short! : b.paras)[i], size: compact ? 22 : 21),
          ],
        ]);
      case AnswerB():
        return MyAnswer(b.text);
      case CardB():
        final tone = b.tone;
        return CardBox(
          color: tone == null ? Colors.white : tone.withValues(alpha: .09),
          line: tone == null ? const Color(0xFFEBDDD6) : tone.withValues(alpha: .5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final l in b.lines) MT(l.text, size: compact ? l.size * 0.9 : l.size, color: l.color, weight: l.weight, align: l.align, height: 1.45),
          ]),
        );
      case TableB():
        return CardBox(
          pad: 10,
          child: Column(children: [
            for (var r = 0; r < b.rows.length; r++)
              Container(
                padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(compact ? 3 : 6)),
                decoration: BoxDecoration(color: b.highlight == r ? const Color(0xFFFFF1DC) : Colors.transparent, borderRadius: BorderRadius.circular(u(10))),
                child: Row(children: [
                  for (var c = 0; c < b.rows[r].length; c++)
                    Expanded(
                      flex: c == 0 ? 4 : 5,
                      child: MT(b.rows[r][c],
                          size: 19,
                          height: 1.2,
                          color: b.rowColors[r] ?? kTableInk,
                          weight: (r == 0 || b.highlight == r) ? FontWeight.w800 : FontWeight.w500),
                    ),
                ]),
              ),
          ]),
        );
      case StepsB():
        return CardBox(
          child: Column(children: [
            for (final st in b.steps)
              Padding(
                padding: EdgeInsets.only(bottom: u(compact ? 4 : 7)),
                child: Row(children: [
                  Container(
                    width: u(30),
                    height: u(30),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: st.color, shape: BoxShape.circle),
                    child: MT(st.n, size: 17, color: Colors.white, weight: FontWeight.w800, height: 1.0),
                  ),
                  SizedBox(width: u(10)),
                  Expanded(child: MT(st.text, size: 21, height: 1.35)),
                ]),
              ),
          ]),
        );
      case QuizB():
        return _QuizView(b, key: ValueKey('quiz_${b.selected}'));
      case ProblemB():
        const marks = ['①', '②', '③', '④', '⑤'];
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          CardBox(color: const Color(0xFFFFFDFB), child: MT(b.stem, size: 22, height: 1.5)),
          SizedBox(height: u(compact ? 6 : 10)),
          for (var i = 0; i < b.options.length; i++) ...[
            _optionTile(context, i, marks[i], b.options[i]),
            SizedBox(height: u(compact ? 4 : 8)),
          ],
        ]);
    }
  }
}

/// 확인 질문 화면의 퀴즈를 미리 고른 상태로 바꾼 화면 (렌더 검증 · 미리보기)
/// 문제 보기 한 줄: 흐름 스코프가 있으면 누를 수 있고, 틀린 보기는 빨간 테두리로 남는다.
Widget _optionTile(BuildContext context, int i, String mark, String text) {
  final scope = SciFlowScope.maybeOf(context);
  final wrong = scope?.wrong.contains(i) ?? false;
  final tile = Container(
    padding: EdgeInsets.symmetric(horizontal: u(16), vertical: u(compact ? 6 : 11)),
    decoration: BoxDecoration(color: wrong ? kPink : Colors.white, borderRadius: BorderRadius.circular(u(16)), border: Border.all(color: wrong ? kRed : kPinkLine, width: 2)),
    child: Row(children: [
      MT(mark, size: 21, color: wrong ? kRed : kGrey, weight: FontWeight.w800, height: 1.2),
      SizedBox(width: u(14)),
      Expanded(child: MT(text, size: 22, weight: FontWeight.w700, height: 1.2, color: wrong ? kRed : kInk)),
      if (wrong) Icon(Icons.close_rounded, size: u(22), color: kRed),
    ]),
  );
  if (scope?.onOption == null || wrong) return tile;
  return GestureDetector(key: ValueKey('hsciOpt$i'), behavior: HitTestBehavior.opaque, onTap: () => scope!.onOption!(i), child: tile);
}

ScreenSpec quizPicked(ScreenSpec s, int? i) => ScreenSpec(
      materials: s.materials,
      scene: s.scene,
      leftBanner: s.leftBanner,
      chips: s.chips,
      blocks: [for (final b in s.blocks) b is QuizB ? b.pick(i) : b],
      actions: s.actions,
    );

/// 이해 확인 퀴즈: 보기 2열 격자 → 고르면 보기별 호롱이 피드백(정답: 원리 정리 · 오답: 왜 틀렸는지)
class _QuizView extends StatefulWidget {
  const _QuizView(this.b, {super.key});
  final QuizB b;
  @override
  State<_QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<_QuizView> {
  late int? sel = widget.b.selected;

  @override
  Widget build(BuildContext context) {
    final opts = widget.b.options;
    const marks = ['①', '②', '③', '④', '⑤'];
    final cols = opts.length <= 3 ? opts.length : 2;
    final rows = (opts.length / cols).ceil();
    final gap = u(compact ? 5 : 8);
    OptState st(int i) {
      if (sel == null) return OptState.normal;
      if (opts[i].ok && sel == i) return OptState.correct;
      if (sel == i) return OptState.wrong;
      return OptState.muted;
    }

    Widget opt(int i) => GestureDetector(
          key: ValueKey('quizOpt_$i'),
          onTap: () => setState(() => sel = i),
          child: _QuizChip('${marks[i]} ${opts[i].text}', st(i)),
        );
    final picked = sel;
    final o = picked == null ? null : opts[picked];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var r = 0; r < rows; r++) ...[
        if (r > 0) SizedBox(height: gap),
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var c = 0; c < cols; c++) ...[
              if (c > 0) SizedBox(width: gap),
              Expanded(child: r * cols + c < opts.length ? opt(r * cols + c) : const SizedBox()),
            ],
          ]),
        ),
      ],
      SizedBox(height: gap),
      if (o == null)
        Container(
          key: const ValueKey('quizHint'),
          padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(compact ? 5 : 9)),
          decoration: BoxDecoration(color: const Color(0xFFF6F3F4), borderRadius: BorderRadius.circular(u(14))),
          child: MT('보기를 골라 보세요. 어떤 보기를 골라도 호롱이가 **왜 그런지** 짚어 줄게요.', size: compact ? 17 : 18, color: kGrey, weight: FontWeight.w600, height: 1.35),
        )
      else
        Container(
          key: ValueKey('quizFeedback_$picked'),
          padding: EdgeInsets.fromLTRB(u(14), u(compact ? 6 : 10), u(14), u(compact ? 6 : 10)),
          decoration: BoxDecoration(
            color: o.ok ? const Color(0xFFE5F6EC) : const Color(0xFFFFF1E6),
            borderRadius: BorderRadius.circular(u(16)),
            border: Border.all(color: (o.ok ? kGreen : kOrange).withValues(alpha: .7), width: 2),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(o.ok ? Icons.check_circle_rounded : Icons.lightbulb_rounded, size: u(24), color: o.ok ? kGreen : const Color(0xFFC96A00)),
            SizedBox(width: u(8)),
            Expanded(child: MT(o.why, size: compact ? 17 : 19, height: 1.38)),
          ]),
        ),
    ]);
  }
}

class _QuizChip extends StatelessWidget {
  const _QuizChip(this.s, this.state);
  final String s;
  final OptState state;
  @override
  Widget build(BuildContext context) {
    final (bg, line, fg) = switch (state) {
      OptState.correct => (const Color(0xFFE5F6EC), kGreen, const Color(0xFF136B43)),
      OptState.wrong => (const Color(0xFFFFE9E9), kRed, kRed),
      OptState.muted => (const Color(0xFFF7F5F6), const Color(0xFFE0DDE0), kGrey),
      _ => (Colors.white, kPinkLine, kInk),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(compact ? 5 : 9)),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(u(14)), border: Border.all(color: line, width: 2)),
      alignment: Alignment.centerLeft,
      child: MT(s, size: compact ? 18 : 19, color: fg, weight: FontWeight.w700, height: 1.3),
    );
  }
}

class _GridPaperPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0xFFE9E2DC)
      ..strokeWidth = 1.2;
    final g = u(32);
    for (var x = g; x < s.width; x += g) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
    for (var y = g; y < s.height; y += g) {
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 추가 자료 블록 렌더러 ─────────────────────────
Widget _caption(String? c) => c == null ? const SizedBox.shrink() : Padding(padding: EdgeInsets.only(top: u(compact ? 3 : 6)), child: MT(c, size: compact ? 14 : 16, color: kTableMuted, weight: FontWeight.w700, align: TextAlign.center));

class _BarView extends StatelessWidget {
  const _BarView(this.b);
  final BarSpec b;
  @override
  Widget build(BuildContext context) {
    final acc = accentOf(context);
    return Column(children: [
      if (b.yTitle.isNotEmpty) Align(alignment: Alignment.centerLeft, child: Padding(padding: EdgeInsets.only(left: u(6), bottom: u(4)), child: MT(b.yTitle, size: 17, weight: FontWeight.w800, height: 1.2))),
      Expanded(
        child: LayoutBuilder(builder: (c, box) {
          final left = u(compact ? 40 : 46), bottom = u(compact ? 28 : 40), top = u(compact ? 10 : 26);
          final plotH = box.maxHeight - bottom - top;
          final plotW = box.maxWidth - left - u(8);
          final n = b.bars.length;
          final slot = plotW / n;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: CustomPaint(painter: _BarGridPainter(left, top, plotH, b.yMax, b.yStep))),
            for (var i = 0; i < n; i++) ...[
              Positioned(
                left: left + slot * i + slot * .2,
                width: slot * .6,
                top: top + plotH * (1 - b.bars[i].value / b.yMax),
                height: plotH * b.bars[i].value / b.yMax,
                child: Container(
                  decoration: BoxDecoration(
                    color: (b.bars[i].color ?? (b.hi.contains(i) ? acc : const Color(0xFF9AA4B5))).withValues(alpha: b.hi.isEmpty || b.hi.contains(i) ? .85 : .45),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(u(8))),
                    border: b.hi.contains(i) ? Border.all(color: kInk, width: 2) : null,
                  ),
                ),
              ),
              if (b.showValues)
                Positioned(
                  left: left + slot * i,
                  width: slot,
                  top: top + plotH * (1 - b.bars[i].value / b.yMax) - u(24),
                  child: MT('${fmtNum(b.bars[i].value)}${b.valueSuffix}', size: 17, weight: FontWeight.w800, align: TextAlign.center, height: 1.2),
                ),
              Positioned(left: left + slot * i, width: slot, top: top + plotH + u(6), child: MT(b.bars[i].label, size: 16, weight: FontWeight.w700, align: TextAlign.center, height: 1.15)),
            ],
          ]);
        }),
      ),
      _caption(b.caption),
    ]);
  }
}

class _BarGridPainter extends CustomPainter {
  _BarGridPainter(this.left, this.top, this.h, this.yMax, this.yStep);
  final double left, top, h, yMax, yStep;
  @override
  void paint(Canvas c, Size s) {
    final g = Paint()..color = const Color(0xFFE6DFDA)..strokeWidth = 1.2;
    final ax = Paint()..color = kInk..strokeWidth = u(2.2);
    for (var y = 0.0; y <= yMax + 1e-9; y += yStep) {
      final yy = top + h * (1 - y / yMax);
      c.drawLine(Offset(left, yy), Offset(s.width, yy), g);
      final tp = TextPainter(text: TextSpan(text: fmtNum(y), style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: u(15), color: kGrey, fontWeight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout();
      tp.paint(c, Offset(left - u(8) - tp.width, yy - tp.height / 2));
    }
    c.drawLine(Offset(left, top - u(6)), Offset(left, top + h), ax);
    c.drawLine(Offset(left, top + h), Offset(s.width, top + h), ax);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}

class _FlowView extends StatelessWidget {
  const _FlowView(this.f);
  final FlowSpec f;
  @override
  Widget build(BuildContext context) {
    final acc = accentOf(context);
    final n = f.nodes.length;
    Widget node(int i) {
      final on = f.hi.contains(i);
      final nd = f.nodes[i];
      return Container(
        padding: EdgeInsets.symmetric(horizontal: u(16), vertical: u(4)),
        decoration: BoxDecoration(
          color: on ? acc.withValues(alpha: .14) : const Color(0xFFF7F4F2),
          borderRadius: BorderRadius.circular(u(16)),
          border: Border.all(color: on ? acc : const Color(0xFFDCD3CD), width: on ? 2.6 : 1.8),
        ),
        child: Row(children: [
          if (nd.icon != null) ...[
            Container(
              width: u(compact ? 40 : 52),
              height: u(compact ? 40 : 52),
              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: (on ? acc : kGrey).withValues(alpha: .4), width: 1.6)),
              child: Icon(nd.icon, size: u(compact ? 24 : 30), color: on ? acc : kInk),
            ),
            SizedBox(width: u(14)),
          ],
          Expanded(
            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: u(12), runSpacing: u(2), children: [
              MT(nd.label, size: 22, weight: FontWeight.w800, height: 1.2),
              if (nd.sub != null) MT(nd.sub!, size: 19, color: on ? acc : const Color(0xFF4A4750), weight: FontWeight.w700, height: 1.2),
            ]),
          ),
        ]),
      );
    }

    Widget arrow(int i) {
      final e = i - 1 < f.edges.length ? f.edges[i - 1] : '';
      return SizedBox(
        height: u(compact ? 30 : 40),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.arrow_downward_rounded, size: u(compact ? 22 : 28), color: kGrey),
          if (e.isNotEmpty) ...[SizedBox(width: u(6)), MT(e, size: 17, color: kGrey, weight: FontWeight.w800, height: 1.1)],
        ]),
      );
    }

    return Column(children: [
      if (f.title != null) Padding(padding: EdgeInsets.only(bottom: u(6)), child: MT(f.title!, size: 19, weight: FontWeight.w800, align: TextAlign.center)),
      Expanded(
        child: LayoutBuilder(builder: (c, box) {
          final ah = u(compact ? 30 : 40);
          final nh = ((box.maxHeight - ah * (n - 1)) / n).clamp(0.0, u(compact ? 64 : 96)) - 0.01;
          return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < n; i++) ...[
              if (i > 0) arrow(i),
              SizedBox(height: nh, child: node(i)),
            ],
          ]);
        }),
      ),
      if (f.notes.isNotEmpty)
        Padding(
          padding: EdgeInsets.only(top: u(8)),
          child: Wrap(spacing: u(8), runSpacing: u(6), alignment: WrapAlignment.center, children: [
            for (final n in f.notes)
              Container(
                padding: EdgeInsets.symmetric(horizontal: u(10), vertical: u(5)),
                decoration: BoxDecoration(color: acc.withValues(alpha: .10), borderRadius: BorderRadius.circular(u(12)), border: Border.all(color: acc.withValues(alpha: .6), width: 1.5)),
                child: MT(n, size: 18, color: kInk, weight: FontWeight.w700, height: 1.25),
              ),
          ]),
        ),
      _caption(f.caption),
    ]);
  }
}

Color _wlColor(double nm) {
  final hue = (1 - ((nm - 400) / 300).clamp(0.0, 1.0)) * 270.0; // 400nm 보라 → 700nm 빨강
  return HSVColor.fromAHSV(1, hue, .85, .95).toColor();
}

class _SpectrumView extends StatelessWidget {
  const _SpectrumView(this.sp);
  final SpectrumSpec sp;
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(
        child: Column(children: [
          for (var r = 0; r < sp.rows.length; r++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: u(4)),
                child: Row(children: [
                  SizedBox(
                    width: u(compact ? 90 : 120),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: u(6), vertical: u(4)),
                      decoration: BoxDecoration(color: sp.hi[r]?.withValues(alpha: .15), borderRadius: BorderRadius.circular(u(8)), border: sp.hi[r] == null ? null : Border.all(color: sp.hi[r]!, width: 2)),
                      child: MT(sp.rows[r].label, size: 17, weight: FontWeight.w800, height: 1.2),
                    ),
                  ),
                  SizedBox(width: u(8)),
                  Expanded(child: CustomPaint(painter: _SpecPainter(sp.rows[r].lines, sp.absorption), child: const SizedBox.expand())),
                ]),
              ),
            ),
          Row(children: [
            SizedBox(width: u(compact ? 98 : 128)),
            Expanded(
              child: LayoutBuilder(builder: (c, box) => SizedBox(
                    height: u(22),
                    child: Stack(clipBehavior: Clip.none, children: [
                      for (final nm in [400, 500, 600, 700])
                        Positioned(left: box.maxWidth * (nm - 400) / 300 - u(30), width: u(60), child: MT('$nm', size: 15, color: kGrey, weight: FontWeight.w700, align: TextAlign.center, height: 1.2)),
                    ]),
                  )),
            ),
          ]),
          Align(alignment: Alignment.centerRight, child: MT('파장 (nm)', size: 15, color: kGrey, weight: FontWeight.w700)),
        ]),
      ),
      _caption(sp.caption),
    ]);
  }
}

class _SpecPainter extends CustomPainter {
  _SpecPainter(this.lines, this.absorption);
  final List<double> lines;
  final bool absorption;
  @override
  void paint(Canvas c, Size s) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(u(6)));
    if (absorption) {
      c.drawRRect(r, Paint()..shader = LinearGradient(colors: [for (var nm = 400.0; nm <= 700; nm += 50) _wlColor(nm)]).createShader(Offset.zero & s));
    } else {
      c.drawRRect(r, Paint()..color = const Color(0xFF15131A));
    }
    for (final nm in lines) {
      final x = s.width * (nm - 400) / 300;
      c.drawLine(Offset(x, 0), Offset(x, s.height), Paint()..color = absorption ? const Color(0xFF111111) : _wlColor(nm)..strokeWidth = u(4));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}

class _AtomView extends StatelessWidget {
  const _AtomView(this.a);
  final AtomSpec a;
  @override
  Widget build(BuildContext context) {
    final acc = accentOf(context);
    return Column(children: [
      Expanded(
        child: Row(children: [
          for (var i = 0; i < a.atoms.length; i++) ...[
            if (i > 0)
              SizedBox(
                width: u(compact ? 50 : 76),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  if (i - 1 < a.arrows.length) MT(a.arrows[i - 1], size: 15, color: kGrey, weight: FontWeight.w800, align: TextAlign.center, height: 1.15),
                  Icon(Icons.arrow_forward_rounded, size: u(30), color: kGrey),
                ]),
              ),
            Expanded(
              child: Column(children: [
                Expanded(
                  child: SizedBox.expand(child: Stack(alignment: Alignment.center, children: [
                    Positioned.fill(child: CustomPaint(painter: _AtomPainter(a.atoms[i].shells, a.hiOuter ? acc : null))),
                    MT(a.atoms[i].symbol + (a.atoms[i].charge.isEmpty ? '' : '\$^{${a.atoms[i].charge}}\$'), size: 22, weight: FontWeight.w800, height: 1.1),
                  ])),
                ),
                if (a.atoms[i].caption != null) MT(a.atoms[i].caption!, size: 16, weight: FontWeight.w700, align: TextAlign.center, height: 1.2),
              ]),
            ),
          ],
        ]),
      ),
      _caption(a.caption),
    ]);
  }
}

class _AtomPainter extends CustomPainter {
  _AtomPainter(this.shells, this.hi);
  final List<int> shells;
  final Color? hi;
  @override
  void paint(Canvas c, Size s) {
    final ctr = s.center(Offset.zero);
    final maxR = (s.shortestSide / 2) - u(8);
    final nucR = maxR * .26;
    c.drawCircle(ctr, nucR, Paint()..color = const Color(0xFFFFE3C8));
    c.drawCircle(ctr, nucR, Paint()..color = const Color(0xFFE59A55)..style = PaintingStyle.stroke..strokeWidth = u(2));
    final n = shells.length;
    for (var k = 0; k < n; k++) {
      final r = nucR + (maxR - nucR) * (k + 1) / n;
      c.drawCircle(ctr, r, Paint()..color = const Color(0xFFB9B2B8)..style = PaintingStyle.stroke..strokeWidth = u(1.6));
      final e = shells[k];
      final outer = k == n - 1;
      for (var j = 0; j < e; j++) {
        final ang = -1.5708 + 6.2832 * j / e;
        final p = ctr + Offset(r * dm.cos(ang), r * dm.sin(ang));
        c.drawCircle(p, u(6), Paint()..color = (outer && hi != null) ? hi! : const Color(0xFF3B6FD8));
        if (outer && hi != null) c.drawCircle(p, u(9), Paint()..color = hi!..style = PaintingStyle.stroke..strokeWidth = u(2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}


const _pt = [
  [1, 0, 0, 0, 0, 0, 0, 2],
  [3, 4, 5, 6, 7, 8, 9, 10],
  [11, 12, 13, 14, 15, 16, 17, 18],
  [19, 20, 0, 0, 0, 0, 0, 0],
];
const _sym = {1: 'H', 2: 'He', 3: 'Li', 4: 'Be', 5: 'B', 6: 'C', 7: 'N', 8: 'O', 9: 'F', 10: 'Ne', 11: 'Na', 12: 'Mg', 13: 'Al', 14: 'Si', 15: 'P', 16: 'S', 17: 'Cl', 18: 'Ar', 19: 'K', 20: 'Ca'};
const _groups = ['1', '2', '13', '14', '15', '16', '17', '18'];

class _PeriodicView extends StatelessWidget {
  const _PeriodicView(this.p);
  final PeriodicSpec p;
  @override
  Widget build(BuildContext context) {
    final acc = accentOf(context);
    return Column(children: [
      Row(children: [
        SizedBox(width: u(54)),
        for (var g = 0; g < 8; g++) Expanded(child: Container(margin: EdgeInsets.symmetric(horizontal: u(2)), padding: EdgeInsets.symmetric(vertical: u(3)), decoration: BoxDecoration(color: p.hiGroup == g ? acc.withValues(alpha: .18) : null, borderRadius: BorderRadius.circular(u(6))), child: MT('${_groups[g]}족', size: 15, color: p.hiGroup == g ? acc : kGrey, weight: FontWeight.w800, align: TextAlign.center, height: 1.1))),
      ]),
      Expanded(
        child: Column(children: [
          for (var r = 0; r < 4; r++)
            Expanded(
              child: Row(children: [
                SizedBox(width: u(54), child: MT('${r + 1}주기', size: 15, color: kGrey, weight: FontWeight.w800, height: 1.1)),
                for (var g = 0; g < 8; g++)
                  Expanded(
                    child: Builder(builder: (_) {
                      final z = _pt[r][g];
                      if (z == 0) return const SizedBox.shrink();
                      final mark = p.marks[z];
                      final hc = p.hi[z] ?? (p.hiGroup == g ? acc : null);
                      return Container(
                        margin: EdgeInsets.all(u(2.5)),
                        decoration: BoxDecoration(
                          color: hc?.withValues(alpha: .16) ?? (mark != null ? const Color(0xFFFFF3DC) : const Color(0xFFF7F4F2)),
                          borderRadius: BorderRadius.circular(u(8)),
                          border: Border.all(color: hc ?? (mark != null ? kOrange : const Color(0xFFDCD3CD)), width: hc != null || mark != null ? 2.2 : 1.4),
                        ),
                        child: Center(
                          child: mark != null
                              ? MT(mark, size: 22, color: const Color(0xFFC96A00), weight: FontWeight.w800, height: 1.1)
                              : Column(mainAxisSize: MainAxisSize.min, children: [
                                  if (p.showNumbers) MT('$z', size: 13, color: kGrey, weight: FontWeight.w700, height: 1.0),
                                  if (p.showNumbers) MT(_sym[z]!, size: 19, weight: FontWeight.w800, height: 1.1),
                                ]),
                        ),
                      );
                    }),
                  ),
              ]),
            ),
        ]),
      ),
      _caption(p.caption),
    ]);
  }
}

class _IconSceneView extends StatelessWidget {
  const _IconSceneView(this.sc);
  final IconSceneSpec sc;
  @override
  Widget build(BuildContext context) {
    final acc = accentOf(context);
    return Column(children: [
      Expanded(
        child: Row(children: [
          for (var i = 0; i < sc.tiles.length; i++) ...[
            if (i > 0) SizedBox(width: u(10)),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [acc.withValues(alpha: .14), acc.withValues(alpha: .04)]),
                  borderRadius: BorderRadius.circular(u(16)),
                ),
                padding: EdgeInsets.all(u(8)),
                child: LayoutBuilder(builder: (c, box) {
                  final d = (box.maxHeight * .5).clamp(0.0, box.maxWidth * .62);
                  return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(
                      width: d,
                      height: d,
                      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: acc.withValues(alpha: .35), width: u(3)), boxShadow: [BoxShadow(color: acc.withValues(alpha: .18), blurRadius: u(14), offset: Offset(0, u(4)))]),
                      child: Icon(sc.tiles[i].$1, size: d * .55, color: acc),
                    ),
                    SizedBox(height: u(12)),
                    MT(sc.tiles[i].$2, size: 20, weight: FontWeight.w800, align: TextAlign.center, height: 1.3),
                  ]);
                }),
              ),
            ),
          ],
        ]),
      ),
      _caption(sc.caption),
    ]);
  }
}

/// <보기> 상자: 문제에서는 진술만, 해설에서는 O/X 표시
class _BogiView extends StatelessWidget {
  const _BogiView(this.b);
  final BogiSpec b;
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: u(16), vertical: u(compact ? 1 : 2)),
          decoration: BoxDecoration(color: const Color(0xFFF3EFEF), borderRadius: BorderRadius.circular(u(8))),
          child: MT('< ${b.title} >', size: compact ? 15 : 17, color: kTableInk, weight: FontWeight.w800, height: 1.2),
        ),
      ),
      SizedBox(height: u(compact ? 2 : 6)),
      Column(mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < b.items.length; i++)
            Padding(
              padding: EdgeInsets.symmetric(vertical: MatLayout.bogiGap / 2),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              MT('${'ㄱㄴㄷㄹ'[i]}.', size: compact ? 17 : 19, color: kTableInk, weight: FontWeight.w800, height: 1.3),
              SizedBox(width: u(8)),
              Expanded(child: MT(b.items[i], size: compact ? 17 : 19, height: 1.3, color: b.truths == null ? kTableInk : (b.truths![i] ? const Color(0xFF136B43) : const Color(0xFFB3261E)))),
              if (b.truths != null) ...[
                SizedBox(width: u(6)),
                Container(
                  width: u(compact ? 24 : 28),
                  height: u(compact ? 24 : 28),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: b.truths![i] ? kGreen : kRed),
                  child: Icon(b.truths![i] ? Icons.circle_outlined : Icons.close_rounded, size: u(compact ? 16 : 18), color: Colors.white),
                ),
              ],
            ]),
            ),
        ]),
    ]);
  }
}

// ───────────────────────── 인터랙션 노드에서 쓰는 공용 조각 ─────────────────────────
Widget twoCol(Widget l, Widget r) => _twoCol(l, r);
Widget nodePill(String t, Color c, {bool filled = true, IconData? icon}) => _nodePill(t, c, filled: filled, icon: icon);
Widget miniPhase(String t, {required bool cur, required bool done, required Color accent}) => _miniPhase(t, cur: cur, done: done, accent: accent);
