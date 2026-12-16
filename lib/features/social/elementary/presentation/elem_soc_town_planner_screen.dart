/// 「우리 고장 배치하기」 공용 마을 계획 게임 화면 (UX v2).
///
/// - 왼쪽(세로 화면은 위): 화면의 60~65% 안팎을 쓰는 넓은 조감 지도(배경 WebP) + 그 위의 건물 부지 10곳 안팎
/// - 오른쪽(세로 화면은 아래): 건물 팔레트 6개 → 점수 3항목·총점·등급 → 주민 말풍선 → 다시 배치하기 · 완성
/// - 놓는 방법 두 가지: ① 팔레트의 건물을 지도로 끌어 놓기(손가락 가까이의 부지에 붙는다)
///   ② 건물을 누르고 부지를 누르기. 놓은 건물도 다시 끌거나 눌러 옮기고, 팔레트로 끌어오면 치운다.
/// - 지도·부지·규칙은 [ElemSocTownPlanSpec] 데이터로만 정한다(다른 단원도 같은 위젯을 쓴다).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/social/elementary/domain/elem_soc_town_plan.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_speech.dart';
import 'package:morpheusmath/features/social/elementary/presentation/elem_social_widgets.dart';

class ElemSocTownPlannerScreen extends ConsumerStatefulWidget {
  const ElemSocTownPlannerScreen({
    super.key,
    required this.spec,
    this.accent = 0xFF2E7D5B,
    this.grade = 3,
    this.initialPlacement = const {},
    this.onFinished,
  });

  final ElemSocTownPlanSpec spec;
  final int accent;
  final int grade;

  /// 시험·미리보기용 처음 배치(건물 id → 땅 id).
  final Map<String, String> initialPlacement;

  /// 「완성!」 결과에서 끝낼 때 부른다(등급, 총점). 없으면 화면만 닫는다.
  final void Function(ElemSocPlanGradeCut grade, int total)? onFinished;

  @override
  ConsumerState<ElemSocTownPlannerScreen> createState() => _ElemSocTownPlannerScreenState();
}

class _ElemSocTownPlannerScreenState extends ConsumerState<ElemSocTownPlannerScreen> with ElemSocSpeech {
  late Map<String, String> _place = Map.of(widget.initialPlacement);
  String? _selected;
  bool _showResult = false;

  /// 끌어 오는 중 손가락 가까이에 붙을 부지 · 부지를 눌러 이름을 보는 중인 부지.
  String? _hoverLot;
  String? _peekLot;
  final GlobalKey _mapKey = GlobalKey();

  /// 끌 때 따라오는 건물 그림 크기(손가락 위쪽에 뜬다).
  static const double _fb = 56;

  /// 새로 생긴 의견이 맨 위에 오도록 규칙 id를 생긴 순서대로 쌓는다.
  final List<String> _order = [];

  ElemSocTownPlanSpec get _spec => widget.spec;
  ElemSocPlanResult get _result => elemSocEvaluatePlan(_spec, _place);

  @override
  void initState() {
    super.initState();
    _syncOrder();
    sayAfterFrame(_spec.intro);
  }

  @override
  void dispose() {
    disposeSpeech();
    super.dispose();
  }

  void _syncOrder() {
    final now = _result.opinions.map((o) => o.rule.id).toSet();
    _order.removeWhere((id) => !now.contains(id));
    for (final id in now) {
      if (!_order.contains(id)) _order.add(id);
    }
  }

  String? _occupant(String lotId) {
    for (final e in _place.entries) {
      if (e.value == lotId) return e.key;
    }
    return null;
  }

  void _put(String building, String lotId) {
    setState(() {
      final other = _occupant(lotId);
      final from = _place[building];
      if (other != null && other != building) {
        if (from != null) {
          _place[other] = from; // 자리 바꾸기
        } else {
          _place.remove(other); // 원래 건물은 타일 칸으로 돌아간다
        }
      }
      _place[building] = lotId;
      _selected = null;
      _peekLot = null;
      _hoverLot = null;
      _syncOrder();
    });
    final newest = _order.isEmpty ? null : _order.last;
    if (newest != null) {
      final r = _spec.rules.firstWhere((r) => r.id == newest);
      unawaited(say('${r.speaker}. ${r.say}'));
    }
  }

