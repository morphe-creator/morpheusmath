import 'dart:io';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';

void require(bool test, String name) {
  if (!test) throw StateError(name);
}

void main() {
  final u = StagedReadingCatalog.regularUnits('social_science', 2).single;
  require(
    u.id == 'SR-social_science-S2-01' &&
        StagedReadingCatalog.isFirstRegularUnit(u),
    'route',
  );
  require(
    StagedReadingCatalog.regularUnits('social_science', 1).single.id ==
        'SR-social_science-S1-01',
    'prior',
  );
  require(
    u.storyParagraphs[2].startsWith('자료 1') &&
        u.storyParagraphs[3].startsWith('자료 2'),
    'source',
  );
  final expected = [1, 2, 0, 3, 1];
  require(u.questions.length == expected.length, 'bank');
  for (final (i, q) in u.questions.indexed) {
    require(
      q.no == i + 1 &&
          q.id == 'SR-social_science-S2-01-Q${i + 1}' &&
          q.choices.toSet().length == 4 &&
          q.answerIndex == expected[i] &&
          q.explanation.isNotEmpty &&
          StagedReadingCatalog.unitOfQuestion(q.id)?.id == u.id,
      q.id,
    );
  }
  final ids = StagedReadingCatalog.allUnits.map((u) => u.id).toList();
  require(ids.toSet().length == ids.length, 'duplicate');
  stdout.writeln(
    'PASS social_science S1 + S2, evidence + 5 items, catalog=${StagedReadingCatalog.unitCount}/${StagedReadingCatalog.examCount}/${StagedReadingCatalog.questionCount}',
  );
}
