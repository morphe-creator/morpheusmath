import 'dart:convert';
import 'dart:math';

import 'package:morpheusmath/features/english/domain/mc_question_utils.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_problem_types.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';

abstract final class KoreanQuestionBuilder {
  KoreanQuestionBuilder._();

  static Map<String, dynamic> parseJson(String raw) {
    final trimmed = raw.trim();
    final fenced = trimmed
        .replaceFirst(RegExp(r'^```(?:json)?\s*', caseSensitive: false), '')
        .replaceFirst(RegExp(r'\s*```$'), '')
        .trim();
    final s = fenced.indexOf('{');
    final e = fenced.lastIndexOf('}');
    if (s == -1) return {};
    if (e <= s) {
      throw const FormatException(
        'AI 응답 JSON이 중간에 끊겼습니다. 문제 생성 응답을 완성하지 못했습니다.',
      );
    }
    try {
      final decoded = jsonDecode(fenced.substring(s, e + 1));
      if (decoded is! Map) return {};
      return Map<String, dynamic>.from(decoded);
    } on FormatException {
      throw const FormatException(
        'AI 응답 JSON 형식이 완성되지 않았습니다. 다시 생성해 주세요.',
      );
    }
  }

  static List<Map<String, dynamic>> fromAiResponse({
    required Map<String, dynamic> data,
    required KoreanExamProblemType type,
    String? sourceText,
  }) {
    final rawList = (data['questions'] as List? ?? []).whereType<Map>();
    if (rawList.isEmpty) {
      throw Exception('${type.labelKo}: AI 응답 문제가 없습니다.');
    }

    final questions = <Map<String, dynamic>>[];
    for (final item in rawList) {
      final q = Map<String, dynamic>.from(item);
      final normalized = McQuestionUtils.normalizeQuestion(q);
      if (normalized == null) continue;
      final optionTexts = (normalized['options'] as List)
          .map((e) => e.toString().trim())
          .toList();
      if (optionTexts.toSet().length != optionTexts.length) continue;

      final evidence = _normalizeEvidence(
        normalized['evidence'] ?? normalized['evidences'],
        sourceText: sourceText,
        fallbackIndex: (normalized['evidenceSentenceIndex'] as num?)?.toInt() ??
            ((_asIntList(normalized['evidenceSentenceIndexes']).isEmpty)
                ? null
                : _asIntList(normalized['evidenceSentenceIndexes']).first),
        fallbackQuote: (normalized['evidenceQuote'] ?? '').toString(),
      );
      final rationales = _normalizeChoiceReasons(normalized);
      final difficulty = normalized['difficulty']?.toString();
      // 객관식 구조가 정상이라면 문항을 살리고, 부가 품질 필드의 누락은
      // 전체 생성을 실패시키지 않고 경고로 기록한다. AI가 오답 이유를
      // 5개 모두 작성하지 못한 경우에도 문제 자체는 풀이 가능해야 한다.
      final qualityWarnings = <String>[];
      if (sourceText != null && evidence.isEmpty) {
        qualityWarnings.add('evidence_missing_or_invalid');
      }
      if (sourceText != null &&
          copiesSourceGlitch(
            [
              (normalized['question'] ?? '').toString(),
              ...optionTexts,
              (normalized['explanation'] ?? '').toString(),
            ].join(' '),
            sourceText,
          )) {
        qualityWarnings.add('source_typo_reproduced');
      }
      if (sourceText != null && (rationales == null || rationales.length < 5)) {
        qualityWarnings.add('distractor_rationales_incomplete');
      }
      if (sourceText != null &&
          (difficulty == null ||
              !const {'basic', 'standard', 'advanced'}.contains(difficulty))) {
        qualityWarnings.add('difficulty_missing_or_invalid');
      }

      questions.add({
        'question': (normalized['question'] ?? type.examStem).toString(),
        if (normalized['displayPassage'] != null)
          'displayPassage': normalized['displayPassage'].toString(),
        if (normalized['insertSentence'] != null)
          'insertSentence': normalized['insertSentence'].toString(),
        'options': normalized['options'],
        'correctIndex': normalized['correctIndex'],
        'explanation': normalized['explanation']?.toString() ?? '',
        if (rationales != null && rationales.length == McQuestionUtils.choiceCount)
          'optionRationales': rationales,
        if (rationales != null && rationales.isNotEmpty) 'choiceReasons': rationales,
        if (evidence.isNotEmpty) 'evidence': evidence,
        if (evidence.isNotEmpty)
          'evidenceSentenceIndex': evidence.first['segmentIndex'],
        if (evidence.isNotEmpty)
          'evidenceSentenceIndexes': [
            for (final item in evidence) item['segmentIndex'],
          ],
        if (rationales != null && rationales.isNotEmpty)
          'distractorRationales': rationales,
        'difficulty': ?difficulty,
        if ((normalized['targetWord'] ?? normalized['underlineWord'] ?? '')
            .toString()
            .trim()
            .isNotEmpty)
          'targetWord': (normalized['targetWord'] ??
                  normalized['underlineWord'])
              .toString()
              .trim(),
        if (qualityWarnings.isNotEmpty) '_qualityWarnings': qualityWarnings,
        '_compositeType': type.id,
        '_typeLabel': type.labelKo,
      });
    }

    if (questions.isEmpty) {
      throw Exception('${type.labelKo}: 유효한 객관식 문제를 만들지 못했습니다.');
    }
    return questions;
  }

