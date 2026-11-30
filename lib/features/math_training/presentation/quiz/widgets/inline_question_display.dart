import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/box_aware_math_text.dart';
import 'package:morpheusmath/core/widgets/math_expression_display.dart';
import 'package:morpheusmath/features/math_training/domain/special_equation_answer.dart';

/// 문제 문자열의 등호(또는 등호 자리) 옆에 입력 중인 답을 표시합니다.
/// 주관식 정답 칸은 **문제 아래**에 사각형 박스로 배치합니다.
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
    final questionFontScale = fontScale(context);
    final baseSize = (compact
            ? (horizontalLayout ? 8.5 : 9.5)
            : (horizontalLayout ? 11.0 : 13.0)) *
        textScale;
    final questionStyle = TextStyle(
      color: Colors.white,
      fontSize: baseSize * 1.2 * questionFontScale,
      fontWeight: FontWeight.bold,
      height: compact ? 1.25 : 1.35,
    );

    final prefixStyle = questionStyle.copyWith(color: Colors.white70);

    final questionText = BoxAwareMathText(
      text: layout.beforeSlot,
      style: questionStyle,
    );

    final hasAnswerWidgets = !hideAnswerSlot || remainderMode;
    final answerRow = <Widget>[
      if (layout.slotPrefix != null && layout.slotPrefix!.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Text(layout.slotPrefix!, style: prefixStyle),
        ),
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
          compact: compact,
          textScale: textScale,
        )
      else if (!hideAnswerSlot)
        _AnswerSlot(
          value: rawAnswer,
          style: _singleSlotStyle(questionStyle, rawAnswer),
          minWidth: (horizontalLayout
                  ? (compact ? 28.0 : 36.0)
                  : (compact ? 36.0 : 48.0)) *
              scale,
          showCorrectRing: showCorrectMatch,
          showWrongStar: answered && !isCorrect && rawAnswer.isNotEmpty,
          compact: compact,
        ),
    ];

    // 여러 줄·극한 등: 고정 높이 가로 스트립이면 보기와 겹침 → 세로 자연 높이
    final needsTallLayout = _needsTallMathLayout(question);

    // 주관식·일반: 문제 본문 아래 정답 칸
    final placeAnswerBelow =
        hasAnswerWidgets && (!horizontalLayout || needsTallLayout);

    if (placeAnswerBelow) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final body = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              questionText,
              Padding(
                padding: EdgeInsets.only(top: compact ? 8 : 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: answerRow,
                ),
              ),
            ],
          );
          return _scrollableWhenOverflow(
            constraints: constraints,
            child: body,
          );
        },
      );
    }

    // 객관식 + 여러 줄/극한: 높이 고정 없이 본문, 초과 시 세로 스크롤
    if (needsTallLayout) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return _scrollableWhenOverflow(
            constraints: constraints,
            child: questionText,
          );
        },
      );
    }

    // 가로형 짧은 수식: 문제와 같은 줄에 정답 박스
    final content = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: compact ? 4 : 6,
      children: [
        questionText,
        ...answerRow,
      ],
    );

    if (compact) return content;

    // 가로 슬라이드 없이 폭 안에서 줄바꿈
    return LayoutBuilder(
      builder: (context, constraints) {
        return _scrollableWhenOverflow(
          constraints: constraints,
          child: content,
        );
      },
    );
  }

  /// 세로 공간이 필요한 수식 여부
  ///
  /// · 여러 줄 (H-LIM-09 f·g + lim 등)
  /// · lim / ∑ 아래·위 첨자
  /// · 단순 a/b 한 줄 분수는 가로 스트립 유지
  static bool _needsTallMathLayout(String q) {
    if (q.contains('\n')) return true;
    if (q.contains('lim')) return true;
    if (q.contains('∑') || q.toUpperCase().contains('SIGMA')) return true;
    return false;
  }

  /// 폭·높이 초과 시 세로 스크롤. 넘치지 않으면 자연 크기.
  /// 가로 슬라이드 없이 최대 폭에 맞춰 줄바꿈.
  static Widget _scrollableWhenOverflow({
    required BoxConstraints constraints,
    required Widget child,
  }) {
    final maxW =
        constraints.maxWidth.isFinite ? constraints.maxWidth : double.infinity;
    final maxH = constraints.maxHeight.isFinite ? constraints.maxHeight : null;

    // 항상 폭을 고정해 줄바꿈. 가로 슬라이드 없음.
    final wrapped = maxW.isFinite
        ? SizedBox(
            width: maxW,
            child: child,
          )
        : child;
    if (maxH != null && maxH.isFinite && maxH > 0) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW, maxHeight: maxH),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: wrapped,
        ),
      );
    }
    return maxW.isFinite
        ? ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: child,
          )
        : child;
  }

  TextStyle _singleSlotStyle(TextStyle questionStyle, String value) {
    return questionStyle.copyWith(
      color: _slotColor(value),
      decoration: TextDecoration.none,
    );
  }

  Color _slotColor(String value) {
    if (showCorrectMatch) return Colors.lightGreenAccent;
    if (answered) {
      return isCorrect ? Colors.lightGreenAccent : Colors.redAccent;
    }
    if (value.isEmpty) return Colors.white54;
    return Colors.redAccent;
  }
}

