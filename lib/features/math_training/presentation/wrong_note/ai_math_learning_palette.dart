import 'package:flutter/material.dart';

/// Light learning-room colors scoped to the AI math studio and list.
abstract final class AiMathLearningPalette {
  static const canvas = Color(0xFFF0F7FF);
  static const surface = Colors.white;
  static const ink = Color(0xFF142D48);
  static const muted = Color(0xFF435A74);
  static const blue = Color(0xFF174F8C);
  static const sky = Color(0xFFE2F0FF);
  static const border = Color(0xFF8DA9C5);
  static const pausedText = Color(0xFF4F6275);
  static const pausedFill = Color(0xFFDCE7F2);

  static ThemeData theme(BuildContext context) {
    final parent = Theme.of(context);
    final scheme = const ColorScheme.light(
      primary: blue,
      onPrimary: Colors.white,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: muted,
      secondaryContainer: sky,
      onSecondaryContainer: ink,
      outline: border,
      error: Color(0xFFA12832),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      textTheme: parent.textTheme.apply(bodyColor: ink, displayColor: ink),
      appBarTheme: const AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: blue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: pausedFill,
          disabledForegroundColor: pausedText,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: blue,
          disabledForegroundColor: pausedText,
          side: const BorderSide(color: border),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: blue,
          disabledForegroundColor: pausedText,
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: surface,
        selectedColor: sky,
        labelStyle: TextStyle(color: ink),
        secondaryLabelStyle: TextStyle(color: ink),
        checkmarkColor: blue,
        side: BorderSide(color: border),
      ),
    );
  }

  static BoxDecoration card({Color color = surface}) => BoxDecoration(
    color: color,
    border: Border.all(color: border),
    borderRadius: BorderRadius.circular(16),
  );
}
