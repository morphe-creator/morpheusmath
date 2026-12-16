/// 과학·사회·정보 공용 종이 화면(O/X · 자료해석 · 실전) 색과 라이트 테마.
///
/// 앱 전체 테마는 다크(흰 글자)라서, 종이색 바탕 위에 그대로 얹으면 색을 직접
/// 주지 않은 글자(AppBar 제목 · 표 · 힌트 · 자료판)가 흰색으로 묻힌다.
/// [PaperTheme.of]로 화면 최상단을 한 번 감싸면 모든 기본 글자가 [PaperTokens.ink]로
/// 나온다. 글자·면 쌍은 역학과 에너지 EyChrome과 같은 WCAG AA 4.5:1 이상 팔레트다
/// (test/assessment_screen_paper_theme_test.dart).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class PaperTokens {
  // 면
  static const bg = Color(0xFFF6F1E7);
  static const card = Color(0xFFFFFBF4);
  static const subtleSurface = Color(0xFFF9F4EA);
  static const tableHeader = Color(0xFFEDE4D3);
  static const border = Color(0xFFD4C4A8);
  static const divider = Color(0xFFE7DCC8);

  // 글자
  static const ink = Color(0xFF2A241C);
  static const inkMuted = Color(0xFF5A4E40);
  static const inkDisabled = Color(0xFF9C8F7E);

  // 상태: 선택(첫 터치 · 확정 전)
  static const selectedBg = Color(0xFFE4F0F2);
  static const selectedBorder = Color(0xFF1F4E5F);
  static const selectedInk = Color(0xFF1F4E5F);

  // 상태: 정답
  static const correctBg = Color(0xFFE5F4EC);
  static const correctBorder = Color(0xFF2E7D32);
  static const correctInk = Color(0xFF1B5E20);

  // 상태: 오답(내 답)
  static const wrongBg = Color(0xFFF8E4DC);
  static const wrongBorder = Color(0xFFC62828);
  static const wrongInk = Color(0xFF9A2A1A);

  // 과목 포인트 색: 진행 막대 · 탭 밑줄 · 과목 배지 · 다음 버튼에만 쓴다.
  static const scienceAccent = Color(0xFF1F6F62);
  static const socialAccent = Color(0xFF1E4D8C);
  static const informaticsAccent = Color(0xFF2F6B3A);

  /// WCAG 대비(1~21).
  static double contrast(Color a, Color b) {
    final x = a.computeLuminance();
    final y = b.computeLuminance();
    return x >= y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
  }
}

/// 보기 칸 상태.
enum PaperChoiceState { idle, selected, recorded, correct, wrong }

extension PaperChoiceStateColors on PaperChoiceState {
  Color get fill => switch (this) {
    PaperChoiceState.idle => PaperTokens.card,
    PaperChoiceState.selected ||
    PaperChoiceState.recorded => PaperTokens.selectedBg,
    PaperChoiceState.correct => PaperTokens.correctBg,
    PaperChoiceState.wrong => PaperTokens.wrongBg,
  };

  Color get edge => switch (this) {
    PaperChoiceState.idle => PaperTokens.border,
    PaperChoiceState.selected ||
    PaperChoiceState.recorded => PaperTokens.selectedBorder,
    PaperChoiceState.correct => PaperTokens.correctBorder,
    PaperChoiceState.wrong => PaperTokens.wrongBorder,
  };

  Color get tone => switch (this) {
    PaperChoiceState.idle => PaperTokens.ink,
    PaperChoiceState.selected ||
    PaperChoiceState.recorded => PaperTokens.selectedInk,
    PaperChoiceState.correct => PaperTokens.correctInk,
    PaperChoiceState.wrong => PaperTokens.wrongInk,
  };

  String? get chip => switch (this) {
    PaperChoiceState.idle => null,
    PaperChoiceState.selected => '선택',
    PaperChoiceState.recorded => '내 답',
    PaperChoiceState.correct => '✓ 정답',
    PaperChoiceState.wrong => '✕ 내 답',
  };
}

