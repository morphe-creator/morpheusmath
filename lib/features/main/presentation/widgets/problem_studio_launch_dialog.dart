import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/english/presentation/english_maker_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_quick_ai_studio_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 영어교실 「영어문제 제작소」 진입 팝업.
///
/// 영어교실 안에서는 국어 학습소(국어학습실) 바로가기를 두지 않는다.
/// (국어는 1층 로비의 「국어학습실」에서 들어간다)
class ProblemStudioLaunchDialog extends StatelessWidget {
  const ProblemStudioLaunchDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => const ProblemStudioLaunchDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const accent = Color(0xFF7DD3FC);

    return CosmicDialogShell(
      title: l10n.mainEnglishMaker,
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
            title: l10n.englishMakerTitle,
            description: l10n.englishMakerHint,
            icon: Icons.auto_stories_outlined,
            accentColor: Colors.amberAccent,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EnglishMakerScreen()),
              );
            },
          ),
          const SizedBox(height: 12),
          _StudioOptionCard(
            title: '⚡ 빠른 AI 분석소',
            description: '지문만 붙여넣으면 분석 + 문제세트·학원형 워크북 + Word를 한 번에',
            icon: Icons.bolt,
            accentColor: const Color(0xFFFFD54F),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EnglishQuickAiStudioScreen()),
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
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accentColor.withValues(alpha: 0.35)),
                ),
                child: Icon(icon, color: accentColor, size: 28),
              ),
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