  void _tapTile(String building) => setState(() => _selected = _selected == building ? null : building);

  void _tapLot(String lotId) {
    final sel = _selected;
    if (sel != null) {
      _put(sel, lotId);
      return;
    }
    final occ = _occupant(lotId);
    setState(() {
      if (occ != null) {
        _selected = occ;
        _peekLot = null;
      } else {
        _peekLot = _peekLot == lotId ? null : lotId;
      }
    });
  }

  void _unplace(String building) {
    if (!_place.containsKey(building)) return;
    setState(() {
      _place.remove(building);
      _selected = null;
      _hoverLot = null;
      _syncOrder();
    });
  }

  void _reset() => setState(() {
        _place = {};
        _selected = null;
        _peekLot = null;
        _hoverLot = null;
        _showResult = false;
        _syncOrder();
      });

  void _finish() {
    final r = _result;
    if (!r.complete) return;
    setState(() => _showResult = true);
    sayAfterFrame('배치를 마쳤어요. ${r.grade.title}. 총점 ${r.total}점이에요.', voice: ElemSocVoice.narrator);
  }

  void _done() {
    final r = _result;
    final cb = widget.onFinished;
    if (cb != null) {
      cb(r.grade, r.total);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    bindSpeechSettings();
    final r = _result;
    return StudyShell(
      layout: StudyTemplateLayout.forGrade(widget.grade),
      title: _spec.title,
      subtitle: '건물을 지도에 끌어다 놓으면 주민들이 바로 말해 줘요',
      accent: Color(widget.accent),
      onReplay: () => unawaited(say(_spec.intro, force: true)),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
            child: LayoutBuilder(
              builder: (context, c) {
                final asp = _spec.mapAspect;
                final wide = c.maxWidth >= c.maxHeight * 1.15;
                if (wide) {
                  // 지도: 화면 가로의 64%까지, 세로가 모자라면 세로에 맞춘다.
                  final mw = math.min(c.maxWidth * 0.66, c.maxHeight * asp);
                  final mh = mw / asp;
                  // 큰 화면에서는 지도와 오른쪽 칸을 같은 높이로 묶어 세로 가운데에 둔다.
                  return Center(
                    child: SizedBox(
                      height: mh,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(width: mw, height: mh, child: _board(mw, mh)),
                          const SizedBox(width: 10),
                          Expanded(child: _panel(r)),
                        ],
                      ),
                    ),
                  );
                }
                final mw = math.min(c.maxWidth, c.maxHeight * 0.5 * asp);
                final mh = mw / asp;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: SizedBox(width: mw, height: mh, child: _board(mw, mh))),
                    const SizedBox(height: 8),
                    Expanded(child: _panel(r)),
                  ],
                );
              },
            ),
          ),
          if (_showResult) Positioned.fill(child: _resultCard(r)),
        ],
      ),
    );
  }

  // ───────────────────────── 넓은 지도 ─────────────────────────

  /// 끌고 있는 건물 그림의 가운데(지도 안 좌표)에서 가장 가까운 부지. 너무 멀면 null.
  String? _snap(Offset globalCenter, double w, double h, double reach) {
    final box = _mapKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final p = box.globalToLocal(globalCenter);
    String? best;
    var bestD = reach;
    for (final l in _spec.lots) {
      final d = (Offset(l.x * w, l.y * h) - p).distance;
      if (d <= bestD) {
        bestD = d;
        best = l.id;
      }
    }
    return best;
  }

  Widget _board(double w, double h) {
    final d = (h * 0.16).clamp(36.0, 60.0);
    final hit = math.max(d, 44.0);
    final bigMap = w >= 600;
    final dragging = _selected != null;
    return ClipRRect(
      key: const ValueKey('planner-board'),
      borderRadius: BorderRadius.circular(16),
      child: DragTarget<String>(
        onWillAcceptWithDetails: (_) => true,
        onMove: (m) {
          final id = _snap(m.offset + const Offset(_fb / 2, _fb / 2), w, h, d * 1.3);
          if (id != _hoverLot) setState(() => _hoverLot = id);
        },
        onLeave: (_) {
          if (_hoverLot != null) setState(() => _hoverLot = null);
        },
        onAcceptWithDetails: (m) {
          final id = _snap(m.offset + const Offset(_fb / 2, _fb / 2), w, h, d * 1.3);
          setState(() => _hoverLot = null);
          if (id != null) _put(m.data, id);
        },
        builder: (context, cand, _) => Stack(
          key: _mapKey,
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(
              child: Image.asset(
                _spec.mapAsset,
                key: const ValueKey('planner-map-image'),
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFDDEFC9)),
              ),
            ),
            for (final t in _spec.labels)
              Positioned(
                left: t.x * w,
                top: t.y * h,
                child: FractionalTranslation(
                  translation: const Offset(-0.5, -0.5),
                  child: IgnorePointer(child: _mapLabel(t.text)),
                ),
              ),
            for (final l in _spec.lots)
              Positioned(
                left: l.x * w - hit / 2,
                top: l.y * h - hit / 2,
                width: hit,
                height: hit,
                child: _lot(l, d, hit, showHint: bigMap, dragging: dragging || cand.isNotEmpty),
              ),
            // 부지 이름: 큰 지도는 늘 보이고, 작은 지도는 끌거나 눌렀을 때 그 부지만 보인다.
            for (final l in _spec.lots)
              if (_occupant(l.id) == null && (bigMap || l.id == _hoverLot || l.id == _peekLot))
                Positioned(
                  left: l.x > 0.85 ? l.x * w + d / 2 : (l.x < 0.1 ? l.x * w - d / 2 : l.x * w),
                  top: l.y * h + d / 2 + 1,
                  child: FractionalTranslation(
                    translation: Offset(l.x > 0.85 ? -1 : (l.x < 0.1 ? 0 : -0.5), 0),
                    child: IgnorePointer(child: _hintChip(l.hint, strong: l.id == _hoverLot || l.id == _peekLot)),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _mapLabel(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.82), borderRadius: BorderRadius.circular(9)),
        child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: StudyColors.ink, height: 1.15)),
      );

  Widget _hintChip(String text, {required bool strong}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: strong ? const Color(0xFFFFF1C2) : Colors.white.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(text,
            maxLines: 1,
            softWrap: false,
            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: StudyColors.ink, height: 1.15)),
      );

  Widget _lot(ElemSocLot l, double d, double hit, {required bool showHint, required bool dragging}) {
    final occ = _occupant(l.id);
    final b = occ == null ? null : _spec.building(occ);
    final selectedHere = occ != null && occ == _selected;
    final hot = _hoverLot == l.id;
    final open = occ == null && (dragging || _selected != null);
    final marker = Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: b == null ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: b == null ? null : BorderRadius.circular(d * 0.28),
        color: b != null
            ? Colors.white.withValues(alpha: 0.96)
            : (hot ? const Color(0xFFFFE08A) : (open ? const Color(0xFFFFF4D6).withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.55))),
        border: Border.all(
          color: selectedHere
              ? ElemSocColors.fill(widget.accent)
              : (hot ? const Color(0xFFE0A800) : (open ? const Color(0xFFE0A800) : Colors.white)),
          width: selectedHere || hot ? 3.5 : 2,
        ),
        boxShadow: const [BoxShadow(blurRadius: 4, color: Color(0x55000000), offset: Offset(0, 1))],
      ),
      padding: const EdgeInsets.all(2),
      alignment: Alignment.center,
      child: b == null
          ? Text('＋', style: TextStyle(fontSize: d * 0.42, fontWeight: FontWeight.w900, color: open ? const Color(0xFF9A6A00) : StudyColors.inkSoft, height: 1))
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(b.emoji, style: TextStyle(fontSize: d * 0.46, height: 1.05)),
                  Text(b.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: StudyColors.ink, height: 1.05)),
                ],
              ),
            ),
    );
    final tap = InkResponse(
      key: ValueKey('planner-lot-${l.id}'),
      radius: hit / 2,
      onTap: () => _tapLot(l.id),
      child: Center(child: marker),
    );
    if (b == null) return tap;
    return Draggable<String>(
      data: b.id,
      dragAnchorStrategy: (_, _, _) => const Offset(_fb / 2, _fb * 0.65),
      feedback: _dragFeedback(b),
      childWhenDragging: Opacity(opacity: 0.3, child: tap),
      onDragStarted: () => setState(() => _selected = null),
      onDragEnd: (_) {
        if (_hoverLot != null) setState(() => _hoverLot = null);
      },
      child: tap,
    );
  }

  Widget _dragFeedback(ElemSocBuilding b) => Material(
        color: Colors.transparent,
        child: Container(
          width: _fb,
          height: _fb,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ElemSocColors.fill(widget.accent), width: 3),
            boxShadow: const [BoxShadow(blurRadius: 10, color: Color(0x44000000))],
          ),
          child: Text(b.emoji, style: const TextStyle(fontSize: _fb * 0.5)),
        ),
      );

  // ───────────────────────── 오른쪽 칸 ─────────────────────────

  Widget _panel(ElemSocPlanResult r) {
    return LayoutBuilder(
      builder: (context, c) {
        final low = c.maxHeight < 360;
        final inner = c.maxWidth - (low ? 16 : 24);
        return Container(
          key: const ValueKey('planner-panel'),
          padding: EdgeInsets.all(low ? 8 : 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(low ? 16 : 18),
            border: Border.all(color: StudyColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _tiles(inner, low),
              SizedBox(height: low ? 5 : 10),
              _scores(r, low, inner),
              SizedBox(height: low ? 5 : 10),
              Expanded(child: _opinions(r)),
              SizedBox(height: low ? 5 : 10),
              _buttons(r, low),
            ],
          ),
        );
      },
    );
  }

  Widget _tiles(double width, bool low) {
    // 낮은 칸: 한 줄에 6개를 세로(그림 위·이름 아래)로 늘어놓아 아래 의견 칸을 넓힌다.
    final vertical = low && width >= 250;
    final perRow = (width >= 460 || vertical) ? 6 : 3;
    final h = vertical ? 46.0 : (low ? 40.0 : 54.0);
    final rows = <List<ElemSocBuilding>>[];
    for (var i = 0; i < _spec.buildings.length; i += perRow) {
      rows.add(_spec.buildings.sublist(i, math.min(i + perRow, _spec.buildings.length)));
    }
    // 놓은 건물을 팔레트 쪽으로 끌어오면 치운다.
    return DragTarget<String>(
      onWillAcceptWithDetails: (d) => _place.containsKey(d.data),
      onAcceptWithDetails: (d) => _unplace(d.data),
      builder: (context, cand, _) => Container(
        key: const ValueKey('planner-tiles'),
        decoration: BoxDecoration(
          color: cand.isNotEmpty ? const Color(0xFFFFF4D6) : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            for (var k = 0; k < rows.length; k++) ...[
              if (k > 0) SizedBox(height: low ? 4 : 6),
              SizedBox(
                height: h,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < perRow; i++) ...[
                      if (i > 0) SizedBox(width: low ? 4 : 6),
                      Expanded(child: i < rows[k].length ? _tile(rows[k][i], h, vertical) : const SizedBox()),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tile(ElemSocBuilding b, double h, bool vertical) {
    final placed = _place.containsKey(b.id);
    final sel = _selected == b.id;
    final face = Material(
      color: sel ? ElemSocColors.tint(widget.accent) : (placed ? const Color(0xFFF3F1EC) : const Color(0xFFFFFDF7)),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('planner-tile-${b.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => _tapTile(b.id),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: sel ? ElemSocColors.fill(widget.accent) : StudyColors.line, width: sel ? 3 : 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _tileFace(b, placed: placed, sel: sel, vertical: vertical),
            ),
          ),
        ),
      ),
    );
    return Draggable<String>(
      data: b.id,
      dragAnchorStrategy: (_, _, _) => const Offset(_fb / 2, _fb * 0.65),
      feedback: _dragFeedback(b),
      childWhenDragging: Opacity(opacity: 0.35, child: face),
      onDragStarted: () => setState(() => _selected = null),
      onDragEnd: (_) {
        if (_hoverLot != null) setState(() => _hoverLot = null);
      },
      child: face,
    );
  }

  Widget _tileFace(ElemSocBuilding b, {required bool placed, required bool sel, required bool vertical}) {
    final dim = placed && !sel;
    final emoji = Opacity(opacity: dim ? 0.45 : 1, child: Text(b.emoji, style: TextStyle(fontSize: vertical ? 22 : 24, height: 1.1)));
    final name = Text(placed ? '${b.name}✓' : b.name,
        style: TextStyle(fontSize: vertical ? 12 : 15, height: 1.1, fontWeight: FontWeight.w900, color: dim ? StudyColors.inkSoft : StudyColors.ink));
    if (vertical) return Column(mainAxisSize: MainAxisSize.min, children: [emoji, name]);
    return Row(mainAxisSize: MainAxisSize.min, children: [emoji, const SizedBox(width: 2), name]);
  }

  /// 좁은 칸은 항목을 세로로 쌓고 등급 배지를 오른쪽에, 넓은 칸은 항목을 가로로 늘어놓는다.
  Widget _scores(ElemSocPlanResult r, bool low, double width) {
    if (width < 420) {
      return Row(
        key: const ValueKey('planner-scores'),
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final cat in _spec.categories) _gaugeRow(cat, r.scores[cat.id] ?? 0, low),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _gradeBadge(r, low),
        ],
      );
    }
    return Row(
      key: const ValueKey('planner-scores'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (final cat in _spec.categories) ...[
          Expanded(child: _gauge(cat, r.scores[cat.id] ?? 0, low)),
          const SizedBox(width: 6),
        ],
        _gradeBadge(r, low),
      ],
    );
  }

  Color _gaugeColor(int v) => v >= 75 ? const Color(0xFF2E8B57) : (v >= 50 ? const Color(0xFFE0A800) : const Color(0xFFD9534F));

  Widget _gaugeRow(ElemSocPlanCategory cat, int v, bool low) {
    return SizedBox(
      key: ValueKey('planner-score-${cat.id}'),
      height: low ? 18 : 24,
      child: Row(
        children: [
          Expanded(
            flex: 11,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text('${cat.emoji} ${cat.name}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: StudyColors.ink)),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            flex: 8,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: v / 100),
                duration: const Duration(milliseconds: 350),
                builder: (context, t, _) => LinearProgressIndicator(
                  value: t,
                  minHeight: 8,
                  color: _gaugeColor(v),
                  backgroundColor: const Color(0xFFEDE8DE),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 30,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text('$v', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: StudyColors.ink)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gauge(ElemSocPlanCategory cat, int v, bool low) {
    final color = _gaugeColor(v);
    return Column(
      key: ValueKey('planner-score-${cat.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: low ? 20 : 24,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text('${cat.emoji} ${cat.name} $v',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: StudyColors.ink)),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: v / 100),
            duration: const Duration(milliseconds: 350),
            builder: (context, t, _) => LinearProgressIndicator(
              value: t,
              minHeight: low ? 8 : 10,
              color: color,
              backgroundColor: const Color(0xFFEDE8DE),
            ),
          ),
        ),
      ],
    );
  }

  Widget _gradeBadge(ElemSocPlanResult r, bool low) {
    final size = low ? 44.0 : 52.0;
    final bg = switch (r.grade.letter) {
      'S' => const Color(0xFF6A3FB5),
      'A' => const Color(0xFF2E7D5B),
      'B' => const Color(0xFF9A6A00),
      _ => const Color(0xFF8A4B3B),
    };
    return Container(
      key: const ValueKey('planner-grade'),
      width: size * 1.3,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(r.grade.letter, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, height: 1)),
              Text('${r.total}점',
                  key: const ValueKey('planner-total'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1)),
            ],
          ),
        ),
      ),
    );
  }

  /// 아직 의견이 없을 때 보여 주는 안내.
  String _guide() {
    final sel = _selected;
    if (sel != null) return '${_spec.building(sel).name}을(를) 놓을 부지를 눌러요. 지도의 산·강·큰길을 살펴봐요.';
    final peek = _peekLot;
    if (peek != null) return '📍 ${_spec.lot(peek).hint} — 아래에서 건물을 골라 끌어다 놓아요.';
    return _spec.intro;
  }

  Widget _opinions(ElemSocPlanResult r) {
    final byId = {for (final o in r.opinions) o.rule.id: o};
    final list = [for (final id in _order.reversed) ?byId[id]];
    if (list.isEmpty) {
      return Container(
        key: const ValueKey('planner-opinions'),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: const Color(0xFFF6F2EA), borderRadius: BorderRadius.circular(14)),
        child: SingleChildScrollView(
          child: Text(
            _guide(),
            key: const ValueKey('planner-guide'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: StudyColors.ink, height: 1.35),
          ),
        ),
      );
    }
    return ListView.separated(
      key: const ValueKey('planner-opinions'),
      padding: EdgeInsets.zero,
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, i) => _opinion(list[i], newest: i == 0),
    );
  }

  Widget _opinion(ElemSocPlanOpinion o, {required bool newest}) {
    final good = o.positive;
    return TweenAnimationBuilder<double>(
      key: ValueKey('planner-opinion-${o.rule.id}'),
      tween: Tween(begin: newest ? 0.0 : 1.0, end: 1),
      duration: const Duration(milliseconds: 300),
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: good ? ElemSocColors.goodBg : ElemSocColors.badBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: good ? const Color(0xFFB9DCC3) : const Color(0xFFF1B8B1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(o.rule.speakerEmoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 6),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: '${o.rule.speaker}  ', style: TextStyle(color: good ? ElemSocColors.goodInk : ElemSocColors.badInk)),
                  TextSpan(text: '“${o.rule.say}”'),
                ]),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: StudyColors.ink, height: 1.3),
              ),
            ),
            const SizedBox(width: 4),
            Text(good ? '+${o.rule.delta}' : '${o.rule.delta}',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w900, color: good ? ElemSocColors.goodInk : ElemSocColors.badInk)),
          ],
        ),
      ),
    );
  }

  Widget _buttons(ElemSocPlanResult r, bool low) {
    return SizedBox(
      height: low ? 38 : 46,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Btn(
              key: const ValueKey('planner-reset'),
              label: '다시 배치하기',
              icon: '↺',
              accent: widget.accent,
              onTap: _place.isEmpty ? null : _reset,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Btn(
              key: const ValueKey('planner-finish'),
              label: r.complete ? '완성!' : '${_place.length}/${_spec.buildings.length} 놓았어요',
              icon: r.complete ? '🏁' : null,
              accent: widget.accent,
              filled: true,
              onTap: r.complete ? _finish : null,
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── 결과 ─────────────────────────

  Widget _resultCard(ElemSocPlanResult r) {
    final best = r.grade.letter == 'S';
    return ColoredBox(
      color: const Color(0x66000000),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Material(
              key: const ValueKey('planner-result'),
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('${r.grade.letter} 등급 · ${r.total}점',
                        key: const ValueKey('planner-result-grade'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: StudyColors.ink)),
                    const SizedBox(height: 2),
                    Text(best ? '🎉 ${r.grade.title}' : r.grade.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: StudyColors.inkSoft)),
                    if (_spec.wrapUp.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(_spec.wrapUp,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: StudyColors.ink, height: 1.35)),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 46,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _Btn(
                              key: const ValueKey('planner-result-retry'),
                              label: best ? '다시 배치하기' : 'S 등급 도전!',
                              icon: '↺',
                              accent: widget.accent,
                              onTap: _reset,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _Btn(
                              key: const ValueKey('planner-result-done'),
                              label: '끝내기',
                              icon: '✓',
                              accent: widget.accent,
                              filled: true,
                              onTap: _done,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({super.key, required this.label, required this.accent, required this.onTap, this.icon, this.filled = false});

  final String label;
  final String? icon;
  final int accent;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final bg = !enabled ? StudyColors.disabledFill : (filled ? ElemSocColors.fill(accent) : ElemSocColors.tint(accent));
    final fg = !enabled ? StudyColors.disabledInk : (filled ? ElemSocColors.onFill(accent) : StudyColors.ink);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(icon == null ? label : '$icon $label',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: fg)),
            ),
          ),
        ),
      ),
    );
  }
}

