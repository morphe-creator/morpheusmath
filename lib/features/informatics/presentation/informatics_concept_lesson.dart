import 'package:flutter/material.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_code_examples.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_lab_specs.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_code_example_card.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_lab_pane.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_recaps.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_network_experiment.dart';
import 'package:morpheusmath/features/informatics/presentation/informatics_recap_card.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';

const _labPage = 'inf.authoredLab';
const _networkPage = 'inf.networkExperiment';
const _recapPage = 'inf.recap';
const _codePage = 'inf.codeExample';

/// Adds Info-only activities to the app plan without modifying authored TXT.
class InformaticsConceptLesson extends StatefulWidget {
  const InformaticsConceptLesson({
    super.key,
    required this.plan,
    required this.onFinish,
  });

  final ElemLessonPlan plan;
  final VoidCallback onFinish;

  @override
  State<InformaticsConceptLesson> createState() =>
      _InformaticsConceptLessonState();
}

class _InformaticsConceptLessonState extends State<InformaticsConceptLesson> {
  late final ElemLessonPlan _plan;

  @override
  void initState() {
    super.initState();
    // Use the existing typed step registry; no shared page or Social default changes.
    ElemPageRegistry.registerExtra(
      _networkPage,
      (c) => _activityLayout(
        c,
        const InformaticsNetworkExperiment(),
        key: const ValueKey('informatics-network-page'),
      ),
    );
    ElemPageRegistry.registerExtra(_labPage, (c) {
      final lab = informaticsLabSpecs[c.field('unit')];
      if (lab == null) return c.chat();
      return _activityLayout(
        c,
        InformaticsLabPane(key: ValueKey(lab.id), spec: lab),
        key: ValueKey('informatics-lab-page-${lab.unitId}'),
      );
    });
    ElemPageRegistry.registerExtra(_recapPage, (c) {
      final recap = informaticsRecaps[c.field('unit')];
      if (recap == null) return c.chat();
      return _activityLayout(
        c,
        InformaticsRecapCard(recap: recap),
        key: const ValueKey('informatics-recap-page'),
      );
    });
    ElemPageRegistry.registerExtra(_codePage, (c) {
      final examples = informaticsCodeExamplesFor(c.field('unit'));
      final index = int.tryParse(c.field('index')) ?? -1;
      if (index < 0 || index >= examples.length) return c.chat();
      final example = examples[index];
      return _activityLayout(
        c,
        InformaticsCodeExampleCard(
          key: ValueKey('informatics-code-${example.id}'),
          example: example,
        ),
        key: ValueKey('informatics-code-page-${example.id}'),
      );
    });
    _plan = _extend(widget.plan);
  }

  ElemLessonPlan _extend(ElemLessonPlan source) {
    final lab = informaticsLabSpecs[source.unitId];
    // The source intro may be represented as numbered app Step 1. The
    // authored title is the stable anchor, not the displayed array index.
    final labAfter = lab == null
        ? -1
        : source.steps.indexWhere((s) => s.title.trim() == lab.stepTitle);
    final codes = informaticsCodeExamplesFor(source.unitId);
    final isNetwork = source.unitId == 'INF-01';
    final marker = source.steps.indexWhere((s) => s.title.trim() == '통신 장치');
    final experimentAfter = marker >= 0 ? marker : source.steps.length - 1;
    return ElemLessonPlan(
      unitId: source.unitId,
      treeId: source.treeId,
      title: source.title,
      supplements: source.supplements,
      supplementAfter: source.supplementAfter,
      steps: [
        for (final (index, step) in source.steps.indexed) ...[
          step,
          // Runnable code right after the Step that explains it.
          for (final (k, code) in codes.indexed)
            if (code.afterStep == step.title.trim())
              ElemConceptStep(
                title: '실행 예제 · ${code.title}',
                type: _codePage,
                fields: {'unit': source.unitId, 'index': '$k'},
                beats: const [
                  ElemStepBeat(
                    speech:
                        '코드를 한 줄씩 따라 읽고 실행 결과를 먼저 예상해 보세요. 예상한 뒤 「실행 결과 보기」를 눌러 확인해요.',
                  ),
                ],
              ),
          if (isNetwork && index == experimentAfter)
            const ElemConceptStep(
              title: '연결 실험',
              type: _networkPage,
              beats: [
                ElemStepBeat(
                  speech:
                      '교실 안의 컴퓨터와 학교 밖 서버까지 연결했어요. 어느 연결을 끊으면 어디까지 데이터가 갈까요? 먼저 예상하고 실험해 봐요.',
                ),
              ],
            ),
          if (lab != null && index == labAfter)
            ElemConceptStep(
              title: '실습 · ${lab.title}',
              type: _labPage,
              fields: {'unit': lab.unitId},
              beats: [
                ElemStepBeat(
                  speech:
                      '방금 본 ${lab.stepTitle}을 직접 확인해 볼까요? 먼저 결과를 예상하고, 조건 하나를 바꿔 기록을 비교해 봐요.',
                ),
              ],
            ),
        ],
        if (informaticsRecaps.containsKey(source.unitId))
          ElemConceptStep(
            title: '인포그래픽 · 한눈에 정리',
            type: _recapPage,
            fields: {'unit': source.unitId},
            beats: const [
              ElemStepBeat(
                speech: '오늘 배운 내용을 그림 카드 한 장에 모았어요. 카드를 눌러 전체 화면으로 다시 살펴봐요.',
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ElemStepConceptView(
    plan: _plan,
    title: _plan.title,
    wrapChoices: true,
    accumulateDialogue: true,
    finishLabel: '이 단원으로 돌아가기',
    onFinish: widget.onFinish,
  );
}

Widget _activityLayout(
  ElemPageContext c,
  Widget activity, {
  required Key key,
}) => LayoutBuilder(
  key: key,
  builder: (context, bounds) {
    final landscape = bounds.maxWidth >= 680;
    final board = ElemTextScalePane.left(child: activity);
    final chat = ElemTextScalePane.right(child: c.chat());
    if (landscape) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 12, child: board),
          const SizedBox(width: 10),
          Expanded(flex: 9, child: chat),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 4, child: chat),
        const SizedBox(height: 8),
        Expanded(flex: 7, child: board),
      ],
    );
  },
);
