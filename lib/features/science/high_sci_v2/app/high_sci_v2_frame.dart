/// 고등 선택과학 v2 공용 템플릿이 기대하는 바탕(박스 PilotApp의 builder와 같은 일).
///
/// 화면 크기로 기기 종류(gDevice: 짧은 변 600 이상 = 태블릿) · 배율(gS)을 정하고,
/// 글자 크기 배율(gText)은 시스템 글자 배율을 100 % ~ 130 % 안에서 따른다.
/// 템플릿은 gText로 글자를 직접 키우므로, 아래쪽에는 시스템 배율을 다시 곱하지 않게 1.0으로 둔다.
library;

import 'package:flutter/material.dart';

import '../common.dart';

class HighSciV2Frame extends StatelessWidget {
  const HighSciV2Frame({super.key, required this.child, this.textScale});

  final Widget child;

  /// 글자 배율을 직접 정할 때(시험 · 미리보기). null이면 시스템 글자 배율(1.0 ~ 1.3).
  final double? textScale;

  /// 박스 검수와 같은 배율 규칙.
  static void applyMetrics(Size sz, double textScale) {
    gDevice = Responsive.kindOf(sz);
    gS = Responsive.scaleOf(sz);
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
