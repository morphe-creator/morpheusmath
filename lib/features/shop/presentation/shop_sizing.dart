import 'package:flutter/material.dart';

/// 매점 진열 패널 크기. 화면 짧은 변 비율 + 최소/최대.
///
/// [fontScale](태블릿 2배)과 겹쳐 쓰지 않는다. 짧은 변만 본다.
class ShopSizing {
  ShopSizing.of(BuildContext context)
    : shortestSide = MediaQuery.sizeOf(context).shortestSide;

  ShopSizing.fromShortest(this.shortestSide);

  final double shortestSide;

  /// `(짧은 변 × 비율).clamp(min, max)`.
  /// [relativeShortSide] (`responsive_layout.dart`)와 같은 공식이다.
  double rs(double fraction, {required double min, required double max}) {
    return relativeShortest(shortestSide, fraction, min: min, max: max);
  }

  /// [relativeShortSide]와 같은 계산. 테스트에서 BuildContext 없이 쓴다.
  static double relativeShortest(
    double shortestSide,
    double fraction, {
    required double min,
    required double max,
  }) {
    return (shortestSide * fraction).clamp(min, max);
  }

  // --- 글자 ---
  double get title => rs(0.034, min: 20, max: 36);
  double get cardName => rs(0.032, min: 18, max: 32);
  double get cardHero => rs(0.042, min: 22, max: 40);
  double get body => rs(0.022, min: 14, max: 20);
  double get caption => rs(0.020, min: 12, max: 18);
  double get previewNum => rs(0.056, min: 28, max: 48);
  double get ctaLabel => rs(0.030, min: 16, max: 24);
  double get unitLabel => rs(0.026, min: 16, max: 22);

  // --- 터치·블록 ---
  /// 단위 버튼·스테퍼 한 변. 머티리얼 최소 48dp.
  double get unitSize => rs(0.082, min: 48, max: 72);
  double get stepperValueW => rs(0.115, min: 64, max: 100);
  double get ctaHeight => rs(0.074, min: 52, max: 72);
  double get targetCardH => rs(0.258, min: 140, max: 240);
  double get amountRowH {
    final h = rs(0.118, min: 72, max: 128);
    return h < unitSize + 20 ? unitSize + 20 : h;
  }

  double get previewH => rs(0.212, min: 120, max: 220);
  double get cardRadius => rs(0.022, min: 16, max: 24);
  double get btnRadius => rs(0.016, min: 12, max: 20);
  double get panelGap => rs(0.015, min: 12, max: 18);
  double get starIcon => rs(0.054, min: 28, max: 58);
  double get tabHeight => rs(0.055, min: 40, max: 52);
  double get adCardH => rs(0.14, min: 72, max: 112);
}
