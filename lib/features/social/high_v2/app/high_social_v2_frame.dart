/// 고등 사회 v2 공용 템플릿이 기대하는 바탕(박스 PilotApp의 builder와 같은 일).
///
/// 화면 크기로 배율(gS) · 태블릿 분기(gTablet) · 화면비(gAspect)를 정하고,
/// 글자 크기 배율(gText)은 시스템 글자 배율을 100 % ~ 130 % 안에서 따른다.
/// 템플릿은 gText로 글자를 직접 키우므로, 아래쪽에는 시스템 배율을 다시 곱하지 않게 1.0으로 둔다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/high_v2/common.dart';

class HighSocV2Frame extends StatelessWidget {
  const HighSocV2Frame({super.key, required this.child, this.textScale});

  final Widget child;

  /// 글자 배율을 직접 정할 때(시험 · 미리보기). null이면 시스템 글자 배율(1.0 ~ 1.3).
  final double? textScale;

  /// 박스 검수와 같은 배율 규칙.
  static void applyMetrics(Size sz, double textScale) {
    gTablet = sz.shortestSide >= kTabletShortest;
    gAspect = sz.height <= 0 ? 16 / 9 : sz.width / sz.height;
    gS = gTablet
        ? math.min(sz.height / 720, sz.width / 1280).clamp(0.85, 1.25).toDouble()
        : (sz.height / 720).clamp(0.54, 1.0).toDouble();
    gText = textScale.clamp(1.0, 1.3).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    applyMetrics(mq.size, textScale ?? mq.textScaler.scale(1));
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.noScaling),
      child: DefaultTextStyle.merge(
        style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback),
        child: child,
      ),
    );
  }
}
