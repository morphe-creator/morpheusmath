import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';

/// 교실 칠판 칸 하나를 눌렀을 때 갈래(예: 초등 · 중등 · 고등)를 고르는 작은 창.
class ClassroomDoorOption<T> {
  const ClassroomDoorOption({
    required this.value,
    required this.label,
    required this.icon,
    this.caption,
    this.key,
  });

  final T value;
  final String label;
  final String? caption;
  final IconData icon;
  final Key? key;
}

abstract final class ClassroomDoorChooser {
  static const _board = Color(0xFF1E3B2F);
  static const _frame = Color(0xFF8A5A2E);
  static const chalk = Color(0xFFF6EED4);

  /// 고른 값을 돌려준다. 바깥이나 「닫기」를 누르면 null.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    String? subtitle,
    required List<ClassroomDoorOption<T>> options,
  }) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '닫기',
      barrierColor: const Color(0x99000000),
      transitionDuration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      pageBuilder: (ctx, anim1, anim2) => _ChooserCard<T>(
        title: title,
        subtitle: subtitle,
        options: options,
      ),
      transitionBuilder: (ctx, anim, secondary, child) {
        if (reduceMotion) return child;
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.88, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _ChooserCard<T> extends StatelessWidget {
  const _ChooserCard({
    required this.title,
    required this.subtitle,
    required this.options,
  });

  final String title;
  final String? subtitle;
  final List<ClassroomDoorOption<T>> options;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 480;
    final maxW = math.min(size.width * 0.86, 620.0);
    final optionH = (size.height * (compact ? 0.34 : 0.22)).clamp(84.0, 150.0);
    final titleSize = compact ? 18.0 : 22.0;
    const chalk = ClassroomDoorChooser.chalk;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                18,
                compact ? 10 : 16,
                18,
                compact ? 10 : 16,
              ),
              decoration: BoxDecoration(
                color: ClassroomDoorChooser._board,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ClassroomDoorChooser._frame, width: 6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x80000000),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 40),
                        Expanded(
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: chalk,
                              fontSize: titleSize,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 40,
                          child: IconButton(
                            key: const ValueKey('door-chooser-close'),
                            tooltip: '닫기',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                            color: chalk.withValues(alpha: 0.8),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: chalk.withValues(alpha: 0.75),
                          fontSize: compact ? 12.5 : 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    SizedBox(height: compact ? 8 : 14),
                    Row(
                      children: [
                        for (var i = 0; i < options.length; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: optionH,
                              child: _OptionTile<T>(
                                option: options[i],
                                compact: compact,
                              ),
                            ),
                          ),
                        ],
                      ],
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

class _OptionTile<T> extends StatelessWidget {
  const _OptionTile({required this.option, required this.compact});

  final ClassroomDoorOption<T> option;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    const chalk = ClassroomDoorChooser.chalk;
    return HubTapObject(
      key: option.key,
      haptic: HubHapticKind.light,
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.of(context).pop(option.value),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0x1AF6EED4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: chalk.withValues(alpha: 0.55), width: 1.4),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(option.icon, color: chalk, size: compact ? 26 : 34),
            SizedBox(height: compact ? 4 : 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                option.label,
                maxLines: 1,
                style: TextStyle(
                  color: chalk,
                  fontSize: compact ? 16 : 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (option.caption != null) ...[
              SizedBox(height: compact ? 2 : 4),
              Flexible(
                child: Text(
                  option.caption!,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: chalk.withValues(alpha: 0.72),
                    fontSize: compact ? 11 : 12.5,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
