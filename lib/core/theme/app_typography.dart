import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

enum ButtonScale { small, medium, large }

/// 앱 전역 타이포·버튼 크기 토큰
abstract final class AppTypography {
  static const fontFallback = [
    'Roboto',
    'Noto Sans KR',
    'Noto Sans JP',
    'Noto Sans SC',
    'sans-serif',
  ];

  static TextTheme darkTextTheme() {
    const base = TextTheme(
      displayLarge: TextStyle(
        fontSize: 56,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.5,
        height: 1,
        color: Colors.white,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: Colors.white,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: Colors.white,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: Colors.white,
      ),
      titleSmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: Colors.white,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: Colors.white,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: Colors.white,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: Colors.white70,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: Colors.white,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: Colors.white,
      ),
      labelSmall: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: Colors.white70,
      ),
    );
    return base.apply(fontFamilyFallback: fontFallback);
  }

  static TextStyle appBarTitle(BuildContext context) {
    return TextStyle(
      fontSize: responsiveScaled(context, phone: 16, tablet: 18),
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    );
  }

  static TextStyle hubButtonLabel(BuildContext context) {
    return TextStyle(
      fontSize: responsiveScaled(context, phone: 14, tablet: 20),
      fontWeight: FontWeight.w600,
      height: 1.25,
    );
  }

  static TextStyle introTitle(BuildContext context) {
    return TextStyle(
      fontSize: responsiveScaled(context, phone: 35, tablet: 46),
      fontWeight: FontWeight.w900,
      color: Colors.white,
      letterSpacing: -0.2,
      height: 1.12,
      shadows: [
        Shadow(
          color: const Color(0xFFFFB347).withValues(alpha: 0.75),
          blurRadius: 12,
          offset: const Offset(0, 2),
        ),
        Shadow(
          color: Colors.black.withValues(alpha: 0.35),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  static TextStyle chalkLabel(BuildContext context) {
    return TextStyle(
      color: Colors.white.withValues(alpha: 0.62),
      fontSize: responsiveScaled(context, phone: 12, tablet: 13),
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
    );
  }

  static TextStyle chalkTitle(BuildContext context) {
    return TextStyle(
      color: Colors.white,
      fontSize: responsiveScaled(context, phone: 14, tablet: 16),
      fontWeight: FontWeight.w700,
      height: 1.25,
    );
  }

  static TextStyle gradeLetter(BuildContext context, {required Color color}) {
    return TextStyle(
      color: color,
      fontSize: responsiveScaled(context, phone: 56, tablet: 88),
      fontWeight: FontWeight.w900,
      height: 0.95,
      letterSpacing: -2,
    );
  }

  static TextStyle gradeScore(BuildContext context) {
    return TextStyle(
      color: Colors.white,
      fontSize: responsiveScaled(context, phone: 28, tablet: 44),
      fontWeight: FontWeight.w800,
      height: 1,
      letterSpacing: -0.5,
    );
  }

  static TextStyle statLabel(BuildContext context) {
    return TextStyle(
      color: Colors.white.withValues(alpha: 0.68),
      fontSize: responsiveScaled(context, phone: 12, tablet: 13),
      fontWeight: FontWeight.w500,
    );
  }

  static TextStyle statValue(BuildContext context) {
    return TextStyle(
      color: Colors.white,
      fontSize: responsiveScaled(context, phone: 13, tablet: 14),
      fontWeight: FontWeight.w700,
    );
  }

  static TextStyle buttonLabel(
    BuildContext context, {
    ButtonScale scale = ButtonScale.medium,
  }) {
    final phoneSize = switch (scale) {
      ButtonScale.small => 12.0,
      ButtonScale.medium => 13.0,
      ButtonScale.large => 17.0,
    };
    final tabletSize = switch (scale) {
      ButtonScale.small => 13.0,
      ButtonScale.medium => 14.0,
      ButtonScale.large => 19.0,
    };
    return TextStyle(
      fontSize: responsiveScaled(context, phone: phoneSize, tablet: tabletSize),
      fontWeight: FontWeight.w600,
      height: 1.15,
    );
  }

  static EdgeInsets buttonPadding(
    BuildContext context, {
    ButtonScale scale = ButtonScale.medium,
  }) {
    return switch (scale) {
      ButtonScale.small => EdgeInsets.symmetric(
        horizontal: responsiveScaled(context, phone: 10, tablet: 12),
        vertical: responsiveScaled(context, phone: 5, tablet: 6),
      ),
      ButtonScale.medium => EdgeInsets.symmetric(
        horizontal: responsiveScaled(context, phone: 14, tablet: 16),
        vertical: responsiveScaled(context, phone: 8, tablet: 9),
      ),
      ButtonScale.large => EdgeInsets.symmetric(
        horizontal: responsiveScaled(context, phone: 30, tablet: 38),
        vertical: responsiveScaled(context, phone: 14, tablet: 17),
      ),
    };
  }

  static double buttonRadius(ButtonScale scale) => switch (scale) {
    ButtonScale.small => 10,
    ButtonScale.medium => 12,
    ButtonScale.large => 18,
  };
}
