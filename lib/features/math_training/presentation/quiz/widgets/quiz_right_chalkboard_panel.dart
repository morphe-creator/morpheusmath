import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/domain/intercept_answer.dart';
import 'package:morpheusmath/features/math_training/domain/linear_equation_answer.dart';
import 'package:morpheusmath/features/math_training/domain/remainder_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';
import 'package:morpheusmath/features/math_training/domain/xy_pair_answer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_input_panel.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_keypad.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/practice_mode_tab_bar.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/scratch_pad.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 오른쪽 칠판: (그래프) · 필기 · 키패드 · 연습장 탭
class QuizRightChalkboardPanel extends StatefulWidget {
  const QuizRightChalkboardPanel({
    super.key,
    required this.problemIndex,
    required this.scratchPadKey,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.extraSymbols = const [],
    this.inkSideSymbols = const [],
    this.graphChild,
    this.initialTabIndex = 0,
    this.showRemainderHint = false,
    this.sequentialRemainder = false,
    this.remainderInput,
    this.onRemainderChanged,
    this.sequentialA1d = false,
    this.sequenceA1dInput,
    this.onSequenceA1dChanged,
    this.onSequenceA1dConfirm,
    this.sequentialSumEven = false,
    this.sequenceSumEvenInput,
    this.onSequenceSumEvenChanged,
    this.expectedSumEven,
    this.sequentialIntercept = false,
    this.interceptInput,
    this.onInterceptChanged,
    this.interceptSingleAskX,
    this.showInterceptHint = false,
    this.sequentialLinearEquation = false,
    this.linearEquationInput,
    this.onLinearEquationChanged,
    this.sequentialXYPair = false,
    this.xyPairInput,
    this.onXYPairChanged,
  });

  final int problemIndex;
  final GlobalKey<ScratchPadState> scratchPadKey;
  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final List<String> extraSymbols;
  final List<String> inkSideSymbols;
  final Widget? graphChild;
  final int initialTabIndex;
  final bool showRemainderHint;
  final bool sequentialRemainder;
  final RemainderAnswerInput? remainderInput;
  final ValueChanged<RemainderAnswerInput>? onRemainderChanged;
  final bool sequentialA1d;
  final SequenceA1dAnswerInput? sequenceA1dInput;
  final ValueChanged<SequenceA1dAnswerInput>? onSequenceA1dChanged;
  final VoidCallback? onSequenceA1dConfirm;
  final bool sequentialSumEven;
  final SequenceSumEvenAnswerInput? sequenceSumEvenInput;
  final ValueChanged<SequenceSumEvenAnswerInput>? onSequenceSumEvenChanged;
  final SumEvenExpected? expectedSumEven;
  final bool sequentialIntercept;
  final InterceptAnswerInput? interceptInput;
  final ValueChanged<InterceptAnswerInput>? onInterceptChanged;
  final bool? interceptSingleAskX;
  final bool showInterceptHint;
  final bool sequentialLinearEquation;
  final LinearEquationAnswerInput? linearEquationInput;
  final ValueChanged<LinearEquationAnswerInput>? onLinearEquationChanged;
  final bool sequentialXYPair;
  final XYPairAnswerInput? xyPairInput;
  final ValueChanged<XYPairAnswerInput>? onXYPairChanged;

  @override
  State<QuizRightChalkboardPanel> createState() =>
      _QuizRightChalkboardPanelState();
}

