import 'package:flutter/material.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';

/// 한 문항 안에서 칸을 바꿔도 해당 칸의 손글씨를 유지한다.
class VerbAnswerInkFields extends StatelessWidget {
  const VerbAnswerInkFields({
    super.key,
    required this.padKeys,
    required this.activeSlot,
    required this.onCandidates,
    required this.onEdited,
    required this.onStateChanged,
    this.recognizeCandidatesOverride,
  });

  final List<GlobalKey<AnswerInkPadState>> padKeys;
  final int activeSlot;
  final void Function(int, List<String>) onCandidates;
  final ValueChanged<int> onEdited;
  final VoidCallback onStateChanged;
  final AnswerInkCandidatesRecognizer? recognizeCandidatesOverride;

  @override
  Widget build(BuildContext context) => IndexedStack(
    index: activeSlot,
    sizing: StackFit.expand,
    children: [
      for (var i = 0; i < padKeys.length; i++)
        AnswerInkPad(
          key: padKeys[i],
          enabled: i == activeSlot,
          expand: true,
          hideHeaderBar: true,
          recognitionMode: InkRecognitionMode.letters,
          autoRecognize: false,
          onRecognized: (_) {},
          onRecognizedCandidates: (values) => onCandidates(i, values),
          onStrokesEdited: () => onEdited(i),
          onInkChanged: onStateChanged,
          recognizeCandidatesOverride: recognizeCandidatesOverride,
        ),
    ],
  );
}
