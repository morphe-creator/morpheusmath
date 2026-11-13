import 'dart:math';

/// 객관식(5지선다) 문제 공통 규칙.
abstract final class McQuestionUtils {
  static const choiceCount = 5;
  static const distractorCount = choiceCount - 1;

  /// 정답 1개 + 오답 풀에서 [distractorCount]개를 뽑아 5지선다를 만듭니다.
  static ({List<String> options, int correctIndex})? buildFiveChoices({
    required String correct,
    required Iterable<String> distractorPool,
    Random? random,
  }) {
    final answer = correct.trim();
    if (answer.isEmpty) return null;

    final rnd = random ?? Random();
    final distractors = <String>{};
    final pool = distractorPool
        .map((d) => d.trim())
        .where((d) => d.isNotEmpty && d != answer)
        .toList();

    if (pool.length < distractorCount) return null;

    pool.shuffle(rnd);
    for (final d in pool) {
      distractors.add(d);
      if (distractors.length >= distractorCount) break;
    }
    if (distractors.length < distractorCount) return null;

    final options = [answer, ...distractors]..shuffle(rnd);
    return (options: options, correctIndex: options.indexOf(answer));
  }

  /// 저장된 문제가 5지선다 형식인지 확인합니다.
  static bool hasFiveChoices(Map<String, dynamic> question) {
    final opts = question['options'];
    if (opts is! List || opts.length != choiceCount) return false;
    final idx = (question['correctIndex'] as num?)?.toInt() ?? -1;
    return idx >= 0 && idx < choiceCount;
  }

  /// 5지선다가 아니면 null (기존 DB 호환: 5개 초과는 앞 5개만 사용).
  static Map<String, dynamic>? normalizeQuestion(Map<String, dynamic> raw) {
    final copy = Map<String, dynamic>.from(raw);
    final opts = (copy['options'] as List? ?? []).map((e) => e.toString()).toList();
    if (opts.length < choiceCount) return null;

    var correctIndex = (copy['correctIndex'] as num?)?.toInt() ?? 0;
    if (opts.length > choiceCount) {
      final trimmed = opts.take(choiceCount).toList();
      if (correctIndex >= choiceCount) return null;
      copy['options'] = trimmed;
      copy['correctIndex'] = correctIndex;
      return copy;
    }

    if (correctIndex < 0 || correctIndex >= choiceCount) return null;
    copy['options'] = opts;
    copy['correctIndex'] = correctIndex;
    return copy;
  }

  static List<Map<String, dynamic>> normalizeQuestions(
    Iterable<Map<String, dynamic>> questions,
  ) {
    return [
      for (final q in questions)
        if (normalizeQuestion(q) case final normalized?) normalized,
    ];
  }
}