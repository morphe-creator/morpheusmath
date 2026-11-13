/// 예문 빈칸 — `( A )` 플레이스홀더, 필기·정답 시 채움
class ClozeBlankDisplay {
  const ClozeBlankDisplay._();

  static final _blankPattern = RegExp(r'_+');

  /// 정답의 첫 알파벳 (공백·하이픈 등은 건너뜀)
  static String firstLetter(String answerWord) {
    final letters = _lettersOnly(answerWord);
    return letters.isEmpty ? '' : letters[0].toUpperCase();
  }

  /// 정답에 포함된 알파벳 수. 기존 화면 표시 로직과의 호환을 유지한다.
  static int letterCount(String answerWord) => _lettersOnly(answerWord).length;

  /// 빈칸 힌트 — 첫 글자 제시 `( A )`
  static String hint(String answerWord) {
    final letter = firstLetter(answerWord);
    if (letter.isEmpty) return '( ? )';
    return '( $letter )';
  }

  /// `_____` 자리에 [filled] 또는 [hint]를 넣은 예문 텍스트
  static String renderSentence({
    required String template,
    required String answerWord,
    String? filled,
    bool? answeredCorrect,
  }) {
    final blank = _resolveBlank(
      answerWord: answerWord,
      filled: filled,
      answeredCorrect: answeredCorrect,
    );
    if (!_blankPattern.hasMatch(template)) return template;
    return template.replaceFirst(_blankPattern, blank);
  }

  /// 완성된 예문에서 표면형을 빈칸 또는 정답으로 치환
  static String blankWordInSentence({
    required String sentence,
    required String answerWord,
    String? filled,
    bool? answeredCorrect,
  }) {
    final blank = _resolveBlank(
      answerWord: answerWord,
      filled: filled,
      answeredCorrect: answeredCorrect,
    );
    final pattern = RegExp(
      '\\b${_escapeRegex(answerWord)}\\b',
      caseSensitive: false,
    );
    if (pattern.hasMatch(sentence)) {
      return sentence.replaceFirst(pattern, blank);
    }
    return sentence;
  }

  /// RichText용 — 빈칸 구간만 강조
  static ({String before, String blank, String after}) splitForDisplay({
    required String template,
    required String answerWord,
    String? filled,
    bool? answeredCorrect,
  }) {
    final match = _blankPattern.firstMatch(template);
    if (match == null) {
      return (before: template, blank: '', after: '');
    }
    final blank = _resolveBlank(
      answerWord: answerWord,
      filled: filled,
      answeredCorrect: answeredCorrect,
    );
    return (
      before: template.substring(0, match.start),
      blank: blank,
      after: template.substring(match.end),
    );
  }

  static String _resolveBlank({
    required String answerWord,
    String? filled,
    bool? answeredCorrect,
  }) {
    if (answeredCorrect == true) return answerWord;
    if (filled != null && filled.trim().isNotEmpty) return filled.trim();
    return hint(answerWord);
  }

  static String _lettersOnly(String word) =>
      word.replaceAll(RegExp(r'[^a-zA-Z]'), '');

  static String _escapeRegex(String word) =>
      word.replaceAllMapped(RegExp(r'[.*+?^${}()|[\]\\]'), (m) => '\\${m[0]}');
}
