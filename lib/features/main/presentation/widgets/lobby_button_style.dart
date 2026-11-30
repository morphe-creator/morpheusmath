import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';

/// 1층 '스타트 테스트' 버튼과 같은 로비 크롬 토큰.
///
/// 원본 [_ViewportChip]과 동일한 색·테두리·모서리·글자·잉크 스플래시를 쓴다.
/// 시작 테스트 버튼에는 BoxShadow가 없어서 그림자는 넣지 않는다.
class LobbyChromeStyle {
  LobbyChromeStyle._();

  static const Color fill = Color(0xCC3A2A18);
  static const Color border = Color(0xFFD4A574);
  static const Color icon = Color(0xFFFFE082);
  static const Color label = Color(0xFFF6EED4);
  static const Color splash = Color(0x33FFFFFF);
  static const Color highlight = Color(0x1AFFFFFF);
  static const double borderWidth = 1.4;
  static const double radiusSize = 8;
  static const BorderRadius radius = BorderRadius.all(
    Radius.circular(radiusSize),
  );

  /// 선택된 도크 칸. 채우기는 같고 테두리만 아이콘 금색으로 밝힌다.
  static const Color selectedBorder = icon;

  static const TextStyle labelStyle = TextStyle(
    color: label,
    fontWeight: FontWeight.w800,
    fontSize: 12,
    height: 1,
  );

  static BoxDecoration decoration({bool selected = false}) {
    return BoxDecoration(
      color: fill,
      borderRadius: radius,
      border: Border.all(
        color: selected ? selectedBorder : border,
        width: borderWidth,
      ),
    );
  }

  /// 80% 채우기를 [backdrop] 위에 올린 실제 배경색. 대비 계산용.
  static Color fillOver(Color backdrop) {
    const a = 0xCC / 255.0;
    return Color.fromARGB(
      255,
      (0x3A * a + backdrop.r * 255.0 * (1 - a)).round(),
      (0x2A * a + backdrop.g * 255.0 * (1 - a)).round(),
      (0x18 * a + backdrop.b * 255.0 * (1 - a)).round(),
    );
  }
}

/// 스타트 테스트와 같은 모양의 로비 버튼. 누름 효과는 [HubTapObject]다.
class LobbyChromeButton extends StatelessWidget {
  const LobbyChromeButton({
    super.key,
    required this.onTap,
    this.icon,
    this.label,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.selected = false,
    this.enabled = true,
    this.haptic = HubHapticKind.selection,
    this.badge,
    this.expandColumn = false,
  });

  final VoidCallback? onTap;
  final IconData? icon;
  final String? label;
  final Widget? child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final bool selected;
  final bool enabled;
  final HubHapticKind haptic;
  final Widget? badge;
  final bool expandColumn;

  @override
  Widget build(BuildContext context) {
    final body = child ?? _defaultBody();
    Widget button = HubTapObject(
      enabled: enabled,
      haptic: haptic,
      borderRadius: LobbyChromeStyle.radius,
      onTap: onTap,
      child: DecoratedBox(
        decoration: LobbyChromeStyle.decoration(selected: selected),
        child: Padding(
          padding:
              padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: body,
        ),
      ),
    );
    if (width != null || height != null) {
      button = SizedBox(width: width, height: height, child: button);
    }
    if (badge == null) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(top: -4, right: -4, child: badge!),
      ],
    );
  }

  Widget _defaultBody() {
    final iconWidget = icon == null
        ? null
        : Icon(icon, color: LobbyChromeStyle.icon, size: 16);
    final text = label == null
        ? null
        : Text(label!, maxLines: 1, style: LobbyChromeStyle.labelStyle);
    if (expandColumn) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (iconWidget != null) Expanded(child: FittedBox(child: iconWidget)),
          if (iconWidget != null && text != null) const SizedBox(height: 2),
          if (text != null) FittedBox(child: text),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ?iconWidget,
        if (iconWidget != null && text != null) const SizedBox(width: 4),
        ?text,
      ],
    );
  }
}

/// 누르지 않는 크롬 상자(이동 막대 배경, 프로필 글자 등).
class LobbyChromeBox extends StatelessWidget {
  const LobbyChromeBox({
    super.key,
    required this.child,
    this.selected = false,
    this.padding,
  });

  final Widget child;
  final bool selected;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LobbyChromeStyle.decoration(selected: selected),
      child: Padding(
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: child,
      ),
    );
  }
}
