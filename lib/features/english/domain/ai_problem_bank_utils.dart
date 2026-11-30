/// AI 문제 뱅크(`aiProblemBanks`) 조회·판별 유틸.
/// 값은 List(grammar) 또는 Map(title/content: questions+correct/good 등) 혼용.
class AiProblemBankUtils {
  static const grammarLabels = ['a', 'b', 'c', 'd', 'e'];

  static bool isTitleBankKey(String key) =>
      key == 'title' || key == 'title_ko' || key == 'title_en';

  static const writingCardMinItems = 3;

  /// (a)text(a) → (a)[text] 변환. 기존 DB 호환용.
  static String normalizeGrammarSentence(String sent) {
    if (sent.isEmpty) return sent;
    var result = sent;
    for (final label in grammarLabels) {
      final pattern = RegExp(r'\(' + label + r'\)\s*([^\(\)\[\]]+?)\s*\(' + label + r'\)', caseSensitive: false);
      result = result.replaceAllMapped(pattern, (m) => '($label)[${m.group(1)!.trim()}]');
    }
    return result;
  }

  static List<Map<String, dynamic>> questionsFromBank(dynamic bank) {
    if (bank == null) return [];
    if (bank is List) {
      return bank
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (bank is Map && bank['questions'] is List) {
      return (bank['questions'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return [];
  }

  static bool hasBankData(String key, dynamic bank) {
    if (bank == null) return false;

    if (key == 'writing_card') {
      if (bank is List) return bank.length >= writingCardMinItems;
      if (bank is Map) {
        return questionsFromBank(bank).length >= writingCardMinItems;
      }
      return false;
    }

    if (bank is List) return bank.isNotEmpty;
    if (bank is! Map) return false;

    final questions = questionsFromBank(bank);
    if (questions.isNotEmpty) return true;

    if (isTitleBankKey(key)) {
      final good = bank['good'] as List? ?? [];
      final bad = bank['bad'] as List? ?? [];
      return good.isNotEmpty && bad.isNotEmpty;
    }
    if (key == 'content_ko' || key == 'content_en') {
      final correct = bank['correct'] as List? ?? bank['good'] as List? ?? [];
      final incorrect = bank['incorrect'] as List? ?? bank['bad'] as List? ?? [];
      return correct.isNotEmpty && incorrect.isNotEmpty;
    }
    if (key == 'analysis') {
      final summary = bank['passageSummary'];
      final sentences = bank['sentenceAnalyses'];
      final hasSummary = summary is Map && summary.isNotEmpty;
      final hasSentences = sentences is Map && sentences.isNotEmpty;
      return hasSummary || hasSentences;
    }
    if (key == 'vocab_transform') {
      final variants = bank['sentenceVariants'] as List? ?? [];
      final questions = bank['questions'] as List? ?? [];
      return variants.isNotEmpty || questions.isNotEmpty;
    }
    if (key == 'grammar') {
      final pool = bank['pool'] as List? ?? [];
      final questions = bank['questions'] as List? ?? [];
      return pool.isNotEmpty || questions.isNotEmpty;
    }
    return bank.isNotEmpty;
  }

  /// JSON 역직렬화용 — List/Map 모두 그대로 보존.
  static Map<String, dynamic>? parseBanksFromJson(dynamic raw) {
    if (raw == null) return null;
    if (raw is! Map) return null;
    return raw.map((k, v) {
      if (v is List) {
        return MapEntry(
          k as String,
          v.map((e) => e is Map ? Map<String, dynamic>.from(e) : e).toList(),
        );
      }
      if (v is Map) {
        return MapEntry(k as String, Map<String, dynamic>.from(v));
      }
      return MapEntry(k as String, v);
    });
  }
}