// ════════════════════════════════════════════════════════════════════
//  중등 과학 공용 노드 화면 (UI 고정) — UnitSpec 만 받아서 그린다.
//   UnitRoadmapScreen   단원 지도 (개념학습 → 개념대화 → Step 1~3 → 인터랙션·심화)
//   ConceptStudyScreen  ① 개념학습 : 좌 WebP 고정 + 우 짧은 스텝 한 줄씩
//   ConceptDialogueScreen ② 개념대화 : 호롱이 질문 · 학생 선택 버튼 · 반응
//   StepNodeScreen      ③~⑤ Step : 자료 소통 → 변형 풀이(5지선다 · 해설)
//   InteractionScreen   ⑥ 인터랙션(깊이 탐사 · 분류) + 심화(고등 맛보기)
// ════════════════════════════════════════════════════════════════════
import 'dart:math' as dm;
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_tap.dart';
import '../common.dart';
import 'materials.dart';
import 'shell.dart';
import 'spec.dart';

const _marks = ['①', '②', '③', '④', '⑤'];

/// 보기 5개: 정답 + 실수 값(우선순위) + 간격 채우기 → 양수 · 중복 없음 · 오름차순
List<num> buildOptions(PracticeInstance inst) {
  final set = <num>[inst.correct];
  for (final d in inst.distractors) {
    if (d > 0 && !set.contains(d) && set.length < 5) set.add(d);
  }
  var k = 1;
  while (set.length < 5) {
    for (final v in [inst.correct + k * inst.fillStep, inst.correct - k * inst.fillStep]) {
      if (v > 0 && !set.contains(v) && set.length < 5) set.add(v);
    }
    k++;
  }
  set.sort();
  return set;
}

// ───────────────────────── 공용 조각 ─────────────────────────
Widget nodePill(String t, Color c, {bool filled = true, IconData? icon, Gradient? gradient}) => Container(
      padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(5)),
      decoration: BoxDecoration(color: gradient == null ? (filled ? c : c.withValues(alpha: .10)) : null, gradient: gradient, borderRadius: BorderRadius.circular(u(30)), border: gradient == null ? Border.all(color: c, width: 1.6) : null),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: u(20), color: filled || gradient != null ? Colors.white : c), SizedBox(width: u(6))],
        MT(t, size: 18, color: filled || gradient != null ? Colors.white : c, weight: FontWeight.w800, height: 1.2, maxLines: 1),
      ]),
    );

Widget miniPhase(String t, {required bool cur, required bool done, required Color accent}) {
  final c = done ? kGreen : (cur ? accent : kGrey);
  return Container(
    margin: EdgeInsets.symmetric(horizontal: u(2)),
    padding: EdgeInsets.symmetric(horizontal: u(11), vertical: u(5)),
    decoration: BoxDecoration(color: cur ? accent : (done ? const Color(0xFFE5F6EC) : const Color(0xFFF3EFEF)), borderRadius: BorderRadius.circular(u(30))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (done) ...[Icon(Icons.check_circle_rounded, size: u(17), color: kGreen), SizedBox(width: u(4))],
      MT(t, size: 16, color: cur ? Colors.white : c, weight: FontWeight.w800, height: 1.2, maxLines: 1),
    ]),
  );
}

Widget phaseRow(List<String> names, int cur, Color accent) => Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < names.length; i++) ...[
        if (i > 0) Icon(Icons.chevron_right_rounded, size: u(18), color: kGrey),
        miniPhase(names[i], cur: i == cur, done: i < cur, accent: accent),
      ],
    ]);

/// 띠: [알약] 제목 …… [오른쪽 진행] — 오른쪽은 자리가 모자라면 줄여서 맞춘다
Widget strip(Widget pill, String title, Widget? trailing) => Row(children: [
      pill,
      SizedBox(width: u(12)),
      Expanded(child: MT(title, size: 20, weight: FontWeight.w800, height: 1.2, maxLines: 1)),
      if (trailing != null) ...[SizedBox(width: u(8)), Flexible(child: Align(alignment: Alignment.centerRight, child: FittedBox(fit: BoxFit.scaleDown, child: trailing)))],
    ]);

Widget twoCol(Widget l, Widget r) => Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(flex: 11, child: l),
      SizedBox(width: u(16)),
      Expanded(flex: 10, child: r),
    ]);

/// 오른쪽 칸 = 스크롤 내용(▼ 안내) + 아래 고정 버튼 줄
Widget rightPane(List<Widget> children, List<Widget> buttons) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: ScrollPane(gap: u(compact ? 6 : 10), children: children)),
      if (buttons.isNotEmpty) ...[
        SizedBox(height: u(8)),
        Row(children: [
          for (var i = 0; i < buttons.length; i++) ...[if (i > 0) SizedBox(width: u(8)), buttons[i]],
        ]),
      ],
    ]);

/// 아래 고정 버튼 (한 줄 · 넘치면 글자를 줄여 맞춤)
class NavBtn extends StatelessWidget {
  const NavBtn(this.label, {super.key, this.primary = false, this.muted = false, this.icon, this.onTap, this.flex = 1});
  final String label;
  final bool primary, muted;
  final IconData? icon;
  final VoidCallback? onTap;
  final int flex;
  @override
  Widget build(BuildContext context) {
    final acc = accentOf(context);
    final bg = primary ? acc : (muted ? const Color(0xFFF1EFF0) : Colors.white);
    final fg = primary ? Colors.white : (muted ? kGrey : kInk);
    return Expanded(
      flex: flex,
      child: GestureDetector(
        onTap: muted ? null : onTap,
        child: Container(
          height: u(56),
          padding: EdgeInsets.symmetric(horizontal: u(14)),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(u(16)), border: Border.all(color: primary ? acc : (muted ? const Color(0xFFE0DDE0) : kPinkLine), width: 2)),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: u(22), color: fg), SizedBox(width: u(6))],
              MT(label, size: 19, color: fg, weight: FontWeight.w800, height: 1.2),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 고르기 버튼 (개념대화 · 자료 소통)
class ChoiceBtn extends StatelessWidget {
  const ChoiceBtn(this.label, {super.key, required this.state, this.onTap, this.mark});
  final String label;
  final OptState state;
  final VoidCallback? onTap;
  final String? mark;
  @override
  Widget build(BuildContext context) {
    final icon = switch (state) {
      OptState.correct => Icons.check_circle_rounded,
      OptState.wrong => Icons.close_rounded,
      _ => null,
    };
    return GestureDetector(onTap: onTap, child: OptBtn(mark == null ? label : '$mark  $label', state: state, icon: icon, size: 19));
  }
}

class LeftImage extends StatelessWidget {
  const LeftImage(this.img, {super.key});
  final StudyImage img;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: CardBox(
            pad: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(u(18)),
              child: Image.asset(img.asset, fit: BoxFit.cover, key: ValueKey(img.asset)),
            ),
          ),
        ),
        SizedBox(height: u(8)),
        Container(
          padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(6)),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(u(14)), border: Border.all(color: const Color(0xFFEBDDD6), width: 1.5)),
          child: Row(children: [
            Icon(Icons.photo_rounded, size: u(20), color: kGrey),
            SizedBox(width: u(8)),
            Expanded(child: MT(img.caption, size: 16, color: kGrey, weight: FontWeight.w700, height: 1.2, maxLines: 1)),
          ]),
        ),
      ]);
}

