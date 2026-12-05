/// 중등 사회 단원 맵(트리): 개념 5단계 → 연습 1~4(각 8문항) → 단원 끝 인터랙션 (→ 보너스).
///
/// 수학학습소 흐름으로 바꾼 단원([midSocMathStyleFor])은 「개념 5단계」 자리에 개념 · 문제 · 최종정리 노드가 차례로 오고,
/// 예전 개념 대화는 맨 아래 「빠른 복습」 칸으로 남는다(읽어 주기 연결도 그대로).
///
/// 칸은 잠그지 않고(학생이 원하는 곳부터 시작 가능),
/// 끝낸 칸에는 ✓와 점수·별을 보여 준다.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_progress.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_screens.dart';
import 'package:morpheusmath/features/social/middle/math_style/mid_soc_math_style.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_concept_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_practice_screen.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_widgets.dart';
import 'package:morpheusmath/features/social/middle/presentation/interactions/mid_soc_interaction_screen.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';

/// 진도 저장소. 시험에서는 덮어쓸 수 있다.
final midSocialProgressProvider = Provider<MidSocialProgressStore>((ref) => MidSocialProgressStore());

class MidSocialUnitMapScreen extends ConsumerStatefulWidget {
  const MidSocialUnitMapScreen({super.key, required this.unit});

  final MidSocialUnit unit;

  @override
  ConsumerState<MidSocialUnitMapScreen> createState() => _MidSocialUnitMapScreenState();
}

class _MidSocialUnitMapScreenState extends ConsumerState<MidSocialUnitMapScreen> {
  MidSocialUnitProgress _p = const MidSocialUnitProgress();
  late final MidSocMathStyle? _style = midSocMathStyleFor(widget.unit.id);
  List<bool> _math = const [];