  /// 내용 일치·불일치 후보를 정규화한다. 후보 자체가 깨진 경우만 제외하고,
  /// 근거·이유가 부족한 후보는 경고 필드와 함께 보존한다.
  static Map<String, List<Map<String, dynamic>>> fromContentCandidateResponse({
    required Map<String, dynamic> data,
    required String sourceText,
    required int minimumCount,
  }) {
    List<Map<String, dynamic>> parse(dynamic raw, {required bool consistent}) {
      if (raw is! List) return [];
      final result = <Map<String, dynamic>>[];
      for (final item in raw.whereType<Map>()) {
        final map = Map<String, dynamic>.from(item);
        final text = (map['text'] ?? map['statement'] ?? '').toString().trim();
        if (text.isEmpty) continue;
        final evidence = (map['evidence'] ?? '').toString().trim();
        final resolvedIndex = resolveSegmentIndex(
          sourceText: sourceText,
          quote: evidence,
          claimedIndex: (map['segmentIndex'] as num?)?.toInt(),
        );
        final warnings = <String>[];
        if (evidence.isEmpty ||
            !sourceText.replaceAll(RegExp(r'\s+'), ' ').contains(
              evidence.replaceAll(RegExp(r'\s+'), ' '),
            )) {
          warnings.add('evidence_missing_or_invalid');
        }
        if (resolvedIndex == null || resolvedIndex < 1) {
          warnings.add('segment_index_missing_or_invalid');
        }
        if ((map['reason'] ?? '').toString().trim().isEmpty) {
          warnings.add('reason_missing');
        }
        if (!consistent && (map['correction'] ?? '').toString().trim().isEmpty) {
          warnings.add('correction_missing');
        }
        if (copiesSourceGlitch(text, sourceText)) {
          warnings.add('source_typo_reproduced');
        }
        if (!consistent && hasExtremeMismatchLanguage(text)) {
          warnings.add('extreme_mismatch_language');
        }
        final distortion = (map['distortion'] ?? '').toString().trim();
        result.add({
          'id': (map['id'] ?? '${consistent ? 'm' : 'x'}_${result.length}').toString(),
          'text': text,
          'consistent': consistent,
          'segmentIndex': resolvedIndex ?? 0,
          'evidence': evidence,
          'reason': (map['reason'] ?? '').toString().trim(),
          'correction': (map['correction'] ?? '').toString().trim(),
          if (distortion.isNotEmpty) 'distortion': distortion,
          if (warnings.isNotEmpty) '_qualityWarnings': warnings,
        });
      }
      return result;
    }

    final match = parse(data['matchCandidates'], consistent: true);
    final mismatch = parse(data['mismatchCandidates'], consistent: false);
    if (match.length < minimumCount || mismatch.length < minimumCount) {
      throw FormatException(
        '내용 일치·불일치 후보가 부족합니다. 일치 ${match.length}개, 불일치 ${mismatch.length}개가 생성되었습니다.',
      );
    }
    return {
      'match': match,
      'mismatch': mismatch,
    };
  }

  /// 생성된 문항의 정답 위치가 한 번호에 몰리지 않도록 선택지 순서를 재배치한다.
  /// 문항 내용은 바꾸지 않고 options와 correctIndex만 함께 이동한다.
  /// 최소 사용 번호 가운데 무작위로 골라, 0·1·2·3·4를 문항 순서대로 채우지 않는다.
  static List<Map<String, dynamic>> rebalanceCorrectPositions(
    List<Map<String, dynamic>> questions, {
    Random? random,
  }) {
    final rng = random ?? Random();
    final counts = List<int>.filled(McQuestionUtils.choiceCount, 0);
    final out = <Map<String, dynamic>>[];
    for (final question in questions) {
      final copy = Map<String, dynamic>.from(question);
      final options = (copy['options'] as List? ?? [])
          .map((e) => e.toString())
          .toList();
      final current = (copy['correctIndex'] as num?)?.toInt() ?? -1;
      if (options.length != McQuestionUtils.choiceCount ||
          current < 0 ||
          current >= options.length) {
        out.add(copy);
        continue;
      }

      var minCount = counts[0];
      for (final count in counts) {
        if (count < minCount) minCount = count;
      }
      final leastUsed = <int>[
        for (var i = 0; i < counts.length; i++)
          if (counts[i] == minCount) i,
      ];
      final target = leastUsed[rng.nextInt(leastUsed.length)];
      _moveCorrectOption(copy, options, current, target);
      counts[target]++;
      out.add(copy);
    }
    return out;
  }

