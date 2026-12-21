import 'package:morpheusmath/templates/response/paper_tokens.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_notebook.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/word_study_font_scale.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/prep_adverb_contrast_card.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 객관식 단어 테스트 — 한국어 뜻 + 영어 보기 2×2
///
/// 레이아웃 원칙:
/// - 하단 보기 영역에 **고정 최소 높이**를 할당 (Flexible에 먹히지 않음)
/// - 상단 뜻은 남은 공간에서 스크롤
/// - maxHeight 무한/0 이어도 보기가 사라지지 않음
class WordMcQuizPanel extends ConsumerWidget {
  const WordMcQuizPanel({
    super.key,
    required this.question,
    required this.promptLabel,
    required this.answered,
    required this.onPick,
    this.selectedChoice,
    this.splitLayout = false,
  });

  final WordQuizQuestion question;
  final String promptLabel;
  final bool answered;
  final String? selectedChoice;
  final ValueChanged<String> onPick;

  /// 문제는 왼쪽, 선택지는 오른쪽에 고정하는 어휘학습소 레이아웃.
  final bool splitLayout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ink = WordNotebook.active(context) ? PaperTokens.ink : Colors.white;
    final muted = WordNotebook.active(context)
        ? PaperTokens.inkMuted
        : Colors.white54;
    final l10n = AppLocalizations.of(context)!;
    final metrics = WordStudyMetrics(context, ref);
    final promptSize = math.min(metrics.fs(26), scaledFont(context, 30));
    final hintSize = metrics.fs(13);
    final choiceSize = math.min(metrics.fs(16), scaledFont(context, 18));
    final choices = question.choices;
    final prompt = question.promptKo.trim().isEmpty
        ? question.correctEn
        : question.promptKo.trim();

    final longest = choices.fold<int>(0, (m, c) => math.max(m, c.length));
    final baseMax = responsiveScaled(context, phone: 440, tablet: 820);
    final wideMax = responsiveScaled(context, phone: 560, tablet: 960);
    final maxWidth = longest >= 14
        ? wideMax
        : longest >= 10
        ? (baseMax + wideMax) / 2
        : baseMax;

