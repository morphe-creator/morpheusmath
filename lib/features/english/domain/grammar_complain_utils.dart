import 'dart:convert';
import 'dart:math';

import 'package:morpheusmath/features/english/domain/analysis_difficulty.dart';
import 'package:morpheusmath/features/english/domain/grammar_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/passage_correction_quiz_utils.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';

/// AI 문법 문제 이의 제기·DB 수정·재생성 유틸.
class GrammarComplainUtils {
  GrammarComplainUtils._();

  static const markers = GrammarQuizUtils.markers;

  static String? poolTrapKey(Map<String, dynamic> question) {
    final idx = question['trapSentenceIndex'];
    final wrong = (question['wrongSentence'] ?? '').toString().trim();
    if (idx is! num || wrong.isEmpty) return null;
    return '${idx.toInt()}::$wrong';
  }

  static Map<String, dynamic> normalizeGrammarBank(dynamic bank) {
    if (bank is! Map) {
      return {'pool': <Map<String, dynamic>>[], 'questions': <Map<String, dynamic>>[]};
    }
    final m = Map<String, dynamic>.from(bank);
    m['pool'] = GrammarQuizUtils.poolFromBank(m);
    m['questions'] = GrammarQuizUtils.questionsFromBank(m);
    if (m['selectedIndices'] is List) {
      m['selectedIndices'] = (m['selectedIndices'] as List)
          .map((e) => (e as num).toInt())
          .toList();
    }
    return m;
  }

  /// 문제와 연관된 pool 항목·캐시 문항 제거.
  static Map<String, dynamic> removeLinkedData(
    Map<String, dynamic> bank,
    Map<String, dynamic> question,
  ) {
    final out = normalizeGrammarBank(bank);
    final trapKey = poolTrapKey(question);
    final trapIdx = (question['trapSentenceIndex'] as num?)?.toInt();

    final pool = (out['pool'] as List).cast<Map<String, dynamic>>();
    out['pool'] = [
      for (final p in pool)
        if (!_poolItemMatches(p, trapKey, trapIdx)) Map<String, dynamic>.from(p),
    ];

    final questions = (out['questions'] as List).cast<Map<String, dynamic>>();
    out['questions'] = [
      for (final q in questions)
        if (!_cachedQuestionMatches(q, question)) Map<String, dynamic>.from(q),
    ];

    return out;
  }

  static bool _poolItemMatches(
    Map<String, dynamic> item,
    String? trapKey,
    int? trapIdx,
  ) {
    final idx = item['sentenceIndex'] as int? ?? -1;
    final wrong = (item['wrongSentence'] ?? '').toString().trim();
    if (trapKey != null && '$idx::$wrong' == trapKey) return true;
    if (trapIdx != null && idx == trapIdx && trapKey != null && wrong == trapKey.split('::').last) {
      return true;
    }
    return false;
  }

  static bool _cachedQuestionMatches(
    Map<String, dynamic> cached,
    Map<String, dynamic> question,
  ) {
    final keyA = poolTrapKey(cached);
    final keyB = poolTrapKey(question);
    if (keyA != null && keyB != null && keyA == keyB) return true;
    final dispA = (cached['displayPassage'] ?? '').toString();
    final dispB = (question['displayPassage'] ?? '').toString();
    return dispA.isNotEmpty && dispA == dispB;
  }

  static String buildComplainReviewPrompt({
    required Map<String, dynamic> question,
    required List<String> sentences,
    required String claimedOption,
    required String userReason,
    required int? userSelectedIndex,
  }) {
    final display = (question['displayPassage'] ?? '').toString();
    final options = (question['options'] as List? ?? []).map((e) => e.toString()).toList();
    final correctIdx = (question['correctIndex'] as num?)?.toInt() ?? 0;
    final correctOpt = correctIdx < options.length ? options[correctIdx] : '?';
    final trapIdx = question['trapSentenceIndex'];
    final wrongSentence = question['wrongSentence'] ?? '';
    final originalSentence = question['originalSentence'] ?? '';
    final errorPhrase = question['errorPhrase'] ?? '';
    final correctPhrase = question['correctPhrase'] ?? '';
    final explanation = question['explanation'] ?? '';

    final optionLines = [
      for (var i = 0; i < options.length; i++)
        '${options[i]}: ${_underlineSummary(question, i)}',
    ].join('\n');

    final userPick = userSelectedIndex != null && userSelectedIndex < options.length
        ? options[userSelectedIndex]
        : '(미선택)';

    return '''
당신은 영어 문법 문제 검토자입니다. 학습자가 아래 「문법 오류 찾기」 문제의 정답/해설에 이의를 제기했습니다.
지문과 보기를 검토하고 JSON으로만 응답하세요.

## 현재 문제
지문:
$display

보기(①~⑤):
$optionLines

현재 정답 보기: $correctOpt
현재 해설: $explanation

오류 문장 인덱스(trapSentenceIndex): $trapIdx
원문 문장: $originalSentence
변형(오류) 문장: $wrongSentence
오류 어구(errorPhrase): $errorPhrase
올바른 어구(correctPhrase): $correctPhrase

## 학습자 제기
- 학습자가 푼 선택: $userPick
- 올바르다고 주장하는 보기: $claimedOption
- 이유: $userReason

## 판단 기준
1. 학습자 주장이 타당하면 action=fix, newCorrectIndex(0~4)와 수정된 pool/explanation 제시
2. 문제 자체가 부적절·오류 문장이 애매하면 action=delete (DB에서 삭제 후 재생성 권고)
3. 기존 정답이 맞으면 action=keep

## 응답 JSON
{
  "verdict": "user_correct" | "original_correct" | "needs_delete",
  "action": "fix" | "delete" | "keep",
  "newCorrectIndex": 0,
  "aiMessage": "학습자에게 보여줄 검토 결과 (한국어)",
  "explanation": "수정된 해설 (action=fix일 때)",
  "poolItem": {
    "sentenceIndex": 0,
    "wrongSentence": "...",
    "correctPhrase": "...",
    "errorPhrase": "...",
    "explanation": "..."
  }
}

action=keep 또는 delete일 때 poolItem은 null 가능.
newCorrectIndex는 보기 ①=0, ②=1, … ⑤=4.
전체 지문 문장(참고):
${sentences.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}
''';
  }