/// 주관식: 문제 **아래**에 두는 정답 미리보기 (사각형 안 `?` → 입력값).
class TrailingAnswerPreview extends StatelessWidget {
  const TrailingAnswerPreview({
    super.key,
    required this.answer,
    this.answered = false,
    this.isCorrect = false,
    this.textScale = 1.0,
    this.compact = false,
  });

  final String answer;
  final bool answered;
  final bool isCorrect;
  final double textScale;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scale = layoutScale(context);
    final fontSize = scaledFont(context, compact ? 15 : 17) * textScale;
    final empty = answer.isEmpty && !answered;

    Color textColor;
    Color borderColor;
    if (answered) {
      textColor = isCorrect ? Colors.lightGreenAccent : Colors.redAccent;
      borderColor = textColor;
    } else if (empty) {
      textColor = Colors.white54;
      borderColor = Colors.white38;
    } else {
      textColor = Colors.redAccent;
      borderColor = Colors.redAccent.withValues(alpha: 0.85);
    }

    final style = TextStyle(
      color: textColor,
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      height: 1.2,
    );

    final minW = (compact ? 40.0 : 52.0) * scale;
    final minH = (compact ? 32.0 : 40.0) * scale;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minW, minHeight: minH),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: compact ? 6 : 8,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          alignment: Alignment.center,
          child: empty
              ? Text('?', style: style)
              : MathExpressionDisplay(
                  expression: formatSpecialEquationAnswer(answer),
                  style: style,
                ),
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
    this.compact = false,
    this.textScale = 1.0,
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
  final bool compact;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    final scale = layoutScale(context);
    final minWidth = (horizontalLayout ? 28.0 : 36.0) * scale;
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
          compact: compact,
          active: !remainderFieldActive && !answered,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('···', style: ellipsisStyle),
        ),
        _AnswerSlot(
          value: remainder,
          style: _partStyle(remainder, active: remainderFieldActive && !answered),
          minWidth: minWidth,
          showCorrectRing: showCorrectMatch,
          showWrongStar: remainderWrong,
          compact: compact,
          active: remainderFieldActive && !answered,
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
      color = active ? Colors.amberAccent : Colors.white54;
    } else {
      color = Colors.amberAccent;
    }

    return questionStyle.copyWith(
      color: color,
      decoration: TextDecoration.none,
    );
  }
}

/// 사각형 테두리 안 `?` / 입력값.
class _AnswerSlot extends StatelessWidget {
  const _AnswerSlot({
    required this.value,
    required this.style,
    required this.minWidth,
    this.showCorrectRing = false,
    this.showWrongStar = false,
    this.compact = false,
    this.active = false,
  });

  final String value;
  final TextStyle style;
  final double minWidth;
  final bool showCorrectRing;
  final bool showWrongStar;
  final bool compact;
  final bool active;

  static const _ringColor = Colors.lightGreenAccent;

  @override
  Widget build(BuildContext context) {
    final empty = value.isEmpty;
    final borderColor = showCorrectRing
        ? _ringColor
        : empty
            ? (active ? Colors.amberAccent : Colors.white38)
            : (style.color ?? Colors.white54);

    Widget inner = empty
        ? Text('?', style: style)
        : MathExpressionDisplay(
            expression: formatSpecialEquationAnswer(value),
            style: style,
          );

    Widget content = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth,
        minHeight: compact ? 28 : 34,
      ),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: borderColor,
            width: showCorrectRing ? 2.5 : 1.5,
          ),
          boxShadow: showCorrectRing
              ? [
                  BoxShadow(
                    color: _ringColor.withValues(alpha: 0.35),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: inner,
      ),
    );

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

    return content;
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