Widget numberedCard(int n, String text, Color c, {bool fresh = false}) => Container(
      padding: EdgeInsets.fromLTRB(u(12), u(10), u(14), u(10)),
      decoration: BoxDecoration(
        color: fresh ? c.withValues(alpha: .08) : Colors.white,
        borderRadius: BorderRadius.circular(u(16)),
        border: Border.all(color: fresh ? c : const Color(0xFFEBDDD6), width: fresh ? 2.2 : 1.6),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: u(30),
          height: u(30),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          child: MT('$n', size: 16, color: Colors.white, weight: FontWeight.w800, height: 1.0),
        ),
        SizedBox(width: u(10)),
        Expanded(child: MT(text, size: 19, height: 1.45)),
      ]),
    );

Widget bubble(String s, {double size = 20}) => HoroBubble(children: [MT(s, size: size, height: 1.45)]);

// ───────────────────────── 단원 지도 ─────────────────────────
class _Node {
  const _Node(this.no, this.label, this.title, this.kind, this.icon, this.hint, this.color, {this.phases, this.session});
  final String no, label, title, kind, hint;
  final String? session;
  final IconData icon;
  final Color color;
  final List<String>? phases;
}

List<_Node> _nodesOf(UnitSpec u) {
  final c = u.accent;
  final deepC = Color.lerp(c, kPurple, .55)!;
  final ms = u.mathStyle;
  if (ms != null) {
    return [
      for (var i = 0; i < ms.nodes.length; i++)
        _Node(
          '${i + 1}',
          ms.nodes[i].label,
          ms.nodes[i].title,
          ms.nodes[i].sub,
          ms.nodes[i].icon,
          ms.nodes[i].hint,
          ms.nodes[i].kind == MathNodeKind.play ? deepC : c,
          session: ms.nodes[i].session,
        ),
    ];
  }
  return [
    _Node('1', '개념학습', '호롱이 설명', '${u.study.length}화면 · 일상 예시부터', Icons.menu_book_rounded, '일상 예시에서 시작해 핵심 용어와 원리를 한 줄씩 차근차근 넘겨요.', c, phases: const ['일상 예시', '핵심 용어', '원리']),
    _Node('2', '개념대화', '묻고 답하기', '${u.dialogue.length}문답 · 고르기', Icons.forum_rounded, '방금 익힌 용어·원리를 호롱이 질문에 버튼으로 답하며 확인해요.', c),
    for (var i = 0; i < u.steps.length; i++)
      _Node('${i + 3}', 'Step ${i + 1}', u.steps[i].title, u.steps[i].kind, u.steps[i].icon, u.steps[i].hint, c, phases: const ['① 자료 소통', '② 변형 풀이']),
    _Node('${u.steps.length + 3}', '인터랙션 · 심화', u.deepTitle, '조작 놀이 + ${u.area.deepSubject} 맛보기', Icons.sports_esports_rounded, '직접 움직여 보는 탐사 놀이 후, 고등 ${u.area.deepSubject}을 살짝 맛봐요.', deepC),
  ];
}

Widget? _stripTail(Widget? a, Widget? b) {
  if (a == null) return b;
  if (b == null) return a;
  return Row(mainAxisSize: MainAxisSize.min, children: [a, SizedBox(width: u(8)), b]);
}

class UnitRoadmapScreen extends StatelessWidget {
  const UnitRoadmapScreen({super.key, required this.unit, this.done = 0, this.showSettings = false, this.openAll = false, this.reviewFigure});
  final UnitSpec unit;
  final int done; // 마친 노드 수 → done 번째가 지금 노드
  final StudyImage? reviewFigure;
  final bool showSettings;

  /// 학습 자유이용권으로 연 단원: 순서와 상관없이 모든 노드를 열 수 있다(2026-12-05).
  final bool openAll;

  @override
  Widget build(BuildContext context) {
    final nodes = _nodesOf(unit);
    final n = nodes.length;
    final sel = done.clamp(0, n - 1);
    final cur = nodes[sel];
    return NodeShell(
      accent: unit.accent,
      badge: unit.badge,
      title: unit.title, // 단원명만(「· 과학 3」 뺌, t3242u)
      step: done,
      total: n,
      showSettings: showSettings,
      strip: strip(
        nodePill('단원 지도', kBlue, icon: Icons.map_rounded),
        unit.mathStyle?.route ?? '개념학습 → 개념대화 → Step 1~3 → 인터랙션·심화, 한 칸씩 내 속도로',
        // 학습지(Word · PDF) — 앱이 UnitFlow.onWorksheet 를 넣을 때만 (2026-12-04)
        _stripTail(
          // 단원에 들어가기 전 O/X(연관 개념) 다시 보기 — 단원 데이터에 있을 때만 (2026-12-05)
          switch (UnitFlowScope.maybeOf(context)?.onPrereq) {
            final pr? => GestureDetector(key: const ValueKey('msciPrereqChip'), onTap: pr, child: nodePill('연관 개념 확인', kBlue, filled: false, icon: Icons.fact_check_outlined)),
            null => null,
          },
          switch (UnitFlowScope.maybeOf(context)?.onWorksheet) {
            final ws? => GestureDetector(key: const ValueKey('msciWorksheet'), onTap: ws, child: nodePill('학습지', kGreen, filled: false, icon: Icons.description_outlined)),
            null => null,
          },
        ),
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (reviewFigure case final figure?)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const ValueKey('msciReviewFigure'),
              icon: const Icon(Icons.image_outlined, size: 18),
              label: const Text('인포그래픽으로 복습'),
              style: TextButton.styleFrom(
                foregroundColor: unit.accent,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _ReviewFigurePage(figure: figure),
                ),
              ),
            ),
          ),
        if (!compact) ...[
          HoroBubble(children: [
            MT(done == 0 ? (unit.mathStyle == null ? '새 단원 **「${unit.title}」**이에요! 먼저 **개념학습**에서 일상 예시부터 같이 살펴볼까요?' : '새 단원 **「${unit.title}」**이에요! **${cur.session ?? ''} ${cur.label}**부터, 부엌에서 시작해 볼까요?') : '**${nodes.take(done).map((e) => e.label).join(' · ')}**까지 마쳤어요! 다음은 **${cur.label}** — ${cur.hint}', size: 20, maxLines: 2, height: 1.4),
          ]),
          SizedBox(height: u(8)),
        ],
        // 노드 행: 한 화면에 약 5~6칸만 두고 가로로 밀어 봐요. 들어오면 지금 노드가 보이게 자동 스크롤(t3241u · 2026-12-05).
        Expanded(
          child: _RoadRow(
            n: n,
            done: done,
            sel: sel,
            node: (i, d) => GestureDetector(
              key: ValueKey('roadNode$i'),
              behavior: HitTestBehavior.opaque,
              // 마친 노드 · 지금 노드만 열 수 있어요(이용권 단원은 모든 노드)
              onTap: (openAll || i <= done) && UnitFlowScope.maybeOf(context)?.onOpen != null ? () => UnitFlowScope.maybeOf(context)!.onOpen!(i) : null,
              child: _nodeView(nodes[i], i < done ? 0 : (i == done ? 1 : (openAll ? 3 : 2)), d),
            ),
          ),
        ),
        SizedBox(height: u(6)),
        _detail(context, cur, sel),
      ]),
    );
  }

  Widget _nodeView(_Node nd, int status, double d) {
    final base = nd.color;
    final fill = status == 2 ? const Color(0xFFEDE9EA) : (status == 0 ? Colors.white : base);
    final border = status == 2 ? const Color(0xFFD5CFD2) : (status == 0 ? kGreen : base);
    final iconC = status == 2 ? kGrey : (status == 0 ? base : Colors.white);
    return Padding(
      padding: EdgeInsets.only(top: u(10)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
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
            left: -u(4),
            top: -u(4),
            child: Container(
              width: u(28),
              height: u(28),
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: status == 2 ? const Color(0xFFB9B3B7) : base, border: Border.all(color: Colors.white, width: 2)),
              child: MT(nd.no, size: 14, color: Colors.white, weight: FontWeight.w800, height: 1.0),
            ),
          ),
          Positioned(
            right: -u(4),
            bottom: -u(2),
            child: Container(
              width: u(28),
              height: u(28),
              decoration: BoxDecoration(shape: BoxShape.circle, color: status == 0 ? kGreen : (status == 1 || status == 3 ? Colors.white : const Color(0xFFB9B3B7)), border: Border.all(color: Colors.white, width: 2)),
              child: Icon(status == 0 ? Icons.check_rounded : (status == 1 || status == 3 ? Icons.play_arrow_rounded : Icons.lock_rounded), size: u(18), color: status == 1 || status == 3 ? base : Colors.white),
            ),
          ),
        ]),
        SizedBox(height: u(8)),
        if (nd.session != null) MT(nd.session!, size: 14, color: status == 2 ? kGrey : nd.color, weight: FontWeight.w800, height: 1.2, align: TextAlign.center, maxLines: 1),
        MT(nd.label, size: 22, color: status == 2 ? kGrey : kInk, weight: FontWeight.w800, height: 1.2, align: TextAlign.center),
        SizedBox(height: u(3)),
        Padding(padding: EdgeInsets.symmetric(horizontal: u(4)), child: MT(nd.title, size: 17, color: status == 2 ? kGrey : kInk, weight: FontWeight.w600, height: 1.25, align: TextAlign.center, maxLines: 2)),
        // 유형 설명 칩(「6쪽 · 직접 해 보기 2」 등)은 지도 밀도를 낮추려고 뺐어요(t3241u). 설명은 아래 상세 카드의 hint 로 충분해요.
      ]),
    );
  }

  Widget _detail(BuildContext context, _Node nd, int index) => CardBox(
        pad: compact ? 8 : 14,
        line: nd.color.withValues(alpha: .5),
        color: nd.color.withValues(alpha: .05),
        child: Row(children: [
          Container(
            width: u(56),
            height: u(56),
            decoration: BoxDecoration(color: nd.color, shape: BoxShape.circle),
            child: Icon(nd.icon, size: u(30), color: Colors.white),
          ),
          SizedBox(width: u(14)),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              MT('${nd.no}. ${nd.session == null ? '' : '${nd.session} '}${nd.label} · ${nd.title}', size: 21, weight: FontWeight.w800, height: 1.25, maxLines: 1),
              if (!compact) ...[
                SizedBox(height: u(3)),
                MT(nd.hint, size: 17, color: kGrey, weight: FontWeight.w600, height: 1.3, maxLines: 2),
                if (nd.phases != null) ...[SizedBox(height: u(6)), FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: phaseRow(nd.phases!, -1, nd.color))],
              ],
            ]),
          ),
          SizedBox(width: u(12)),
          SizedBox(width: u(compact ? 170 : 230), child: Row(children: [NavBtn(done > index ? '${nd.label} 다시 보기  ›' : '${nd.label} 시작  ›', primary: true, onTap: UnitFlowScope.maybeOf(context)?.onOpen == null ? null : () => UnitFlowScope.maybeOf(context)!.onOpen!(index))])),
        ]),
      );
}

