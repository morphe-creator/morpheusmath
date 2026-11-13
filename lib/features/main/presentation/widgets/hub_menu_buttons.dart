import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';

class HubButtonData {
  const HubButtonData({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
}

List<Widget> hubButtonRows({
  required BuildContext context,
  required double gap,
  required double buttonHeight,
  required List<HubButtonData> buttons,
}) {
  final rows = <Widget>[];
  for (var i = 0; i < buttons.length; i += 2) {
    if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
    final left = buttons[i];
    final right = i + 1 < buttons.length ? buttons[i + 1] : null;
    rows.add(
      Row(
        children: [
          Expanded(
            child: HubMenuButton(
              label: left.label,
              icon: left.icon,
              height: buttonHeight,
              onPressed: left.onPressed,
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            child: right == null
                ? const SizedBox.shrink()
                : HubMenuButton(
                    label: right.label,
                    icon: right.icon,
                    height: buttonHeight,
                    onPressed: right.onPressed,
                  ),
          ),
        ],
      ),
    );
  }
  return rows;
}

class HubMenuButton extends StatelessWidget {
  const HubMenuButton({
    super.key,
    required this.label,
    required this.icon,
    required this.height,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final double height;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final onSurface = colorScheme.onSurface;
    final isTablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    final iconSize = responsiveScaled(context, phone: 28, tablet: 40);
    final labelSize = responsiveScaled(context, phone: 15, tablet: 20);
    final hPad = responsiveScaled(context, phone: 14, tablet: 22);
    final iconGap = responsiveScaled(context, phone: 10, tablet: 14);

    return SizedBox(
      width: double.infinity,
      height: height,
      child: StarBurstButton(
        onPressed: onPressed,
        scale: isTablet ? ButtonScale.large : ButtonScale.medium,
        padding: EdgeInsets.symmetric(
          horizontal: responsiveScaled(context, phone: 8, tablet: 12),
          vertical: responsiveScaled(context, phone: 6, tablet: 8),
        ),
        borderRadius: isTablet ? 16 : 12,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: hPad,
            vertical: responsiveScaled(context, phone: 4, tablet: 6),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: iconSize,
                color: onSurface.withValues(alpha: 0.95),
              ),
              SizedBox(width: iconGap),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.hubButtonLabel(context).copyWith(
                      fontSize: labelSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
