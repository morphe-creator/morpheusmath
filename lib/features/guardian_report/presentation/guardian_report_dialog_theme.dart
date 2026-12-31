import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';

/// Local notebook-style modal theme; does not change app-wide themes or permissions.
abstract final class GuardianReportDialogTheme {
  static const paper = Color(0xFFFFFBF4);
  static const ink = Color(0xFF2A241C);
  static const seal = Color(0xFF1F4E5F);
  static const edge = Color(0xFFD4C4A8);
  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(seedColor: seal, brightness: Brightness.light).copyWith(
      primary: seal, onPrimary: Colors.white, surface: paper, onSurface: ink,
      onSurfaceVariant: const Color(0xFF5A4E40), outline: edge,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme,
      fontFamilyFallback: AppTypography.fontFallback);
    return base.copyWith(
      dialogTheme: const DialogThemeData(
        backgroundColor: paper, surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22)), side: BorderSide(color: edge)),
        titleTextStyle: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w800, height: 1.3, fontFamilyFallback: AppTypography.fontFallback),
        contentTextStyle: TextStyle(color: ink, fontSize: 15, height: 1.4, fontFamilyFallback: AppTypography.fontFallback),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: const Size(0,48), tapTargetSize: MaterialTapTargetSize.padded)),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(0,48), tapTargetSize: MaterialTapTargetSize.padded)),
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    );
  }
}

/// Explicitly installs the light theme *inside* the root modal route, even when
/// called from State.context above the light report page Theme widget.
Future<T?> showGuardianReportDialog<T>({required BuildContext context, required WidgetBuilder builder}) => showDialog<T>(
  context: context,
  builder: (ctx) => Theme(data: GuardianReportDialogTheme.theme(), child: Builder(builder: builder)),
);