class _ReviewFigurePage extends StatelessWidget {
  const _ReviewFigurePage({required this.figure});

  final StudyImage figure;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(title: const Text('인포그래픽으로 복습')),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              maxScale: 4,
              child: SizedBox.expand(
                child: Image.asset(
                  figure.asset,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) =>
                    const Center(child: Text('이미지를 불러오지 못했어요.')),
                ),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .25,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Text(figure.caption, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    ),
  );
}

/// 가로로 미는 노드 행. 칸 너비 = max(화면 ÷ 노드 수, 화면 ÷ 5.5) → 넓은 화면에서도 5~6칸만 보여요.
/// 오른쪽(왼쪽)에 더 있으면 가장자리 페이드 + 화살표로 알려 주고, 화살표를 누르면 한 화면씩 넘어가요.
class _RoadRow extends StatefulWidget {
  const _RoadRow({required this.n, required this.done, required this.sel, required this.node});
  final int n, done, sel;
  final Widget Function(int i, double d) node;
  @override
  State<_RoadRow> createState() => _RoadRowState();
}

class _RoadRowState extends State<_RoadRow> {
  final _ctl = ScrollController();
  double _slot = 0, _view = 0;
  bool _placed = false;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _place() {
    if (_placed || !_ctl.hasClients) return;
    _placed = true;
    final target = (widget.sel * _slot - (_view - _slot) / 2).clamp(0.0, _ctl.position.maxScrollExtent);
    _ctl.jumpTo(target);
  }

  void _page(int dir) {
    if (!_ctl.hasClients) return;
    final to = (_ctl.offset + dir * (_view - _slot)).clamp(0.0, _ctl.position.maxScrollExtent);
    _ctl.animateTo(to, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  Widget _edge(bool right) => Positioned(
        top: 0,
        bottom: 0,
        left: right ? null : 0,
        right: right ? 0 : null,
        width: u(64),
        child: GestureDetector(
          key: ValueKey(right ? 'roadMoreRight' : 'roadMoreLeft'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _page(right ? 1 : -1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: right ? Alignment.centerLeft : Alignment.centerRight,
                end: right ? Alignment.centerRight : Alignment.centerLeft,
                colors: [kBg.withValues(alpha: 0), kBg.withValues(alpha: .96)],
              ),
            ),
            child: Align(
              alignment: right ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: u(36),
                height: u(36),
                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: const Color(0xFFD5CFD2), width: 1.5)),
                child: Icon(right ? Icons.chevron_right_rounded : Icons.chevron_left_rounded, size: u(26), color: kGrey),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (c, box) {
        final n = widget.n;
        _view = box.maxWidth;
        _slot = dm.max(box.maxWidth / n, box.maxWidth / 5.5);
        final w = _slot;
        final d = u(compact ? 64 : 108);
        final wave = u(compact ? 16 : 40);
        final contentH = dm.min(box.maxHeight, d + u(compact ? 96 : 170) + wave);
        final off = (box.maxHeight - contentH) / 2;
        if (!_placed) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _place() : null);
        final row = SizedBox(
          width: w * n,
          height: box.maxHeight,
          child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _RoadPainter(n, off + d / 2 + u(10), wave, widget.done))),
            for (var i = 0; i < n; i++)
              Positioned(
                left: w * i,
                width: w,
                top: off + (i.isOdd ? wave : 0),
                height: contentH - wave,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: SizedBox(width: w, child: widget.node(i, d)),
                ),
              ),
          ]),
        );
        return Stack(children: [
          SingleChildScrollView(key: const ValueKey('roadScroll'), controller: _ctl, scrollDirection: Axis.horizontal, child: row),
          ListenableBuilder(
            listenable: _ctl,
            builder: (c, _) {
              final has = _ctl.hasClients && _ctl.position.hasContentDimensions;
              final more = has ? _ctl.offset < _ctl.position.maxScrollExtent - 2 : w * n > box.maxWidth + 2;
              final less = has && _ctl.offset > 2;
              return Stack(children: [if (less) _edge(false), if (more) _edge(true)]);
            },
          ),
        ]);
      });
}

