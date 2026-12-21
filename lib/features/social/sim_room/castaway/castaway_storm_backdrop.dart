import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The original web intro supplies separate sky, ship and near-wave images.
class CastawayStormBackdrop extends StatefulWidget {
  const CastawayStormBackdrop({super.key});

  static const path = 'assets/images/social_sim/castaway/intro/';

  @override
  State<CastawayStormBackdrop> createState() => _CastawayStormBackdropState();
}

class _CastawayStormBackdropState extends State<CastawayStormBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 8600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
      _clock.value = 0;
    } else if (!_clock.isAnimating && !_clock.isCompleted) {
      _clock.forward();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  static Widget _image(String name, BoxFit fit) => Image.asset(
    '${CastawayStormBackdrop.path}$name.webp',
    fit: fit,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => const SizedBox.expand(),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      final narrow = width < 640;
      return IgnorePointer(
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Color(0xff18394f)),
              _image('storm', BoxFit.cover),
              Positioned(
                top: height * .10,
                left: width * (narrow ? .11 : .18),
                width: width * (narrow ? .77 : .65),
                height: height * .78,
                child: AnimatedBuilder(
                  animation: _clock,
                  child: _image('ship', BoxFit.contain),
                  builder: (context, child) {
                    final phase = _clock.value * 4 * math.pi;
                    return Transform.translate(
                      offset: Offset(2 * math.sin(phase), 4 * math.cos(phase)),
                      child: Transform.rotate(
                        angle: -0.0698 * math.cos(phase),
                        alignment: const Alignment(.04, .36),
                        child: child,
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                bottom: -height * .03,
                left: -width * .09,
                width: width * 1.19,
                height: height * (narrow ? .43 : .46),
                child: AnimatedBuilder(
                  animation: _clock,
                  child: _image('wave', BoxFit.fill),
                  builder: (context, child) {
                    final phase = _clock.value * (8600 / 3800) * 2 * math.pi;
                    return Transform.translate(
                      offset: Offset(
                        width * .012 * math.sin(phase),
                        height * .013 * math.cos(phase),
                      ),
                      child: child,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
