import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/intro/widgets/jump_rope_animation.dart';
import 'package:morpheusmath/features/intro/widgets/running_animation.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  bool _isTransitioning = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
      value: 1,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_isTransitioning) return;
    setState(() => _isTransitioning = true);
    await _fadeController.reverse();
    if (!mounted) return;
    context.go(AppRoutes.main);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final content = contentSizeOf(context);
    final isTablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    final animSize = (content.shortestSide * (isTablet ? 0.22 : 0.26))
        .clamp(80.0, isTablet ? 180.0 : 140.0);
    final titleBottomGap = content.height * 0.04;
    final startBottomInset = content.height * (isTablet ? 0.08 : 0.1);

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: responsivePadding(context),
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: JumpRopeAnimation(size: animSize),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  l10n.introTitle,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.introTitle(context),
                                ),
                              ),
                              SizedBox(height: titleBottomGap),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: RunningAnimation(size: animSize),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: startBottomInset),
                    child: StarBurstButton(
                      scale: ButtonScale.large,
                      onPressed: _isTransitioning ? null : _start,
                      child: Text(l10n.start),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
