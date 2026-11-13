import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';

/// 영어 생산소 — 해상도 비율 폰트·패딩 + [FittedBox]로 버튼 오버플로우 방지.
class EnglishResponsiveOutlinedButton extends StatelessWidget {
  const EnglishResponsiveOutlinedButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.style,
    this.forceVertical = false,
  });

  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final ButtonStyle? style;
  final bool forceVertical;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final vertical =
            forceVertical || constraints.maxWidth < scaled(context, 148);
        final iconSize = scaled(context, vertical ? 22 : 18);
        final labelStyle = AppTypography.buttonLabel(
          context,
          scale: ButtonScale.small,
        );
        final padding = EdgeInsets.symmetric(
          horizontal: scaledSpacing(context, 8),
          vertical: scaledSpacing(context, vertical ? 8 : 9),
        );
        final minHeight = scaled(context, vertical ? 58 : 46);

        final labelWidget = FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: labelStyle,
          ),
        );

        final content = vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: iconSize),
                  SizedBox(height: scaledSpacing(context, 4)),
                  labelWidget,
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: iconSize),
                  SizedBox(width: scaledSpacing(context, 6)),
                  Flexible(child: labelWidget),
                ],
              );

        return OutlinedButton(
          onPressed: onPressed,
          style: (style ?? const ButtonStyle()).merge(
            OutlinedButton.styleFrom(
              padding: padding,
              minimumSize: Size(0, minHeight),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          child: content,
        );
      },
    );
  }
}

/// 좁은 하단 툴바용 — 여러 개 나란히 배치해도 글자가 비율로 줄어듦.
class EnglishResponsiveCompactButton extends StatelessWidget {
  const EnglishResponsiveCompactButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.style,
    this.foregroundColor,
    this.borderColor,
    this.maxLines = 2,
    this.footer,
  });

  final VoidCallback? onPressed;
  final String label;
  final ButtonStyle? style;
  final Color? foregroundColor;
  final Color? borderColor;
  final int maxLines;

  /// [label] 아래 한 줄 (예: 별 아이콘 + 개수). 글자 크기는 [label]과 같고,
  /// [FittedBox] 안에 함께 들어가 좁은 폭에서도 넘치지 않는다.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTypography.buttonLabel(
      context,
      scale: ButtonScale.small,
    );
    final padding = EdgeInsets.symmetric(
      horizontal: scaledSpacing(context, 6),
      vertical: scaledSpacing(context, 10),
    );
    final minHeight = scaled(context, 46);

    return OutlinedButton(
      onPressed: onPressed,
      style: (style ??
              OutlinedButton.styleFrom(
                foregroundColor: foregroundColor,
                side: borderColor != null
                    ? BorderSide(color: borderColor!)
                    : null,
              ))
          .merge(
        OutlinedButton.styleFrom(
          padding: padding,
          minimumSize: Size(0, minHeight),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: footer == null
            ? Text(
                label,
                textAlign: TextAlign.center,
                maxLines: maxLines,
                style: labelStyle.copyWith(height: 1.2),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: maxLines,
                    style: labelStyle.copyWith(height: 1.2),
                  ),
                  DefaultTextStyle.merge(
                    style: labelStyle.copyWith(height: 1.2),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: (labelStyle.fontSize ?? 14) * 1.15,
                      ),
                      child: footer!,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// 노랑 별 아이콘 + 개수 (`⭐ 1`). 앱 공통 별 아이콘(`Icons.star_rounded` +
/// [StarKind.color])을 써서 지갑 배지와 같은 모양으로 보인다.
class EnglishStarCostLabel extends StatelessWidget {
  const EnglishStarCostLabel({
    super.key,
    required this.cost,
    this.kind = StarKind.yellow,
  });

  final int cost;
  final StarKind kind;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, color: kind.color),
        const SizedBox(width: 2),
        Text('$cost'),
      ],
    );
  }
}

/// [ElevatedButton.icon] 대체 — 해상도 비율 적용.
class EnglishResponsiveElevatedButton extends StatelessWidget {
  const EnglishResponsiveElevatedButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.style,
  });

  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final iconSize = scaled(context, 18);
    final labelStyle = AppTypography.buttonLabel(
      context,
      scale: ButtonScale.small,
    );
    final padding = EdgeInsets.symmetric(
      horizontal: scaledSpacing(context, 12),
      vertical: scaledSpacing(context, 10),
    );

    return ElevatedButton(
      onPressed: onPressed,
      style: (style ?? const ButtonStyle()).merge(
        ElevatedButton.styleFrom(
          padding: padding,
          minimumSize: Size(0, scaled(context, 44)),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize),
          SizedBox(width: scaledSpacing(context, 6)),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: labelStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}