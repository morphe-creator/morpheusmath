/// 원인 사슬 카드: 원인 → 과정 → 결과 칸이 하나씩 나타나고, 칸 사이 화살표가 그려진다.
///
/// - [revealed]만큼 칸이 보이고, 아직 안 나온 칸은 「?」 자리로 남는다(정답을 미리 드러내지 않음).
/// - [revealed]가 늘면 새 칸만 화살표 그리기 → 칸 나타나기 순서로 움직인다. 줄어들면 바로 맞춘다.
/// - 칸을 누르면 강조되고 그 칸의 한 줄 풀이가 보인다.
/// - 움직임 줄이기([reduceMotion] 또는 기기 설정)면 움직임 없이 바로 그린다.
library;

import 'package:flutter/material.dart';

import 'causal_specs.dart';
import 'causal_style.dart';

class CausalChainCard extends StatefulWidget {
  const CausalChainCard({
    super.key,
    required this.spec,
    required this.revealed,
    this.accent = const Color(0xFFE0703A),
    this.reduceMotion,
    this.onNodeTap,
    this.highlighted,
    this.compact = false,
  });

  final CausalChainSpec spec;
  final int revealed;
  final Color accent;
  final bool? reduceMotion;
  final ValueChanged<int>? onNodeTap;

  /// 밖에서 강조할 칸(없으면 카드가 스스로 누른 칸을 기억).
  final int? highlighted;
  final bool compact;

  @override
  State<CausalChainCard> createState() => _CausalChainCardState();
}

class _CausalChainCardState extends State<CausalChainCard> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: kCausalReveal, value: 1);
  late int _from = widget.revealed;
  int? _tapped;

  int get _shown => widget.revealed.clamp(0, widget.spec.nodes.length);

  @override
  void didUpdateWidget(covariant CausalChainCard old) {
    super.didUpdateWidget(old);
    if (widget.revealed > old.revealed && !causalReduceMotion(context, widget.reduceMotion)) {
      _from = old.revealed.clamp(0, widget.spec.nodes.length);
      _c.forward(from: 0);
    } else {
      _from = _shown;
      _c.value = 1;
    }
    if (widget.revealed < old.revealed && (_tapped ?? -1) >= widget.revealed) _tapped = null;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 새로 나오는 칸 k(= _from + j)의 화살표 · 칸 진행(0~1)
  (double, double) _prog(int i) {
    if (i < _from) return (1, 1);
    final n = (_shown - _from).clamp(1, 99);
    final j = i - _from;
    final t = (_c.value * n - j).clamp(0.0, 1.0);
    return ((t / .55).clamp(0.0, 1.0), ((t - .45) / .55).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final nodes = widget.spec.nodes;
    final hi = widget.highlighted ?? _tapped;
    return Container(
      key: const ValueKey('causal-chain-card'),
      padding: EdgeInsets.fromLTRB(10, widget.compact ? 6 : 8, 10, 8),
      decoration: BoxDecoration(
        color: CausalColors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CausalColors.tint(widget.accent, .45), width: 1.6),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => LayoutBuilder(builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final horizontal = box.maxWidth / nodes.length >= 96 * scale;
          final cells = <Widget>[];
          for (var i = 0; i < nodes.length; i++) {
            final (arrow, cell) = _prog(i);
            if (i > 0) {
              cells.add(_Arrow(
                key: ValueKey('causal-arrow-$i'),
                progress: i < _shown ? arrow : 0,
                horizontal: horizontal,
                color: CausalColors.role(nodes[i].role),
              ));
            }
            cells.add(i < _shown
                ? Opacity(
                    opacity: cell,
                    child: Transform.scale(
                      scale: .9 + .1 * cell,
                      child: _NodeBox(
                        key: ValueKey('causal-node-$i'),
                        node: nodes[i],
                        selected: hi == i,
                        onTap: () {
                          setState(() => _tapped = _tapped == i ? null : i);
                          widget.onNodeTap?.call(i);
                        },
                      ),
                    ),
                  )
                : _HiddenBox(key: ValueKey('causal-node-hidden-$i'), role: nodes[i].role, inline: !horizontal));
          }
          final detail = (hi != null && hi < _shown) ? nodes[hi].detail : null;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Icon(Icons.link_rounded, size: 18, color: widget.accent),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(widget.spec.title,
                      maxLines: 2, overflow: TextOverflow.ellipsis, style: causalText(14.5, weight: FontWeight.w900)),
                ),
                Text('$_shown/${nodes.length}',
                    key: const ValueKey('causal-chain-count'),
                    style: causalText(12.5, weight: FontWeight.w800, color: CausalColors.inkSoft)),
              ]),
              const SizedBox(height: 6),
              if (horizontal)
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (final w in cells) w is _Arrow ? w : Expanded(child: w),
                  ]),
                )
              else
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: cells),
              if (detail != null) ...[
                const SizedBox(height: 6),
                Container(
                  key: const ValueKey('causal-node-detail'),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: CausalColors.tint(CausalColors.role(nodes[hi!].role)), borderRadius: BorderRadius.circular(10)),
                  child: Text(detail, style: causalText(13.5)),
                ),
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _NodeBox extends StatelessWidget {
  const _NodeBox({super.key, required this.node, required this.selected, required this.onTap});

  final CausalNode node;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = CausalColors.role(node.role);
    return Semantics(
      button: true,
      label: '${causalRoleName(node.role)}: ${node.label}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
          decoration: BoxDecoration(
            color: selected ? CausalColors.tint(c, .28) : CausalColors.tint(c, .10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c, width: selected ? 3 : 1.4),
            boxShadow: selected ? [BoxShadow(color: c.withValues(alpha: .35), blurRadius: 8)] : null,
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(causalRoleName(node.role), style: causalText(11.5, weight: FontWeight.w900, color: c, height: 1.2)),
            Text(node.label, style: causalText(14, weight: FontWeight.w800, height: 1.25)),
          ]),
        ),
      ),
    );
  }
}