class _QuizRightChalkboardPanelState extends State<QuizRightChalkboardPanel>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late final bool _hasGraph;

  @override
  void initState() {
    super.initState();
    _hasGraph = widget.graphChild != null;
    final tabCount = _hasGraph ? 4 : 3;
    final initial = widget.initialTabIndex.clamp(0, tabCount - 1);
    _tabs = TabController(length: tabCount, vsync: this, initialIndex: initial);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _handleInkRecognized(String recognized) {
    if (!widget.enabled) return;
    if (widget.sequentialIntercept &&
        widget.interceptInput != null &&
        widget.onInterceptChanged != null) {
      final next = widget.interceptInput!.copy();
      next.applyInkRecognition(recognized);
      widget.onInterceptChanged!(next);
      return;
    }
    if (widget.sequentialRemainder &&
        widget.remainderInput != null &&
        widget.onRemainderChanged != null) {
      final next = widget.remainderInput!.copy();
      next.applyInkRecognition(recognized);
      widget.onRemainderChanged!(next);
      return;
    }
    if (widget.sequentialA1d &&
        widget.sequenceA1dInput != null &&
        widget.onSequenceA1dChanged != null) {
      final next =
          widget.sequenceA1dInput!.applyInkRecognition(recognized);
      widget.onSequenceA1dChanged!(next);
      return;
    }
    if (widget.sequentialLinearEquation &&
        widget.linearEquationInput != null &&
        widget.onLinearEquationChanged != null) {
      final next = widget.linearEquationInput!.copy();
      next.applyInkRecognition(recognized);
      widget.onLinearEquationChanged!(next);
      return;
    }
    if (widget.sequentialXYPair &&
        widget.xyPairInput != null &&
        widget.onXYPairChanged != null) {
      final next = widget.xyPairInput!.copy();
      next.applyInkRecognition(recognized);
      widget.onXYPairChanged!(next);
      return;
    }
    if (widget.sequentialSumEven &&
        widget.sequenceSumEvenInput != null &&
        widget.onSequenceSumEvenChanged != null &&
        widget.expectedSumEven != null) {
      final next = widget.sequenceSumEvenInput!.copy();
      final digits = recognized.replaceAll(RegExp(r'[^\d]'), '');
      if (digits.isNotEmpty) {
        next.appendDigit(digits.substring(digits.length - 1));
        next.advanceIfCorrect(widget.expectedSumEven!);
      }
      widget.onSequenceSumEvenChanged!(next);
      return;
    }
    widget.onChanged(mergeInkRecognition(widget.value, recognized));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final inkOk = digitalInkSupported;

    final tabs = <Tab>[
      if (_hasGraph)
        practiceModeTab(
          context,
          icon: Icons.show_chart_outlined,
          label: l10n.quizGraphTab,
        ),
      practiceModeTab(
        context,
        icon: Icons.draw_outlined,
        label: l10n.answerHandwriting,
      ),
      practiceModeTab(
        context,
        icon: Icons.dialpad_outlined,
        label: l10n.answerKeyboardInput,
      ),
      practiceModeTab(
        context,
        icon: Icons.edit_note_outlined,
        label: l10n.scratchPad,
      ),
    ];

    final views = <Widget>[
      if (_hasGraph) widget.graphChild!,
      inkOk
          ? AnswerInkPad(
              key: ValueKey('ink-${widget.problemIndex}'),
              enabled: widget.enabled,
              expand: true,
              hideHeaderBar: true,
              sideSymbols: widget.sequentialIntercept
                  ? const [',']
                  : widget.sequentialLinearEquation
                      ? const [',']
                      : widget.sequentialXYPair
                          ? const [',']
                          : widget.sequentialRemainder
                              ? const ['R']
                              : widget.inkSideSymbols,
              onSideSymbol: (symbol) {
                if (widget.sequentialIntercept &&
                    symbol == ',' &&
                    widget.interceptInput != null &&
                    widget.onInterceptChanged != null) {
                  final next = widget.interceptInput!.copy();
                  next.advanceToY();
                  widget.onInterceptChanged!(next);
                  return;
                }
                if (widget.sequentialLinearEquation &&
                    symbol == ',' &&
                    widget.linearEquationInput != null &&
                    widget.onLinearEquationChanged != null) {
                  final next = widget.linearEquationInput!.copy();
                  next.advanceToB();
                  widget.onLinearEquationChanged!(next);
                  return;
                }
                if (widget.sequentialXYPair &&
                    symbol == ',' &&
                    widget.xyPairInput != null &&
                    widget.onXYPairChanged != null) {
                  final next = widget.xyPairInput!.copy();
                  next.advanceToY();
                  widget.onXYPairChanged!(next);
                  return;
                }
                if (widget.sequentialRemainder &&
                    symbol == 'R' &&
                    widget.remainderInput != null &&
                    widget.onRemainderChanged != null) {
                  final next = widget.remainderInput!.copy();
                  next.advanceToRemainder();
                  widget.onRemainderChanged!(next);
                  return;
                }
                widget.onChanged(widget.value + symbol);
              },
              onRecognized: _handleInkRecognized,
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  l10n.answerInkUnsupported,
                  style: const TextStyle(color: Colors.white54),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
      LayoutBuilder(
        builder: (context, constraints) => AnswerKeypad(
          value: widget.sequentialA1d ||
                  widget.sequentialSumEven ||
                  widget.sequentialLinearEquation ||
                  widget.sequentialXYPair
              ? ''
              : widget.value,
          onChanged: widget.onChanged,
          showValueDisplay: widget.sequentialIntercept ||
              widget.sequentialRemainder ||
              widget.sequentialA1d ||
              widget.sequentialSumEven ||
              widget.sequentialLinearEquation ||
              widget.sequentialXYPair,
          extraSymbols: widget.extraSymbols,
          showRemainderHint: widget.showRemainderHint,
          enabled: widget.enabled,
          maxHeight: constraints.maxHeight,
          sequentialRemainder: widget.sequentialRemainder,
          remainderInput: widget.remainderInput,
          onRemainderChanged: widget.onRemainderChanged,
          sequentialA1d: widget.sequentialA1d,
          sequenceA1dInput: widget.sequenceA1dInput,
          onSequenceA1dChanged: widget.onSequenceA1dChanged,
          onSequenceA1dConfirm: widget.onSequenceA1dConfirm,
          sequentialSumEven: widget.sequentialSumEven,
          sequenceSumEvenInput: widget.sequenceSumEvenInput,
          onSequenceSumEvenChanged: widget.onSequenceSumEvenChanged,
          expectedSumEven: widget.expectedSumEven,
          sequentialIntercept: widget.sequentialIntercept,
          interceptInput: widget.interceptInput,
          onInterceptChanged: widget.onInterceptChanged,
          interceptSingleAskX: widget.interceptSingleAskX,
          showInterceptHint: widget.showInterceptHint,
          sequentialLinearEquation: widget.sequentialLinearEquation,
          linearEquationInput: widget.linearEquationInput,
          onLinearEquationChanged: widget.onLinearEquationChanged,
          sequentialXYPair: widget.sequentialXYPair,
          xyPairInput: widget.xyPairInput,
          onXYPairChanged: widget.onXYPairChanged,
        ),
      ),
      ExpandableScratchPad(
        scratchPadKey: widget.scratchPadKey,
        enabled: widget.enabled,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        practiceModeTabBar(
          context: context,
          controller: _tabs,
          isScrollable: _hasGraph,
          tabs: tabs,
        ),
        SizedBox(height: quizSpacing(context, 4)),
        Expanded(
          child: AnimatedBuilder(
            animation: _tabs,
            builder: (context, _) => IndexedStack(
              index: _tabs.index,
              sizing: StackFit.expand,
              children: views,
            ),
          ),
        ),
      ],
    );
  }
}
