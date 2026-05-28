import 'package:flutter/material.dart';

/// `3/4 + 1/2 =` 형태의 수식에서 `/` 대신 가로 분수선으로 표시합니다.
class MathExpressionDisplay extends StatelessWidget {
  const MathExpressionDisplay({
    super.key,
    required this.expression,
    required this.style,
  });

  final String expression;
  final TextStyle style;

  static final _fractionRegex = RegExp(r'-?\d+/-?\d+');

  @override
  Widget build(BuildContext context) {
    if (!_fractionRegex.hasMatch(expression)) {
      return Text(expression, style: style);
    }

    final widgets = <Widget>[];
    var cursor = 0;
    for (final match in _fractionRegex.allMatches(expression)) {
      if (match.start > cursor) {
        widgets.add(Text(expression.substring(cursor, match.start), style: style));
      }
      final parts = match.group(0)!.split('/');
      widgets.add(
        _StackedFraction(
          numerator: parts[0],
          denominator: parts[1],
          style: style,
        ),
      );
      cursor = match.end;
    }
    if (cursor < expression.length) {
      widgets.add(Text(expression.substring(cursor), style: style));
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 3,
      runSpacing: 4,
      children: widgets,
    );
  }
}

class _StackedFraction extends StatelessWidget {
  const _StackedFraction({
    required this.numerator,
    required this.denominator,
    required this.style,
  });

  final String numerator;
  final String denominator;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final baseSize = style.fontSize ?? 14;
    final fracStyle = style.copyWith(
      fontSize: baseSize * 0.72,
      height: 1.05,
      fontWeight: FontWeight.w700,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(numerator, style: fracStyle, textAlign: TextAlign.center),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 1),
              height: (baseSize * 0.09).clamp(1.5, 3.0),
              color: style.color ?? Colors.white,
            ),
            Text(denominator, style: fracStyle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