class _RoadPainter extends CustomPainter {
  _RoadPainter(this.n, this.y, this.wave, this.done);
  final int n;
  final double y, wave;
  final int done;
  @override
  void paint(Canvas c, Size s) {
    final w = s.width / n;
    Offset pt(int i) => Offset(w * (i + .5), y + (i.isOdd ? wave : 0));
    for (var i = 0; i < n - 1; i++) {
      final a = pt(i), b = pt(i + 1);
      final p = Paint()
        ..color = i < done ? kGreen : const Color(0xFFCFC8CC)
        ..strokeWidth = u(6)
        ..strokeCap = StrokeCap.round;
      if (i < done) {
        c.drawLine(a, b, p);
      } else {
        final len = (b - a).distance;
        final dir = (b - a) / len;
        for (var t = 0.0; t < len; t += u(22)) {
          c.drawLine(a + dir * t, a + dir * dm.min(t + u(12), len), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}

// ───────────────────────── ① 개념학습 ─────────────────────────
class ConceptStudyScreen extends StatefulWidget {
  const ConceptStudyScreen({super.key, required this.unit, this.index = 0, this.revealed = 1, this.showSettings = false});
  final UnitSpec unit;
  final int index;
  final int revealed; // 처음 보이는 스텝 수
  final bool showSettings;
  @override
  State<ConceptStudyScreen> createState() => _ConceptStudyState();
}

class _ConceptStudyState extends State<ConceptStudyScreen> {
  late int idx = widget.index;
  late int shown = widget.revealed;

  @override
  Widget build(BuildContext context) {
    final u0 = widget.unit;
    final s = u0.study[idx];
    final acc = u0.accent;
    final all = shown >= s.steps.length;
    final last = idx == u0.study.length - 1;
    return NodeShell(
      accent: acc,
      badge: u0.badge,
      title: u0.title,
      step: idx + 1,
      total: u0.study.length,
      showSettings: widget.showSettings,
      strip: strip(nodePill('① 개념학습', acc, icon: Icons.menu_book_rounded), s.headline.replaceAll('**', ''), phaseRow([for (final t in StudyTag.values) t.label], s.tag.index, acc)),
      body: twoCol(
        LeftImage(s.image),
        rightPane([
          Row(children: [
            Chip2(s.tag.label, color: acc, filled: true, icon: s.tag.icon),
            SizedBox(width: u(8)),
            Flexible(child: MT('개념학습 ${idx + 1} / ${u0.study.length} · 스텝 ${dm.min(shown, s.steps.length)} / ${s.steps.length}', size: 15, color: kGrey, weight: FontWeight.w700, maxLines: 1)),
          ]),
          bubble(s.headline),
          for (var i = 0; i < dm.min(shown, s.steps.length); i++) numberedCard(i + 1, s.steps[i], acc, fresh: i == shown - 1),
          if (all && s.terms.isNotEmpty)
            Wrap(spacing: u(8), runSpacing: u(6), children: [
              MT('핵심 용어', size: 16, color: kGrey, weight: FontWeight.w800),
              for (final t in s.terms) Chip2(t, color: kBlue, size: 16),
            ]),
        ], [
          NavBtn('이전', icon: Icons.chevron_left_rounded, muted: idx == 0 && shown <= 1, onTap: () => setState(() {
                if (shown > 1) {
                  shown--;
                } else if (idx > 0) {
                  idx--;
                  shown = u0.study[idx].steps.length;
                }
              })),
          NavBtn(!all ? '다음 줄 보기  ▼' : (last ? '개념대화로  ›' : '다음 화면  ›'), primary: true, flex: 2, onTap: () {
            if (all && last) {
              UnitFlowScope.maybeOf(context)?.onComplete();
              return;
            }
            setState(() {
                if (!all) {
                  shown++;
                } else if (!last) {
                  idx++;
                  shown = 1;
                }
              });
          }),
        ]),
      ),
    );
  }
}

// ───────────────────────── ② 개념대화 ─────────────────────────
class ConceptDialogueScreen extends StatefulWidget {
  const ConceptDialogueScreen({super.key, required this.unit, this.index = 0, this.picked, this.showSettings = false});
  final UnitSpec unit;
  final int index;
  final int? picked;
  final bool showSettings;
  @override
  State<ConceptDialogueScreen> createState() => _DialogueState();
}

class _DialogueState extends State<ConceptDialogueScreen> {
  late int idx = widget.index;
  late final Set<int> tried = {if (widget.picked != null) widget.picked!};
  late int? last = widget.picked;

  @override
  Widget build(BuildContext context) {
    final u0 = widget.unit;
    final t = u0.dialogue[idx];
    final acc = u0.accent;
    final solved = tried.contains(t.correct);
    return NodeShell(
      accent: acc,
      badge: u0.badge,
      title: u0.title,
      step: idx + 1,
      total: u0.dialogue.length,
      showSettings: widget.showSettings,
      strip: strip(nodePill('② 개념대화', acc, icon: Icons.forum_rounded), '개념학습에서 익힌 용어·원리를 호롱이와 확인해요', MT('질문 ${idx + 1} / ${u0.dialogue.length}', size: 17, color: kGrey, weight: FontWeight.w800)),
      body: twoCol(
        LeftImage(t.image),
        rightPane([
          bubble(t.ask),
          for (var i = 0; i < t.choices.length; i++)
            ChoiceBtn(t.choices[i],
                state: tried.contains(i) ? (i == t.correct ? OptState.correct : OptState.wrong) : (solved ? OptState.muted : OptState.normal),
                onTap: solved || tried.contains(i) ? null : () => setState(() => tried.add(last = i))),
          if (last != null) ...[
            MyAnswer(t.choices[last!]),
            HoroBubble(children: [
              Row(children: [
                Icon(last == t.correct ? Icons.celebration_rounded : Icons.tips_and_updates_rounded, size: u(22), color: last == t.correct ? kGreen : kOrange),
                SizedBox(width: u(6)),
                MT(last == t.correct ? '맞았어요!' : '아쉬워요, 힌트!', size: 18, color: last == t.correct ? kGreen : const Color(0xFFC96A00), weight: FontWeight.w800),
              ]),
              SizedBox(height: u(4)),
              MT(t.reactionFor(last!), size: 19, height: 1.45),
            ]),
          ],
        ], [
          solved
              ? NavBtn(idx < u0.dialogue.length - 1 ? '다음 질문  ›' : 'Step 1 자료로  ›', primary: true, onTap: () {
                  if (idx >= u0.dialogue.length - 1) {
                    UnitFlowScope.maybeOf(context)?.onComplete();
                    return;
                  }
                  setState(() {
                    idx++;
                    tried.clear();
                    last = null;
                  });
                })
              : const NavBtn('답을 골라 보세요', muted: true),
        ]),
      ),
    );
  }
}

// ───────────────────────── ③~⑤ Step ─────────────────────────
enum StepPhase { talk, question, solution }

class StepNodeScreen extends StatefulWidget {
  const StepNodeScreen({super.key, required this.unit, required this.stepIndex, this.phase = StepPhase.talk, this.talkIndex = 0, this.talkPicked, this.params, this.picked, this.showSettings = false});
  final UnitSpec unit;
  final int stepIndex;
  final StepPhase phase;
  final int talkIndex;
  final int? talkPicked;
  final Map<String, int>? params;
  final int? picked; // 변형 풀이에서 고른 보기 번호(0~4)
  final bool showSettings;
  @override
  State<StepNodeScreen> createState() => _StepState();
}

class _StepState extends State<StepNodeScreen> with ElemTwoTapState<StepNodeScreen> {
  @override
  void initState() {
    super.initState();
    initTwoTap();
  }

  late StepPhase phase = widget.phase;
  late int talk = widget.talkIndex;
  late final Set<int> tried = {if (widget.talkPicked != null) widget.talkPicked!};
  late int? lastTalk = widget.talkPicked;
  late final List<Map<String, int>> pool = widget.unit.steps[widget.stepIndex].rule.all();
  late int vi = dm.max(0, pool.indexWhere((p) => _same(p, widget.params ?? widget.unit.steps[widget.stepIndex].rule.defaults)));
  late int? picked = widget.picked;

  static bool _same(Map<String, int> a, Map<String, int> b) => a.length == b.length && a.keys.every((k) => a[k] == b[k]);

  @override
  Widget build(BuildContext context) {
    final u0 = widget.unit;
    final st = u0.steps[widget.stepIndex];
    final acc = u0.accent;
    final inTalk = phase == StepPhase.talk;
    final inst = st.rule.build(pool[vi]);
    final opts = buildOptions(inst);
    final ci = opts.indexOf(inst.correct);
    final mats = switch (phase) {
      StepPhase.talk => st.talks[talk].materials,
      StepPhase.question => inst.questionMaterials,
      StepPhase.solution => inst.solutionMaterials,
    };
    final left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < mats.length; i++) ...[if (i > 0) SizedBox(height: u(8)), Expanded(child: MaterialCard(mats[i]))],
      if (!inTalk) ...[
        SizedBox(height: u(8)),
        Container(
          padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(7)),
          decoration: BoxDecoration(color: const Color(0xFFFFF3DC), borderRadius: BorderRadius.circular(u(14)), border: Border.all(color: kOrange.withValues(alpha: .6), width: 2)),
          child: Row(children: [
            Icon(Icons.autorenew_rounded, size: u(22), color: const Color(0xFFC96A00)),
            SizedBox(width: u(8)),
            Expanded(child: MT('${st.rule.typeLabel} · 수치 변형 ${vi + 1} / ${pool.length}', size: 16, color: const Color(0xFF8A4A00), weight: FontWeight.w800, height: 1.2, maxLines: 1)),
          ]),
        ),
      ],
    ]);
    late final List<Widget> right, buttons;
    switch (phase) {
      case StepPhase.talk:
        final t = st.talks[talk];
        final solved = tried.contains(t.correct);
        right = [
          Row(children: [Chip2('자료 소통 ${talk + 1} / ${st.talks.length}', color: kBlue, filled: true, icon: Icons.insights_rounded), SizedBox(width: u(8)), Flexible(child: MT(st.kind, size: 15, color: kGrey, weight: FontWeight.w700, maxLines: 1))]),
          // 설명 우선 → 보완 질문: lead가 있으면 원리 설명을 먼저, 질문은 그 아래 한 줄로
          if (t.lead != null)
            HoroBubble(children: [
              MT(t.lead!, size: 18, height: 1.45),
              SizedBox(height: u(8)),
              Container(
                key: const ValueKey('talkAsk'),
                padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(8)),
                decoration: BoxDecoration(color: kBlue.withValues(alpha: .07), borderRadius: BorderRadius.circular(u(12)), border: Border.all(color: kBlue.withValues(alpha: .35), width: 1.4)),
                child: MT('**질문** · ${t.ask}', size: 19, height: 1.4),
              ),
            ])
          else
            bubble(t.ask),
          for (var i = 0; i < t.choices.length; i++)
            ChoiceBtn(t.choices[i],
                mark: _marks[i],
                state: tried.contains(i) ? (i == t.correct ? OptState.correct : OptState.wrong) : (solved ? OptState.muted : (tapArmed == i ? OptState.selected : OptState.normal)),
                onTap: solved || tried.contains(i)
                    ? null
                    : () {
                        // 보기 두 번 터치로 확정(t3258u): 첫 터치는 강조, 같은 보기를 다시 터치하면 채점.
                        if (!twoTap(i, 'talk$talk-$vi')) return;
                        setState(() => tried.add(lastTalk = i));
                      }),
          if (tapHintOn && tapArmed != null && !solved) const Align(alignment: Alignment.centerLeft, child: ElemTwoTapHint()),
          if (lastTalk != null) ...[
            MyAnswer(t.choices[lastTalk!]),
            bubble(lastTalk == t.correct ? t.explain : (t.hints[lastTalk] ?? '자료의 축과 단위를 먼저 읽어 볼까요? 다시 골라 봐요.'), size: 19),
            if (lastTalk == t.correct && t.keyPoint != null) CardBox(pad: 12, color: kGreen.withValues(alpha: .08), line: kGreen.withValues(alpha: .5), child: MT('**기억!** ${t.keyPoint}', size: 18, color: const Color(0xFF136B43), height: 1.4)),
          ],
        ];
        buttons = [
          solved
              ? NavBtn(talk < st.talks.length - 1 ? '다음 자료 질문  ›' : '② 변형 풀이 시작  ›', primary: true, onTap: () => setState(() {
                    if (talk < st.talks.length - 1) {
                      talk++;
                      tried.clear();
                      lastTalk = null;
                    } else {
                      phase = StepPhase.question;
                    }
                  }))
              : const NavBtn('답을 골라 보세요', muted: true),
        ];
      case StepPhase.question:
        right = [
          Row(children: [Chip2('② 변형 풀이', color: acc, filled: true, icon: Icons.edit_note_rounded), SizedBox(width: u(8)), Flexible(child: MT('5지선다 · 하나를 고르세요', size: 15, color: kGrey, weight: FontWeight.w700, maxLines: 1))]),
          CardBox(color: const Color(0xFFFFFDFB), child: MT(inst.stem, size: 20, height: 1.5)),
          for (var i = 0; i < 5; i++)
            GestureDetector(
              onTap: () {
                // 보기 두 번 터치로 확정(t3258u): 강조된 보기를 다시 터치하면 채점(풀이)으로 간다.
                if (picked == i) {
                  setState(() {
                    twoTapClear();
                    phase = StepPhase.solution;
                  });
                  return;
                }
                twoTap(i, 'q${widget.stepIndex}-$vi');
                setState(() => picked = i);
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: u(16), vertical: u(compact ? 6 : 9)),
                decoration: BoxDecoration(color: picked == i ? const Color(0xFFE6EEFF) : Colors.white, borderRadius: BorderRadius.circular(u(14)), border: Border.all(color: picked == i ? kBlue : kPinkLine, width: 2)),
                child: Row(children: [
                  MT(_marks[i], size: 20, color: picked == i ? kBlue : kGrey, weight: FontWeight.w800, height: 1.2),
                  SizedBox(width: u(14)),
                  Expanded(child: MT('${fmtNum(opts[i])} ${inst.unit}', size: 20, weight: FontWeight.w700, height: 1.2, color: picked == i ? const Color(0xFF1E4FA8) : kInk)),
                ]),
              ),
            ),
          if (tapHintOn && tapArmed != null) const Align(alignment: Alignment.centerLeft, child: ElemTwoTapHint()),
        ];
        buttons = [
          NavBtn('연습장', icon: Icons.edit_rounded, onTap: () => SettingsScope.of(context).setPen(true)),
        ];
      case StepPhase.solution:
        final ok = picked == ci;
        right = [
          ElemTwoTapPop(active: true, child: Wrap(spacing: u(8), runSpacing: u(6), children: [
            Chip2('정답 ${_marks[ci]} ${fmtNum(inst.correct)} ${inst.unit}', color: kGreen, filled: true, icon: Icons.check_circle_rounded),
            if (picked != null && !ok) Chip2('내 답 ${_marks[picked!]} ${fmtNum(opts[picked!])} ${inst.unit}', color: kRed, icon: Icons.close_rounded),
            const Chip2('해설', color: kBlue),
          ])),
          bubble(ok ? '정확해요! 풀이 순서를 한 번 더 짚어 볼게요.' : '괜찮아요, 어디서 갈렸는지 순서대로 볼까요?', size: 19),
          for (var i = 0; i < inst.solution.length; i++) numberedCard(i + 1, inst.solution[i].text, acc, fresh: i == inst.solution.length - 1),
          CardBox(pad: 12, color: kOrange.withValues(alpha: .08), line: kOrange.withValues(alpha: .5), child: MT('**실수 주의** · ${inst.trap}', size: 18, height: 1.45, color: const Color(0xFF8A4A00))),
        ];
        final flow = UnitFlowScope.maybeOf(context);
        void nextVariant() => setState(() {
              vi = (vi + 1) % pool.length;
              picked = null;
              phase = StepPhase.question;
            });
        buttons = flow != null && ok
            ? [
                // 앱 흐름: 맞힌 뒤에는 다음 변형을 더 풀거나 단원 지도로 돌아가 다음 노드로
                NavBtn('다음 변형 문제', icon: Icons.autorenew_rounded, onTap: nextVariant),
                NavBtn('다음 단계로  ›', primary: true, flex: 2, onTap: flow.onComplete),
              ]
            : [
                NavBtn('다시 풀기', icon: Icons.replay_rounded, onTap: () => setState(() {
                      phase = StepPhase.question;
                      picked = null;
                    })),
                NavBtn('다음 변형 문제  ›', primary: true, flex: 2, onTap: nextVariant),
              ];
    }
    return NodeShell(
      accent: acc,
      badge: u0.badge,
      title: u0.title,
      step: inTalk ? talk + 1 : vi + 1,
      total: inTalk ? st.talks.length : pool.length,
      showSettings: widget.showSettings,
      strip: strip(nodePill('Step ${widget.stepIndex + 1}', acc, icon: st.icon), st.title, phaseRow(const ['① 자료 소통', '② 변형 풀이'], inTalk ? 0 : 1, acc)),
      body: twoCol(left, rightPane(right, buttons)),
    );
  }
}