  /// 풀이 시작할 때 보기를 다시 섞어 정답 번호가 회차마다 달라지게 한다.
  static List<Map<String, dynamic>> shuffleQuestionOptions(
    List<Map<String, dynamic>> questions, {
    Random? random,
  }) {
    final rng = random ?? Random();
    return [
      for (final question in questions)
        shuffleSingleQuestionOptions(question, random: rng),
    ];
  }

  static Map<String, dynamic> shuffleSingleQuestionOptions(
    Map<String, dynamic> question, {
    required Random random,
  }) {
    final copy = Map<String, dynamic>.from(question);
    final options = (copy['options'] as List? ?? [])
        .map((e) => e.toString())
        .toList();
    final current = (copy['correctIndex'] as num?)?.toInt() ?? -1;
    if (options.length < 2 || current < 0 || current >= options.length) {
      return copy;
    }
    final target = random.nextInt(options.length);
    _moveCorrectOption(copy, options, current, target);
    return copy;
  }

  static void _moveCorrectOption(
    Map<String, dynamic> copy,
    List<String> options,
    int current,
    int target,
  ) {
    if (current != target) {
      final answer = options.removeAt(current);
      options.insert(target, answer);
    }
    copy['options'] = options;
    copy['correctIndex'] = target;
    for (final key in ['optionRationales', 'distractorRationales', 'choiceReasons']) {
      final rawRationales = copy[key];
      if (rawRationales is! List || rawRationales.length != options.length) {
        continue;
      }
      final rationales = rawRationales.map((e) => e.toString()).toList();
      if (current != target) {
        final rationale = rationales.removeAt(current);
        rationales.insert(target, rationale);
      }
      copy[key] = rationales;
    }
  }

  /// 지문의 깨진 괄호·교정 흔적이 보기 문장에 그대로 들어갔는지 본다.
  static bool copiesSourceGlitch(String text, String sourceText) {
    final haystack = _normalizeWhitespace(text);
    if (haystack.isEmpty) return false;
    if (_hasUnbalancedParentheses(haystack)) return true;
    for (final snippet in sourceGlitchSnippets(sourceText)) {
      if (haystack.contains(_normalizeWhitespace(snippet))) return true;
    }
    return false;
  }

  static List<String> sourceGlitchSnippets(String sourceText) {
    final snippets = <String>[];
    final paren = RegExp(r'\([^)]{1,40}\)[가-힣]{1,3}');
    for (final match in paren.allMatches(sourceText)) {
      snippets.add(match.group(0)!);
    }
    final dangling = RegExp(r'\[[^\]]{0,40}\]|\{[^}]{0,40}\}');
    for (final match in dangling.allMatches(sourceText)) {
      final value = match.group(0)!;
      if (value.contains('판독') || value.length <= 2) continue;
      snippets.add(value);
    }
    return snippets;
  }

  static bool hasExtremeMismatchLanguage(String text) {
    return RegExp(r'(전혀|항상|절대|결코|모두|모조리|하나도\s*없|기능은\s*없다)')
        .hasMatch(text);
  }

  /// 후보를 고를 때 품질 경고가 적은 쪽을 우선한다.
  static int qualityPenalty(Map<String, dynamic> candidate) {
    final warnings = candidate['_qualityWarnings'];
    if (warnings is! List) return 0;
    var score = warnings.length;
    if (warnings.contains('source_typo_reproduced')) score += 3;
    if (warnings.contains('extreme_mismatch_language')) score += 1;
    if (warnings.contains('segment_index_missing_or_invalid')) score += 1;
    return score;
  }

  /// 인용문이 들어 있는 문장 번호(1부터)를 되돌린다. 주장이 틀리면 고친다.
  static int? resolveSegmentIndex({
    required String sourceText,
    required String quote,
    int? claimedIndex,
    KoreanPassageKind kind = KoreanPassageKind.nonfiction,
  }) {
    final segments = KoreanSentenceUtils.split(sourceText, kind);
    if (segments.isEmpty) return claimedIndex;
    final needle = _normalizeWhitespace(quote);
    if (needle.isNotEmpty) {
      for (var i = 0; i < segments.length; i++) {
        if (_normalizeWhitespace(segments[i]).contains(needle)) {
          return i + 1;
        }
      }
    }
    if (claimedIndex != null &&
        claimedIndex >= 1 &&
        claimedIndex <= segments.length) {
      return claimedIndex;
    }
    return null;
  }

