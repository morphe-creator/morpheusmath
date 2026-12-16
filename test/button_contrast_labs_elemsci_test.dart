import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/presentation/elementary_study_theme.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

double _ratio(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  final hi = x > y ? x : y;
  final lo = x > y ? y : x;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('과학실험소 선택·강조 면은 크림 글자와 4.5:1 이상', () {
    expect(_ratio(LabChrome.creamSoft, LabChrome.tealFill), greaterThanOrEqualTo(4.5));
    expect(_ratio(LabChrome.cream, LabChrome.tealFill), greaterThanOrEqualTo(4.5));
  });

  test('초등 과학 큰 단추: 모든 면색에서 글자가 4.5:1 이상', () {
    const accents = <int>[
      0xFFEF6C00, 0xFFD81B60, 0xFF2E7D32, 0xFF1565C0, 0xFF6A1B9A, 0xFF283593,
      0xFFC62828, 0xFF0288D1, 0xFF43A047, 0xFF6D4C41, 0xFF8E24AA, 0xFF8D8A94,
    ];
    for (final a in accents) {
      final fill = elemSciButtonFill(Color(a));
      final fg = elemSciOnFill(fill);
      expect(
        _ratio(fg, fill),
        greaterThanOrEqualTo(4.5),
        reason: '0x${a.toRadixString(16)}',
      );
    }
    expect(
      _ratio(ElemSciColors.inkSoft, const Color(0xFFE0DCD4)),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('초등 밝은 학습 테마 채운 단추 글자는 4.5:1 이상', () {
    final theme = elementaryLightStudyTheme();
    final style = theme.filledButtonTheme.style!;
    final bg = style.backgroundColor!.resolve(<WidgetState>{})!;
    final fg = style.foregroundColor!.resolve(<WidgetState>{})!;
    expect(_ratio(fg, bg), greaterThanOrEqualTo(4.5));
  });
}