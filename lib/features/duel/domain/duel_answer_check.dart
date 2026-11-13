import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart'
    show sameWordList;

/// 대결 작문 채점. 문법학습소 `acceptsBuilt`와 같은 단어열 비교에
/// 대소문자·끝 문장부호·곧은/둥근 따옴표 차이만 너그럽게 본다.
abstract final class DuelAnswerCheck {
  static final _punct = RegExp('[.,!?;:"\u201C\u201D]');
  static final _space = RegExp(r'\s+');

  static String normalizeToken(String token) => token
      .toLowerCase()
      .replaceAll('\u2019', "'")
      .replaceAll('\u2018', "'")
      .replaceAll(_punct, '')
      .trim();

  static List<String> tokens(String sentence) => [
    for (final raw in sentence.split(_space))
      if (normalizeToken(raw).isNotEmpty) normalizeToken(raw),
  ];

  /// [built] 카드 단어들이 [acceptedSentences] 중 하나와 같으면 true.
  static bool acceptsWords(List<String> built, List<String> acceptedSentences) {
    final words = [for (final w in built) ...tokens(w)];
    if (words.isEmpty) return false;
    for (final sentence in acceptedSentences) {
      if (sameWordList(words, tokens(sentence))) return true;
    }
    return false;
  }
}
