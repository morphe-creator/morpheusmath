/// 단계별 훈련 진도 키. 분야를 키 앞에 붙인다.
library;

import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';

abstract final class StagedReadingProgress {
  /// LessonTrack와 함께 쓰는 챕터 키. 예: philosophy|SR-philosophy-S1-01
  static String chapterKey({
    required String field,
    required String unitId,
  }) =>
      '$field|$unitId';

  static String chapterKeyFor(StagedReadingUnit unit) =>
      chapterKey(field: unit.field, unitId: unit.id);

  static String writingDraftKey({
    required String field,
    required String writingId,
  }) =>
      'staged_reading.writing.$field.$writingId';
}
