import 'dart:convert';

import 'package:morpheusmath/features/english/domain/mc_question_utils.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_problem_types.dart';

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
        normalized['evidence'],
        sourceText: sourceText,
      );
      final rationales = (normalized['distractorRationales'] as List?)
          ?.map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
      final difficulty = normalized['difficulty']?.toString();
      // 객관식 구조가 정상이라면 문항을 살리고, 부가 품질 필드의 누락은
      // 전체 생성을 실패시키지 않고 경고로 기록한다. AI가 오답 이유를
      // 5개 모두 작성하지 못한 경우에도 문제 자체는 풀이 가능해야 한다.
      final qualityWarnings = <String>[];
      if (sourceText != null && evidence.isEmpty) {
        qualityWarnings.add('evidence_missing_or_invalid');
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
        if (evidence.isNotEmpty) 'evidence': evidence,
        if (rationales != null && rationales.isNotEmpty)
          'distractorRationales': rationales,
        if (difficulty != null) 'difficulty': difficulty,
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
        final segmentIndex = (map['segmentIndex'] as num?)?.toInt();
        final warnings = <String>[];
        if (evidence.isEmpty ||
            !sourceText.replaceAll(RegExp(r'\s+'), ' ').contains(
              evidence.replaceAll(RegExp(r'\s+'), ' '),
            )) {
          warnings.add('evidence_missing_or_invalid');
        }
        if (segmentIndex == null || segmentIndex < 1) {
          warnings.add('segment_index_missing_or_invalid');
        }
        if ((map['reason'] ?? '').toString().trim().isEmpty) {
          warnings.add('reason_missing');
        }
        if (!consistent && (map['correction'] ?? '').toString().trim().isEmpty) {
          warnings.add('correction_missing');
        }
        result.add({
          'id': (map['id'] ?? '${consistent ? 'm' : 'x'}_${result.length}').toString(),
          'text': text,
          'consistent': consistent,
          'segmentIndex': segmentIndex ?? 0,
          'evidence': evidence,
          'reason': (map['reason'] ?? '').toString().trim(),
          'correction': (map['correction'] ?? '').toString().trim(),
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
  static List<Map<String, dynamic>> rebalanceCorrectPositions(
    List<Map<String, dynamic>> questions,
  ) {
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

      var target = 0;
      for (var i = 1; i < counts.length; i++) {
        if (counts[i] < counts[target]) target = i;
      }
      final answer = options.removeAt(current);
      options.insert(target, answer);
      copy['options'] = options;
      copy['correctIndex'] = target;
      for (final key in ['optionRationales', 'distractorRationales']) {
        final rawRationales = copy[key];
        if (rawRationales is! List || rawRationales.length != options.length) {
          continue;
        }
        final rationales = rawRationales.map((e) => e.toString()).toList();
        final rationale = rationales.removeAt(current);
        rationales.insert(target, rationale);
        copy[key] = rationales;
      }
      counts[target]++;
      out.add(copy);
    }
    return out;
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

  static List<Map<String, dynamic>> _normalizeEvidence(
    dynamic raw, {
    String? sourceText,
  }) {
    if (raw is! List) return const [];
    final source = _normalizeWhitespace(sourceText ?? '');
    final result = <Map<String, dynamic>>[];
    for (final item in raw.whereType<Map>()) {
      final quote = (item['quote'] ?? '').toString().trim();
      final segmentIndex = (item['segmentIndex'] as num?)?.toInt();
      if (quote.isEmpty || segmentIndex == null || segmentIndex < 1) continue;
      if (sourceText != null &&
          !source.contains(_normalizeWhitespace(quote))) {
        continue;
      }
      result.add({'segmentIndex': segmentIndex, 'quote': quote});
    }
    return result;
  }

  static String _normalizeWhitespace(String value) =>
      value.replaceAll(RegExp(r'\s+'), ' ').trim();
}
