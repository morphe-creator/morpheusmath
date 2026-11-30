/// 퀴즈·연습이 한 단원을 끝냈을 때 알린다. 매일 미션함이 같은 날 칸을 닫는 데 쓴다.
class LessonCompletionBus {
  LessonCompletionBus._();

  static final List<void Function(String levelId)> _listeners = [];

  static void addListener(void Function(String levelId) listener) {
    _listeners.add(listener);
  }

  static void removeListener(void Function(String levelId) listener) {
    _listeners.remove(listener);
  }

  static void emit(String levelId) {
    if (levelId.isEmpty) return;
    for (final listener in List.of(_listeners)) {
      listener(levelId);
    }
  }
}
