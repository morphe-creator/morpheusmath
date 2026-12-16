import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 로비 문패 톤 — 네이비·크림·틸. Material 보라 버튼 대신 쓴다.
abstract final class LabChrome {
  static const Color navy = Color(0xFF1B2A4A);
  static const Color navyDeep = Color(0xFF12182C);
  static const Color cream = Color(0xFFF4E8C8);
  static const Color creamSoft = Color(0xFFFFF6E4);
  static const Color teal = Color(0xFF2A9D8F);
  static const Color tealDeep = Color(0xFF1D7A70);

  /// 크림 글자가 올라가는 선택·강조 면. [teal]은 크림과 3.1:1이라 면에는 쓰지 않는다.
  /// (크림 F4E8C8 4.9:1 · FFF6E4 5.4:1)
  static const Color tealFill = Color(0xFF1A7068);
  static const Color ink = Color(0xFF1B2A4A);

  static TextStyle titleStyle(BuildContext context) => TextStyle(
        color: cream,
        fontSize: scaledFont(context, 17),
        fontWeight: FontWeight.w800,
        height: 1.25,
      );

  static TextStyle labelStyle(BuildContext context) => TextStyle(
        color: creamSoft,
        fontSize: scaledFont(context, 13.5),
        fontWeight: FontWeight.w700,
        height: 1.3,
      );

  static TextStyle hintStyle(BuildContext context) => TextStyle(
        color: cream.withValues(alpha: 0.72),
        fontSize: scaledFont(context, 13),
        fontWeight: FontWeight.w600,
        height: 1.3,
      );

  static BoxDecoration panel({Color? fill}) => BoxDecoration(
        color: (fill ?? navyDeep).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cream.withValues(alpha: 0.38)),
      );

  static TabBar tabBar({
    required TabController controller,
    required List<String> labels,
  }) {
    return TabBar(
      controller: controller,
      isScrollable: false,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: const BoxDecoration(
        color: tealFill,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      labelColor: creamSoft,
      unselectedLabelColor: cream.withValues(alpha: 0.72),
      labelStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      dividerColor: cream.withValues(alpha: 0.2),
      tabs: [for (final label in labels) Tab(text: label)],
    );
  }
}

class LabFilledButton extends StatelessWidget {
  const LabFilledButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final child = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: LabChrome.navy,
        disabledBackgroundColor: LabChrome.navy.withValues(alpha: 0.38),
        foregroundColor: LabChrome.cream,
        disabledForegroundColor: LabChrome.cream.withValues(alpha: 0.45),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        textStyle: TextStyle(
          fontSize: scaledFont(context, 15),
          fontWeight: FontWeight.w800,
        ),
        side: const BorderSide(color: LabChrome.teal, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    return expanded ? SizedBox(width: double.infinity, child: child) : child;
  }
}

class LabOutlinedButton extends StatelessWidget {
  const LabOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final child = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: LabChrome.cream,
        disabledForegroundColor: LabChrome.cream.withValues(alpha: 0.4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        textStyle: TextStyle(
          fontSize: scaledFont(context, 15),
          fontWeight: FontWeight.w800,
        ),
        side: BorderSide(
          color: onPressed == null
              ? LabChrome.cream.withValues(alpha: 0.22)
              : LabChrome.cream.withValues(alpha: 0.72),
          width: 1.4,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    return expanded ? SizedBox(width: double.infinity, child: child) : child;
  }
}

class LabAccentButton extends StatelessWidget {
  const LabAccentButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: LabChrome.tealFill,
        disabledBackgroundColor: LabChrome.tealFill.withValues(alpha: 0.35),
        foregroundColor: LabChrome.creamSoft,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        textStyle: TextStyle(
          fontSize: scaledFont(context, 16),
          fontWeight: FontWeight.w900,
        ),
        side: const BorderSide(color: LabChrome.cream, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
