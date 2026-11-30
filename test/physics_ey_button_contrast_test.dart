import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

double contrastRatio(Color a, Color b) {
  double lin(Color c) {
    double f(double ch) => ch <= 0.04045
        ? ch / 12.92
        : math.pow((ch + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
  }

  final l1 = lin(a);
  final l2 = lin(b);
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

void main() {
  test('모든 상태의 글자·면 쌍이 WCAG AA 4.5:1 이상이다', () {
    for (final e in EyChrome.contrastPairs.entries) {
      final r = contrastRatio(e.value.$1, e.value.$2);
      expect(r, greaterThanOrEqualTo(4.5), reason: '${e.key} ${r.toStringAsFixed(2)}');
    }
  });

  test('버튼 스타일은 종이용 스킴의 on 색을 상태마다 쓴다', () {
    final filled = EyChrome.filled();
    final outlined = EyChrome.outlined();
    const states = <Set<WidgetState>>[
      {},
      {WidgetState.pressed},
      {WidgetState.disabled},
      {WidgetState.hovered},
    ];
    for (final s in states) {
      for (final style in [filled, outlined]) {
        final fg = style.foregroundColor!.resolve(s)!;
        final bg = style.backgroundColor!.resolve(s)!;
        expect(contrastRatio(fg, bg), greaterThanOrEqualTo(4.5), reason: '$s');
      }
    }
    expect(filled.foregroundColor!.resolve({}), EyChrome.scheme.onPrimary);
    expect(filled.backgroundColor!.resolve({}), EyChrome.scheme.primary);
  });

  test('사회 노트의 미달 쌍(inkSoft on paperDeep, market 글자)을 쓰지 않는다', () {
    for (final e in EyChrome.contrastPairs.entries) {
      final p = e.value;
      expect(p.$1 == SocialStudyChrome.inkSoft && p.$2 == SocialStudyChrome.paperDeep,
          isFalse, reason: e.key);
      expect(p.$1 == SocialStudyChrome.market, isFalse, reason: e.key);
      expect(p.$1 == Colors.white &&
              (p.$2 == EyChrome.paper || p.$2 == EyChrome.paperCard),
          isFalse, reason: e.key);
    }
  });
}
