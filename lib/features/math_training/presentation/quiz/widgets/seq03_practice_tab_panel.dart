import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_a1d_answer.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_keypad.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/practice_mode_tab_bar.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/scratch_pad.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 등차수열3(SEQ-03) — 연습장 영역: 필기 / 키패드 / 연습장 탭
class Seq03PracticeTabPanel extends StatefulWidget {
  const Seq03PracticeTabPanel({
    super.key,
    required this.problemIndex,
    required this.sequenceA1dInput,
    required this.onSequenceA1dChanged,
    required this.onSequenceA1dConfirm,
    required this.scratchPadKey,
    this.enabled = true,
    this.extraSymbols = const [],
  });

  final int problemIndex;
  final SequenceA1dAnswerInput sequenceA1dInput;
  final ValueChanged<SequenceA1dAnswerInput> onSequenceA1dChanged;
  final VoidCallback onSequenceA1dConfirm;
  final GlobalKey<ScratchPadState> scratchPadKey;
  final bool enabled;
  final List<String> extraSymbols;

  @override
  State<Seq03PracticeTabPanel> createState() => _Seq03PracticeTabPanelState();
}

class _Seq03PracticeTabPanelState extends State<Seq03PracticeTabPanel>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this, initialIndex: 1);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _onInkRecognized(String recognized) {
    if (!widget.enabled) return;
    final next = widget.sequenceA1dInput.applyInkRecognition(recognized);
    widget.onSequenceA1dChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final inkOk = digitalInkSupported;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        practiceModeTabBar(
          context: context,
          controller: _tabs,
          tabs: [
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
          ],
        ),
        SizedBox(height: quizSpacing(context, 4)),
        Expanded(
          child: AnimatedBuilder(
            animation: _tabs,
            builder: (context, _) => IndexedStack(
              index: _tabs.index,
              sizing: StackFit.expand,
              children: [
              inkOk
                  ? AnswerInkPad(
                      key: ValueKey('seq03-ink-${widget.problemIndex}'),
                      enabled: widget.enabled,
                      expand: true,
                      hideHeaderBar: true,
                      onRecognized: _onInkRecognized,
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
                  value: '',
                  onChanged: (_) {},
                  showValueDisplay: false,
                  extraSymbols: widget.extraSymbols,
                  enabled: widget.enabled,
                  maxHeight: constraints.maxHeight,
                  sequentialA1d: true,
                  sequenceA1dInput: widget.sequenceA1dInput,
                  onSequenceA1dChanged: widget.onSequenceA1dChanged,
                  onSequenceA1dConfirm: widget.onSequenceA1dConfirm,
                ),
              ),
              ScratchPad(
                key: widget.scratchPadKey,
                enabled: widget.enabled,
              ),
            ],
            ),
          ),
        ),
      ],
    );
  }
}
