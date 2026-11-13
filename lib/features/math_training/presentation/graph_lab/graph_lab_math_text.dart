import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';

/// 연구소 화면의 식과 설명. 저장된 문자열은 `1/x`, `√x`, `½` 그대로 두고
/// 화면에서만 분수선과 근호 가로선으로 그린다.
class GraphLabMathText extends StatelessWidget {
  const GraphLabMathText({
    super.key,
    required this.expression,
    required this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.singleLine = false,
  });

  final String expression;
  final TextStyle style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  /// 기본형처럼 한 줄로 둘 식. 폭이 좁으면 줄바꿈 대신 축소한다.
  final bool singleLine;

  static const _vulgar = {
    '½': '1/2',
    '⅓': '1/3',
    '⅔': '2/3',
    '¼': '1/4',
    '¾': '3/4',
    '⅕': '1/5',
    '⅖': '2/5',
    '⅗': '3/5',
    '⅘': '4/5',
    '⅙': '1/6',
    '⅚': '5/6',
    '⅛': '1/8',
    '⅜': '3/8',
    '⅝': '5/8',
    '⅞': '7/8',
  };

  /// `½ˣ` → `(1/2)ˣ`, 남은 `½` → `1/2`. 기호 분수는 `/` 파서가 읽지 못한다.
  static String prepare(String raw) {
    final keys = _vulgar.keys.join();
    var s = raw.replaceAllMapped(RegExp('([$keys])(?=[ˣ^⁰¹²³⁴⁵⁶⁷⁸⁹⁽₀₁₂₃₄₅₆₇₈₉_{])'), (m) {
      return '(${_vulgar[m.group(1)]})';
    });
    for (final entry in _vulgar.entries) {
      s = s.replaceAll(entry.key, entry.value);
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final display = MathExpressionDisplay(
      expression: prepare(expression),
      style: style,
      textAlign: textAlign,
      maxLines: singleLine ? 1 : maxLines,
      overflow: singleLine ? TextOverflow.visible : overflow,
    );
    if (!singleLine) return display;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: textAlign == TextAlign.center
          ? Alignment.center
          : Alignment.centerLeft,
      child: display,
    );
  }
}
