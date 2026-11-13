import 'package:flutter/material.dart';

/// 휴대폰(가로)과 태블릿(가로) 레이아웃 분기.
enum DeviceLayout { phone, tablet }

/// Layout rule for every classroom / learning screen: LEFT/RIGHT panes.
///
/// The app is landscape-locked, so learning screens never split top/bottom
/// on a landscape window unless a single pane would be narrower than
/// [kLearningSideBySideMinWidth]. The decision uses fixed logical pixels (not
/// scaled by the window) so a device does not flip layouts because of insets
/// or density.
const double kLearningSideBySideMinWidth = 480;

/// Portrait windows (portrait-locked input screens only) keep a wider limit.
const double kLearningPortraitSideBySideMinWidth = 720;

/// true => stack panes top/bottom (fallback only); false => left/right.
bool shouldStackLearningLayout({
  required Size screenSize,
  required double availableWidth,
}) {
  final isLandscape = screenSize.width >= screenSize.height;
  final minWidth = isLandscape
      ? kLearningSideBySideMinWidth
      : kLearningPortraitSideBySideMinWidth;
  return availableWidth < minWidth;
}

/// Convenience for screens: true => use left/right (Row) panes.
bool useSideBySideLearningLayout(BuildContext context, double availableWidth) {
  return !shouldStackLearningLayout(
    screenSize: MediaQuery.sizeOf(context),
    availableWidth: availableWidth,
  );
}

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

double fontDeviceScale(BuildContext context) =>
    deviceLayoutOf(context) == DeviceLayout.tablet ? 2.0 : 1.0;

double fontScale(BuildContext context) =>
    layoutScale(context) * fontDeviceScale(context);

/// [base] × [layoutScale]
double scaled(BuildContext context, double base) =>
    base * layoutScale(context);

/// 폰트·여백 등에 공통 적용
double scaledFont(BuildContext context, double base) =>
    base * fontScale(context);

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

/// 화면의 짧은 변을 기준으로 UI 크기를 계산한다.
///
/// 가로·세로 방향이 바뀌거나 태블릿의 해상도가 달라도 같은 비율로
/// 보이게 하되, 너무 작거나 커지는 것을 막기 위해 범위를 제한한다.
double relativeShortSide(
  BuildContext context,
  double fraction, {
  required double min,
  required double max,
}) {
  return (MediaQuery.sizeOf(context).shortestSide * fraction)
      .clamp(min, max)
      .toDouble();
}

/// SafeArea를 제외한 콘텐츠 세로 길이를 기준으로 UI 높이를 계산한다.
double relativeContentHeight(
  BuildContext context,
  double fraction, {
  required double min,
  required double max,
}) {
  return (contentSizeOf(context).height * fraction).clamp(min, max).toDouble();
}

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
  return base * 1.2 * fontScale(context);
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
    fontSize: baseFontSize * 0.8 * fontScale(context),
    height: height ?? 1.45,
  );
}

double quizSpacing(BuildContext context, double base) =>
    scaledSpacing(context, base);

EdgeInsets quizFramePadding(BuildContext context) =>
    scaledInsetsAll(context, 12);

double quizPaneGap(BuildContext context) => quizSpacing(context, 12);