// ───────────────────────── ⑥ 인터랙션 · 심화 ─────────────────────────
class InteractionScreen extends StatefulWidget {
  const InteractionScreen({super.key, required this.unit, this.page = 0, this.depth = 0, this.placed = const {}, this.selected, this.deepPicked, this.labValue, this.showSettings = false});
  final UnitSpec unit;
  final int page; // 0..interactions-1 = 인터랙션, 그 뒤 = 심화 화면
  final int depth; // 깊이 탐사 시작 깊이
  final Map<int, int> placed; // 분류: 카드 → 바구니
  final int? selected;
  final int? deepPicked;
  final double? labValue; // 실험 조작 시작값 (null = 최솟값)
  final bool showSettings;
  @override
  State<InteractionScreen> createState() => _InteractionState();
}

class _InteractionState extends State<InteractionScreen> {
  late int page = widget.page;
  late int depth = widget.depth;
  late int reached = widget.depth;
  late final Map<int, int> placed = {...widget.placed};
  late int? sel = widget.selected;
  String? sortMsg;
  late int? deepPick = widget.deepPicked;
  double? labX;
  final Set<String> seenZones = {};

  int get pages => widget.unit.interactions.length + widget.unit.deep.length;

  @override
  Widget build(BuildContext context) {
    final u0 = widget.unit;
    final acc = u0.accent;
    final deepC = Color.lerp(acc, kPurple, .55)!;
    final isDeep = page >= u0.interactions.length;
    final names = [for (final it in u0.interactions) it.title, '심화'];
    final (left, right, buttons) = isDeep ? _deep(u0.deep[page - u0.interactions.length], deepC) : _interaction(u0.interactions[page], acc);
    return NodeShell(
      accent: acc,
      badge: u0.badge,
      title: u0.title,
      step: page + 1,
      total: pages,
      showSettings: widget.showSettings,
      strip: strip(
        nodePill(isDeep ? '심화 · 고등 ${u0.area.deepSubject} 맛보기' : '⑥ 인터랙션', deepC, icon: isDeep ? Icons.rocket_launch_rounded : Icons.sports_esports_rounded, gradient: LinearGradient(colors: [acc, deepC])),
        isDeep ? u0.deepTitle : u0.interactions[page].title,
        phaseRow(names, isDeep ? names.length - 1 : page, acc),
      ),
      body: twoCol(left, rightPane(right, buttons)),
    );
  }

