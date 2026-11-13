import 'dart:convert';

class QuestionComplaintReview {
  const QuestionComplaintReview({
    required this.verdict,
    required this.message,
    required this.evidence,
    this.correctIndex,
    this.confidence,
  });

  final String verdict;
  final String message;
  final String evidence;
  final int? correctIndex;
  final String? confidence;

  bool get problemValid => verdict == 'original_correct';
  bool get userClaimValid => verdict == 'user_correct';
}

abstract final class QuestionComplaintUtils {
  static String buildPrompt({
    required String passage,
    required Map<String, dynamic> question,
    required String userReason,
  }) {
    final options = (question['options'] as List? ?? [])
        .map((e) => e.toString())
        .toList();
    final correctIndex = (question['correctIndex'] as num?)?.toInt() ?? -1;
    final correct = correctIndex >= 0 && correctIndex < options.length
        ? options[correctIndex]
        : '(확인 불가)';
    return '''
당신은 학습 문제의 이의제기를 검토하는 평가자입니다.
지문, 발문, 보기, 현재 정답과 학습자의 의견을 모두 대조하여 문제의 정답 판정이 타당한지 판단하세요.
반드시 JSON만 출력하세요.

## 지문
$passage

## 문제
발문: ${(question['question'] ?? question['prompt'] ?? '').toString()}
보기:
${options.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}
현재 정답: $correct
현재 해설: ${(question['explanation'] ?? '').toString()}

## 학습자 이의제기 (100자 이내)
$userReason

## 판정 기준
- original_correct: 현재 정답과 해설이 타당함
- user_correct: 학습자의 지적이 타당하고 정답 또는 해설 수정이 필요함
- ambiguous: 지문 근거가 부족하거나 복수 정답 가능성이 있어 문제 자체를 재검토해야 함
- 지문에 없는 배경지식으로 판단하지 마세요.
- evidence에는 지문에서 실제로 확인되는 짧은 근거를 적으세요.

## JSON 형식
{
  "verdict": "original_correct" | "user_correct" | "ambiguous",
  "message": "학습자에게 보여줄 쉬운 한국어 판정 설명",
  "evidence": "판정의 핵심이 되는 지문 근거",
  "correctIndex": 0,
  "confidence": "high" | "medium" | "low"
}
''';
  }

  static QuestionComplaintReview? parse(String raw) {
    try {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start < 0 || end <= start) return null;
      final decoded = jsonDecode(raw.substring(start, end + 1));
      if (decoded is! Map) return null;
      final map = Map<String, dynamic>.from(decoded);
      final verdict = (map['verdict'] ?? '').toString().trim();
      if (!const {'original_correct', 'user_correct', 'ambiguous'}
          .contains(verdict)) {
        return null;
      }
      return QuestionComplaintReview(
        verdict: verdict,
        message: (map['message'] ?? map['aiMessage'] ?? '').toString().trim(),
        evidence: (map['evidence'] ?? '').toString().trim(),
        correctIndex: (map['correctIndex'] as num?)?.toInt(),
        confidence: (map['confidence'] ?? '').toString().trim(),
      );
    } catch (_) {
      return null;
    }
  }
}
