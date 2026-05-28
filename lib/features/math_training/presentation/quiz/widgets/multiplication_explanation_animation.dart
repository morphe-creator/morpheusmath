import 'package:flutter/material.dart';

/// 곱셈 해설: 3×4 = 3+3+3+3 애니메이션
class MultiplicationExplanationAnimation extends StatefulWidget {
  const MultiplicationExplanationAnimation({
    super.key,
    required this.factor,
    required this.multiplier,
  });

  final int factor;
  final int multiplier;

  @override
  State<MultiplicationExplanationAnimation> createState() =>
      _MultiplicationExplanationAnimationState();
}

class _MultiplicationExplanationAnimationState
    extends State<MultiplicationExplanationAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400 * widget.multiplier + 400),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.factor * widget.multiplier;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final step = (_controller.value * widget.multiplier).floor();
        final shown = List.generate(
          step.clamp(0, widget.multiplier),
          (_) => widget.factor,
        );
        final sum = shown.fold<int>(0, (a, b) => a + b);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${widget.factor} × ${widget.multiplier}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              children: [
                for (var i = 0; i < shown.length; i++) ...[
                  _NumberBubble(value: widget.factor, visible: true),
                  if (i < shown.length - 1)
                    const Text('+', style: TextStyle(color: Colors.white54)),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(
              step >= widget.multiplier
                  ? '${shown.join('+')} = $product'
                  : '= $sum',
              style: const TextStyle(color: Colors.amber, fontSize: 18),
            ),
          ],
        );
      },
    );
  }
}

class _NumberBubble extends StatelessWidget {
  const _NumberBubble({required this.value, required this.visible});

  final int value;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: visible ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.blue.withValues(alpha: 0.35),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.lightBlueAccent),
        ),
        child: Text(
          '$value',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

/// explanation 문자열에서 곱셈 인수 파싱 (예: 3×4 = ...)
(int, int)? parseMultiplicationFactors(String explanation) {
  final match = RegExp(r'(\d+)×(\d+)').firstMatch(explanation);
  if (match == null) return null;
  return (int.parse(match.group(1)!), int.parse(match.group(2)!));
}
