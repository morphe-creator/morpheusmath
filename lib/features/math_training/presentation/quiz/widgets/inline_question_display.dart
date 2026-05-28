import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';

/// 문제 문자열의 등호(또는 등호 자리) 옆에 입력 중인 답을 표시합니다.
class InlineQuestionDisplay extends StatelessWidget {
  const InlineQuestionDisplay({
    super.key,
    required this.question,
    required this.horizontalLayout,
    required this.rawAnswer,
    this.answerPrefix,
    this.answered = false,
    this.isCorrect = false,
    this.showCorrectMatch = false,
    this.compact = false,
    this.remainderMode = false,
    this.quotient = '',
    this.remainder = '',
    this.remainderFieldActive = false,
    this.expectedQuotient,
    this.expectedRemainder,
    this.hideAnswerSlot = false,
    this.textScale = 1.0,
  });

  final String question;
  final bool horizontalLayout;
  final bool compact;
  final bool hideAnswerSlot;
  final String rawAnswer;
  final String? answerPrefix;
  final bool answered;
  final bool isCorrect;
  final bool showCorrectMatch;

  /// 나머지 나눗셈: [몫] ··· [나머지] 순차 입력 표시
  final bool remainderMode;
  final String quotient;
  final String remainder;
  final bool remainderFieldActive;
  final String? expectedQuotient;
  final String? expectedRemainder;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    final layout = _resolveLayout(
      question,
      answerPrefix,
      hideAnswerSlot: hideAnswerSlot,
    );
    final scale = layoutScale(context);
    final baseSize = (compact
            ? (horizontalLayout ? 8.5 : 9.5)
            : (horizontalLayout ? 11.0 : 13.0)) *
        textScale;
    final questionStyle = TextStyle(
      color: Colors.white,
      fontSize: baseSize * 1.2 * scale,
      fontWeight: FontWeight.bold,
      height: compact ? 1.25 : 1.35,
    );

    final prefixStyle = questionStyle.copyWith(color: Colors.white70);

    final content = Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 0,
        runSpacing: compact ? 4 : 6,
        children: [
          MathExpressionDisplay(
            expression: layout.beforeSlot,
            style: questionStyle,
          ),
          if (layout.gapBeforeSlot) const SizedBox(width: 10),
          if (layout.slotPrefix != null && layout.slotPrefix!.isNotEmpty)
            Text(layout.slotPrefix!, style: prefixStyle),
          if (remainderMode)
            _RemainderAnswerSlots(
              quotient: quotient,
              remainder: remainder,
              remainderFieldActive: remainderFieldActive,
              horizontalLayout: horizontalLayout,
              questionStyle: questionStyle,
              answered: answered,
              isCorrect: isCorrect,
              showCorrectMatch: showCorrectMatch,
              expectedQuotient: expectedQuotient,
              expectedRemainder: expectedRemainder,
            )
          else if (!hideAnswerSlot)
            _AnswerSlot(
              value: rawAnswer,
              style: _singleSlotStyle(questionStyle, rawAnswer),
              minWidth: (horizontalLayout ? (compact ? 11.0 : 14.0) : (compact ? 14.0 : 18.0)) *
                  scale,
              showCorrectRing: showCorrectMatch,
              showWrongStar: answered && !isCorrect && rawAnswer.isNotEmpty,
            ),
        ],
      );

    if (compact) return content;

    if (horizontalLayout) {
      final rowHeight = (baseSize * 1.2 * scale * 1.35)
          .clamp(28.0 * textScale, 56.0 * textScale)
          .toDouble();
      return SizedBox(
        height: rowHeight,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: content,
        ),
      );
    }

    return content;
  }

  TextStyle _singleSlotStyle(TextStyle questionStyle, String value) {
    return questionStyle.copyWith(
      color: _slotColor(value),
      decoration: value.isEmpty && !answered
          ? TextDecoration.underline
          : TextDecoration.none,
      decorationColor: Colors.white38,
      decorationThickness: 2,
    );
  }

  Color _slotColor(String value) {
    if (showCorrectMatch) return Colors.lightGreenAccent;
    if (answered) {
      return isCorrect ? Colors.lightGreenAccent : Colors.redAccent;
    }
    if (value.isEmpty) return Colors.white38;
    return Colors.redAccent;
  }
}

/// 문제 본문 오른쪽에 입력 중인 답을 붉은 글씨로 표시
class TrailingAnswerPreview extends StatelessWidget {
  const TrailingAnswerPreview({
    super.key,
    required this.answer,
    this.answered = false,
    this.isCorrect = false,
    this.textScale = 1.0,
  });

