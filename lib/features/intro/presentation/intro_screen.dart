import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/intro/presentation/intro_gate_geometry.dart';
import 'package:morpheusmath/features/settings/presentation/settings_sheet.dart';

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen>
    with TickerProviderStateMixin {
  late final AnimationController _transitionController;
  late final Animation<double> _gateAnimation;
  late final Animation<double> _walkScale;
  late final Animation<double> _fadeAnimation;
  bool _isTransitioning = false;

  static const _entranceBg = 'assets/image/intro/school_entrance_nogate.webp';
  static const _gateSprite = 'assets/image/intro/school_gate_sprite.webp';
  static const _backgroundSize = Size(1672, 941);

  Rect _coverMapped(Size box, Rect normalized) {
    final scale = math.max(
      box.width / _backgroundSize.width,
      box.height / _backgroundSize.height,
    );
    final fitted = Size(
      _backgroundSize.width * scale,
      _backgroundSize.height * scale,
    );
    final origin = Offset(
      (box.width - fitted.width) / 2,
      (box.height - fitted.height) / 2,
    );
    return Rect.fromLTWH(
      origin.dx + normalized.left * fitted.width,
      origin.dy + normalized.top * fitted.height,
      normalized.width * fitted.width,
      normalized.height * fitted.height,
    );
  }

  @override
  void initState() {
    super.initState();
    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _gateAnimation = CurvedAnimation(
      parent: _transitionController,
      curve: const Interval(0.0, 0.62, curve: Curves.easeInOutCubic),
    );
    _walkScale = Tween<double>(begin: 1.0, end: 1.18).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: const Interval(0.28, 0.92, curve: Curves.easeInCubic),
      ),
    );
    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: const Interval(0.55, 1.0, curve: Curves.easeIn),
      ),
    );
  }

  @override
  void dispose() {
    _transitionController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_isTransitioning) return;
    try {
      await HapticFeedback.lightImpact().timeout(const Duration(seconds: 1));
    } catch (_) {}
    if (!mounted) return;
    setState(() => _isTransitioning = true);
    await _transitionController.forward();
    if (!mounted) return;
    context.go(AppRoutes.main);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF87C6E8),
      body: AnimatedBuilder(
        animation: _transitionController,
        builder: (context, _) {
          final fade = _fadeAnimation.value;
          return Opacity(
            opacity: fade,
            child: Transform.scale(
              scale: _walkScale.value,
              alignment: const Alignment(0, 0.18),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final gateRect = _coverMapped(
                    Size(constraints.maxWidth, constraints.maxHeight),
                    const Rect.fromLTRB(0.187, 0.36, 0.801, 0.82),
                  );
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _start,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(_entranceBg, fit: BoxFit.cover),
                              IgnorePointer(
                                child: _AnimatedGate(
                                  asset: _gateSprite,
                                  openProgress: _gateAnimation.value,
                                  gateRect: gateRect,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SafeArea(
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(0, 6, 8, 0),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: '설정',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => showSettingsSheet(context),
                                  icon: Icon(
                                    Icons.settings_outlined,
                                    size: responsiveScaled(
                                      context,
                                      phone: 22,
                                      tablet: 26,
                                    ),
                                    color: Colors.white.withValues(alpha: 0.92),
                                    shadows: const [
                                      Shadow(
                                        color: Color(0x66000000),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AnimatedGate extends StatelessWidget {
  const _AnimatedGate({
    required this.asset,
    required this.openProgress,
    required this.gateRect,
  });

  final String asset;
  final double openProgress;
  final Rect gateRect;

  @override
  Widget build(BuildContext context) {
    final angle = openProgress * math.pi / 2;
    return Stack(
      children: [
        Positioned.fromRect(
          rect: gateRect,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: IntroGateUv.leftPostFlex,
                child: _SpriteSlice(asset: asset, uv: IntroGateUv.leftPost),
              ),
              Expanded(
                flex: IntroGateUv.leftLeafFlex,
                child: Transform(
                  alignment: Alignment.centerLeft,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(-angle),
                  child: _SpriteSlice(asset: asset, uv: IntroGateUv.leftLeaf),
                ),
              ),
              Expanded(
                flex: IntroGateUv.rightLeafFlex,
                child: Transform(
                  alignment: Alignment.centerRight,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(angle),
                  child: _SpriteSlice(asset: asset, uv: IntroGateUv.rightLeaf),
                ),
              ),
              Expanded(
                flex: IntroGateUv.rightPostFlex,
                child: _SpriteSlice(asset: asset, uv: IntroGateUv.rightPost),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One UV window of the gate sprite, already clipped. rotateY wraps this so
/// the other leaf is never in the layer being transformed.
class _SpriteSlice extends StatelessWidget {
  const _SpriteSlice({required this.asset, required this.uv});

  final String asset;
  final Rect uv;

  @override
  Widget build(BuildContext context) {
    final wf = (uv.right - uv.left).clamp(0.001, 1.0);
    final hf = (uv.bottom - uv.top).clamp(0.001, 1.0);
    final alignment = spriteSliceAlignment(uv);
    return ClipRect(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return OverflowBox(
            alignment: alignment,
            minWidth: constraints.maxWidth / wf,
            maxWidth: constraints.maxWidth / wf,
            minHeight: constraints.maxHeight / hf,
            maxHeight: constraints.maxHeight / hf,
            child: Image.asset(
              asset,
              fit: BoxFit.fill,
              width: constraints.maxWidth / wf,
              height: constraints.maxHeight / hf,
              filterQuality: FilterQuality.medium,
            ),
          );
        },
      ),
    );
  }
}
