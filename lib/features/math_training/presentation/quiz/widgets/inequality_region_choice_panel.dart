import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/quiz_choice_panel.dart';

bool isVisualInequalityRegionProblem(String? practiceTypeId) =>
    practiceTypeId == 'plane-inequality-region-visual';

int visualInequalityUpperX(String question) {
  final match = RegExp(
    r'0≤x≤\s*(\d+)',
  ).firstMatch(question.replaceAll(' ', ''));
  return int.tryParse(match?.group(1) ?? '') ?? 8;
}

/// `y≥x, 0≤x≤a`의 네 보기를 말 대신 2행×2열 좌표 그래프로 제시한다.
class InequalityRegionChoicePanel extends StatelessWidget {
  const InequalityRegionChoicePanel({
    super.key,
    required this.question,
    required this.enabled,
    required this.onSelected,
    this.selected,
    this.answered = false,
    this.correctIndex = 4,
  });

  final String question;
  final bool enabled;
  final ValueChanged<int> onSelected;
  final int? selected;
  final bool answered;
  final int correctIndex;

  @override
  Widget build(BuildContext context) {
    final stem = question.split('\n').first.trim();
    final upperX = visualInequalityUpperX(question);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          stem,
          style: TextStyle(
            color: Colors.white,
            fontSize: scaledFont(context, 14),
            fontWeight: FontWeight.w800,
            height: 1.3,
          ),
        ),
        SizedBox(height: scaledSpacing(context, 8)),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: scaledSpacing(context, 7),
              mainAxisSpacing: scaledSpacing(context, 7),
              childAspectRatio: 1.7,
            ),
            itemCount: 4,
            itemBuilder: (context, i) {
              final index = i + 1;
              final showCorrect = answered && index == correctIndex;
              final showWrong =
                  answered && selected == index && index != correctIndex;
              final selectedNow = selected == index;
              final border = showCorrect
                  ? Colors.lightGreenAccent
                  : showWrong
                  ? Colors.redAccent
                  : selectedNow
                  ? Colors.amberAccent
                  : Colors.white38;
              return StarBurstButton(
                scale: ButtonScale.small,
                onPressed: enabled ? () => onSelected(index) : null,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                borderColor: border,
                padding: const EdgeInsets.all(4),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        key: ValueKey('inequality-region-graph-$index'),
                        painter: _RegionOptionPainter(
                          option: index,
                          upperX: upperX,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 3,
                      top: 2,
                      child: Text(
                        QuizChoicePanel.circledIndex(index),
                        style: TextStyle(
                          color: Colors.amberAccent,
                          fontWeight: FontWeight.w900,
                          fontSize: scaledFont(context, 11),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RegionOptionPainter extends CustomPainter {
  const _RegionOptionPainter({required this.option, required this.upperX});

  final int option;
  final int upperX;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 13.0;
    final maxX = math.max(upperX + 2.0, 6.0);
    final minX = -2.0;
    final minY = -2.0;
    final maxY = maxX;
    final plot = Rect.fromLTRB(pad, pad, size.width - 5, size.height - 7);
    double px(double x) => plot.left + (x - minX) / (maxX - minX) * plot.width;
    double py(double y) =>
        plot.bottom - (y - minY) / (maxY - minY) * plot.height;

    final shade = Paint()..color = const Color(0x554FC3F7);
    final line = Paint()
      ..color = const Color(0xFFFFD54F)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    final bound = Paint()
      ..color = const Color(0xFF80CBC4)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    canvas.save();
    canvas.clipRect(plot);
    if (option == 1) {
      final path = Path()
        ..moveTo(px(minX), py(minY))
        ..lineTo(px(maxX), py(minY))
        ..lineTo(px(maxX), py(maxX))
        ..lineTo(px(minX), py(minX))
        ..close();
      canvas.drawPath(path, shade);
    } else if (option == 2) {
      canvas.drawRect(Rect.fromLTRB(px(0), py(0), px(maxX), py(minY)), shade);
    } else if (option == 3) {
      canvas.drawLine(
        Offset(px(upperX.toDouble()), py(minY)),
        Offset(px(upperX.toDouble()), py(maxY)),
        Paint()
          ..color = const Color(0x664FC3F7)
          ..strokeWidth = 7,
      );
    } else {
      final path = Path()
        ..moveTo(px(0), py(0))
        ..lineTo(px(0), py(maxY))
        ..lineTo(px(upperX.toDouble()), py(maxY))
        ..lineTo(px(upperX.toDouble()), py(upperX.toDouble()))
        ..close();
      canvas.drawPath(path, shade);
      canvas.drawLine(Offset(px(0), py(minY)), Offset(px(0), py(maxY)), bound);
      canvas.drawLine(
        Offset(px(upperX.toDouble()), py(minY)),
        Offset(px(upperX.toDouble()), py(maxY)),
        bound,
      );
    }

    canvas.drawLine(
      Offset(px(minX), py(minX)),
      Offset(px(maxX), py(maxX)),
      line,
    );
    canvas.restore();

    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1;
    canvas.drawLine(Offset(plot.left, py(0)), Offset(plot.right, py(0)), axis);
    canvas.drawLine(Offset(px(0), plot.top), Offset(px(0), plot.bottom), axis);
    _label(canvas, Offset(plot.right - 7, py(0) + 2), 'x');
    _label(canvas, Offset(px(0) + 3, plot.top), 'y');
    if (option == 3 || option == 4) {
      _label(canvas, Offset(px(upperX.toDouble()) - 4, py(0) + 2), '$upperX');
    }
  }

  void _label(Canvas canvas, Offset offset, String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.white70, fontSize: 8),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _RegionOptionPainter oldDelegate) =>
      oldDelegate.option != option || oldDelegate.upperX != upperX;
}
