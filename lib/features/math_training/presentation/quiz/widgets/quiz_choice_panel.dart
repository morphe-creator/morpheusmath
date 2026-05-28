import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 객관식 번호 선택 (1~N)
class QuizChoicePanel extends StatelessWidget {
  const QuizChoicePanel({
    super.key,
    required this.optionCount,
    required this.enabled,
    required this.onSelected,
    this.selected,
  });

  final int optionCount;
  final bool enabled;
  final ValueChanged<int> onSelected;
  final int? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.multipleChoiceHint(optionCount),
          style: TextStyle(
            color: Colors.amber.withValues(alpha: 0.9),
            fontSize: scaledFont(context, 11),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: scaledSpacing(context, 8)),
        Wrap(
          spacing: scaledSpacing(context, 8),
          runSpacing: scaledSpacing(context, 8),
          children: [
            for (var i = 1; i <= optionCount; i++)
              StarBurstButton(
                scale: ButtonScale.small,
                onPressed: enabled ? () => onSelected(i) : null,
                backgroundColor: selected == i
                    ? Colors.lightGreenAccent.withValues(alpha: 0.35)
                    : Colors.white.withValues(alpha: 0.12),
                borderColor: selected == i
                    ? Colors.lightGreenAccent
                    : Colors.white30,
                padding: EdgeInsets.symmetric(
                  horizontal: scaledSpacing(context, 14),
                  vertical: scaledSpacing(context, 10),
                ),
                child: Text(
                  '$i',
                  style: TextStyle(
                    fontSize: scaledFont(context, 16),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
