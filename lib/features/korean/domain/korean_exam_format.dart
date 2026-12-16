/// 비문학 시험 화면용 표기. 학생에게 보이는 번호·머리말만 다룬다.
enum KoreanQuizSessionMode {
  /// 한 문항씩 바로 채점한다.
  practice,

  /// 세트를 모두 고른 뒤 한꺼번에 채점한다.
  exam,
}

enum KoreanPassageLengthClass {
  short,
  standard,
}

abstract final class KoreanExamFormat {
  KoreanExamFormat._();

  static const circledLabels = ['①', '②', '③', '④', '⑤'];

  /// 권장 세트 시간(분). 화면 안내에만 쓰고, 시간이 지나도 강제 제출하지 않는다.
  static const recommendedSetMinutesMin = 8;
  static const recommendedSetMinutesMax = 12;

  /// 이 글자 수(공백 포함) 미만이면 단문으로 보고 4문항을 권장한다.
  static const shortPassageCharLimit = 1500;

  static String optionLabel(int index) {
    if (index >= 0 && index < circledLabels.length) {
      return circledLabels[index];
    }
    return '${index + 1}.';
  }

  /// `[1~4] 다음 글을 읽고 물음에 답하시오.`
  static String setHeader({int start = 1, required int end}) {
    final safeStart = start < 1 ? 1 : start;
    final safeEnd = end < safeStart ? safeStart : end;
    return '[$safeStart~$safeEnd] 다음 글을 읽고 물음에 답하시오.';
  }

  /// 발문 앞에 `1.`을 붙인다. 이미 번호가 있으면 지금 번호로 바꾼다.
  static String numberedStem(int number, String stem) {
    final trimmed = stem.trimLeft();
    final stripped = trimmed.replaceFirst(
      RegExp(r'^(\d+\s*[.．]|[①-⑳])\s*'),
      '',
    );
    return '$number. ${stripped.trimLeft()}';
  }

  static int charCount(String text) => text.trim().length;

  static KoreanPassageLengthClass lengthClass(int charCount) {
    return charCount < shortPassageCharLimit
        ? KoreanPassageLengthClass.short
        : KoreanPassageLengthClass.standard;
  }

  /// 단문은 4문항, 그 외·(가)(나)는 최대 6문항.
  static int recommendedQuestionCount({
    required int charCount,
    bool hasGaNa = false,
  }) {
    if (hasGaNa) return 6;
    return lengthClass(charCount) == KoreanPassageLengthClass.short ? 4 : 6;
  }

  static bool hasGaNa(String text) {
    return text.contains('(가)') && text.contains('(나)');
  }

  static bool isNegativeStem(String stem) {
    final text = stem.replaceAll(RegExp(r'\s+'), '');
    const negatives = [
      '적절하지않은',
      '적절하지못하다',
      '일치하지않는',
      '거리가먼',
      '볼수없는',
      '말할수없는',
      '해당하지않는',
      '아닌것은',
    ];
    return negatives.any(text.contains);
  }

  static int negativeStemCount(Iterable<String> stems) =>
      stems.where(isNegativeStem).length;

  static double negativeStemRatio(Iterable<String> stems) {
    final list = stems.toList();
    if (list.isEmpty) return 0;
    return negativeStemCount(list) / list.length;
  }

  /// 부정 발문이 절반 미만이면 품질 경고.
  static const negativeStemRatioTarget = 0.5;

  static bool hasNegativeStemBalanceWarning(Iterable<String> stems) {
    final list = stems.toList();
    if (list.length < 2) return false;
    return negativeStemRatio(list) < negativeStemRatioTarget;
  }

  static String formatElapsed(Duration elapsed) {
    final total = elapsed.inSeconds;
    final m = total ~/ 60;
    final s = total % 60;
    return '$m분 ${s.toString().padLeft(2, '0')}초';
  }

  static const recommendedTimeGuide = '권장 시간 8~12분';
}

/// 지문의 같은 낱말에 ⓐ, ㉠처럼 표지를 한 번만 붙인다.
abstract final class KoreanSharedPassageMarks {
  KoreanSharedPassageMarks._();

  static const circleLetters = ['ⓐ', 'ⓑ', 'ⓒ', 'ⓓ', 'ⓔ'];
  static const circledHangul = ['㉠', '㉡', '㉢', '㉣', '㉤'];

  /// [words] 순서대로 지문에 처음 나오는 위치에 표지를 붙인다.
  /// 이미 표지가 붙어 있으면 그대로 둔다.
  static String apply({
    required String passage,
    required List<String> words,
    bool hangulMarks = false,
  }) {
    final marks = hangulMarks ? circledHangul : circleLetters;
    var result = passage;
    var used = 0;
    for (final raw in words) {
      if (used >= marks.length) break;
      final word = raw.trim();
      if (word.isEmpty) continue;
      if (_alreadyMarked(result, word)) continue;
      final index = result.indexOf(word);
      if (index < 0) continue;
      final mark = marks[used++];
      result = result.replaceFirst(word, '$mark$word');
    }
    return result;
  }

  static bool _alreadyMarked(String passage, String word) {
    final marks = [...circleLetters, ...circledHangul].join();
    return RegExp('[$marks]$word').hasMatch(passage);
  }
}