  static String _underlineSummary(Map<String, dynamic> question, int markerIndex) {
    final spans = (question['passageSpans'] as List? ?? []).whereType<Map>().toList();
    if (spans.isEmpty) return '(지문 참조)';
    final marker = markerIndex < markers.length ? markers[markerIndex] : '?';
    for (final s in spans) {
      if (s['m']?.toString().startsWith(marker) == true ||
          s['m']?.toString() == '$marker)') {
        return (s['t'] ?? '').toString();
      }
    }
    return '(밑줄 구 없음)';
  }

  static String grammarRegeneratePrompt({
    required int sentenceIndex,
    required String sentence,
    required List<String> excludeWrong,
    GradeBand difficulty = GradeBand.high,
  }) {
    final excluded = excludeWrong.take(6).join('\n');
    return '''
${problemTypeDifficultyBlock(difficulty)}

문법 오류 찾기 DB에 **새 변형 1개**만 추가하세요.
문장 번호 ${sentenceIndex + 1}:
$sentence

기존 wrongSentence와 중복 금지:
$excluded

JSON만:
{
  "items": [
    {
      "sentenceIndex": ${sentenceIndex + 1},
      "wrongSentence": "...",
      "correctPhrase": "...",
      "errorPhrase": "...",
      "explanation": "..."
    }
  ]
}
''';
  }

