/// 숙제 진입 세션 — 맵 해금과 무관하게 지정 스테이지만 플레이 허용.
/// 맵 노드를 영구 해금하지 않는다.
class HomeworkPlaySession {
  HomeworkPlaySession._();

  static String? assignmentId;
  static String? stageId;
  static String? subjectWire;

  static bool get isActive => stageId != null && stageId!.isNotEmpty;

  static bool allowsStage(String id) => isActive && stageId == id;

  static void begin({
    required String assignmentId,
    required String stageId,
    String? subjectWire,
  }) {
    HomeworkPlaySession.assignmentId = assignmentId;
    HomeworkPlaySession.stageId = stageId;
    HomeworkPlaySession.subjectWire = subjectWire;
  }

  static void clear() {
    assignmentId = null;
    stageId = null;
    subjectWire = null;
  }
}
