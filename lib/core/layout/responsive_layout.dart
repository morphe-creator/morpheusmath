import 'package:flutter/material.dart';

/// 휴대폰(가로)과 태블릿(가로) 레이아웃 분기.
enum DeviceLayout { phone, tablet }

/// 기준 해상도 — 가로 모드 짧은 변·긴 변 (dp)
const double kLayoutRefShortSide = 360;
const double kLayoutRefLongSide = 640;

DeviceLayout deviceLayoutOf(BuildContext context) {
  final shortestSide = MediaQuery.sizeOf(context).shortestSide;
  return shortestSide >= 600 ? DeviceLayout.tablet : DeviceLayout.phone;
}

double responsiveValue({
  required BuildContext context,
  required double phone,
  required double tablet,
}) {
  return deviceLayoutOf(context) == DeviceLayout.tablet ? tablet : phone;
}

/// 현재 화면 크기 ÷ 기준 해상도 (0.68~1.15)
double layoutScale(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  final byShort = size.shortestSide / kLayoutRefShortSide;
  final byLong = size.longestSide / kLayoutRefLongSide;
  return ((byShort + byLong) / 2).clamp(0.68, 1.15);
}

/// [base] × [layoutScale]
double scaled(BuildContext context, double base) =>
    base * layoutScale(context);

/// 폰트·여백 등에 공통 적용
double scaledFont(BuildContext context, double base) => scaled(context, base);

double scaledSpacing(BuildContext context, double base) => scaled(context, base);

/// phone/tablet 선택 후 해상도 비율 적용
double responsiveScaled(
  BuildContext context, {
  required double phone,
  required double tablet,
}) {
  return responsiveValue(context: context, phone: phone, tablet: tablet) *
      layoutScale(context);
}

EdgeInsets responsivePadding(BuildContext context) {
  return EdgeInsets.all(responsiveScaled(context, phone: 16, tablet: 28));
}

/// 가로·세로 화면 크기 대비 비율 (0~1)
double screenWidthFraction(BuildContext context, double fraction) =>
    MediaQuery.sizeOf(context).width * fraction;

double screenHeightFraction(BuildContext context, double fraction) =>
    MediaQuery.sizeOf(context).height * fraction;

/// 패딩·SafeArea 제외한 콘텐츠 영역
Size contentSizeOf(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  final pad = MediaQuery.paddingOf(context);
  return Size(
    size.width - pad.left - pad.right,
    size.height - pad.top - pad.bottom,
  );
}

EdgeInsets scaledInsetsAll(BuildContext context, double base) =>
    EdgeInsets.all(scaledSpacing(context, base));

// --- 퀴즈 전용 (layoutScale과 동일) ---

double quizContentScale(BuildContext context) => layoutScale(context);

double quizQuestionFontSize(
  BuildContext context, {
  double base = 20,
}) {
  return base * 1.2 * layoutScale(context);
}

TextStyle quizQuestionTextStyle(
  BuildContext context, {
  double baseFontSize = 20,
  double? height,
  Color color = Colors.white,
  FontWeight fontWeight = FontWeight.bold,
}) {
  return TextStyle(
    color: color,
    fontSize: quizQuestionFontSize(context, base: baseFontSize),
    fontWeight: fontWeight,
    height: height ?? 1.4,
  );
}

TextStyle quizSecondaryTextStyle(
  BuildContext context, {
  double baseFontSize = 13,
  double? height,
  Color? color,
}) {
  return TextStyle(
    color: color ?? Colors.white.withValues(alpha: 0.85),
    fontSize: baseFontSize * 0.8 * layoutScale(context),
    height: height ?? 1.45,
  );
}

double quizSpacing(BuildContext context, double base) =>
    scaledSpacing(context, base);

EdgeInsets quizFramePadding(BuildContext context) =>
    scaledInsetsAll(context, 12);

double quizPaneGap(BuildContext context) => quizSpacing(context, 12);
