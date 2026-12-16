import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/templates/source_blocks/source_blocks.dart';

/// 검수된 통합사회 문항(JSON → [SciencePredictItem])을 과학·사회·정보 공용
/// 종이 화면([AssessmentScreen]) 문항으로 바꾼다.
///
/// 지문은 자료 칸에 공용 자료 부품으로 그린다. 「갑: …」처럼 화자가 앞에 붙은
/// 줄이 이어지면 갑·을 대화 블록([DialogueBlock])으로, 표는 공용 표로 보여 준다.
AssessmentItem reviewedSocialAssessmentItem(
  SciencePredictItem item, {
  String? figure,
}) {
  final cut = item.question.lastIndexOf('\n\n');
  final passage = cut < 0 ? '' : item.question.substring(0, cut).trim();
  final prompt = cut < 0 ? item.question : item.question.substring(cut + 2);
  final image = item.imageAsset ?? figure;
  final hasMaterial =
      passage.isNotEmpty || item.tables.isNotEmpty || image != null;
  return AssessmentItem(
    id: item.id,
    prompt: prompt.trim(),
    explanation: item.why,
    options: item.choices,
    correctOption: item.correctIndex,
    optionFeedback: item.wrongReasons == null
        ? const []
        : [for (final reason in item.wrongReasons!) reason ?? ''],
    wideMaterial: item.tables.isNotEmpty || passage.length > 220,
    material: hasMaterial
        ? (_) => ReviewedSocialMaterial(
            key: ValueKey('reviewed-social-material-${item.id}'),
            passage: passage,
            tables: item.tables,
            image: image,
          )
        : null,
  );
}

final _speakerLine = RegExp(
  r'^(갑|을|병|정|무|교사|학생|학생 [A-E]|[A-E]|기자|시민 [A-E]|주민 [A-E])\s*:\s*(.+)$',
);

/// 「갑: …」 대화 줄을 (화자, 말)로 나눈다. 화자 줄이 아니면 null.
(String, String)? reviewedSocialSpeakerTurn(String line) {
  final match = _speakerLine.firstMatch(line.trim());
  return match == null ? null : (match.group(1)!, match.group(2)!.trim());
}

class ReviewedSocialMaterial extends StatelessWidget {
  const ReviewedSocialMaterial({
    super.key,
    required this.passage,
    this.tables = const [],
    this.image,
  });

  final String passage;
  final List<ScienceTheoryTable> tables;
  final String? image;

  @override
  Widget build(BuildContext context) {
    final blocks = <Widget>[];
    final turns = <(String, String)>[];
    void flushTurns() {
      if (turns.isEmpty) return;
      blocks.add(DialogueBlock(turns: List.of(turns)));
      turns.clear();
    }

    for (final line in passage.split('\n')) {
      if (line.trim().isEmpty) {
        flushTurns();
        continue;
      }
      final turn = reviewedSocialSpeakerTurn(line);
      if (turn != null) {
        turns.add(turn);
        continue;
      }
      flushTurns();
      final boxed = line.trim() == '〈보기〉' || line.trim() == '<보기>';
      blocks.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            line.trim(),
            style: TextStyle(
              height: 1.55,
              fontWeight: boxed ? FontWeight.w800 : FontWeight.w400,
            ),
          ),
        ),
      );
    }
    flushTurns();
    for (final (i, table) in tables.indexed) {
      blocks.add(
        PracticeSourceView(
          source: PracticeSource(
            id: 'table-$i',
            title: '',
            rows: [table.headers, ...table.rows],
          ),
        ),
      );
    }
    if (image case final path?) {
      blocks.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Image.asset(
            path,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: blocks,
    );
  }
}