  static GrammarComplainReview? parseReviewResponse(String raw) {
    try {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start == -1 || end == -1) return null;
      var jsonStr = raw.substring(start, end + 1);
      jsonStr = jsonStr.replaceAll('```json', '').replaceAll('```', '').trim();
      final decoded = jsonDecode(jsonStr);
      if (decoded is! Map) return null;
      final m = Map<String, dynamic>.from(decoded);
      final action = (m['action'] ?? 'keep').toString();
      final verdict = (m['verdict'] ?? '').toString();
      final aiMessage = (m['aiMessage'] ?? m['message'] ?? '').toString().trim();
      final newCorrectIndex = (m['newCorrectIndex'] as num?)?.toInt();
      final explanation = (m['explanation'] ?? '').toString().trim();

      Map<String, dynamic>? poolItem;
      final rawPool = m['poolItem'] ?? m['pool_item'];
      if (rawPool is Map) {
        poolItem = _normalizePoolItem(Map<String, dynamic>.from(rawPool));
      }

      return GrammarComplainReview(
        verdict: verdict,
        action: action,
        aiMessage: aiMessage.isNotEmpty ? aiMessage : _defaultMessage(action),
        newCorrectIndex: newCorrectIndex,
        explanation: explanation,
        poolItem: poolItem,
      );
    } catch (_) {
      return null;
    }
  }

  static String _defaultMessage(String action) => switch (action) {
        'fix' => '검토 결과 문제를 수정했습니다.',
        'delete' => '문제를 삭제하고 새로 생성하는 것이 좋습니다.',
        _ => '기존 정답과 해설이 타당합니다.',
      };

  /// 검토 결과를 bank에 반영하고 갱신된 문항 1개 반환(가능 시).
  static ({Map<String, dynamic> bank, Map<String, dynamic>? question}) applyReview({
    required Map<String, dynamic> bank,
    required Map<String, dynamic> question,
    required List<String> sentences,
    required GrammarComplainReview review,
    Random? random,
  }) {
    var working = normalizeGrammarBank(bank);

    switch (review.action) {
      case 'delete':
        working = removeLinkedData(working, question);
        break;
      case 'fix':
        working = removeLinkedData(working, question);
        if (review.poolItem != null) {
          GrammarQuizUtils.mergePoolItems(
            working['pool'] as List<Map<String, dynamic>>,
            [review.poolItem!],
          );
        }
        break;
      case 'keep':
      default:
        return (bank: working, question: null);
    }

    final rebuilt = rebuildQuestion(
      sentences: sentences,
      bank: working,
      preferTrapIndex: (question['trapSentenceIndex'] as num?)?.toInt(),
      random: random,
    );

    if (rebuilt != null && review.action == 'fix') {
      if (review.newCorrectIndex != null &&
          review.newCorrectIndex! >= 0 &&
          review.newCorrectIndex! < GrammarQuizUtils.optionCount) {
        rebuilt['correctIndex'] = review.newCorrectIndex;
      }
      if (review.explanation.isNotEmpty) {
        rebuilt['explanation'] = review.explanation;
      }
    }

    final questions = (working['questions'] as List).cast<Map<String, dynamic>>();
    if (rebuilt != null) {
      questions.add(Map<String, dynamic>.from(rebuilt));
      working['questions'] = questions;
    }

    return (bank: working, question: rebuilt);
  }

  /// 연관 DB 삭제 후 새 pool 1개 병합·문항 재조립.
  static ({Map<String, dynamic> bank, Map<String, dynamic>? question}) applyRegeneration({
    required Map<String, dynamic> bank,
    required Map<String, dynamic> question,
    required List<String> sentences,
    required List<Map<String, dynamic>> newPoolItems,
    Random? random,
  }) {
    var working = removeLinkedData(bank, question);
    if (newPoolItems.isNotEmpty) {
      GrammarQuizUtils.mergePoolItems(
        working['pool'] as List<Map<String, dynamic>>,
        newPoolItems,
      );
    }

    final rebuilt = rebuildQuestion(
      sentences: sentences,
      bank: working,
      preferTrapIndex: (question['trapSentenceIndex'] as num?)?.toInt(),
      random: random,
    );

    final questions = (working['questions'] as List).cast<Map<String, dynamic>>();
    if (rebuilt != null) {
      questions.add(Map<String, dynamic>.from(rebuilt));
      working['questions'] = questions;
    }

    return (bank: working, question: rebuilt);
  }

  static Map<String, dynamic>? rebuildQuestion({
    required List<String> sentences,
    required Map<String, dynamic> bank,
    int? preferTrapIndex,
    Random? random,
  }) {
    final built = GrammarQuizUtils.buildQuestions(
      sentences,
      bank,
      maxCount: GrammarQuizUtils.quizCountForPassage(sentences),
      random: random ?? Random(),
    );
    if (built.isEmpty) return null;
    if (preferTrapIndex != null) {
      for (final q in built) {
        if (q['trapSentenceIndex'] == preferTrapIndex) return Map<String, dynamic>.from(q);
      }
    }
    return Map<String, dynamic>.from(built.first);
  }

  static Map<String, dynamic>? _normalizePoolItem(Map<String, dynamic> raw) {
    final parsed = GrammarQuizUtils.parsePoolItems('{"items":[${jsonEncode(raw)}]}');
    if (parsed.isNotEmpty) return parsed.first;
    var idx = (raw['sentenceIndex'] as num?)?.toInt() ?? -1;
    if (idx >= 1) idx -= 1;
    final wrong = (raw['wrongSentence'] ?? '').toString().trim();
    if (idx < 0 || wrong.isEmpty) return null;
    return {
      'sentenceIndex': idx,
      'wrongSentence': wrong,
      if ((raw['correctPhrase'] ?? '').toString().isNotEmpty)
        'correctPhrase': raw['correctPhrase'].toString(),
      if ((raw['errorPhrase'] ?? '').toString().isNotEmpty)
        'errorPhrase': raw['errorPhrase'].toString(),
      'explanation': (raw['explanation'] ?? '').toString(),
    };
  }

  static bool isGrammarMcQuestion(Map<String, dynamic> q, String effectiveType) =>
      effectiveType == 'grammar' &&
      !PassageCorrectionQuizUtils.isDescriptiveQuestion(q) &&
      !(q['mode']?.toString().startsWith('choice_') ?? false) && // 자리별/개수/조합형은 이의제기(한 밑줄 판정) 대상이 아님
      (q['options'] as List?)?.isNotEmpty == true;
}

class GrammarComplainReview {
  const GrammarComplainReview({
    required this.verdict,
    required this.action,
    required this.aiMessage,
    this.newCorrectIndex,
    this.explanation = '',
    this.poolItem,
  });

  final String verdict;
  final String action;
  final String aiMessage;
  final int? newCorrectIndex;
  final String explanation;
  final Map<String, dynamic>? poolItem;
}