    final split = _buildSplitLayout(
      context,
      l10n: l10n,
      prompt: prompt,
      promptLabel: promptLabel,
      choices: choices,
      choiceSize: choiceSize,
      promptSize: promptSize,
      hintSize: hintSize,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (splitLayout &&
            constraints.maxWidth >= 570 &&
            scale <= 1.35 &&
            (longest < 22 || constraints.maxWidth >= 760))
          return split;
        final panelW = math.min(
          maxWidth,
          constraints.maxWidth.isFinite ? constraints.maxWidth : maxWidth,
        );
        // 부모 Expanded가 주는 높이. 비정상이면 폴백.
        var totalH = constraints.maxHeight;
        if (!totalH.isFinite || totalH <= 0) {
          totalH = responsiveScaled(context, phone: 420, tablet: 520);
        }

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: panelW,
            height: totalH,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(scaledSpacing(context, 6)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    promptLabel,
                    style: TextStyle(color: muted, fontSize: hintSize),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: scaledSpacing(context, 6)),
                  Text(
                    prompt,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ink,
                      fontSize: promptSize,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  PrepAdverbQuestionHint(
                    lemma: question.targetLemma ?? question.correctEn,
                    pos: question.pos,
                    clozeSentence: question.clozeSentence,
                    fontSize: hintSize,
                  ),
                  SizedBox(height: scaledSpacing(context, 12)),
                  if (choices.isEmpty)
                    Text(
                      l10n.wordMcChoicesShort,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted),
                    )
                  else
                    for (var index = 0; index < choices.length; index++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: scaledSpacing(context, 8),
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: _ChoiceTile(
                            index: index + 1,
                            label: choices[index],
                            fontSize: choiceSize,
                            answered: answered,
                            isCorrectOption:
                                choices[index].toLowerCase() ==
                                question.correctEn.toLowerCase(),
                            isSelected:
                                choices[index].toLowerCase() ==
                                selectedChoice?.toLowerCase(),
                            onPressed: answered
                                ? null
                                : () => onPick(choices[index]),
                            horizontalPad: 12,
                            verticalPad: 10,
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSplitLayout(
    BuildContext context, {
    required AppLocalizations l10n,
    required String prompt,
    required String promptLabel,
    required List<String> choices,
    required double choiceSize,
    required double promptSize,
    required double hintSize,
  }) {
    final ink = WordNotebook.active(context) ? PaperTokens.ink : Colors.white;
    final muted = WordNotebook.active(context)
        ? PaperTokens.inkMuted
        : Colors.white54;
    final gap = scaledSpacing(context, 10);

    return LayoutBuilder(
      builder: (context, constraints) {
        // 휴대폰 세로 화면에서도 좌우 구조를 유지한다. 오른쪽 폭이 좁으면
        // 보기만 1열로 바꿔 글자가 아래로 밀리거나 잘리지 않게 한다.
        final rightWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth * 0.6 - gap / 2
            : 240.0;
        final columns =
            rightWidth < responsiveScaled(context, phone: 220, tablet: 320)
            ? 1
            : 2;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 2,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: scaledSpacing(context, 4),
                    vertical: scaledSpacing(context, 8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        promptLabel,
                        style: TextStyle(color: muted, fontSize: hintSize),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: scaledSpacing(context, 8)),
                      Text(
                        prompt,
                        style: TextStyle(
                          color: ink,
                          fontSize: promptSize,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                        softWrap: true,
                      ),
                      SizedBox(height: scaledSpacing(context, 8)),
                      PrepAdverbQuestionHint(
                        lemma: question.targetLemma ?? question.correctEn,
                        pos: question.pos,
                        clozeSentence: question.clozeSentence,
                        fontSize: hintSize,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: gap),
            Expanded(
              flex: 3,
              child: choices.isEmpty
                  ? Center(
                      child: Text(
                        l10n.wordMcChoicesShort,
                        style: TextStyle(color: muted),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : _McEqualChoiceGrid(
                      choices: choices,
                      correctEn: question.correctEn,
                      choiceSize: choiceSize,
                      answered: answered,
                      selectedChoice: selectedChoice,
                      onPick: onPick,
                      columns: columns,
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// 2열 균등 너비 선택 그리드.
class _McEqualChoiceGrid extends StatelessWidget {
  const _McEqualChoiceGrid({
    required this.choices,
    required this.correctEn,
    required this.choiceSize,
    required this.answered,
    required this.onPick,
    this.columns = 2,
    this.selectedChoice,
  });

  final List<String> choices;
  final String correctEn;
  final double choiceSize;
  final bool answered;
  final String? selectedChoice;
  final ValueChanged<String> onPick;
  final int columns;

  static double _minTileH(BuildContext context) =>
      responsiveScaled(context, phone: 52, tablet: 76);

  @override
  Widget build(BuildContext context) {
    final gap = scaledSpacing(context, 10);
    final hPad = responsiveScaled(context, phone: 10, tablet: 18);
    final vPad = responsiveScaled(context, phone: 10, tablet: 16);
    final minH = _minTileH(context);
    final ink = WordNotebook.active(context) ? PaperTokens.ink : Colors.white;
    final muted = WordNotebook.active(context)
        ? PaperTokens.inkMuted
        : Colors.white54;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = math.max(1, columns);
        final n = choices.length;
        if (n == 0) {
          return Center(
            child: Text('보기가 없습니다', style: TextStyle(color: muted)),
          );
        }
        final rows = (n + cols - 1) ~/ cols;
        final maxW = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : 320.0;
        final maxH = constraints.maxHeight.isFinite && constraints.maxHeight > 0
            ? constraints.maxHeight
            : minH * rows + gap * (rows - 1);
        final tileW = (maxW - gap * (cols - 1)) / cols;
        final textMaxW = math.max(
          1.0,
          tileW - hPad * 2 - 26 - scaledSpacing(context, 6),
        );

        final style = TextStyle(
          fontSize: choiceSize,
          fontWeight: FontWeight.w700,
          height: 1.25,
          color: ink,
        );

        // 내용 높이 vs 가용 높이 → 타일 균등 분배
        var contentH = minH;
        for (final c in choices) {
          final painter = TextPainter(
            text: TextSpan(text: c, style: style),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: textMaxW);
          contentH = math.max(contentH, painter.height + vPad * 2 + 4);
        }

        final totalGaps = gap * math.max(0, rows - 1);
        final perRowFromSpace = rows > 0 && maxH.isFinite
            ? (maxH - totalGaps) / rows
            : minH;
        var uniformH = contentH;
        if (perRowFromSpace.isFinite &&
            perRowFromSpace > 0 &&
            perRowFromSpace >= minH * 0.85 &&
            contentH <= perRowFromSpace) {
          // 공간이 넉넉하면 행을 균등 분배
          uniformH = perRowFromSpace;
        }
        // 무한/비정상 값 방지 (스크롤 뷰 안 Row stretch 크래시 방지)
        if (!uniformH.isFinite || uniformH <= 0) {
          uniformH = minH;
        }
        uniformH = math.max(minH * 0.9, uniformH);

        final gridH = uniformH * rows + totalGaps;
        final needScroll = maxH.isFinite && gridH > maxH + 0.5;

        final rowWidgets = <Widget>[];
        for (var r = 0; r < rows; r++) {
          final children = <Widget>[];
          for (var c = 0; c < cols; c++) {
            final i = r * cols + c;
            if (c > 0) children.add(SizedBox(width: gap));
            if (i < n) {
              children.add(
                SizedBox(
                  width: tileW,
                  height: uniformH,
                  child: _ChoiceTile(
                    index: i + 1,
                    label: choices[i],
                    fontSize: choiceSize,
                    answered: answered,
                    isCorrectOption:
                        choices[i] == correctEn ||
                        choices[i].toLowerCase() == correctEn.toLowerCase(),
                    isSelected:
                        selectedChoice != null &&
                        (choices[i] == selectedChoice ||
                            choices[i].toLowerCase() ==
                                selectedChoice!.toLowerCase()),
                    onPressed: answered ? null : () => onPick(choices[i]),
                    horizontalPad: hPad,
                    verticalPad: vPad,
                  ),
                ),
              );
            } else {
              children.add(SizedBox(width: tileW, height: uniformH));
            }
          }
          // 고정 높이로 감싸 스크롤 영역에서도 세로 제약 유지
          rowWidgets.add(
            SizedBox(
              height: uniformH,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          );
          if (r < rows - 1) rowWidgets.add(SizedBox(height: gap));
        }

        final column = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: rowWidgets,
        );

        if (needScroll) {
          return SingleChildScrollView(child: column);
        }
        return column;
      },
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.index,
    required this.label,
    required this.fontSize,
    required this.answered,
    required this.isCorrectOption,
    required this.isSelected,
    required this.onPressed,
    required this.horizontalPad,
    required this.verticalPad,
  });

  final int index;
  final String label;
  final double fontSize;
  final bool answered;
  final bool isCorrectOption;
  final bool isSelected;
  final VoidCallback? onPressed;
  final double horizontalPad;
  final double verticalPad;

  @override
  Widget build(BuildContext context) {
    final paper = WordNotebook.active(context);
    final ink = paper ? PaperTokens.ink : Colors.white;
    Color bg = Colors.white.withValues(alpha: 0.10);
    Color border = Colors.white.withValues(alpha: 0.32);
    if (answered) {
      if (isCorrectOption) {
        bg = Colors.green.withValues(alpha: 0.42);
        border = Colors.greenAccent.withValues(alpha: 0.7);
      } else if (isSelected) {
        bg = Colors.red.withValues(alpha: 0.32);
        border = Colors.redAccent.withValues(alpha: 0.65);
      }
    }

    if (paper) {
      final state = answered && isCorrectOption
          ? PaperChoiceState.correct
          : answered && isSelected
          ? PaperChoiceState.wrong
          : PaperChoiceState.idle;
      bg = state.fill;
      border = state.edge;
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 1.2),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: verticalPad,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 26,
                  child: Text(
                    index <= 5
                        ? const ['①', '②', '③', '④', '⑤'][index - 1]
                        : '$index',
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(width: scaledSpacing(context, 6)),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      color: ink,
                    ),
                    textAlign: TextAlign.left,
                    softWrap: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
