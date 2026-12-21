import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 풀이요령 힌트 — 정답확인 버튼 옆에 배치
class SolutionHintButton extends StatelessWidget {
  const SolutionHintButton({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.horong = false,
  });

  final VoidCallback onPressed;
  final bool enabled;
  final bool horong;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StarBurstButton(
      scale: ButtonScale.small,
      onPressed: enabled ? onPressed : null,
      backgroundColor: Colors.amber.withValues(alpha: 0.14),
      borderColor: Colors.amber.withValues(alpha: 0.55),
      padding: EdgeInsets.symmetric(
        horizontal: scaledSpacing(context, 10),
        vertical: scaledSpacing(context, 7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lightbulb_outline,
            size: scaled(context, 15),
            color: Colors.amber.shade100,
          ),
          SizedBox(width: scaledSpacing(context, 4)),
          Text(
            horong ? '호롱이에게 도움 요청' : l10n.solutionHintButton,
            style: TextStyle(
              color: Colors.amber.shade100,
              fontSize: scaledFont(context, 12),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