  Widget _next(String label) => NavBtn(label, primary: true, onTap: page < pages - 1 ? () => setState(() => page++) : null);

  (Widget, List<Widget>, List<Widget>) _interaction(InteractionSpec it, Color acc) {
    switch (it) {
      case DepthProbeSpec():
        final b = it.bandAt(depth);
        final visited = {for (final x in it.bands) if (x.fromKm <= reached) x.name};
        final left = CardBox(pad: 6, color: const Color(0xFFFBF7F0), child: CustomPaint(painter: EarthWedgePainter(it.bands, depth, visited), child: const SizedBox.expand()));
        final right = <Widget>[
          bubble(it.guide, size: 19),
          CardBox(
            pad: 12,
            color: b.color.withValues(alpha: .10),
            line: b.color,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: u(18), height: u(18), decoration: BoxDecoration(color: b.color, shape: BoxShape.circle)),
                SizedBox(width: u(8)),
                Expanded(child: MT('지금 위치: **${b.name}**', size: 22, weight: FontWeight.w700, height: 1.2)),
                Chip2(b.state, color: b.state == '액체' ? kOrange : kBlue, filled: true, size: 16),
              ]),
              SizedBox(height: u(6)),
              MT('깊이 ${b.fromKm} ~ ${b.toKm} km 구간 · ${b.note}', size: 17, color: kInk, height: 1.4),
            ]),
          ),
          CardBox(
            pad: 10,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Icon(Icons.vertical_align_bottom_rounded, size: u(22), color: acc),
                SizedBox(width: u(6)),
                Expanded(child: MT('드릴 깊이 **$depth km**', size: 19, height: 1.2)),
              ]),
              Slider(
                key: const ValueKey('depthSlider'),
                value: depth.toDouble(),
                min: 0,
                max: it.maxDepth.toDouble(),
                divisions: it.maxDepth ~/ it.step,
                activeColor: acc,
                onChanged: (v) => setState(() {
                  depth = v.round();
                  reached = dm.max(reached, depth);
                }),
              ),
            ]),
          ),
          CardBox(
            pad: 10,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              MT('탐사 미션', size: 17, color: kGrey, weight: FontWeight.w800),
              for (final m in it.missions)
                Padding(
                  padding: EdgeInsets.only(top: u(4)),
                  child: Row(children: [
                    Icon(m.check(reached, visited) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: u(22), color: m.check(reached, visited) ? kGreen : kGrey),
                    SizedBox(width: u(8)),
                    Expanded(child: MT(m.text, size: 18, height: 1.3, color: m.check(reached, visited) ? const Color(0xFF136B43) : kInk)),
                  ]),
                ),
            ]),
          ),
        ];
        return (left, right, [_next(page < widget.unit.interactions.length - 1 ? '다음 놀이  ›' : '심화 맛보기  ›')]);
      case SliderLabSpec():
        final x = labX ?? (widget.labValue ?? it.min).clamp(it.min, it.max).toDouble();
        final z = it.zoneAt(x);
        if (z != null && seenZones.isEmpty) seenZones.add(z.label);
        String f1(double v) => fmtNum((v * 10).round() / 10);
        final frac = ((x - it.min) / (it.max - it.min)).clamp(0.0, 1.0);
        // 게이지: 기준 위치는 막대 바깥 좌우의 ▶ ◀ 포인터로만 표시 (구역 이름 글자와 겹치지 않음)
        final pw = u(14);
        Widget vbar(String top, String bottom, double f, List<Widget> fill, {bool pointer = false}) => Column(children: [
              SizedBox(height: u(30), child: FittedBox(fit: BoxFit.scaleDown, child: MT(top, size: 20, height: 1.1))),
              SizedBox(height: u(4)),
              Expanded(
                child: LayoutBuilder(builder: (c, box) {
                  final y = (1 - f) * box.maxHeight;
                  return Stack(clipBehavior: Clip.none, children: [
                    Positioned(left: pw + u(2), right: pw + u(2), top: 0, bottom: 0, child: ClipRRect(borderRadius: BorderRadius.circular(u(12)), child: Column(children: fill))),
                    Positioned(left: pw + u(2), right: pw + u(2), top: 0, bottom: 0, child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(u(12)), border: Border.all(color: const Color(0xFFD9CFC6), width: 1.5))))),
                    if (pointer) ...[
                      Positioned(key: const ValueKey('labPointerL'), left: 0, top: y - pw * .65, width: pw, height: pw * 1.3, child: CustomPaint(painter: _PointerPainter(right: true))),
                      Positioned(key: const ValueKey('labPointerR'), right: 0, top: y - pw * .65, width: pw, height: pw * 1.3, child: CustomPaint(painter: _PointerPainter(right: false))),
                    ],
                  ]);
                }),
              ),
              SizedBox(height: u(6)),
              SizedBox(height: u(26), child: FittedBox(fit: BoxFit.scaleDown, child: MT(bottom, size: 17, color: kGrey, weight: FontWeight.w800, height: 1.1))),
            ]);
        final left = CardBox(
          pad: 14,
          color: const Color(0xFFFBF7F0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              child: vbar(
                '**${f1(x)}** ${it.unit}',
                it.varLabel,
                frac,
                it.zones.isEmpty
                    ? [Expanded(flex: ((1 - frac) * 1000).round() + 1, child: Container(color: const Color(0xFFEDE6E0))), Expanded(flex: (frac * 1000).round() + 1, child: Container(color: acc.withValues(alpha: .45)))]
                    : [
                        for (final zz in it.zones.reversed)
                          Expanded(
                            flex: ((zz.to.clamp(it.min, it.max) - zz.from.clamp(it.min, it.max)) * 1000 ~/ (it.max - it.min)).clamp(1, 1000),
                            child: Container(
                              decoration: BoxDecoration(color: zz.color.withValues(alpha: z == zz ? 1 : .4), border: z == zz ? Border.all(color: kInk, width: 2) : null),
                              alignment: Alignment.center,
                              padding: EdgeInsets.all(u(2)),
                              child: FittedBox(fit: BoxFit.scaleDown, child: MT(seenZones.contains(zz.label) ? zz.label : '?', size: 17, weight: FontWeight.w800, height: 1.1)),
                            ),
                          ),
                      ],
                pointer: true,
              ),
            ),
            for (final r in it.readouts) ...[
              SizedBox(width: u(14)),
              Expanded(
                child: vbar('**${f1(r.f(x))}** ${r.unit}', r.label, 0, [
                  Expanded(flex: ((1 - (r.f(x) / r.max).clamp(0.0, 1.0)) * 1000).round() + 1, child: Container(color: const Color(0xFFEDE6E0))),
                  Expanded(flex: ((r.f(x) / r.max).clamp(0.0, 1.0) * 1000).round() + 1, child: Container(color: acc)),
                ]),
              ),
            ],
          ]),
        );
        final right = <Widget>[
          bubble(it.guide, size: 19),
          if (z != null)
            CardBox(
              pad: 12,
              color: z.color.withValues(alpha: .12),
              line: z.color,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                MT('지금: **${z.label}**', size: 21, height: 1.2),
                SizedBox(height: u(4)),
                MT(z.note, size: 17, height: 1.4),
              ]),
            ),
          CardBox(
            pad: 10,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              MT('${it.varLabel} 바꾸기', size: 17, color: kGrey, weight: FontWeight.w800),
              Slider(
                key: const ValueKey('labSlider'),
                value: x,
                min: it.min,
                max: it.max,
                divisions: ((it.max - it.min) / it.step).round(),
                activeColor: acc,
                onChanged: (v) => setState(() {
                  labX = v;
                  final zz = it.zoneAt(v);
                  if (zz != null) seenZones.add(zz.label);
                }),
              ),
            ]),
          ),
          if (it.missions.isNotEmpty)
            CardBox(
              pad: 10,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                MT('실험 미션', size: 17, color: kGrey, weight: FontWeight.w800),
                for (final m in it.missions)
                  Padding(
                    padding: EdgeInsets.only(top: u(4)),
                    child: Row(children: [
                      Icon(m.check(x, seenZones) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: u(22), color: m.check(x, seenZones) ? kGreen : kGrey),
                      SizedBox(width: u(8)),
                      Expanded(child: MT(m.text, size: 18, height: 1.3, color: m.check(x, seenZones) ? const Color(0xFF136B43) : kInk)),
                    ]),
                  ),
              ]),
            ),
        ];
        return (left, right, [_next(page < widget.unit.interactions.length - 1 ? '다음 놀이  ›' : '심화 맛보기  ›')]);
      case SortSpec():
        final done = placed.length == it.items.length;
        final correct = placed.entries.where((e) => it.items[e.key].bin == e.value).length;
        final left = Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var bi = 0; bi < it.bins.length; bi++) ...[
            if (bi > 0) SizedBox(width: u(8)),
            Expanded(
              child: GestureDetector(
                onTap: sel == null
                    ? null
                    : () => setState(() {
                          final item = it.items[sel!];
                          placed[sel!] = bi;
                          sortMsg = item.bin == bi ? '좋아요! ${item.label} → ${it.bins[bi]}. ${item.why}' : '음, ${item.label}은(는) ${it.bins[bi]}이(가) 아니에요. ${item.why}';
                          sel = null;
                        }),
                child: CardBox(
                  pad: 8,
                  color: sel == null ? Colors.white : acc.withValues(alpha: .06),
                  line: sel == null ? const Color(0xFFEBDDD6) : acc,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Container(
                      padding: EdgeInsets.symmetric(vertical: u(6)),
                      decoration: BoxDecoration(color: [acc, kOrange, kPurple][bi % 3], borderRadius: BorderRadius.circular(u(12))),
                      child: FittedBox(fit: BoxFit.scaleDown, child: MT(it.bins[bi], size: 19, color: Colors.white, weight: FontWeight.w800, height: 1.2)),
                    ),
                    SizedBox(height: u(6)),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          for (final e in placed.entries.where((e) => e.value == bi))
                            Padding(
                              padding: EdgeInsets.only(bottom: u(5)),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: u(8), vertical: u(6)),
                                decoration: BoxDecoration(color: it.items[e.key].bin == bi ? const Color(0xFFE5F6EC) : const Color(0xFFFFE9E9), borderRadius: BorderRadius.circular(u(10))),
                                child: Row(children: [
                                  Icon(it.items[e.key].bin == bi ? Icons.check_rounded : Icons.close_rounded, size: u(18), color: it.items[e.key].bin == bi ? kGreen : kRed),
                                  SizedBox(width: u(4)),
                                  Expanded(child: MT(it.items[e.key].label, size: 17, weight: FontWeight.w700, height: 1.2)),
                                ]),
                              ),
                            ),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ],
        ]);
        final right = <Widget>[
          bubble(it.guide, size: 19),
          Row(children: [
            Chip2('${placed.length} / ${it.items.length} 분류', color: acc, filled: true),
            SizedBox(width: u(8)),
            Chip2('맞힘 $correct', color: kGreen),
          ]),
          Wrap(spacing: u(8), runSpacing: u(8), children: [
            for (var i = 0; i < it.items.length; i++)
              if (!placed.containsKey(i))
                GestureDetector(
                  onTap: () => setState(() => sel = i),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(8)),
                    decoration: BoxDecoration(color: sel == i ? acc : Colors.white, borderRadius: BorderRadius.circular(u(14)), border: Border.all(color: sel == i ? acc : kPinkLine, width: 2)),
                    child: MT(it.items[i].label, size: 18, color: sel == i ? Colors.white : kInk, weight: FontWeight.w800, height: 1.2),
                  ),
                ),
          ]),
          if (sel != null) MT('왼쪽 바구니를 눌러 **${it.items[sel!].label}**을(를) 넣어요', size: 17, color: kGrey, weight: FontWeight.w700),
          if (sortMsg != null) bubble(sortMsg!, size: 18),
          if (done) CardBox(pad: 10, color: kGreen.withValues(alpha: .08), line: kGreen, child: MT('분류 완료! ${it.items.length}개 중 **$correct개** 맞혔어요.', size: 18, color: const Color(0xFF136B43))),
        ];
        return (left, right, [_next('심화 맛보기  ›')]);
    }
  }

  (Widget, List<Widget>, List<Widget>) _deep(DeepScreen d, Color c) {
    final right = <Widget>[
      bubble(d.headline, size: 19),
      for (final (t, s) in d.cards)
        CardBox(
          pad: 12,
          color: c.withValues(alpha: .06),
          line: c.withValues(alpha: .45),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            MT(t, size: 19, weight: FontWeight.w800, color: c, height: 1.25),
            SizedBox(height: u(3)),
            MT(s, size: 17, height: 1.4),
          ]),
        ),
      if (d.ask != null) ...[
        bubble(d.ask!, size: 18),
        for (var i = 0; i < d.choices.length; i++)
          ChoiceBtn(d.choices[i], state: deepPick == null ? OptState.normal : (i == d.correct ? OptState.correct : (i == deepPick ? OptState.wrong : OptState.muted)), onTap: () => setState(() => deepPick = i)),
        if (deepPick != null) bubble(d.answerNote, size: 18),
      ],
    ];
    final isLast = page == pages - 1;
    return (LeftImage(d.image), right, [isLast ? NavBtn('단원 완료 🏅', primary: true, onTap: UnitFlowScope.maybeOf(context)?.onComplete) : _next('다음 심화  ›')]);
  }
}