abstract final class PaperTheme {
  /// 다크 앱 테마 위에서도 종이 화면 글자가 진하게 나오는 라이트 테마.
  /// 글꼴(textTheme 글꼴)은 바깥 테마의 것을 그대로 쓴다.
  static ThemeData of(
    BuildContext context, {
    Color accent = PaperTokens.scienceAccent,
  }) {
    final base = Theme.of(context);
    const ink = PaperTokens.ink;
    final scheme = ColorScheme.light(
      primary: accent,
      onPrimary: Colors.white,
      primaryContainer: Color.alphaBlend(
        accent.withValues(alpha: .12),
        PaperTokens.card,
      ),
      onPrimaryContainer: ink,
      secondary: PaperTokens.selectedBorder,
      onSecondary: Colors.white,
      secondaryContainer: PaperTokens.selectedBg,
      onSecondaryContainer: ink,
      tertiary: PaperTokens.socialAccent,
      onTertiary: Colors.white,
      error: PaperTokens.wrongInk,
      onError: Colors.white,
      surface: PaperTokens.card,
      onSurface: ink,
      onSurfaceVariant: PaperTokens.inkMuted,
      surfaceContainerLowest: PaperTokens.card,
      surfaceContainerLow: PaperTokens.subtleSurface,
      surfaceContainer: PaperTokens.subtleSurface,
      surfaceContainerHigh: PaperTokens.tableHeader,
      surfaceContainerHighest: PaperTokens.subtleSurface,
      outline: PaperTokens.border,
      outlineVariant: PaperTokens.divider,
      surfaceTint: Colors.transparent,
    );
    final text = base.textTheme.apply(
      bodyColor: ink,
      displayColor: ink,
      decorationColor: ink,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return ThemeData(
      useMaterial3: base.useMaterial3,
      brightness: Brightness.light,
      colorScheme: scheme,
      textTheme: text,
      primaryTextTheme: base.primaryTextTheme.apply(
        bodyColor: ink,
        displayColor: ink,
      ),
      platform: base.platform,
      visualDensity: base.visualDensity,
      materialTapTargetSize: base.materialTapTargetSize,
      splashFactory: base.splashFactory,
      pageTransitionsTheme: base.pageTransitionsTheme,
      scaffoldBackgroundColor: PaperTokens.bg,
      canvasColor: PaperTokens.bg,
      cardColor: PaperTokens.card,
      dividerColor: PaperTokens.divider,
      disabledColor: PaperTokens.inkDisabled,
      hintColor: PaperTokens.inkMuted,
      iconTheme: const IconThemeData(color: ink),
      appBarTheme: AppBarTheme(
        backgroundColor: PaperTokens.bg,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: ink),
        actionsIconTheme: const IconThemeData(color: ink),
        titleTextStyle: (text.titleLarge ?? const TextStyle()).copyWith(
          color: ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        shape: const Border(bottom: BorderSide(color: PaperTokens.divider)),
      ),
      cardTheme: const CardThemeData(
        color: PaperTokens.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: PaperTokens.border),
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: const WidgetStatePropertyAll(PaperTokens.tableHeader),
        dataRowColor: const WidgetStatePropertyAll(PaperTokens.card),
        headingTextStyle: (text.bodyMedium ?? const TextStyle()).copyWith(
          color: ink,
          fontWeight: FontWeight.w800,
        ),
        dataTextStyle: (text.bodyMedium ?? const TextStyle()).copyWith(
          color: ink,
        ),
        dividerThickness: 1,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        textColor: ink,
        collapsedTextColor: ink,
        iconColor: accent,
        collapsedIconColor: PaperTokens.inkMuted,
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        shape: const Border(),
        collapsedShape: const Border(),
      ),
      listTileTheme: const ListTileThemeData(
        textColor: ink,
        iconColor: PaperTokens.inkMuted,
      ),
      dividerTheme: const DividerThemeData(
        color: PaperTokens.divider,
        thickness: 1,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        side: const BorderSide(color: PaperTokens.inkMuted, width: 1.5),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: PaperTokens.divider,
      ),
      tooltipTheme: const TooltipThemeData(
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
        textStyle: TextStyle(color: Colors.white, fontSize: 13),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: PaperTokens.tableHeader,
          disabledForegroundColor: PaperTokens.inkMuted,
          minimumSize: const Size(88, 48),
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          disabledForegroundColor: PaperTokens.inkDisabled,
          side: const BorderSide(color: PaperTokens.border),
          minimumSize: const Size(72, 48),
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: PaperTokens.selectedInk),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
    );
  }
}

/// 종이 화면 글자 크기 단계(가− / 100% / 가+). 기기에 저장한다.
abstract final class PaperTextScale {
  static const List<double> steps = [0.8, 0.9, 1.0, 1.15, 1.3, 1.5, 1.7];
  static const double normal = 1.0;
  static const String prefsKey = 'paper_ui_v1:assessment_text_scale';

  static double sanitize(double? value) {
    if (value == null || value.isNaN || value.isInfinite) return normal;
    var best = steps.first;
    for (final step in steps) {
      if ((value - step).abs() < (value - best).abs()) best = step;
    }
    return best;
  }

  static double up(double value) {
    final v = sanitize(value);
    return steps.firstWhere((s) => s > v + 1e-9, orElse: () => steps.last);
  }

  static double down(double value) {
    final v = sanitize(value);
    return steps.lastWhere((s) => s < v - 1e-9, orElse: () => steps.first);
  }

  static Future<double> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return sanitize(prefs.getDouble(prefsKey));
    } catch (_) {
      return normal;
    }
  }

  static Future<void> save(double value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(prefsKey, sanitize(value));
    } catch (_) {
      // 화면 배율은 유지하고 저장만 건너뛴다.
    }
  }
}

/// 상단 바의 「가− 100% 가+」 단추.
class PaperTextScaleButtons extends StatelessWidget {
  const PaperTextScaleButtons({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final v = PaperTextScale.sanitize(value);
    final canDown = v > PaperTextScale.steps.first + 1e-9;
    final canUp = v < PaperTextScale.steps.last - 1e-9;
    final percent = '${(v * 100).round()}%';
    Widget glyph({
      required String id,
      required String label,
      required String tip,
      required bool on,
      required double next,
      required double size,
    }) => Tooltip(
      message: tip,
      child: InkWell(
        key: ValueKey(id),
        borderRadius: BorderRadius.circular(8),
        onTap: on ? () => onChanged(next) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: on ? PaperTokens.ink : PaperTokens.inkDisabled,
                fontSize: size,
                fontWeight: FontWeight.w900,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: PaperTokens.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: PaperTokens.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          glyph(
            id: 'paper-scale-down',
            label: '가−',
            tip: '글자 작게',
            on: canDown,
            next: PaperTextScale.down(v),
            size: 13,
          ),
          Semantics(
            label: '글자 크기 $percent',
            child: Text(
              percent,
              key: const ValueKey('paper-scale-value'),
              style: const TextStyle(
                color: PaperTokens.inkMuted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          glyph(
            id: 'paper-scale-up',
            label: '가+',
            tip: '글자 크게',
            on: canUp,
            next: PaperTextScale.up(v),
            size: 16,
          ),
        ],
      ),
    );
  }
}