  MidSocialProgressStore get _store => ref.read(midSocialProgressProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  Future<void> _reload() async {
    final p = await _store.load(widget.unit);
    final style = _style;
    final done = style == null ? const <String, bool>{} : await _store.loadNodes(widget.unit, style.nodes.map((n) => n.id));
    final math = style == null ? const <bool>[] : [for (final n in style.nodes) done[n.id] ?? false];
    if (mounted) {
      setState(() {
        _p = p;
        _math = math;
      });
    }
  }

  Future<void> _open(Widget Function(BuildContext) builder) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: builder));
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    final style = _style;
    final nodes = <Widget>[
      if (style == null)
        _node(
        key: 'mid-soc-node-concept',
        icon: '📖',
        top: '개념',
        title: '개념 5단계',
        sub: '',
        done: _p.conceptDone,
        status: _p.conceptDone ? '다 봤어요' : null,
        onTap: () => _open((ctx) => MidSocialConceptScreen(
              unit: u,
              onFinished: () async {
                await _store.markConcept(u);
                if (ctx.mounted) Navigator.of(ctx).maybePop();
              },
            )),
      ),
      if (style?.prereq != null)
        _node(
          key: 'mid-soc-node-prereq',
          icon: '⭕',
          top: '들어가기',
          title: '연관 개념 O/X',
          sub: '',
          done: false,
          onTap: () => _open((ctx) => midSocPrereqScreen(u, style!)),
        ),
      if (style != null)
        for (var i = 0; i < style.nodes.length; i++) _mathNode(style, i),
      for (var s = 0; s < 4; s++)
        _node(
          key: 'mid-soc-node-set${s + 1}',
          icon: '✏️',
          top: '연습',
          title: '연습 ${s + 1}',
          sub: '',
          done: _p.setBest[s] >= 6,
          status: _p.setBest[s] > 0 ? '최고 ${_p.setBest[s]}/8' : null,
          onTap: () => _open((ctx) => MidSocialPracticeScreen(
                unit: u,
                setIndex: s,
                onFinished: (c) => unawaited(_store.saveSet(u, s + 1, c)),
              )),
        ),
      _node(
        key: 'mid-soc-node-act',
        icon: '🎯',
        top: '활동',
        title: midSocInteractionKindName(u.interaction.kind),
        sub: '',
        done: _p.actStars > 0,
        status: _p.actStars > 0 ? '별 ${_p.actStars}개' : null,
        onTap: () => _open((ctx) => MidSocialInteractionScreen(
              unit: u,
              onFinished: (stars) => unawaited(_store.saveAct(u, stars)),
            )),
      ),
      if (u.bonus != null)
        _node(
          key: 'mid-soc-node-bonus',
          icon: '🏠',
          top: '보너스',
          title: midSocInteractionKindName(u.bonus!.kind),
          sub: '',
          done: _p.bonusStars > 0,
          status: _p.bonusStars > 0 ? '별 ${_p.bonusStars}개' : null,
          onTap: () => _open((ctx) => MidSocialInteractionScreen(
                unit: u,
                bonus: true,
                onFinished: (stars) => unawaited(_store.saveBonus(u, stars)),
              )),
        ),
      if (style != null)
        _node(
          key: 'mid-soc-node-review',
          icon: '📝',
          top: '복습',
          title: '대화 5단계',
          sub: '',
          done: false,
          onTap: () => _open((ctx) => MidSocialConceptScreen(
                unit: u,
                onFinished: () {
                  if (ctx.mounted) Navigator.of(ctx).maybePop();
                },
              )),
        ),
      // 학습지(Word · PDF) 만들기 — 진도에는 세지 않는다 (2026-12-04)
      _node(
        key: 'mid-soc-node-worksheet',
        icon: '🖨️',
        top: '학습지',
        title: '학습지 만들기',
        sub: '',
        done: false,
        onTap: () => openWorksheetExport(context, ref, adapterId: WorksheetAdapterIds.midSocialV2, unitId: u.code),
      ),
    ];
    // 지금 할 차례: 수학 흐름에서 아직 안 끝낸 첫 칸(없으면 처음).
    var current = 0;
    if (style != null) {
      final off = style.prereq != null ? 1 : 0;
      final i = List.generate(style.nodes.length, (i) => i).firstWhere((i) => !(i < _math.length && _math[i]), orElse: () => -1);
      current = i < 0 ? 0 : i + off;
    }
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(u.grade),
      // 상단 제목은 단원명만(2026-12-05 t3241u).
      title: u.title,
      accent: Color(style?.accent ?? u.accent),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _NodeRow(key: const ValueKey('mid-soc-unit-tree'), current: current, accent: style?.accent ?? u.accent, children: nodes),
            const SizedBox(height: 8),
            Expanded(
              child: StudySplit(
                left: StudyTextPane.left(
                  child: StudyScrollPane(
                    child: MidSocPicture(
                      art: MidSocArt(slotId: '${u.id}-cover', scene: u.steps.first.art.scene),
                      showStickers: false,
                    ),
                  ),
                ),
                right: StudyTextPane.right(
                  child: StudyScrollPane(
                    child: MidSocPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MidSocBody('${u.emoji} ${u.title}', bold: true, size: 20),
                          const SizedBox(height: 4),
                          MidSocBody(u.subtitle, size: 15, color: StudyColors.inkSoft),
                          if (style != null) ...[
                            const SizedBox(height: 6),
                            MidSocBody(style.route, size: 14, color: StudyColors.inkSoft),
                          ],
                          const SizedBox(height: 8),
                          Text('진도 ${_p.doneSteps} / ${MidSocialUnitProgress.totalSteps}',
                              key: const ValueKey('mid-soc-unit-progress'),
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: MidSocColors.inkOn(u.accent))),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 수학 흐름 노드 [i](개념 · 문제 · 개념별 연습 · 단원 마무리 · 최종정리).
  Widget _mathNode(MidSocMathStyle style, int i) {
    final u = widget.unit;
    final n = style.nodes[i];
    final done = i < _math.length && _math[i];
    final quiz = n.kind == MidSocMathKind.quiz || n.kind == MidSocMathKind.practice;
    Future<void> open() => _open((ctx) => midSocMathNodeScreen(u, n, onFinished: () async {
          await _store.markNode(u, n.id, style.nodes.where((x) => x.requiredForConcept).map((x) => x.id));
          // 문제 풀이는 결과(별)를 보여 주고 학생이 「끝내기」로 닫는다.
          if (!quiz && ctx.mounted) Navigator.of(ctx).maybePop();
        }));
    if (n.isSmall) return _smallNode(key: 'mid-soc-node-math$i', title: n.label, done: done, onTap: open);
    return _node(
      key: 'mid-soc-node-math$i',
      icon: switch (n.kind) {
        MidSocMathKind.concept => '📖',
        MidSocMathKind.problem => '🧩',
        MidSocMathKind.wrap => '🔗',
        MidSocMathKind.quiz => '🏁',
        MidSocMathKind.practice => '✏️',
      },
      top: switch (n.kind) {
        MidSocMathKind.wrap => '정리',
        MidSocMathKind.quiz => '마무리',
        _ => '${n.session} · ${n.label}',
      },
      title: n.kind == MidSocMathKind.quiz ? n.label : n.title,
      sub: '',
      done: done,
      status: done ? '다 했어요' : null,
      onTap: open,
    );
  }

  /// 개념별 연습: 단원 지도가 복잡해지지 않게 좁은 작은 칸.
  Widget _smallNode({required String key, required String title, required bool done, required VoidCallback onTap}) => SizedBox(
        width: 92,
        child: Material(
          color: done ? MidSocColors.goodBg : const Color(0xFFFAF8F3),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            key: ValueKey(key),
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: done ? MidSocColors.goodInk : StudyColors.line)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(done ? '✅' : '✏️', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 2),
                Text(title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: StudyColors.inkSoft)),
              ]),
            ),
          ),
        ),
      );

  Widget _node({
    required String key,
    required String icon,
    required String title,
    required String sub,
    required bool done,
    required VoidCallback onTap,
    String top = '',
    String? status,
  }) {
    final u = widget.unit;
    return SizedBox(
      width: 176,
      child: Material(
        color: done ? MidSocColors.goodBg : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: ValueKey(key),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: done ? MidSocColors.goodInk : StudyColors.line, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(children: [
                  Text(icon, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(top,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: MidSocColors.inkOn(u.accent))),
                  ),
                  if (done) const Icon(Icons.check_circle_rounded, color: MidSocColors.goodInk, size: 18),
                ]),
                const SizedBox(height: 4),
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: StudyColors.ink, height: 1.2)),
                if (status != null)
                  Text(status,
                      maxLines: 1,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: done ? MidSocColors.goodInk : MidSocColors.inkOn(u.accent))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 단원 지도 노드 줄: 가로 스크롤 · 넉넉한 간격 · 지금 칸으로 자동 스크롤 · 오른쪽에 더 있으면 힌트.
