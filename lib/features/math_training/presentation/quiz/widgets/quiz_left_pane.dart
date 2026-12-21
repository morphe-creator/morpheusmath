import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/correct_answer_circle_overlay.dart';

/// 퀴즈 왼쪽 패널: 진행·문제·(키패드)·피드백 — 정답확인·힌트는 문제 영역 오른쪽 아래
class QuizLeftPane extends StatelessWidget {
  const QuizLeftPane({
    super.key,
    required this.header,
    required this.question,
    this.keypad,
    this.reference,
    this.referenceLabel = '자료',
    this.questionSession,
    this.footer,
    this.submitButton,
    this.hintButton,
    this.hintPopup,
    this.showCorrectCircle = false,
    this.questionFlex = 2,
    this.keypadFlex = 3,
  });

  final Widget header;
  final Widget question;
  final Widget? keypad;
  final Widget? reference;
  final String referenceLabel;
  final Object? questionSession;
  final Widget? footer;
  final Widget? submitButton;
  final Widget? hintButton;
  final Widget? hintPopup;
  final bool showCorrectCircle;
  final int questionFlex;
  final int keypadFlex;

  bool get _hasBottomActions => submitButton != null || hintButton != null;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            SizedBox(height: scaledSpacing(context, 8)),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final minQuestionH = scaled(
                    context,
                    48.0,
                  ).clamp(32.0, 120.0).toDouble();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: questionFlex,
                        child: Builder(
                          builder: (context) {
                            final stem = LayoutBuilder(
                              builder: (context, scrollConstraints) {
                                final reserveBottom = _hasBottomActions
                                    ? scaled(context, 44.0)
                                    : 0.0;
                                return Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    SingleChildScrollView(
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight: math.max(
                                            minQuestionH,
                                            scrollConstraints.maxHeight,
                                          ),
                                          maxWidth: scrollConstraints.maxWidth,
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            right: _hasBottomActions
                                                ? scaledSpacing(context, 4)
                                                : 0,
                                            bottom: reserveBottom,
                                          ),
                                          child: question,
                                        ),
                                      ),
                                    ),
                                    if (showCorrectCircle)
                                      Positioned.fill(
                                        child: IgnorePointer(
                                          child: CorrectAnswerCircleOverlay(
                                            visible: showCorrectCircle,
                                          ),
                                        ),
                                      ),
                                    if (_hasBottomActions)
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            ?hintButton,
                                            if (hintButton != null &&
                                                submitButton != null)
                                              SizedBox(
                                                width: scaledSpacing(
                                                  context,
                                                  6,
                                                ),
                                              ),
                                            ?submitButton,
                                          ],
                                        ),
                                      ),
                                  ],
                                );
                              },
                            );
                            if (reference == null) return stem;
                            return QuizReferenceTabs(
                              key: ValueKey(questionSession),
                              question: stem,
                              reference: reference!,
                              label: referenceLabel,
                            );
                          },
                        ),
                      ),
                      if (keypad != null) ...[
                        SizedBox(height: scaledSpacing(context, 6)),
                        Expanded(flex: keypadFlex, child: keypad!),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        if (footer != null) Positioned(right: 0, bottom: 0, child: footer!),
        ?hintPopup,
      ],
    );
  }
}

/// Reference ink is scratch work, never the submitted answer.
class QuizReferenceTabs extends StatefulWidget {
  const QuizReferenceTabs({
    super.key,
    required this.question,
    required this.reference,
    required this.label,
  });

  final Widget question;
  final Widget reference;
  final String label;

  @override
  State<QuizReferenceTabs> createState() => _QuizReferenceTabsState();
}

class _QuizReferenceTabsState extends State<QuizReferenceTabs> {
  final _ink = ElemInkController();
  bool _showReference = false;
  bool _drawing = false;

  @override
  void dispose() {
    _ink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, bool reference) {
      final active = _showReference == reference;
      return Expanded(
        child: Semantics(
          selected: active,
          child: TextButton(
            key: ValueKey(
              reference ? 'quiz-reference-tab' : 'quiz-question-tab',
            ),
            onPressed: active
                ? null
                : () => setState(() => _showReference = reference),
            style: TextButton.styleFrom(
              backgroundColor: active
                  ? Theme.of(context).colorScheme.secondaryContainer
                  : null,
              disabledForegroundColor: Theme.of(
                context,
              ).colorScheme.onSecondaryContainer,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 2),
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(children: [tab('문제', false), tab(widget.label, true)]),
        Expanded(
          child: IndexedStack(
            sizing: StackFit.expand,
            index: _showReference ? 1 : 0,
            children: [
              widget.question,
              Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      key: const ValueKey('quiz-reference-ink-toggle'),
                      tooltip: _drawing ? '필기 끝내기' : '자료에 필기',
                      isSelected: _drawing,
                      selectedIcon: const Icon(Icons.edit_off_outlined),
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => setState(() => _drawing = !_drawing),
                    ),
                  ),
                  Expanded(
                    child: ClipRect(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          widget.reference,
                          ElemInkSurface(
                            controller: _ink,
                            enabled: _drawing,
                            paper: false,
                            surfaceKey: const ValueKey(
                              'quiz-reference-ink-surface',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Visibility(
                    visible: _drawing,
                    maintainState: true,
                    maintainAnimation: true,
                    maintainSize: true,
                    child: ElemInkToolbar(controller: _ink, enabled: _drawing),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
