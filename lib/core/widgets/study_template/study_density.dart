/// 학년별 내용량에 맞춘 공용 학습 템플릿 배치 변형.
///
/// - [StudyDensity.lower] (초1~2): 큰 그림 + 간결한 본문 + 큰 단추.
///   글씨 크기는 「본문」 하나로 조절한다.
/// - [StudyDensity.upper] (초3~6·중·고): 내용이 많아지는 화면용.
///   가로 화면 좌우 2단(5:5), 스크롤 ▼ 반짝임 안내, 필기 덧칠 허용,
///   글씨 크기는 왼쪽·오른쪽을 따로 조절한다.
///
/// 새 학년·과목은 [StudyTemplateLayout.forGrade]로 고르거나,
/// 프리셋을 [StudyTemplateLayout.copyWith]로 조금씩 바꿔 쓴다.
library;

import 'package:flutter/foundation.dart';

/// 학년별 내용 밀도.
enum StudyDensity {
  /// 초1~2: 큰 그림·큰 단추·짧은 본문.
  lower,

  /// 초3~6·중·고: 많은 본문·2단 분할·스크롤 안내·필기.
  upper;

  /// 학년 번호(초1=1 … 초6=6, 중1=7 … 고3=12)로 밀도를 고른다.
  static StudyDensity forGrade(int grade) =>
      grade <= 2 ? StudyDensity.lower : StudyDensity.upper;
}

/// 설정 창에서 글씨 크기를 몇 칸으로 나눠 조절할지.
enum StudyTextScaleMode {
  /// 본문 하나(저학년).
  single,

  /// 왼쪽·오른쪽 따로(고학년·중고등).
  split,
}

/// 공용 학습 템플릿의 배치·크기 값.
@immutable
class StudyTemplateLayout {
  const StudyTemplateLayout({
    required this.density,
    required this.leftFlex,
    required this.rightFlex,
    required this.wideMinWidth,
    required this.gap,
    required this.buttonMinHeight,
    required this.titleFontSize,
    required this.bodyFontSize,
    required this.textScaleMode,
    required this.showScrollHint,
    required this.allowInk,
  });

  /// 초1~2: 그림 45 : 글 55, 큰 단추(56), 본문 21pt, 글씨 크기 한 칸.
  static const lowerGrades = StudyTemplateLayout(
    density: StudyDensity.lower,
    leftFlex: 9,
    rightFlex: 11,
    wideMinWidth: 560,
    gap: 16,
    buttonMinHeight: 56,
    titleFontSize: 26,
    bodyFontSize: 21,
    textScaleMode: StudyTextScaleMode.single,
    showScrollHint: true,
    allowInk: false,
  );

  /// 초3~6·중·고: 좌우 5 : 5, 단추 48, 본문 18pt, 왼쪽·오른쪽 글씨 크기,
  /// 스크롤 ▼ 안내와 필기 덧칠 허용.
  static const upperGrades = StudyTemplateLayout(
    density: StudyDensity.upper,
    leftFlex: 1,
    rightFlex: 1,
    wideMinWidth: 600,
    gap: 14,
    buttonMinHeight: 48,
    titleFontSize: 22,
    bodyFontSize: 18,
    textScaleMode: StudyTextScaleMode.split,
    showScrollHint: true,
    allowInk: true,
  );

  static StudyTemplateLayout forDensity(StudyDensity density) =>
      density == StudyDensity.lower ? lowerGrades : upperGrades;

  static StudyTemplateLayout forGrade(int grade) =>
      forDensity(StudyDensity.forGrade(grade));

  final StudyDensity density;
  final int leftFlex;
  final int rightFlex;

  /// 이 너비 이상이고 가로가 세로보다 길면 좌우 2단으로 놓는다.
  final double wideMinWidth;
  final double gap;
  final double buttonMinHeight;
  final double titleFontSize;
  final double bodyFontSize;
  final StudyTextScaleMode textScaleMode;
  final bool showScrollHint;
  final bool allowInk;

  bool isWide(double maxWidth, double maxHeight) =>
      maxWidth >= wideMinWidth && maxWidth > maxHeight;

  StudyTemplateLayout copyWith({
    StudyDensity? density,
    int? leftFlex,
    int? rightFlex,
    double? wideMinWidth,
    double? gap,
    double? buttonMinHeight,
    double? titleFontSize,
    double? bodyFontSize,
    StudyTextScaleMode? textScaleMode,
    bool? showScrollHint,
    bool? allowInk,
  }) {
    return StudyTemplateLayout(
      density: density ?? this.density,
      leftFlex: leftFlex ?? this.leftFlex,
      rightFlex: rightFlex ?? this.rightFlex,
      wideMinWidth: wideMinWidth ?? this.wideMinWidth,
      gap: gap ?? this.gap,
      buttonMinHeight: buttonMinHeight ?? this.buttonMinHeight,
      titleFontSize: titleFontSize ?? this.titleFontSize,
      bodyFontSize: bodyFontSize ?? this.bodyFontSize,
      textScaleMode: textScaleMode ?? this.textScaleMode,
      showScrollHint: showScrollHint ?? this.showScrollHint,
      allowInk: allowInk ?? this.allowInk,
    );
  }
}
