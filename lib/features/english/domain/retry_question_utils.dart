import 'dart:math';

/// 오답 다시풀기 시 보기 순서를 바꿔도 되는 유형 (지문 위치·번호와 무관한 선지).
abstract final class RetryQuestionUtils {
  static const _shufflableTypes = {
    'title',
    'content_ko',
    'content_en',
    'content_match',
  };

  static String _resolveType(Map<String, dynamic> question) {
    return (question['_compositeType'] ?? question['questionType'] ?? '')
        .toString()
        .trim();
  }

  static bool optionsOrderIndependent(Map<String, dynamic> question) {
    return _shufflableTypes.contains(_resolveType(question));
  }

  /// 보기 텍스트 순서를 섞고 [correctIndex]를 함께 갱신합니다.
  static Map<String, dynamic> shuffleOptionsIfApplicable(
    Map<String, dynamic> question, {
    Random? random,
  }) {
    final copy = Map<String, dynamic>.from(question);
    if (!optionsOrderIndependent(copy)) return copy;

    final opts = copy['options'];
    if (opts is! List || opts.length < 2) return copy;

    final correctIndex = (copy['correctIndex'] as num?)?.toInt() ?? 0;
    if (correctIndex < 0 || correctIndex >= opts.length) return copy;

    final rnd = random ?? Random();
    final order = List<int>.generate(opts.length, (i) => i)..shuffle(rnd);

    copy['options'] = [for (final i in order) opts[i].toString()];
    copy['correctIndex'] = order.indexOf(correctIndex);
    return copy;
  }

  static List<Map<String, dynamic>> prepareForRetry(
    Iterable<Map<String, dynamic>> questions, {
    Random? random,
  }) {
    final rnd = random ?? Random();
    return [
      for (final q in questions)
        shuffleOptionsIfApplicable(q, random: rnd),
    ];
  }
}