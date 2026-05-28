import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/coming_soon_dialog.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/settings/presentation/settings_sheet.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class MainHubScreen extends ConsumerWidget {
  const MainHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final layout = deviceLayoutOf(context);
    final isTablet = layout == DeviceLayout.tablet;
    final content = contentSizeOf(context);
    final pad = responsivePadding(context);

    final leftWidth = content.width * (isTablet ? 0.36 : 0.44);
    final gap = content.height * 0.022;
    final buttonHeight =
        ((content.height - gap * 3) / 4).clamp(48.0, content.height * 0.24);
    final settingsTop = content.height * 0.02;
    final settingsRight = content.width * 0.015;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: pad,
                child: Row(
                  children: [
                    SizedBox(
                      width: leftWidth,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _HubButton(
                            label: l10n.mainMathTraining,
                            icon: Icons.calculate_outlined,
                            height: buttonHeight,
                            onPressed: () => context.go(AppRoutes.mathTraining),
                          ),
                          SizedBox(height: gap),
                          _HubButton(
                            label: l10n.mainWordTraining,
                            icon: Icons.menu_book_outlined,
                            height: buttonHeight,
                            onPressed: () => context.go(AppRoutes.wordTraining),
                          ),
                          SizedBox(height: gap),
                          _HubButton(
                            label: l10n.mainGrammar,
                            icon: Icons.spellcheck_outlined,
                            height: buttonHeight,
                            onPressed: () => showComingSoonDialog(context),
                          ),
                          SizedBox(height: gap),
                          _HubButton(
                            label: l10n.mainPractice,
                            icon: Icons.sports_martial_arts_outlined,
                            height: buttonHeight,
                            onPressed: () => showComingSoonDialog(context),
                          ),
                        ],
                      ),
                    ),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ),
              Positioned(
                top: settingsTop,
                right: settingsRight,
                child: StarBurstButton(
                  onPressed: () => showSettingsSheet(context),
                  scale: ButtonScale.small,
                  padding: EdgeInsets.all(scaledSpacing(context, 10)),
                  borderRadius: 10,
                  child: Icon(
                    Icons.settings_outlined,
                    size: scaledFont(context, 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HubButton extends StatelessWidget {
  const _HubButton({
    required this.label,
    required this.icon,
    required this.height,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final double height;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: StarBurstButton(
        onPressed: onPressed,
        scale: ButtonScale.medium,
        padding: EdgeInsets.symmetric(horizontal: scaledSpacing(context, 18)),
        borderRadius: 12,
        child: Row(
          children: [
            Icon(icon, size: scaledFont(context, 22)),
            SizedBox(width: scaledSpacing(context, 12)),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.hubButtonLabel(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
