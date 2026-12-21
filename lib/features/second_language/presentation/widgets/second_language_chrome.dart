/// 제2외국어관 공용 종이 크롬 · 수학 학습소 템플릿 색과 고대비 규칙.
///
/// 앱 전역이 다크 테마라도 밝은 종이 배경 위 글자·아이콘·버튼이 흰색으로 묻히지
/// 않도록 [lightTheme]과 명시적 잉크/면 색을 제공한다.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

/// 종이 노트 바탕과 수학 템플릿(EyChrome) 계열의 고대비 팔레트.
class SecondLanguageChrome {
  SecondLanguageChrome._();

  static const paper = Color(0xFFFBF6EC);
  static const paperCard = Color(0xFFFFFDF7);
  static const paperDeep = Color(0xFFEDE5D6);
  static const line = Color(0xFFD6C9B4);
  static const ink = Color(0xFF2A241C);
  static const inkSoft = Color(0xFF5A5248);

  /// 수학 템플릿 핵심 강조색(진한 청록 남색).
  static const seal = Color(0xFF1F4E5F);
  static const sealPressed = Color(0xFF163A47);

  /// 비활성 버튼도 밝은 종이 위에서 뚜렷이 읽히도록 대비 확보.
  static const disabledFill = Color(0xFFEDE5D6);
  static const disabledInk = Color(0xFF5A4E40);

  /// 호롱이 말풍선(수학 템플릿과 동일).
  static const teacherBubble = Color(0xFFFFF3D0);
  static const teacherInk = Color(0xFF3A2A00);
  static const teacherName = Color(0xFF7A4E00);

  /// 완료/정답 및 주의/재시도 상태 색.
  static const doneBg = Color(0xFFE5F4EC);
  static const doneInk = Color(0xFF1B5E20);
  static const warnBg = Color(0xFFF8E4DC);
  static const warnInk = Color(0xFF9A2A1A);

  static const titleStyle = TextStyle(
    color: ink,
    fontSize: 18,
    fontWeight: FontWeight.w800,
  );

  static const appBarTheme = AppBarTheme(
    backgroundColor: paper,
    foregroundColor: ink,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    iconTheme: IconThemeData(color: ink),
    actionsIconTheme: IconThemeData(color: ink),
    titleTextStyle: titleStyle,
  );

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: seal,
    onPrimary: Colors.white,
    secondary: Color(0xFF2B6CB0),
    onSecondary: Colors.white,
    error: warnInk,
    onError: Colors.white,
    surface: paperCard,
    onSurface: ink,
    surfaceContainerHighest: paperDeep,
    onSurfaceVariant: inkSoft,
    outline: line,
  );

  /// 전역 다크 테마를 차단하고 종이 학습 화면 전용 라이트 테마를 적용한다.
  static ThemeData lightTheme(ThemeData base) {
    return base.copyWith(
      brightness: Brightness.light,
      colorScheme: lightScheme,
      scaffoldBackgroundColor: paper,
      appBarTheme: appBarTheme,
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
      iconTheme: const IconThemeData(color: ink),
      cardTheme: const CardThemeData(
        color: paperCard,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(style: filledButtonStyle()),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: outlinedButtonStyle(),
      ),
      textButtonTheme: TextButtonThemeData(style: textButtonStyle()),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: paperDeep,
        selectedColor: seal,
        labelStyle: const TextStyle(
          color: ink,
          fontWeight: FontWeight.w700,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
        side: const BorderSide(color: line),
      ),
    );
  }

  static ButtonStyle filledButtonStyle({Color background = seal}) => ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return disabledFill;
      if (states.contains(WidgetState.pressed)) return sealPressed;
      return background;
    }),
    foregroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return disabledInk;
      return Colors.white;
    }),
    side: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return const BorderSide(color: line);
      }
      return BorderSide.none;
    }),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(fontWeight: FontWeight.w800),
    ),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  static ButtonStyle outlinedButtonStyle({Color foreground = ink}) =>
      ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabledFill;
          return paperCard;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabledInk;
          return foreground;
        }),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return const BorderSide(color: line, width: 1.2);
          }
          return BorderSide(color: foreground.withValues(alpha: 0.55), width: 1.4);
        }),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontWeight: FontWeight.w800),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

  static ButtonStyle tonalButtonStyle({
    Color background = paperDeep,
    Color foreground = ink,
  }) => ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return disabledFill;
      return background;
    }),
    foregroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return disabledInk;
      return foreground;
    }),
    side: const WidgetStatePropertyAll(BorderSide(color: line, width: 1.2)),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(fontWeight: FontWeight.w800),
    ),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  /// 밝은 바탕 위 TextButton. 비활성일 때도 진한 잉크색이 읽히도록 대비 확보.
  static ButtonStyle textButtonStyle({Color color = ink}) => ButtonStyle(
    foregroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return disabledInk;
      }
      return color;
    }),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(fontWeight: FontWeight.w800),
    ),
  );
}