class _NodeRow extends StatefulWidget {
  const _NodeRow({super.key, required this.children, required this.current, required this.accent});
  final List<Widget> children;
  final int current;
  final int accent;

  @override
  State<_NodeRow> createState() => _NodeRowState();
}

class _NodeRowState extends State<_NodeRow> {
  final _c = ScrollController();
  final _keys = <GlobalKey>[];
  bool _more = false;
  bool _left = false;
  int _scrolledTo = -1;

  @override
  void initState() {
    super.initState();
    _c.addListener(_hint);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _hint() {
    if (!_c.hasClients) return;
    final more = _c.offset < _c.position.maxScrollExtent - 4;
    final left = _c.offset > 4;
    if (more != _more || left != _left) {
      setState(() {
        _more = more;
        _left = left;
      });
    }
  }

  void _toCurrent() {
    if (!mounted || !_c.hasClients || _scrolledTo == widget.current) return;
    _scrolledTo = widget.current;
    final i = widget.current.clamp(0, _keys.length - 1);
    final ctx = _keys[i].currentContext;
    if (ctx != null) {
      final box = ctx.findRenderObject() as RenderBox;
      final row = context.findRenderObject() as RenderBox;
      final x = box.localToGlobal(Offset.zero, ancestor: row).dx + _c.offset;
      _c.jumpTo((x - 24).clamp(0.0, _c.position.maxScrollExtent));
    }
    _hint();
  }

  @override
  Widget build(BuildContext context) {
    while (_keys.length < widget.children.length) {
      _keys.add(GlobalKey());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _toCurrent());
    final h = MediaQuery.sizeOf(context).height;
    final rowH = h < 420 ? 108.0 : 116.0;
    final ink = MidSocColors.inkOn(widget.accent);
    Widget fade(bool right) => IgnorePointer(
          child: Container(
            width: 44,
            alignment: right ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: right ? Alignment.centerLeft : Alignment.centerRight,
                end: right ? Alignment.centerRight : Alignment.centerLeft,
                colors: [StudyColors.paper.withValues(alpha: 0), StudyColors.paper],
              ),
            ),
            child: Icon(right ? Icons.chevron_right_rounded : Icons.chevron_left_rounded, color: ink, size: 30),
          ),
        );
    return SizedBox(
      height: rowH,
      child: Stack(children: [
        SingleChildScrollView(
          controller: _c,
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < widget.children.length; i++) ...[
                if (i > 0)
                  Center(child: Container(width: 30, height: 4, margin: const EdgeInsets.symmetric(horizontal: 6), color: MidSocColors.fill(widget.accent))),
                Container(
                  key: _keys[i],
                  decoration: i == widget.current
                      ? BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: MidSocColors.fill(widget.accent), width: 3))
                      : null,
                  padding: const EdgeInsets.all(2),
                  child: widget.children[i],
                ),
              ],
              const SizedBox(width: 30),
            ],
          ),
        ),
        if (_left) Positioned(left: 0, top: 0, bottom: 0, child: fade(false)),
        if (_more) Positioned(right: 0, top: 0, bottom: 0, child: Semantics(label: '오른쪽에 더 있어요', child: fade(true))),
      ]),
    );
  }
}
