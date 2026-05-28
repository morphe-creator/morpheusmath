import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/domain/remainder_answer.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_keypad.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

enum AnswerInputMode { ink, keypad }

class AnswerInputPanel extends StatelessWidget {
  const AnswerInputPanel({
    super.key,
    required this.value,
    required this.onChanged,
    required this.inputMode,
    required this.onInputModeChanged,
    required this.problemIndex,
    this.extraSymbols = const [],
    this.inkSideSymbols = const [],
    this.enabled = true,
    this.showRemainderHint = false,
    this.sequentialRemainder = false,
    this.remainderInput,
    this.onRemainderChanged,
    this.sequentialA1d = false,
    this.sequenceA1dInput,
    this.onSequenceA1dChanged,
    this.onSequenceA1dConfirm,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final AnswerInputMode inputMode;
  final ValueChanged<AnswerInputMode> onInputModeChanged;
  final int problemIndex;
  final List<String> extraSymbols;
  final List<String> inkSideSymbols;
  final bool enabled;
  final bool showRemainderHint;
  final bool sequentialRemainder;
  final RemainderAnswerInput? remainderInput;
  final ValueChanged<RemainderAnswerInput>? onRemainderChanged;
  final bool sequentialA1d;
  final SequenceA1dAnswerInput? sequenceA1dInput;
  final ValueChanged<SequenceA1dAnswerInput>? onSequenceA1dChanged;
  final VoidCallback? onSequenceA1dConfirm;

  static const _toolbarHeightBase = 28.0;

  bool get _inkAvailable => digitalInkSupported;

  void _selectMode(BuildContext context, AnswerInputMode mode) {
    if (mode == AnswerInputMode.ink && !_inkAvailable) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.answerInkUnsupported),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    if (mode != inputMode) {
      onInputModeChanged(mode);
    }
  }

  void _handleInkRecognized(String recognized) {
    if (sequentialRemainder &&
        remainderInput != null &&
        onRemainderChanged != null) {
      final next = remainderInput!.copy();
      next.applyInkRecognition(recognized);
      onRemainderChanged!(next);
      return;
    }
    onChanged(mergeInkRecognition(value, recognized));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final inkMode = inputMode == AnswerInputMode.ink;

    final toolbarHeight = quizSpacing(context, _toolbarHeightBase);

    if (inkMode && _inkAvailable) {
      return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: AnswerInkPad(
              key: ValueKey(problemIndex),
              enabled: enabled,
              expand: true,
              hideHeaderBar: true,
              sideSymbols: sequentialRemainder
                  ? const ['R']
                  : inkSideSymbols,
              onSideSymbol: (symbol) {
                if (sequentialRemainder &&
                    symbol == 'R' &&
                    remainderInput != null &&
                    onRemainderChanged != null) {
                  final next = remainderInput!.copy();
                  next.advanceToRemainder();
                  onRemainderChanged!(next);
                  return;
                }
                onChanged(value + symbol);
              },
              onRecognized: _handleInkRecognized,
              ),
            ),
            Positioned(
              top: 6,
              left: 6,
              child: _ModeToolbar(
                height: toolbarHeight,
                l10n: l10n,
                inkMode: inkMode,
                enabled: enabled,
                inkAvailable: _inkAvailable,
                alignStart: true,
                onSelectInk: () => _selectMode(context, AnswerInputMode.ink),
                onSelectKeypad: () =>
                    _selectMode(context, AnswerInputMode.keypad),
              ),
            ),
          ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ModeToolbar(
          height: toolbarHeight,
          l10n: l10n,
          inkMode: inkMode,
          enabled: enabled,
          inkAvailable: _inkAvailable,
          onSelectInk: () => _selectMode(context, AnswerInputMode.ink),
          onSelectKeypad: () => _selectMode(context, AnswerInputMode.keypad),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return AnswerKeypad(
                value: value,
                onChanged: onChanged,
                showValueDisplay: false,
                extraSymbols: extraSymbols,
                showRemainderHint: showRemainderHint,
                enabled: enabled,
                maxHeight: constraints.maxHeight,
                sequentialRemainder: sequentialRemainder,
                remainderInput: remainderInput,
                onRemainderChanged: onRemainderChanged,
                sequentialA1d: sequentialA1d,
                sequenceA1dInput: sequenceA1dInput,
                onSequenceA1dChanged: onSequenceA1dChanged,
                onSequenceA1dConfirm: onSequenceA1dConfirm,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ModeToolbar extends StatelessWidget {
  const _ModeToolbar({
    required this.height,
    required this.l10n,
    required this.inkMode,
    required this.enabled,
    required this.inkAvailable,
    required this.onSelectInk,
    required this.onSelectKeypad,
    this.alignStart = false,
  });

  final double height;
  final AppLocalizations l10n;
  final bool inkMode;
  final bool enabled;
  final bool inkAvailable;
  final VoidCallback onSelectInk;
  final VoidCallback onSelectKeypad;
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    final toolbar = SizedBox(
      height: height,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment:
            alignStart ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          _InputModeChip(
            label: l10n.answerHandwriting,
            icon: Icons.draw_outlined,
            selected: inkMode,
            enabled: enabled && inkAvailable,
            onTap: onSelectInk,
          ),
          const SizedBox(width: 6),
          _InputModeChip(
            label: l10n.answerKeyboardInput,
            icon: Icons.dialpad_outlined,
            selected: !inkMode,
            enabled: enabled,
            onTap: onSelectKeypad,
          ),
        ],
      ),
    );

    if (!alignStart) return toolbar;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(6),
      ),
      child: toolbar,
    );
  }
}

class _InputModeChip extends StatelessWidget {
  const _InputModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = selected ? Colors.amber : Colors.white70;
    final inactiveColor = enabled ? Colors.white54 : Colors.white30;

    return Material(
      color: selected
          ? Colors.amber.withValues(alpha: 0.2)
          : Colors.white10,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? activeColor : inactiveColor,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: selected ? activeColor : inactiveColor,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 필기 인식 결과를 기존 답(√ 등 기호 포함)과 병합합니다.
String mergeInkRecognition(String current, String recognized) {
  final next = recognized.trim();
  if (next.isEmpty) return current;
  if (current.isEmpty) return next;
  if (current.endsWith('√')) return current + next;
  if (RegExp(r'^-?\d+√$').hasMatch(current)) return current + next;
  return next;
}
