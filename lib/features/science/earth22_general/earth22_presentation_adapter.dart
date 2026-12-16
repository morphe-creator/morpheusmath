import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_dialogue.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_registry.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'earth22_development_adapter.dart';

enum Earth22AssessmentPhase {
  ox('개념 OX', AssessmentMode.ox),
  dataPractice('자료해석', AssessmentMode.practice1),
  practice1('실전문제 1', AssessmentMode.practice1),
  practice2('실전문제 2', AssessmentMode.practice2);

  const Earth22AssessmentPhase(this.title, this.screenMode);
  final String title;
  final AssessmentMode screenMode;
}

List<AssessmentItem> earth22AssessmentItems(
  Earth22Json unit,
  Earth22AssessmentPhase phase,
) {
  final raw = ((unit['assessment'] as Earth22Json)[phase.name] as List)
      .cast<Earth22Json>();
  final ids = <String>{};
  return [
    for (final q in raw)
      if (ids.add(q['id'] as String))
        _assessmentItem(unit, q, phase)
      else
        throw FormatException('지구과학 문항 ID 중복: ${q['id']}'),
  ];
}

AssessmentItem _assessmentItem(
  Earth22Json unit,
  Earth22Json q,
  Earth22AssessmentPhase phase,
) {
  final card = earth22AssessmentCard(unit, q);
  final ox = phase == Earth22AssessmentPhase.ox;
  final options = List<String>.from(q['options'] as List? ?? const []);
  final feedback = List<String>.from(q['optionFeedback'] as List? ?? const []);
  final correct = q['correctIndex'] as int?;
  final wrong = q['isTrue'] == false;
  if ((ox && q['isTrue'] is! bool) ||
      (!ox &&
          (options.length != 5 ||
              options.toSet().length != 5 ||
              feedback.length != options.length ||
              correct == null ||
              correct < 0 ||
              correct >= options.length))) {
    throw FormatException('지구과학 문항 형식 불일치: ${q['id']}');
  }
  return AssessmentItem(
    id: q['id'] as String,
    prompt: q['prompt'] as String,
    explanation: q['explanation'] as String,
    hint: q['hint'] as String?,
    wholeStatementOx: ox,
    falseClause: ox && wrong ? 0 : null,
    correction: q['correction'] as String?,
    options: options,
    correctOption: correct,
    optionFeedback: feedback,
    wideMaterial: card?.image != null,
    material: card == null ? null : (_) => Earth22SourceCardView(card: card),
  );
}

class Earth22SourceCardView extends StatelessWidget {
  const Earth22SourceCardView({super.key, required this.card});
  final Earth22AssessmentCard card;

  @override
  Widget build(BuildContext context) {
    final path = card.image;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(card.title, style: Theme.of(context).textTheme.titleMedium),
          if (path != null) _Earth22Figure(path, alt: card.alt),
          if (card.text.isNotEmpty) Text(card.text),
        ],
      ),
    );
  }
}

class _Earth22Figure extends StatelessWidget {
  const _Earth22Figure(this.path, {this.alt});
  final String path;
  final String? alt;

  Widget _buildArt(BoxFit fit) => Image.asset(
    path,
    fit: fit,
    semanticLabel: alt ?? '지구과학 자료 그림',
    errorBuilder: (_, _, _) => const Text('그림을 읽지 못했어요.'),
  );

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: 700,
          height: 700,
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: CloseButton(),
              ),
              Expanded(
                child: InteractiveViewer(
                  maxScale: 4,
                  child: _buildArt(BoxFit.contain),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    child: _buildArt(BoxFit.contain),
  );
}

/// Register when the Earth screen is opened with a complete asset index.
void registerEarth22VisualPage() {
  ElemPageRegistry.registerExtra(earth22VisualPage, (context) {
    final image = context.field('beat${context.beatIndex}');
    if (image.isEmpty || context.step.beats[context.beatIndex].prompt != null) {
      return buildElemPageDialogue(context);
    }
    final art = ElemTextScalePane.left(
      child: Center(child: _Earth22Figure(image)),
    );
    final chat = ElemTextScalePane.right(child: context.chat());
    return LayoutBuilder(
      builder: (_, box) {
        if (box.maxWidth >= 680) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: art),
              const SizedBox(width: 10),
              Expanded(child: chat),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: art),
            const SizedBox(height: 8),
            Expanded(child: chat),
          ],
        );
      },
    );
  });
}