  final String answer;
  final bool answered;
  final bool isCorrect;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    final scale = layoutScale(context);
    Color color;
    if (answered) {
      color = isCorrect ? Colors.lightGreenAccent : Colors.redAccent;
    } else if (answer.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: scaledSpacing(context, 2)),
        child: Text(
          '?',
          style: TextStyle(
            color: Colors.white38,
            fontSize: scaledFont(context, 16) * scale * textScale,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else {
      color = Colors.redAccent;
    }

    return Padding(
      padding: EdgeInsets.only(top: scaledSpacing(context, 2)),
      child: Text(
        answer,
        style: TextStyle(
          color: color,
          fontSize: scaledFont(context, 16) * scale * textScale,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _RemainderAnswerSlots extends StatelessWidget {
  const _RemainderAnswerSlots({
    required this.quotient,
    required this.remainder,
    required this.remainderFieldActive,
    required this.horizontalLayout,
    required this.questionStyle,
    required this.answered,
    required this.isCorrect,
    required this.showCorrectMatch,
    this.expectedQuotient,
    this.expectedRemainder,
  });

  final String quotient;
  final String remainder;
  final bool remainderFieldActive;
  final bool horizontalLayout;
  final TextStyle questionStyle;
  final bool answered;
  final bool isCorrect;
  final bool showCorrectMatch;
  final String? expectedQuotient;
  final String? expectedRemainder;

  @override
  Widget build(BuildContext context) {
    final scale = layoutScale(context);
    final minWidth = (horizontalLayout ? 12.0 : 16.0) * scale;
    final ellipsisStyle = questionStyle.copyWith(
      color: Colors.white54,
      fontWeight: FontWeight.w600,
    );

    final quotientWrong = answered &&
        !isCorrect &&
        expectedQuotient != null &&
        quotient != expectedQuotient;
    final remainderWrong = answered &&
        !isCorrect &&
        expectedRemainder != null &&
        remainder != expectedRemainder;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _AnswerSlot(
          value: quotient,
          style: _partStyle(quotient, active: !remainderFieldActive && !answered),
          minWidth: minWidth,
          showCorrectRing: showCorrectMatch,
          showWrongStar: quotientWrong,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text('···', style: ellipsisStyle),
        ),
        _AnswerSlot(
          value: remainder,
          style: _partStyle(remainder, active: remainderFieldActive && !answered),
          minWidth: minWidth,
          showCorrectRing: showCorrectMatch,
          showWrongStar: remainderWrong,
        ),
      ],
    );
  }

  TextStyle _partStyle(String value, {required bool active}) {
    Color color;
    if (showCorrectMatch) {
      color = Colors.lightGreenAccent;
    } else if (answered) {
      color = isCorrect ? Colors.lightGreenAccent : Colors.redAccent;
    } else if (value.isEmpty) {
      color = active ? Colors.amberAccent : Colors.white38;
    } else {
      color = Colors.amberAccent;
    }

    return questionStyle.copyWith(
      color: color,
      decoration: value.isEmpty && !answered
          ? TextDecoration.underline
          : TextDecoration.none,
      decorationColor: active ? Colors.amberAccent : Colors.white38,
      decorationThickness: 2,
    );
  }
}

class _AnswerSlot extends StatelessWidget {
  const _AnswerSlot({
    required this.value,
    required this.style,
    required this.minWidth,
    this.showCorrectRing = false,
    this.showWrongStar = false,
  });

  final String value;
  final TextStyle style;
  final double minWidth;
  final bool showCorrectRing;
  final bool showWrongStar;

  static const _ringColor = Colors.lightGreenAccent;

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (value.isEmpty) {
      content = ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth),
        child: Text('?', style: style),
      );
    } else {
      content = ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth),
        child: MathExpressionDisplay(expression: value, style: style),
      );
    }

    if (showWrongStar) {
      content = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          content,
          Positioned(
            top: -10,
            right: -6,
            child: Icon(
              Icons.star,
              color: Colors.redAccent,
              size: 16,
              shadows: [
                Shadow(
                  color: Colors.redAccent.withValues(alpha: 0.6),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (!showCorrectRing) return content;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _ringColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: _ringColor.withValues(alpha: 0.35),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: content,
    );
  }
}

class _QuestionLayout {
  const _QuestionLayout({
    required this.beforeSlot,
    this.slotPrefix,
    this.gapBeforeSlot = false,
  });

  final String beforeSlot;
  final String? slotPrefix;
  final bool gapBeforeSlot;
}

_QuestionLayout _resolveLayout(
  String question,
  String? answerPrefix, {
  bool hideAnswerSlot = false,
}) {
  if (hideAnswerSlot) {
    return _QuestionLayout(beforeSlot: question.trimRight());
  }

  final trimmed = question.trimRight();
  if (trimmed.endsWith('=')) {
    return _QuestionLayout(beforeSlot: trimmed);
  }

  if (question.contains('=')) {
    return _QuestionLayout(
      beforeSlot: question,
      slotPrefix: answerPrefix,
      gapBeforeSlot: true,
    );
  }

  return _QuestionLayout(beforeSlot: '$question =');
}
