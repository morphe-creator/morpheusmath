/// 단계별 훈련 경로. 분야(field) 키를 항상 포함한다.
library;

abstract final class StagedReadingRoutes {
  static const root = '/nonfiction-training/staged';

  static String fieldOf(String field) => '$root/$field';

  static String stageOf(String field, int stage) =>
      '$root/$field/stage/$stage';

  static String unitOf(String field, String unitId) =>
      '$root/$field/unit/$unitId';

  static String quizOf(String field, String unitId) =>
      '${unitOf(field, unitId)}/quiz';

  static String writingOf(String field, String unitId) =>
      '${unitOf(field, unitId)}/writing';
}