  static bool _hasUnbalancedParentheses(String text) {
    var count = 0;
    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      if (ch == '(') count++;
      if (ch == ')') count--;
      if (count < 0) return true;
    }
    return count != 0;
  }

  /// 정답 선택지만 지나치게 긴 문항의 인덱스를 반환한다.
  static List<int> correctOptionLengthOutliers(
    List<Map<String, dynamic>> questions, {
    bool lenient = false,
  }) {
    final outliers = <int>[];
    for (var qi = 0; qi < questions.length; qi++) {
      final q = questions[qi];
      final options = (q['options'] as List? ?? [])
          .map((e) => _normalizedLength(e.toString()))
          .toList();
      final correct = (q['correctIndex'] as num?)?.toInt() ?? -1;
      if (options.length != McQuestionUtils.choiceCount ||
          correct < 0 ||
          correct >= options.length) {
        continue;
      }
      final distractors = [
        for (var i = 0; i < options.length; i++)
          if (i != correct) options[i],
      ];
      final average = distractors.reduce((a, b) => a + b) / distractors.length;
      // 단순히 정답이 조금 긴 것은 허용하고, 눈에 띄는 극단적 편향만 거부한다.
      final minimumLength = lenient ? 20 : 12;
      final gap = lenient ? 20 : 12;
      final ratio = lenient ? 1.85 : 1.45;
      if (options[correct] >= minimumLength &&
          options[correct] - average >= gap &&
          options[correct] / average >= ratio) {
        outliers.add(qi);
      }
    }
    return outliers;
  }

  static Map<String, int> correctIndexHistogram(
    List<Map<String, dynamic>> questions,
  ) {
    final counts = <String, int>{for (var i = 0; i < 5; i++) '$i': 0};
    for (final q in questions) {
      final index = (q['correctIndex'] as num?)?.toInt();
      if (index != null && index >= 0 && index < 5) {
        counts['$index'] = counts['$index']! + 1;
      }
    }
    return counts;
  }

  static int _normalizedLength(String value) =>
      value.replaceAll(RegExp(r'\s+'), '').length;

  static List<int> _asIntList(dynamic raw) {
    if (raw is num) return [raw.toInt()];
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is num) item.toInt(),
    ];
  }

  static List<String>? _normalizeChoiceReasons(Map<String, dynamic> question) {
    final raw = question['choiceReasons'] ??
        question['optionRationales'] ??
        question['distractorRationales'];
    if (raw is! List) return null;
    final values = raw
        .map((e) => e.toString().replaceAll(RegExp(r'\s+'), ' ').trim())
        .toList();
    if (values.every((e) => e.isEmpty)) return null;
    return values;
  }

  static List<Map<String, dynamic>> _normalizeEvidence(
    dynamic raw, {
    String? sourceText,
    int? fallbackIndex,
    String fallbackQuote = '',
  }) {
    final source = _normalizeWhitespace(sourceText ?? '');
    final result = <Map<String, dynamic>>[];
    final items = <dynamic>[];
    if (raw is List) {
      items.addAll(raw);
    } else if (raw is String && raw.trim().isNotEmpty) {
      items.add({'quote': raw.trim(), 'segmentIndex': fallbackIndex});
    }
    if (fallbackQuote.trim().isNotEmpty) {
      items.add({'quote': fallbackQuote.trim(), 'segmentIndex': fallbackIndex});
    }
    for (final item in items) {
      if (item is String && item.trim().isNotEmpty) {
        final resolved = sourceText == null
            ? fallbackIndex
            : resolveSegmentIndex(
                sourceText: sourceText,
                quote: item,
                claimedIndex: fallbackIndex,
              );
        if (resolved != null && resolved >= 1) {
          result.add({'segmentIndex': resolved, 'quote': item.trim()});
        }
        continue;
      }
      if (item is! Map) continue;
      final quote = (item['quote'] ?? '').toString().trim();
      final segmentIndex = (item['segmentIndex'] as num?)?.toInt();
      if (quote.isEmpty) continue;
      if (sourceText != null &&
          !source.contains(_normalizeWhitespace(quote))) {
        continue;
      }
      final resolved = sourceText == null
          ? segmentIndex
          : resolveSegmentIndex(
              sourceText: sourceText,
              quote: quote,
              claimedIndex: segmentIndex,
            );
      if (resolved == null || resolved < 1) continue;
      result.add({'segmentIndex': resolved, 'quote': quote});
    }
    return result;
  }

  static String _normalizeWhitespace(String value) =>
      value.replaceAll(RegExp(r'\s+'), ' ').trim();
}
