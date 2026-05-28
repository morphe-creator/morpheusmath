import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/sequence_formula_hint.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 왼쪽 문제 영역 위 풀이요령 팝업 — 바깥 터치 시 닫힘
class SolutionHintPopup extends StatelessWidget {
  const SolutionHintPopup({
    super.key,
    required this.text,
    required this.onDismiss,
    this.diagram,
  });

  final String text;
  final VoidCallback onDismiss;
  final Widget? diagram;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: Colors.black.withValues(alpha: 0.52),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onDismiss,
        child: SafeArea(
          child: Align(
            alignment: Alignment.centerLeft,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                scaledSpacing(context, 12),
                scaledSpacing(context, 8),
                scaledSpacing(context, 36),
                scaledSpacing(context, 8),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: scaled(context, 320).clamp(220.0, 400.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SequenceFormulaHint(text: text),
                    if (diagram != null) diagram!,
                    SizedBox(height: scaledSpacing(context, 8)),
                    Text(
                      l10n.solutionHintTapToClose,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: scaledFont(context, 10),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
