import 'package:morpheusmath/templates/response/paper_tokens.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_notebook.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/word_training/domain/cloze_blank_display.dart';

/// 예문 빈칸 — 힌트·필기·정오답 색상 피드백
/// 오답 시 정답 단어는 빈칸 아래가 아니라 문제 하단 정리 패널에 표시한다.
class ClozeSentenceText extends StatelessWidget {
  const ClozeSentenceText({
    super.key,
    required this.template,
    required this.answerWord,
    this.userAnswer,
    this.answered = false,
    this.isCorrect,
    this.fontSize = 26,
    this.textAlign = TextAlign.center,
  });

  final String template;
  final String answerWord;
  final String? userAnswer;
  final bool answered;
  final bool? isCorrect;
  final double fontSize;
  final TextAlign textAlign;

  static const _hintColor = Color(0xFF7DD3FC);
  static const _typingColor = Color(0xFFFFD54F);
  static const _correctColor = Color(0xFF81C784);
  static const _wrongColor = Color(0xFFE57373);

  @override
  Widget build(BuildContext context) {
    final paper = WordNotebook.active(context);
    final parts = ClozeBlankDisplay.splitForDisplay(
      template: template,
      answerWord: answerWord,
      filled: userAnswer,
      answeredCorrect: answered && isCorrect == true ? true : null,
    );

    final baseStyle = TextStyle(
      color: paper ? PaperTokens.ink : Colors.white,
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      height: 1.35,
    );

    if (parts.blank.isEmpty) {
      return Text(template, style: baseStyle, textAlign: textAlign);
    }

    final typed = userAnswer?.trim() ?? '';
    final hasTyped = typed.isNotEmpty;
    final hint = ClozeBlankDisplay.hint(answerWord);
    final showFilled = answered && isCorrect == true;

    final blankMainText = showFilled ? answerWord : (hasTyped ? typed : hint);

    final blankMainColor = switch ((answered, isCorrect, hasTyped)) {
      (false, _, true) => _typingColor,
      (false, _, false) => _hintColor,
      (true, true, _) => _correctColor,
      (true, false, _) => _wrongColor,
      _ => _hintColor,
    };

    final blankMainStyle = baseStyle.copyWith(
      color: paper
          ? (answered
                ? (isCorrect == true
                      ? PaperTokens.correctInk
                      : PaperTokens.wrongInk)
                : PaperTokens.socialAccent)
          : blankMainColor,
      letterSpacing: showFilled || hasTyped ? 0.5 : 0,
      fontWeight: showFilled || hasTyped ? FontWeight.bold : FontWeight.w600,
    );

    return RichText(
      textScaler: MediaQuery.textScalerOf(context),
      textAlign: textAlign,
      text: TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: parts.before),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Text(blankMainText, style: blankMainStyle),
          ),
          TextSpan(text: parts.after),
        ],
      ),
    );
  }
}
