import 'package:morpheusmath/templates/response/paper_tokens.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 필기판 하단: 인식 · 지우기 · (엔터) · trailing(힌트·정답확인 등)
class AnswerInkControlBar extends StatelessWidget {
  const AnswerInkControlBar({
    super.key,
    required this.recognizing,
    required this.hasInk,
    required this.enabled,
    required this.onRecognize,
    required this.onClear,
    this.showEnterButton = false,
    this.onEnterPressed,
    this.trailing,
    this.packWithTrailing = false,
    this.paper = false,
  });

  final bool recognizing;
  final bool hasInk;
  final bool enabled;
  final VoidCallback? onRecognize;
  final VoidCallback? onClear;
  final bool showEnterButton;
  final VoidCallback? onEnterPressed;
  final Widget? trailing;

  /// 인식·지우기와 trailing 버튼을 오른쪽에 한 묶음으로 붙인다.
  final bool packWithTrailing;
  final bool paper;

  static double barHeight(BuildContext context, {bool hasTrailing = false}) {
    final base = quizSpacing(context, 48).clamp(44.0, 56.0);
    if (!hasTrailing) return base;
    return (base + 8).clamp(52.0, 64.0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final height = barHeight(context, hasTrailing: trailing != null);
    final compact = deviceLayoutOf(context) == DeviceLayout.phone;
    final primary = paper ? PaperTokens.socialAccent : Colors.amber;
    final secondary = paper ? PaperTokens.inkMuted : Colors.white70;
    final labelStyle = TextStyle(fontSize: compact ? 11 : 12);
    final btnHeight = (height - 10).clamp(36.0, 44.0);
    final btnStyle = OutlinedButton.styleFrom(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8, vertical: 4),
      minimumSize: Size(0, btnHeight),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          onPressed: enabled && hasInk && !recognizing ? onRecognize : null,
          icon: recognizing
              ? SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primary.withValues(alpha: 0.9),
                  ),
                )
              : const Icon(Icons.text_fields, size: 16),
          label: Text(
            recognizing ? l10n.answerInkRecognizing : l10n.answerRecognize,
            style: labelStyle,
            overflow: TextOverflow.ellipsis,
          ),
          style: btnStyle.copyWith(
            foregroundColor: WidgetStatePropertyAll(primary),
            side: WidgetStatePropertyAll(
              BorderSide(color: primary.withValues(alpha: 0.45)),
            ),
          ),
        ),
        SizedBox(width: quizSpacing(context, 4)),
        OutlinedButton.icon(
          onPressed: enabled && hasInk ? onClear : null,
          icon: const Icon(Icons.delete_outline, size: 16),
          label: Text(l10n.answerInkClear, style: labelStyle),
          style: btnStyle.copyWith(
            foregroundColor: WidgetStatePropertyAll(secondary),
            side: WidgetStatePropertyAll(
              BorderSide(color: paper ? PaperTokens.border : Colors.white30),
            ),
          ),
        ),
        if (showEnterButton) ...[
          SizedBox(width: quizSpacing(context, 4)),
          AnswerInkEnterButton(
            enabled: enabled,
            onPressed: onEnterPressed,
            height: btnHeight,
          ),
        ],
      ],
    );

    return Container(
      height: height,
      padding: EdgeInsets.symmetric(
        horizontal: quizSpacing(context, 6),
        vertical: quizSpacing(context, 3),
      ),
      decoration: BoxDecoration(
        color: paper ? PaperTokens.card : Colors.white.withValues(alpha: 0.06),
        border: Border(
          top: BorderSide(
            color: paper ? PaperTokens.border : Colors.white24,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (packWithTrailing) const Spacer(),
          if (packWithTrailing)
            controls
          else
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: controls,
                ),
              ),
            ),
          if (trailing != null) ...[
            SizedBox(width: quizSpacing(context, 6)),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// 나머지 입력 등 — R 대신 엔터(↵) 아이콘
class AnswerInkEnterButton extends StatelessWidget {
  const AnswerInkEnterButton({
    super.key,
    required this.enabled,
    required this.onPressed,
    this.height = 36,
  });

  final bool enabled;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? Colors.white12 : Colors.white10,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: height * 1.15,
          height: height,
          child: Icon(
            Icons.keyboard_return,
            size: (height * 0.52).clamp(18.0, 26.0),
            color: enabled ? Colors.amber : Colors.white38,
          ),
        ),
      ),
    );
  }
}