class _HiddenBox extends StatelessWidget {
  const _HiddenBox({super.key, required this.role, this.inline = false});

  final CausalRole role;

  /// 세로로 쌓일 때는 한 줄(「원인  ?」)로 줄여 왼쪽 판을 덜 차지한다.
  final bool inline;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CausalColors.line, width: 1.4),
        ),
        child: inline
            ? Row(children: [
                Text(causalRoleName(role), style: causalText(11.5, weight: FontWeight.w900, color: CausalColors.inkSoft, height: 1.2)),
                const SizedBox(width: 10),
                Text('?', style: causalText(14, weight: FontWeight.w800, color: CausalColors.inkSoft, height: 1.25)),
              ])
            : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(causalRoleName(role), style: causalText(11.5, weight: FontWeight.w900, color: CausalColors.inkSoft, height: 1.2)),
                Text('?', style: causalText(14, weight: FontWeight.w800, color: CausalColors.inkSoft, height: 1.25)),
              ]),
      );
}

/// 칸 사이 화살표. [progress]만큼 선이 그려지고 끝에 화살촉이 붙는다.
class _Arrow extends StatelessWidget {
  const _Arrow({super.key, required this.progress, required this.horizontal, required this.color});

  final double progress;
  final bool horizontal;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: horizontal ? 22 : null,
        height: horizontal ? null : 16,
        child: CustomPaint(painter: _ArrowPainter(progress, horizontal, color)),
      );
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.p, this.horizontal, this.color);

  final double p;
  final bool horizontal;
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final faint = Paint()
      ..color = CausalColors.line
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final a = horizontal ? Offset(2, s.height / 2) : Offset(s.width / 2, 1);
    final b = horizontal ? Offset(s.width - 2, s.height / 2) : Offset(s.width / 2, s.height - 1);
    canvas.drawLine(a, b, faint);
    if (p <= 0) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final e = Offset.lerp(a, b, p)!;
    canvas.drawLine(a, e, paint);
    if (p >= .6) {
      final h = horizontal ? const Offset(-6, -5) : const Offset(-5, -6);
      final h2 = horizontal ? const Offset(-6, 5) : const Offset(5, -6);
      canvas.drawLine(e, e + h, paint);
      canvas.drawLine(e, e + h2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter o) => o.p != p || o.horizontal != horizontal || o.color != color;
}
