import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';

/// 별을 받았을 때 한 번 커지고 반짝인 뒤 멈추는 팝업.
class StarRewardPopup extends StatefulWidget {
  const StarRewardPopup({
    super.key,
    required this.kind,
    required this.amount,
    required this.subtitle,
  });

  final StarKind kind;
  final int amount;
  final String subtitle;

  static Future<void> show(
    BuildContext context, {
    required StarKind kind,
    required int amount,
    required String subtitle,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) =>
          StarRewardPopup(kind: kind, amount: amount, subtitle: subtitle),
    );
  }

  @override
  State<StarRewardPopup> createState() => _StarRewardPopupState();
}

class _StarRewardPopupState extends State<StarRewardPopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    return Dialog(
      backgroundColor: const Color(0xFF142033),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: kind.color.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 96,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = Curves.easeOutBack.transform(_controller.value);
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      for (var i = 0; i < 6; i++)
                        _sparkle(i, _controller.value),
                      Transform.scale(
                        scale: 0.55 + 0.45 * t,
                        child: Icon(
                          Icons.star_rounded,
                          size: 54,
                          color: kind.color,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Text(
              '${kind.labelKo} ${widget.amount}개를 받았습니다',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, height: 1.4),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('확인'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sparkle(int index, double t) {
    final angle = (math.pi * 2 * index) / 6 - math.pi / 2;
    final travel = 18 + 28 * t;
    final fade = t < 0.15 ? t / 0.15 : (1 - t).clamp(0.0, 1.0);
    return Transform.translate(
      offset: Offset(math.cos(angle) * travel, math.sin(angle) * travel),
      child: Opacity(
        opacity: fade,
        child: Icon(Icons.auto_awesome, size: 14, color: widget.kind.color),
      ),
    );
  }
}
