import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_notation_tokens.dart';

/// 초등 □ 방정식과 선분·반직선·직선의 표준 기호를 문장 안에 표시합니다.
///
/// 기하 기호 토큰:
/// - `SEG{AB}` → AB 위에 선분 기호
/// - `RAY{AB}` → AB 위에 오른쪽 화살표
/// - `LINE{AB}` → AB 위에 양방향 화살표
class BoxAwareMathText extends StatelessWidget {
  const BoxAwareMathText({
    super.key,
    required this.text,
    required this.style,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  static const boxChar = '□';
  static final geometryTokenPattern = GeometryNotationTokens.tokenPattern;

  /// 문제·해설 문자열의 한글 「네모」를 □ 기호로 통일하고 선분 기호 토큰을 붙인다.
  static String normalize(String raw) =>
      GeometryNotationTokens.normalize(raw.replaceAll('네모', boxChar));

  static bool needsBoxRendering(String raw) =>
      raw.contains(boxChar) || raw.contains('네모');

  static bool needsGeometryNotationRendering(String raw) =>
      geometryTokenPattern.hasMatch(normalize(raw));

  @override
  Widget build(BuildContext context) {
    final normalized = normalize(text);
    if (!normalized.contains(boxChar) &&
        !needsGeometryNotationRendering(normalized)) {
      return MathExpressionDisplay(
        expression: normalized,
        style: style,
        textAlign: textAlign,
      );
    }

    final lines = normalized.split('\n');
    final children = <Widget>[];
    for (var i = 0; i < lines.length; i++) {
      if (i > 0) children.add(const SizedBox(height: 6));
      children.add(_LineWithInlineMath(line: lines[i], style: style));
    }

    final body = Column(
      crossAxisAlignment: textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );

    if (textAlign == TextAlign.center) {
      return Align(alignment: Alignment.center, child: body);
    }
    return body;
  }
}

class _LineWithInlineMath extends StatelessWidget {
  const _LineWithInlineMath({required this.line, required this.style});

  final String line;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final widgets = <Widget>[];
    var cursor = 0;
    final tokenPattern = RegExp(r'(□)|(SEG|RAY|LINE)\{([^}]+)\}');

    for (final match in tokenPattern.allMatches(line)) {
      if (match.start > cursor) {
        widgets.add(
          MathExpressionDisplay(
            expression: line.substring(cursor, match.start),
            style: style,
          ),
        );
      }
      if (match.group(1) != null) {
        widgets.add(_BoxShape(style: style));
      } else {
        widgets.add(
          GeometryNotation(
            kind: switch (match.group(2)!) {
              'RAY' => GeometryNotationKind.ray,
              'LINE' => GeometryNotationKind.line,
              _ => GeometryNotationKind.segment,
            },
            label: match.group(3)!,
            style: style,
          ),
        );
      }
      cursor = match.end;
    }

    if (cursor < line.length) {
      widgets.add(
        MathExpressionDisplay(expression: line.substring(cursor), style: style),
      );
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 1,
      runSpacing: 4,
      children: widgets,
    );
  }
}

enum GeometryNotationKind { segment, ray, line }

/// 두 글자 위에 선분·반직선·직선의 표준 기호를 직접 그립니다.
class GeometryNotation extends StatelessWidget {
  const GeometryNotation({
    super.key,
    required this.kind,
    required this.label,
    required this.style,
  });

  final GeometryNotationKind kind;
  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final fontSize = style.fontSize ?? 14;
    return Semantics(
      label: switch (kind) {
        GeometryNotationKind.segment => '선분 $label',
        GeometryNotationKind.ray => '반직선 $label',
        GeometryNotationKind.line => '직선 $label',
      },
      child: CustomPaint(
        foregroundPainter: _GeometryNotationPainter(
          kind: kind,
          color: style.color ?? Colors.white,
          strokeWidth: (fontSize * 0.085).clamp(1.1, 2.0),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: fontSize * 0.08,
            right: fontSize * 0.08,
            top: fontSize * 0.30,
          ),
          child: Text(label, style: style.copyWith(height: 1.0)),
        ),
      ),
    );
  }
}

class _GeometryNotationPainter extends CustomPainter {
  const _GeometryNotationPainter({
    required this.kind,
    required this.color,
    required this.strokeWidth,
  });

  final GeometryNotationKind kind;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final inset = size.width * 0.08;
    final start = Offset(inset, size.height * 0.16);
    final end = Offset(size.width - inset, size.height * 0.16);
    canvas.drawLine(start, end, paint);

    final arrowSize = (size.height * 0.16).clamp(2.5, 5.0);
    if (kind == GeometryNotationKind.ray || kind == GeometryNotationKind.line) {
      _drawArrow(canvas, end, pointsRight: true, paint: paint, size: arrowSize);
    }
    if (kind == GeometryNotationKind.line) {
      _drawArrow(
        canvas,
        start,
        pointsRight: false,
        paint: paint,
        size: arrowSize,
      );
    }
  }

  void _drawArrow(
    Canvas canvas,
    Offset tip, {
    required bool pointsRight,
    required Paint paint,
    required double size,
  }) {
    final direction = pointsRight ? -1.0 : 1.0;
    canvas.drawLine(
      tip,
      Offset(tip.dx + direction * size, tip.dy - size * 0.55),
      paint,
    );
    canvas.drawLine(
      tip,
      Offset(tip.dx + direction * size, tip.dy + size * 0.55),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _GeometryNotationPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}

class _BoxShape extends StatelessWidget {
  const _BoxShape({required this.style});

  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final size = (style.fontSize ?? 14) * 1.1;
    final color = style.color ?? Colors.white;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size * 0.08),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          border: Border.all(
            color: color,
            width: (size * 0.14).clamp(1.5, 3.0),
          ),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