/// 지구 단면 쐐기 + 드릴 (조작형 인터랙션 그림 — 지나간 층만 이름 표시)
class EarthWedgePainter extends CustomPainter {
  EarthWedgePainter(this.bands, this.depth, this.visited);
  final List<Band> bands;
  final int depth;
  final Set<String> visited;

  void _text(Canvas c, String s, Offset p, {double size = 18, Color color = kInk, Alignment a = Alignment.center, FontWeight w = FontWeight.w800, Color? bg}) {
    final tp = TextPainter(text: TextSpan(text: s, style: sciText(size: u(size), color: color, weight: w)), textDirection: TextDirection.ltr)..layout();
    final o = p - Offset(tp.width * (a.x + 1) / 2, tp.height * (a.y + 1) / 2);
    if (bg != null) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx - u(8), o.dy - u(3), tp.width + u(16), tp.height + u(6)), Radius.circular(u(10))), Paint()..color = bg);
    }
    tp.paint(c, o);
  }

  /// 표시용 깊이 비율: 너무 얇은 층(지각)은 최소 두께로 키워 보이게 (그림 아래 '두께 과장' 안내)
  double frac(num km) {
    final total = bands.last.toKm.toDouble();
    final w = [for (final b in bands) dm.max((b.toKm - b.fromKm) / total, 0.04)];
    final sum = w.fold(0.0, (a, b) => a + b);
    var acc = 0.0;
    for (var i = 0; i < bands.length; i++) {
      final b = bands[i];
      if (km <= b.toKm || i == bands.length - 1) {
        final t = ((km - b.fromKm) / (b.toKm - b.fromKm)).clamp(0.0, 1.0);
        return (acc + w[i] * t) / sum;
      }
      acc += w[i];
    }
    return 1;
  }

  @override
  void paint(Canvas c, Size s) {
    final total = bands.last.toKm.toDouble();
    const half = 38 * dm.pi / 180;
    final pad = u(16);
    final r = dm.min(s.height - pad * 2 - u(40), (s.width / 2 - pad) / dm.sin(half));
    final center = Offset(s.width / 2, (s.height + r) / 2 + u(14));
    // 하늘·지표
    final sky = Paint()..color = const Color(0xFFDDF1F6);
    c.drawRect(Rect.fromLTWH(0, 0, s.width, center.dy - r * dm.cos(half) + u(4)), sky);
    for (final b in bands) {
      final ro = r * (1 - frac(b.fromKm));
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(Rect.fromCircle(center: center, radius: ro), -dm.pi / 2 - half, half * 2, false)
        ..close();
      c.drawPath(path, Paint()..color = b.color);
      c.drawPath(path, Paint()
        ..color = Colors.white.withValues(alpha: .7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);
    }
    // 지나간 층 이름 (오른쪽 가장자리 쪽)
    for (final b in bands) {
      final mid = r * (1 - (frac(b.fromKm) + frac(b.toKm)) / 2);
      final ang = -dm.pi / 2 + half * .55;
      final p = center + Offset(dm.cos(ang), dm.sin(ang)) * mid;
      final known = visited.contains(b.name);
      if (b.toKm - b.fromKm < total * 0.05) {
        // 얇은 지각은 바깥에 표시
        final q = center + Offset(dm.cos(-dm.pi / 2 + half * .8), dm.sin(-dm.pi / 2 + half * .8)) * (r + u(14));
        _text(c, known ? b.name : '?', q, size: 16, color: known ? kInk : kGrey);
      } else {
        _text(c, known ? b.name : '?', p, size: 19, color: kInk, bg: Colors.white.withValues(alpha: known ? .88 : .55));
      }
    }
    // 드릴
    final top = center - Offset(0, r);
    final tip = center - Offset(0, r * (1 - frac(depth)));
    _text(c, '지각 두께는 잘 보이도록 과장해 그렸어요', Offset(s.width - u(10), s.height - u(10)), size: 13, color: kGrey, a: Alignment.bottomRight, w: FontWeight.w700);
    c.drawLine(top - Offset(0, u(20)), tip, Paint()
      ..color = const Color(0xFF3B3F46)
      ..strokeWidth = u(6)
      ..strokeCap = StrokeCap.round);
    c.drawRect(Rect.fromCenter(center: top - Offset(0, u(24)), width: u(34), height: u(16)), Paint()..color = const Color(0xFFEF8A1D));
    final head = Path()
      ..moveTo(tip.dx - u(10), tip.dy - u(4))
      ..lineTo(tip.dx + u(10), tip.dy - u(4))
      ..lineTo(tip.dx, tip.dy + u(14))
      ..close();
    c.drawPath(head, Paint()..color = const Color(0xFF26252B));
    c.drawCircle(tip, u(18), Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = u(3));
    _text(c, '$depth km', tip + Offset(-u(30), 0), size: 17, color: Colors.white, a: Alignment.centerRight, bg: const Color(0xFF26252B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}


/// 실험 조작 게이지 바깥의 ▶ / ◀ 기준 포인터
class _PointerPainter extends CustomPainter {
  _PointerPainter({required this.right});
  final bool right;
  @override
  void paint(Canvas c, Size s) {
    final p = Path();
    if (right) {
      p..moveTo(0, 0)..lineTo(s.width, s.height / 2)..lineTo(0, s.height)..close();
    } else {
      p..moveTo(s.width, 0)..lineTo(0, s.height / 2)..lineTo(s.width, s.height)..close();
    }
    c.drawPath(p, Paint()..color = kInk);
  }

  @override
  bool shouldRepaint(_PointerPainter o) => o.right != right;
}
