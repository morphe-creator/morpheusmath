import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/korean/presentation/korean_data_production_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_quick_ai_studio_screen.dart';
import 'package:morpheusmath/features/korean/presentation/korean_passage_list_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 국어학습실의 비문학 분석실 진입 시 분석실과 데이터 생산소를 선택하는 팝업.
class KoreanPassageStudioLaunchDialog extends StatelessWidget {
  const KoreanPassageStudioLaunchDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => const KoreanPassageStudioLaunchDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const accent = Colors.tealAccent;

    return CosmicDialogShell(
      title: '비문학 분석실',
      accentColor: accent,
      maxWidth: 440,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: CosmicDialogShell.cancelButtonStyle,
          child: Text(l10n.cancel),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StudioOptionCard(
            title: l10n.koreanProblemStudio,
            description: l10n.koreanProblemStudioDesc,
            icon: Icons.assignment_outlined,
            accentColor: Colors.tealAccent,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const KoreanPassageListScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _StudioOptionCard(
            title: '⚡ 빠른 비문학 분석',
            description: '지문 붙여넣기·사진 → 문단 분석 + 문제세트 + Word·PDF 한 번에',
            icon: Icons.bolt,
            accentColor: Colors.amberAccent,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const KoreanQuickAiStudioScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _StudioOptionCard(
            title: l10n.koreanDataStudio,
            description: l10n.koreanDataStudioDesc,
            icon: Icons.document_scanner_outlined,
            accentColor: Colors.lightGreenAccent,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const KoreanDataProductionScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StudioOptionCard extends StatelessWidget {
  const _StudioOptionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accentColor.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              Icon(icon, color: accentColor, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: accentColor.withValues(alpha: 0.85),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
