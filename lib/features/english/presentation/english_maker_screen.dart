import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/mlkit_translation_service.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/presentation/english_data_production_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_problem_production_list_screen.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';


/// 영어문제 제작소 메인
/// 이제는 두 스튜디오를 선택하는 selector 역할만 함.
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
                const SizedBox(height: 20),

                // 상단 선택: (왼쪽) 문제데이터 생산소 → (오른쪽) 문제 생산소
                Row(
                  children: [
                    Expanded(
                      child: _StudioSelectorCard(
                        title: l10n.englishMakerDataStudio,
                        description: l10n.englishMakerDataStudioDesc,
                        icon: Icons.edit_note_outlined,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const EnglishDataProductionScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _StudioSelectorCard(
                        title: l10n.englishMakerProblemStudio,
                        description: l10n.englishMakerProblemStudioDesc,
                        icon: Icons.assignment_outlined,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const EnglishProblemProductionListScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    l10n.englishMakerHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ),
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
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Colors.amberAccent),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
