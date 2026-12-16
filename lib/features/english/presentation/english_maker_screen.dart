import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/mlkit_translation_service.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/presentation/english_data_production_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_problem_production_list_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_quick_ai_studio_screen.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 영어문제 제작소 메인.
/// 문제데이터 · 문제 · 빠른 AI 분석소를 한눈에 고르는 1행 3열 화면이다.
class EnglishMakerScreen extends ConsumerStatefulWidget {
  const EnglishMakerScreen({super.key});

  @override
  ConsumerState<EnglishMakerScreen> createState() => _EnglishMakerScreenState();
}

class _EnglishMakerScreenState extends ConsumerState<EnglishMakerScreen> {
  @override
  void initState() {
    super.initState();
    // Earliest proactive ML Kit model preload for all English production flows.
    // "애초에 ML Kit를 설치하고 시작되도록" — when user enters the English maker,
    // we kick off the (one-time ~30-45MB) on-device EN/KO translation model download
    // in the background so that later "ML" buttons (in 어휘력 강화, passage ML translate, etc.)
    // have zero or minimal wait. Safe and idempotent.
    MlKitTranslationService().ensureModelsDownloaded(wifiOnly: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.englishMakerTitle),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: const [WalletStarAppBarAction(focus: StarKind.yellow)],
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: scaledSpacing(context, 12)),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final gap = constraints.maxWidth < 700 ? 8.0 : 16.0;
                      return Row(
                        key: const ValueKey('english-maker-studio-row'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _StudioSelectorCard(
                              key: const ValueKey(
                                'english-maker-data-studio',
                              ),
                              title: l10n.englishMakerDataStudio,
                              icon: Icons.edit_note_outlined,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const EnglishDataProductionScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          SizedBox(width: gap),
                          Expanded(
                            child: _StudioSelectorCard(
                              key: const ValueKey(
                                'english-maker-problem-studio',
                              ),
                              title: l10n.englishMakerProblemStudio,
                              icon: Icons.assignment_outlined,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const EnglishProblemProductionListScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          SizedBox(width: gap),
                          Expanded(
                            child: _StudioSelectorCard(
                              key: const ValueKey(
                                'english-maker-quick-ai-studio',
                              ),
                              title: '빠른 AI 분석소',
                              icon: Icons.bolt,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const EnglishQuickAiStudioScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: scaledSpacing(context, 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 간단한 선택 카드 위젯
class _StudioSelectorCard extends StatelessWidget {
  const _StudioSelectorCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: scaledSpacing(context, 12),
          vertical: scaledSpacing(context, 16),
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: relativeShortSide(context, 0.09, min: 34, max: 54),
              color: Colors.amberAccent,
            ),
            SizedBox(height: scaledSpacing(context, 12)),
            Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
