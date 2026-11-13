import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/korean/presentation/korean_data_production_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_passage_list_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_tree_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 국어학습소 — 지문 데이터 생산 / 문제 생산 진입
class KoreanHubScreen extends StatelessWidget {
  const KoreanHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(l10n.mainKoreanTraining),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: '메인 로비로 돌아가기',
            onPressed: () => context.go(AppRoutes.main),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                _StudioCard(
                  title: '초등 한글학습소',
                  description: '유치원·초등 1~2학년을 위한 자음·모음 듣기와 글자 만들기',
                  icon: Icons.auto_stories_outlined,
                  color: const Color(0xFF8DE8FF),
                  onTap: () => context.push(AppRoutes.koreanHangul),
                ),
                const SizedBox(height: 14),
                _StudioCard(
                  title: '국어 어휘훈련소',
                  description: '초등 고학년부터 고등학교까지 학년별 핵심 어휘를 익혀요.',
                  icon: Icons.translate_rounded,
                  color: const Color(0xFF66D9C1),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const KoreanVocabularyTreeScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _StudioCard(
                  title: l10n.koreanGrammarStudio,
                  description: l10n.koreanGrammarStudioDesc,
                  icon: Icons.menu_book_outlined,
                  color: const Color(0xFFFFF59D),
                  onTap: () => context.push(AppRoutes.koreanGrammar),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _StudioCard(
                        title: l10n.koreanProblemStudio,
                        description: l10n.koreanProblemStudioDesc,
                        icon: Icons.assignment_outlined,
                        color: Colors.tealAccent,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const KoreanPassageListScreen(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _StudioCard(
                        title: l10n.koreanDataStudio,
                        description: l10n.koreanDataStudioDesc,
                        icon: Icons.document_scanner_outlined,
                        color: Colors.lightGreenAccent,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const KoreanDataProductionScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StudioCard extends StatelessWidget {
  const _StudioCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(scaledSpacing(context, 16)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: scaled(context, 32)),
              SizedBox(height: scaledSpacing(context, 10)),
              Text(
                title,
                style: TextStyle(
                  color: const Color(0xFF12345B),
                  fontSize: scaledFont(context, 16),
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: scaledSpacing(context, 6)),
              Text(
                description,
                style: TextStyle(
                  color: const Color(0xFF294966),
                  fontSize: scaledFont(context, 12),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