/// 앱 전역 왼손잡이 설정을 제2외국어 학습 화면에서 안전하게 읽는다.
class SecondLanguageHandedness {
  SecondLanguageHandedness._();

  static bool readFromContext(BuildContext context) {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      return container.read(settingsRepositoryProvider).getLeftHanded();
    } catch (_) {
      return false;
    }
  }
}

/// 수학 학습소 템플릿을 따른 깔끔한 제2외국어 상단 바:
/// 뒤로 · 글씨 크기(가-/가+) · 발음 듣기 · 제목 · 진행 표시(Step N / M) · 추가 액션.
class SecondLanguageStudyAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const SecondLanguageStudyAppBar({
    super.key,
    required this.title,
    this.stepLabel,
    this.onSpeak,
    this.onPrevious,
    this.onNext,
    this.onFontSmaller,
    this.onFontLarger,
    this.previousTooltip = '이전 글자',
    this.nextTooltip = '다음 글자',
    this.actions = const [],
  });

  final String title;
  final String? stepLabel;
  final VoidCallback? onSpeak;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onFontSmaller;
  final VoidCallback? onFontLarger;
  final String previousTooltip;
  final String nextTooltip;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final narrow = (MediaQuery.maybeOf(context)?.size.width ?? 1000) < 600;
    return AppBar(
      backgroundColor: SecondLanguageChrome.paper,
      foregroundColor: SecondLanguageChrome.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      iconTheme: const IconThemeData(color: SecondLanguageChrome.ink),
      actionsIconTheme: const IconThemeData(color: SecondLanguageChrome.ink),
      titleSpacing: 0,
      leading: IconButton(
        key: const ValueKey('second-lang-back'),
        tooltip: '뒤로',
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: Row(
        children: [
          IconButton(
            key: const ValueKey('second-lang-font-smaller'),
            tooltip: '글씨 크기 줄이기',
            visualDensity: VisualDensity.compact,
            onPressed: onFontSmaller,
            icon: _FontSizeLabel(
              '가-',
              color: onFontSmaller == null
                  ? SecondLanguageChrome.disabledInk.withValues(alpha: 0.55)
                  : SecondLanguageChrome.ink,
            ),
          ),
          IconButton(
            key: const ValueKey('second-lang-font-larger'),
            tooltip: '글씨 크기 키우기',
            visualDensity: VisualDensity.compact,
            onPressed: onFontLarger,
            icon: _FontSizeLabel(
              '가+',
              color: onFontLarger == null
                  ? SecondLanguageChrome.disabledInk.withValues(alpha: 0.55)
                  : SecondLanguageChrome.ink,
            ),
          ),
          if (!narrow && onSpeak != null) ...[
            const SizedBox(width: 4),
            OutlinedButton.icon(
              key: const ValueKey('second-lang-top-speak'),
              style: SecondLanguageChrome.outlinedButtonStyle(
                foreground: SecondLanguageChrome.ink,
              ).copyWith(
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                minimumSize: const WidgetStatePropertyAll(Size(0, 34)),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onSpeak,
              icon: const Icon(Icons.volume_up_rounded, size: 17),
              label: const Text('발음 듣기', style: TextStyle(fontSize: 13)),
            ),
          ],
          if (onPrevious != null || onNext != null) ...[
            IconButton(
              key: const ValueKey('second-lang-top-prev'),
              tooltip: previousTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              key: const ValueKey('second-lang-top-next'),
              tooltip: nextTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SecondLanguageChrome.titleStyle,
            ),
          ),
        ],
      ),
      actions: [
        if (!narrow && stepLabel != null)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                stepLabel!,
                key: const ValueKey('second-lang-step-indicator'),
                style: const TextStyle(
                  color: SecondLanguageChrome.inkSoft,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ...actions,
      ],
    );
  }
}

/// 본문 글씨 배율. 시스템 배율에 곱해서 적용한다.
class SecondLanguageFontScale extends InheritedWidget {
  const SecondLanguageFontScale({
    super.key,
    required this.scale,
    required super.child,
  });

  final double scale;

  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SecondLanguageFontScale>()
          ?.scale ??
      1.0;

  @override
  bool updateShouldNotify(SecondLanguageFontScale oldWidget) =>
      oldWidget.scale != scale;
}

Widget withSecondLanguageFontScale(
  BuildContext context,
  double scale,
  Widget child,
) {
  final media = MediaQuery.of(context);
  final base = media.textScaler.scale(10) / 10;
  return SecondLanguageFontScale(
    scale: scale,
    child: MediaQuery(
      data: media.copyWith(textScaler: TextScaler.linear(base * scale)),
      child: child,
    ),
  );
}

class _FontSizeLabel extends StatelessWidget {
  const _FontSizeLabel(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w900,
        color: color,
      ),
    );
  }
}
