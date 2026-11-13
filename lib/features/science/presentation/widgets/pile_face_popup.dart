import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 질량 슬라이더를 움직일 때 한 명만, 줌 인→아웃 얼굴.
class PileFacePopup extends StatefulWidget {
  const PileFacePopup({
    super.key,
    required this.eun,
    required this.heavy,
    required this.onFinished,
  });

  final bool eun;
  final bool heavy;
  final VoidCallback onFinished;

  static const eunCurious = 'assets/image/cast/expr/eunseol/pile_curious.webp';
  static const eunHeavy = 'assets/image/cast/expr/eunseol/pile_heavy.webp';
  static const heukCurious = 'assets/image/cast/expr/heukseol/pile_curious.webp';
  static const heukHeavy = 'assets/image/cast/expr/heukseol/pile_heavy.webp';
  static const eunExcited = 'assets/image/cast/expr/eunseol/excited.webp';
  static const eunStrain = 'assets/image/cast/expr/eunseol/strain.webp';
  static const heukExcited = 'assets/image/cast/expr/heukseol/excited.webp';
  static const heukStrain = 'assets/image/cast/expr/heukseol/strain.webp';

  @override
  State<PileFacePopup> createState() => _PileFacePopupState();
}

class _PileFacePopupState extends State<PileFacePopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.7, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 48,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.12, end: 0.85)
            .chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 52,
      ),
    ]).animate(_c);
    _fade = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 22,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 40),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 38,
      ),
    ]).animate(_c);
    _c.forward().whenComplete(widget.onFinished);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String get _src {
    if (widget.eun) {
      return widget.heavy ? PileFacePopup.eunHeavy : PileFacePopup.eunCurious;
    }
    return widget.heavy ? PileFacePopup.heukHeavy : PileFacePopup.heukCurious;
  }

  String get _fallback {
    if (widget.eun) {
      return widget.heavy ? PileFacePopup.eunStrain : PileFacePopup.eunExcited;
    }
    return widget.heavy ? PileFacePopup.heukStrain : PileFacePopup.heukExcited;
  }

  @override
  Widget build(BuildContext context) {
    final short = MediaQuery.sizeOf(context).shortestSide;
    final width = (short * 0.62).clamp(168.0, 320.0);
    final height = width * 2 / 3;
    final ring = widget.eun ? const Color(0xFF80CBC4) : const Color(0xFFFFB74D);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          return Opacity(
            opacity: _fade.value.clamp(0.0, 1.0),
            child: Center(
              child: Transform.scale(
                scale: _scale.value,
                child: child,
              ),
            ),
          );
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: ring.withValues(alpha: 0.45),
                blurRadius: 28,
                spreadRadius: 4,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: width,
              height: height,
              child: ColoredBox(
                color: LabChrome.navyDeep,
                child: Image.asset(
                  _src,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.12),
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (context, error, stack) => Image.asset(
                    _fallback,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.12),
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
