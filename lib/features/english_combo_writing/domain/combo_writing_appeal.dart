import 'dart:convert';

import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_models.dart';

/// 이의 제기 AI 판정 세 가지(W11).
enum ComboAppealVerdict {
  /// 뜻과 목표 문법이 모두 맞다 → 정답 처리, 별 그대로, 노랑별 환급.
  accepted,

  /// 문법은 맞지만 이 문제가 노리는 문법을 쓰지 않았다 → 오답 유지.
  grammaticalNotTarget,

  /// 틀린 문장이거나 뜻이 다르다 → 오답 유지.
  wrong;

  String get wireName => switch (this) {
    ComboAppealVerdict.accepted => 'accepted',
    ComboAppealVerdict.grammaticalNotTarget => 'grammatical_not_target',
    ComboAppealVerdict.wrong => 'wrong',
  };

  String get labelKo => switch (this) {
    ComboAppealVerdict.accepted => '정답으로 인정',
    ComboAppealVerdict.grammaticalNotTarget => '문법은 맞지만 이 문제의 문법이 아님',
    ComboAppealVerdict.wrong => '오답',
  };

  static ComboAppealVerdict? fromWire(String raw) {
    final v = raw.trim().toLowerCase();
    for (final verdict in ComboAppealVerdict.values) {
      if (verdict.wireName == v) return verdict;
    }
    return null;
  }
}

class ComboAppealReview {
  const ComboAppealReview({
    required this.verdict,
    required this.reason,
    this.shakyGrammarIds = const [],
  });

  final ComboAppealVerdict verdict;

  /// 학습자에게 보여 줄 짧은 이유(어느 문법이 흔들렸는지).
  final String reason;

  /// 흔들린 문법 코드(tense, modal, inf …).
  final List<String> shakyGrammarIds;
}

abstract final class ComboWritingAppeal {
  /// 이의 제기 1회 노랑별 1개. AI가 인정하면 돌려준다.
  static const yellowCost = 1;

  static String buildPrompt({
    required ComboWritingItem item,
    required String learnerAnswer,
  }) {
    final chunkLines = [
      for (final c in item.chunks)
        '- 「${c.textKo}」 → 목표 문법: ${c.grammar.nameKo} (${c.grammarId}). 안내: ${c.hintKo}',
    ].join('\n');
    final accepted = [item.correct, ...item.accepted]
        .map((a) => '- $a')
        .join('\n');
    return '''
당신은 중학생 영어 작문을 채점하는 검토자입니다. 이 문제는 한 문장 안에서 여러 문법을 함께 쓰는 「실전영작훈련」입니다.
학습자의 답이 모범답안과 달라 오답 처리되자, 학습자가 이의를 제기했습니다. 반드시 JSON만 출력하세요.

## 문제
한글 뜻: ${item.promptKo}
덩어리와 목표 문법:
$chunkLines

## 모범답안(인정 답 포함)
$accepted

## 학습자 답안
$learnerAnswer

## 판정 기준
- 대소문자, 쉼표, 끝 문장부호 차이는 보지 마세요(학습자는 단어 카드로 문장을 만들어 문장부호를 넣을 수 없습니다).
- accepted: 영어 문장이 문법적으로 맞고, 한글 뜻과 같으며, 위의 목표 문법을 모두 실제로 썼다.
- grammatical_not_target: 문장은 문법적으로 맞고 뜻도 통하지만, 목표 문법 중 하나 이상을 쓰지 않고 다른 길로 표현했다(예: 목적의 to부정사 대신 so that, 조동사 대신 다른 표현).
- wrong: 문법이 틀렸거나, 한글 뜻과 다르거나, 문장이 완성되지 않았다.
- 애매하면 accepted로 판정하지 마세요. 교과서·시험 기준으로 판단하세요.
- reason은 학습자에게 보여 줄 쉬운 한국어 1~3문장입니다. 어느 문법이 맞았고 어느 문법이 흔들렸는지 말하세요.

## JSON 형식
{
  "verdict": "accepted" | "grammatical_not_target" | "wrong",
  "reason": "쉬운 한국어 설명",
  "shakyGrammar": ["tense" | "modal" | "inf" 등 흔들린 문법 코드]
}
''';
  }

  static ComboAppealReview? parse(String raw) {
    try {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start < 0 || end <= start) return null;
      final decoded = jsonDecode(raw.substring(start, end + 1));
      if (decoded is! Map) return null;
      final verdict = ComboAppealVerdict.fromWire(
        (decoded['verdict'] ?? '').toString(),
      );
      if (verdict == null) return null;
      final shaky = decoded['shakyGrammar'];
      return ComboAppealReview(
        verdict: verdict,
        reason: (decoded['reason'] ?? decoded['message'] ?? '')
            .toString()
            .trim(),
        shakyGrammarIds: shaky is List
            ? [for (final s in shaky) s.toString()]
            : const [],
      );
    } catch (_) {
      return null;
    }
  }
}
