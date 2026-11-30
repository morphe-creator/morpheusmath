/// 문제 틀: 객관식 / 그림 객관식 / 주관식 / 그림 주관식.
///
/// 가로 화면에서 왼쪽은 문항(필요하면 그림), 오른쪽은 연습장(손가락 필기).
/// 연습장의 필기는 문항이 바뀌면 지워지며 저장하지 않는다.
/// 효과음은 [ElemPageSfx] 호출 자리를 남겨 두었다(지금은 무음).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scratch_pad.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_infographic.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_sfx.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

/// 개념 원고에서 `형식: 객관식` 등을 골랐을 때. 왼쪽은 그림(있으면)·대화·입력, 오른쪽은 연습장.
Widget buildElemPageProblem(ElemPageContext c, {required bool withFigure}) {
  final fig = withFigure ? c.figure : null;
  return Row(
    key: ValueKey('elem-page-${c.step.type}'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: 52,
        child: Column(
          children: [
            if (fig != null) ...[
              Expanded(flex: 5, child: ElemFigureCard(figure: fig, label: c.step.title)),
              const SizedBox(height: 8),
            ],
            Expanded(flex: fig == null ? 10 : 5, child: c.chat()),
          ],
        ),
      ),
      const SizedBox(width: 10),
      Expanded(flex: 48, child: elemProblemScratchPad(keySuffix: '${c.stepIndex}-${c.beatIndex}')),
    ],
  );
}

Widget buildElemPageChoice(ElemPageContext c) => buildElemPageProblem(c, withFigure: false);
Widget buildElemPageChoiceFigure(ElemPageContext c) => buildElemPageProblem(c, withFigure: true);
Widget buildElemPageInput(ElemPageContext c) => buildElemPageProblem(c, withFigure: false);
Widget buildElemPageInputFigure(ElemPageContext c) => buildElemPageProblem(c, withFigure: true);

/// 연습 화면용 문제 틀 본문: 왼쪽 문항(+그림), 오른쪽 연습장.
class ElemProblemPracticeBody extends StatelessWidget {
  const ElemProblemPracticeBody({
    super.key,
    required this.problem,
    required this.padKey,
    this.answerBox,
    this.feedback,
    this.kindLabel = '문제',
  });

  final ElemProblem problem;
  final String padKey;
  final Widget? answerBox;
  final Widget? feedback;
  final String kindLabel;

  String get typeKey => ElemPageTypes.ofProblem(isChoice: problem.isChoice, hasFigure: problem.figure != null);

  @override
  Widget build(BuildContext context) {
    final fig = problem.figure;
    return Row(
      key: ValueKey('elem-problem-body-$typeKey'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 52,
          child: EyPaperCard(
            key: const ValueKey('elem-problem-question'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Align(alignment: Alignment.centerLeft, child: ElemPaneLabel(kindLabel)),
                if (fig != null) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 180,
                    child: ColoredBox(
                      color: Colors.white,
                      child: ElemFigureView(fig),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                elemMathText(
                  problem.prompt,
                  key: const ValueKey('elem-prompt'),
                  style: const TextStyle(
                    color: EyChrome.ink,
                    fontSize: ElemText.prompt + 2,
                    height: 1.4,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (answerBox != null) ...[
                  const SizedBox(height: 12),
                  answerBox!,
                ],
                if (feedback != null) ...[
                  const SizedBox(height: 12),
                  feedback!,
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(flex: 48, child: elemProblemScratchPad(keySuffix: padKey)),
      ],
    );
  }
}

/// 문항마다 키가 바뀌어 필기가 남지 않는다. 저장하지 않는다.
Widget elemProblemScratchPad({required String keySuffix}) {
  return EyPaperCard(
    key: ValueKey('elem-problem-pad-$keySuffix'),
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ElemPaneLabel('연습장'),
        const SizedBox(height: 6),
        Expanded(child: ElemScratchPad(key: ValueKey('elem-scratch-$keySuffix'))),
      ],
    ),
  );
}