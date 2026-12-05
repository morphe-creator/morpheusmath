import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_models.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 역학과 에너지 학습 화면의 종이 크롬. 통합사회 노트 색을 그대로 가져오고
/// ([SocialStudyChrome] 원본은 고치지 않는다), 버튼은 종이용 밝은
/// [ColorScheme]의 on 색만 쓴다. 모든 글자·면 쌍은 WCAG AA 4.5:1 이상이다
/// (`test/physics_ey_button_contrast_test.dart`).
class EyChrome {
  EyChrome._();

  static const paper = SocialStudyChrome.paper;
  static const paperCard = SocialStudyChrome.paperCard;
  static const paperDeep = SocialStudyChrome.paperDeep;
  static const ink = SocialStudyChrome.ink;
  static const inkSoft = SocialStudyChrome.inkSoft;
  static const line = SocialStudyChrome.line;
  static const seal = SocialStudyChrome.seal;

  /// 누른 상태 면(seal보다 어둡다).
  static const sealPressed = Color(0xFF163A47);

  /// 비활성 버튼: 연한 면 + 충분히 어두운 글자(사회 노트의 미달 쌍은 쓰지 않는다).
  static const disabledFill = Color(0xFFEDE5D6);
  static const disabledInk = Color(0xFF5A4E40);

  /// 보기 칸 상태 면(글자는 [ink]).
  static const choiceSelected = Color(0xFFE4F0F2);
  static const choiceCorrect = Color(0xFFE5F4EC);
  static const choiceWrong = Color(0xFFF8E4DC);
  static const correctInk = Color(0xFF1B5E20);
  static const wrongInk = Color(0xFF9A2A1A);

  /// 말풍선(TheoryChatView와 같은 색).
  static const studentBubble = Color(0xFFE6F0FA);
  static const studentInk = Color(0xFF16293B);
  static const studentName = Color(0xFF1565C0);
  static const teacherBubble = Color(0xFFFFF3D0);
  static const teacherInk = Color(0xFF3A2A00);
  static const teacherName = Color(0xFF7A4E00);

  /// 요점 상자: 핵심(빨강) · 왜 그럴까?(초록) · 기억할 것(노랑).
  static const coreBorder = Color(0xFFC62828);
  static const coreFill = Color(0xFFFDECEA);
  static const coreTitle = Color(0xFFC62828);
  static const whyBorder = Color(0xFF2E7D32);
  static const whyFill = Color(0xFFEEF7EE);
  static const whyTitle = Color(0xFF2E7D32);
  static const keyBorder = Color(0xFFE0B000);
  static const keyFill = Color(0xFFFFF8E1);
  static const keyTitle = Color(0xFF6D4C00);

  static Color pointBorder(EyPointKind k) => switch (k) {
    EyPointKind.core => coreBorder,
    EyPointKind.why => whyBorder,
    EyPointKind.key => keyBorder,
  };

  static Color pointFill(EyPointKind k) => switch (k) {
    EyPointKind.core => coreFill,
    EyPointKind.why => whyFill,
    EyPointKind.key => keyFill,
  };

  static Color pointTitle(EyPointKind k) => switch (k) {
    EyPointKind.core => coreTitle,
    EyPointKind.why => whyTitle,
    EyPointKind.key => keyTitle,
  };

  /// 종이 표면용 밝은 스킴. 버튼 글자는 여기의 on 색을 쓴다.
  static const ColorScheme scheme = ColorScheme(
    brightness: Brightness.light,
    primary: seal,
    onPrimary: Colors.white,
    secondary: SocialStudyChrome.peace,
    onSecondary: Colors.white,
    error: Color(0xFF9A2A1A),
    onError: Colors.white,
    surface: paperCard,
    onSurface: ink,
    surfaceContainerHighest: paperDeep,
    onSurfaceVariant: ink,
    outline: line,
  );

  static ThemeData theme(ThemeData base) => base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: paper,
    textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
    iconTheme: const IconThemeData(color: ink),
  );

  /// 채운 버튼(다음·확인 등). 상태마다 면/글자 쌍이 정해져 있다.
  static ButtonStyle filled() => ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith((s) {
      if (s.contains(WidgetState.disabled)) return disabledFill;
      if (s.contains(WidgetState.pressed)) return sealPressed;
      return scheme.primary;
    }),
    foregroundColor: WidgetStateProperty.resolveWith((s) {
      if (s.contains(WidgetState.disabled)) return disabledInk;
      return scheme.onPrimary;
    }),
    side: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.disabled)
          ? const BorderSide(color: line)
          : BorderSide.none,
    ),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 14,
        fontFamily: 'Roboto',
        fontFamilyFallback: AppTypography.fontFallback,
      ),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    minimumSize: const WidgetStatePropertyAll(Size(64, 38)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );

  /// 테두리 버튼(이전·도형 보기 등). 글자는 seal(on paper 8:1).
  static ButtonStyle outlined() => ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith((s) {
      if (s.contains(WidgetState.disabled)) return disabledFill;
      if (s.contains(WidgetState.pressed)) return choiceSelected;
      return paperCard;
    }),
    foregroundColor: WidgetStateProperty.resolveWith((s) {
      if (s.contains(WidgetState.disabled)) return disabledInk;
      return scheme.primary;
    }),
    side: WidgetStateProperty.resolveWith(
      (s) => BorderSide(
        color: s.contains(WidgetState.disabled) ? line : scheme.primary,
        width: 1.2,
      ),
    ),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 14,
        fontFamily: 'Roboto',
        fontFamilyFallback: AppTypography.fontFallback,
      ),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    ),
    minimumSize: const WidgetStatePropertyAll(Size(56, 38)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );

  /// 대비 검사용 상태별 (글자, 면) 쌍.
  static Map<String, (Color, Color)> get contrastPairs => {
    'filled.default': (scheme.onPrimary, scheme.primary),
    'filled.pressed': (scheme.onPrimary, sealPressed),
    'filled.disabled': (disabledInk, disabledFill),
    'outlined.default': (scheme.primary, paperCard),
    'outlined.onPaper': (scheme.primary, paper),
    'outlined.pressed': (scheme.primary, choiceSelected),
    'outlined.disabled': (disabledInk, disabledFill),
    'choice.default': (ink, paperCard),
    'choice.selected': (ink, choiceSelected),
    'choice.correct': (ink, choiceCorrect),
    'choice.wrong': (ink, choiceWrong),
    'feedback.correct': (correctInk, choiceCorrect),
    'feedback.wrong': (wrongInk, choiceWrong),
    'chip.current': (scheme.onPrimary, scheme.primary),
    'chip.other': (ink, paperDeep),
    'bubble.student': (studentInk, studentBubble),
    'bubble.studentName': (studentName, studentBubble),
    'bubble.teacher': (teacherInk, teacherBubble),
    'bubble.teacherName': (teacherName, teacherBubble),
    'point.coreTitle': (coreTitle, coreFill),
    'point.whyTitle': (whyTitle, whyFill),
    'point.keyTitle': (keyTitle, keyFill),
    'point.coreBody': (ink, coreFill),
    'point.whyBody': (ink, whyFill),
    'point.keyBody': (ink, keyFill),
    'body.inkSoft': (inkSoft, paperCard),
  };
}
