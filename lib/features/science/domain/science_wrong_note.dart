import 'package:morpheusmath/core/services/study_wrong_note.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

Future<void> savePredictWrong(
  String subject,
  String unit,
  SciencePredictItem item, {
  String? extraFigure,
}) async {
  if (item.correctIndex < 0 || item.correctIndex >= item.choices.length) return;
  final store = await StudyWrongNoteStore.open();
  Map<String, Object> table(ScienceTheoryTable value) => {
    'caption': value.caption,
    'rows': [value.headers, ...value.rows],
  };
  await store.wrong(subject, {
    'id': item.id,
    'unit': unit,
    'prompt': item.question,
    'options': item.choices,
    'answer': item.correctIndex,
    'explanation': [
      item.why,
      if (item.whyPoints case final points?) points,
    ].join('\n'),
    'assets': {
      if (item.imageAsset case final asset?) asset,
      if (item.sceneAsset case final asset?) asset,
      if (item.popupFigureAsset case final asset?) asset,
      if (extraFigure != null) extraFigure,
    }.toList(),
    'choiceAssets': item.choiceImageAssets,
    'sources': [
      for (final entry in item.materials)
        {
          'text': entry.text,
          if (entry.table case final value?) 'table': table(value),
        },
      for (final value in item.tables) {'table': table(value)},
    ],
  });
}
