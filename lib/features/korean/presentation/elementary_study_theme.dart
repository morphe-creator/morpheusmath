import 'package:flutter/material.dart';

import 'package:morpheusmath/core/theme/app_typography.dart';

/// 별관 학습창은 밝은 바탕이다.
/// 앱의 어두운 테마가 제목과 버튼 글자를 흰색으로 두지 않게 한다.
ThemeData elementaryLightStudyTheme() {
  const ink = Color(0xFF12345B);
  // 흰 글자와 4.5:1 이상(이전 287BC1은 4.47:1이라 살짝 모자랐다).
  const primary = Color(0xFF2272B5);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: primary,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: ink,
      );
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamilyFallback: AppTypography.fontFallback,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
    iconTheme: const IconThemeData(color: ink),
    appBarTheme: const AppBarTheme(
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
      iconTheme: IconThemeData(color: ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
  );
}
