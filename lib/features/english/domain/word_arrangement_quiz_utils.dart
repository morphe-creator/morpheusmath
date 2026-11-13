import 'dart:math';

/// 작문배열 — 종합·실전 시험용 5지선다(단어 순서) 문항 생성.
class WordArrangementQuizUtils {
  WordArrangementQuizUtils._();

  static const minWords = 5;
  static const maxWords = 14;

  static List<String> tokenize(String sentence) {
    return sentence
        .replaceAll(RegExp(r"[^\w\s'-]"), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.trim().isNotEmpty)
        .toList();
  }

  static bool isEligibleSentence(String sentence) {
    final n = tokenize(sentence).length;
    return n >= minWords && n <= maxWords;
  }

  static Map<String, dynamic>? buildMcQuestion(
    String sentence, {
    Random? random,
    String question = '다음 단어들을 올바른 순서로 나열한 것은?',
  }) {
    final words = tokenize(sentence);
    if (!isEligibleSentence(sentence)) return null;

    final rnd = random ?? Random();
    final correct = words.join(' ');

    final options = <String>{correct};
    var guard = 0;
    while (options.length < 5 && guard < 300) {
      guard++;
      final perm = List<String>.from(words)..shuffle(rnd);
      final candidate = perm.join(' ');
      if (candidate != correct) options.add(candidate);
    }

    final optionList = options.toList()..shuffle(rnd);
    final correctIndex = optionList.indexOf(correct);
    if (correctIndex < 0) return null;

    final shuffled = List<String>.from(words)..shuffle(rnd);

    return {
      '_compositeType': 'word_arrangement',
      '_typeLabel': '작문배열',
      'question': question,
      'displayPassage': '주어진 단어: ${shuffled.join(' · ')}',
      'options': optionList,
      'correctIndex': correctIndex,
      'explanation': '정답 문장: $correct',
      'targetSentence': sentence,
    };
  }

  static Map<String, dynamic>? pickForSentences(
    List<String> sentences, {
    Random? random,
    Set<int>? excludeIndices,
  }) {
    final rnd = random ?? Random();
    final eligible = <int>[
      for (var i = 0; i < sentences.length; i++)
        if (isEligibleSentence(sentences[i]) && !(excludeIndices?.contains(i) ?? false)) i,
    ];
    if (eligible.isEmpty) return null;
    final idx = eligible[rnd.nextInt(eligible.length)];
    final q = buildMcQuestion(sentences[idx], random: rnd);
    if (q == null) return null;
    q['sentenceIndex'] = idx;
    return q;
  }
}