/// 과목 공용 학습 템플릿의 색과 대비 규칙.
///
/// 모든 글자·아이콘과 그 바탕은 WCAG AA 4.5:1 이상을 지킨다.
/// [studyButtonFill]·[studyOnFill]은 초등 과학 크롬의 `elemSciButtonFill`·
/// `elemSciOnFill`과 같은 규칙(흰 글자 우선, 중간 밝기 면만 살짝 어둡게)이다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

abstract final class StudyColors {
  /// 종이 바탕(기본 화면 배경).
  static const paper = Color(0xFFFFFBF2);

  /// 설정 창 바탕.
  static const sheet = Colors.white;

  /// 본문 먹색(종이·흰 바탕 위 13:1 이상).
  static const ink = Color(0xFF2B2A33);

  /// 보조 먹색(흰 바탕 위 6:1 이상).
  static const inkSoft = Color(0xFF5E5A66);

  /// 테두리선(장식용, 글자색으로 쓰지 않는다).
  static const line = Color(0xFFD9D3C7);

  /// 공용 강조색(흰 글자 4.5:1 이상). 고대비 단추 기준 `#2272B5`와 같다.
  static const accent = Color(0xFF2272B5);

  /// 한계(최소·최대)에 닿아 흐려진 단추의 면·글자.
  static const disabledFill = Color(0xFFECE9EF);
  static const disabledInk = Color(0xFF9A96A1);
}

/// 두 색의 WCAG 대비율.
double studyContrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// 단추 면색. 흰 글자(4.5:1)도 먹색 글자(4.5:1)도 못 올리는 중간 밝기 면만
/// 흰 글자가 4.5:1이 되도록 조금 어둡게 한다. 나머지는 그대로 둔다.
Color studyButtonFill(Color fill) {
  if (studyContrast(Colors.white, fill) >= 4.5 ||
      studyContrast(StudyColors.ink, fill) >= 4.5) {
    return fill;
  }
  var c = fill;
  for (var i = 0; i < 14 && studyContrast(Colors.white, c) < 4.5; i++) {
    c = Color.lerp(c, Colors.black, 0.08)!;
  }
  return c;
}

/// [studyButtonFill] 면 위의 글자·아이콘색(흰색 우선, 안 되면 먹색).
Color studyOnFill(Color fill) {
  final white = studyContrast(Colors.white, fill);
  if (white >= 4.5) return Colors.white;
  return studyContrast(StudyColors.ink, fill) > white
      ? StudyColors.ink
      : Colors.white;
}
