/// 대비 카드: 헷갈리는 두 개념을 같은 상황에서 나란히(넓으면 양쪽, 좁으면 넘겨 보기) 본다.
///
/// 넓은 칸에서는 두 쪽이 양옆에서 밀려 들어오고, 좁은 칸에서는 위 탭으로 바꾸면 옆으로 넘어간다.
/// 움직임 줄이기면 바로 보인다.
library;

import 'package:flutter/material.dart';

import 'causal_specs.dart';
import 'causal_style.dart';

class CausalContrastCard extends StatefulWidget {
  const CausalContrastCard({super.key, required this.spec, this.reduceMotion, this.accent = const Color(0xFFE0703A), this.sideBySideMin = 430});

  final CausalContrastSpec spec;
  final bool? reduceMotion;
  final Color accent;

  /// 이 폭 이상이면 양쪽을 나란히 놓는다.
  final double sideBySideMin;

  @override
  State<CausalContrastCard> createState() => _CausalContrastCardState();
}

class _CausalContrastCardState extends State<CausalContrastCard> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: kCausalSlide * 1.6);
  int _side = 0;
  bool _forward = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (causalReduceMotion(context, widget.reduceMotion)) {
      _in.value = 1;
    } else if (_in.value == 0 && !_in.isAnimating) {
      _in.forward();
    }
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.spec;
    final rm = causalReduceMotion(context, widget.reduceMotion);
    return Container(
      key: const ValueKey('causal-contrast-card'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: CausalColors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CausalColors.tint(widget.accent, .45), width: 1.6),
      ),
      child: LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth >= widget.sideBySideMin * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.15);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Icon(Icons.compare_arrows_rounded, size: 18, color: widget.accent),
            const SizedBox(width: 4),
            Expanded(child: Text(s.situation, style: causalText(14, weight: FontWeight.w800))),
          ]),
          const SizedBox(height: 8),
          if (wide)
            AnimatedBuilder(
              animation: _in,
              builder: (context, _) {
                final t = Curves.easeOutCubic.transform(_in.value);
                return IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: FractionalTranslation(translation: Offset(-(1 - t) * .25, 0), child: Opacity(opacity: t, child: _Side(key: const ValueKey('causal-contrast-a'), side: s.a, color: CausalColors.cause)))),
                    const SizedBox(width: 8),
                    Expanded(child: FractionalTranslation(translation: Offset((1 - t) * .25, 0), child: Opacity(opacity: t, child: _Side(key: const ValueKey('causal-contrast-b'), side: s.b, color: const Color(0xFF2F6FB3))))),
                  ]),
                );
              },
            )
          else ...[
            Row(children: [
              for (var i = 0; i < 2; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: GestureDetector(
                    key: ValueKey('causal-contrast-tab-$i'),
                    onTap: () => setState(() {
                      _forward = i > _side;
                      _side = i;
                    }),
                    child: AnimatedContainer(
                      duration: rm ? Duration.zero : const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      decoration: BoxDecoration(
                        color: _side == i ? (i == 0 ? CausalColors.cause : const Color(0xFF2F6FB3)) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: i == 0 ? CausalColors.cause : const Color(0xFF2F6FB3), width: 1.6),
                      ),
                      child: Text(i == 0 ? s.a.title : s.b.title,
                          textAlign: TextAlign.center,
                          style: causalText(14, weight: FontWeight.w900, color: _side == i ? Colors.white : CausalColors.ink)),
                    ),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 6),
            AnimatedSwitcher(
              duration: rm ? Duration.zero : kCausalSlide,
              transitionBuilder: (child, anim) {
                final incoming = child.key == ValueKey('causal-contrast-${_side == 0 ? 'a' : 'b'}');
                final dx = (incoming ? 1 : -1) * (_forward ? 1 : -1) * .35;
                return SlideTransition(position: Tween(begin: Offset(dx, 0), end: Offset.zero).animate(anim), child: FadeTransition(opacity: anim, child: child));
              },
              child: _side == 0
                  ? _Side(key: const ValueKey('causal-contrast-a'), side: s.a, color: CausalColors.cause, showTitle: false)
                  : _Side(key: const ValueKey('causal-contrast-b'), side: s.b, color: const Color(0xFF2F6FB3), showTitle: false),
            ),
          ],
          if (s.punch != null) ...[
            const SizedBox(height: 8),
            Text(s.punch!, key: const ValueKey('causal-contrast-punch'), style: causalText(13.5, weight: FontWeight.w800, color: widget.accent)),
          ],
        ]);
      }),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({super.key, required this.side, required this.color, this.showTitle = true});

  final CausalContrastSide side;
  final Color color;
  final bool showTitle;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        decoration: BoxDecoration(
          color: CausalColors.tint(color, .08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1.6),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          if (showTitle) ...[
            Text(side.title, style: causalText(15, weight: FontWeight.w900, color: color)),
            const SizedBox(height: 4),
          ],
          for (final (k, v) in side.rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text.rich(TextSpan(children: [
                TextSpan(text: '$k  ', style: causalText(12.5, weight: FontWeight.w900, color: color)),
                TextSpan(text: v, style: causalText(13.5)),
              ])),
            ),
          if (side.example != null) ...[
            const SizedBox(height: 2),
            Text('예) ${side.example!}', style: causalText(13, color: CausalColors.inkSoft)),
          ],
        ]),
      );
}
