import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_format.dart';
import 'package:morpheusmath/features/korean/domain/korean_exam_set_builder.dart';

Map<String, dynamic> _q({
  required String type,
  required String stem,
  String? word,
  String passage = '원문',
}) {
  return {
    'question': stem,
    'options': ['가', '나', '다', '라', '마'],
    'correctIndex': 0,
    '_compositeType': type,
    '_typeLabel': type,
    if (word != null) 'targetWord': word,
    '_passageSnapshot': {'text': passage},
  };
}

void main() {
  final shortPassage = '짧은 글. ' * 20; // well under 1500
  final longPassage = '이 글은 상당히 긴 비문학 지문이다. ' * 120; // over 1500
  final gaNaPassage = '(가) 첫 글은 정의를 논한다. ' * 40 + '(나) 둘째 글은 평등을 논한다. ' * 40;

  test('실전 세트는 일치-추론-보기-어휘 순이고 문맥 어휘가 마지막이다', () {
    final banks = {
      'theme': [_q(type: 'theme', stem: '주제로 적절한 것은?')],
      'content_match': [_q(type: 'content_match', stem: '일치하지 않는 것은?')],
      'inference': [_q(type: 'inference', stem: '추론할 수 있는 것은?')],
      'viewpoint': [_q(type: 'viewpoint', stem: '보기로 적절하지 않은 것은?')],
      'context_vocab': [
        _q(type: 'context_vocab', stem: '문맥상 의미와 가장 가까운 것은?', word: '정의'),
      ],
      'reorder': [_q(type: 'reorder', stem: '바르게 배열한 것은?')],
      'insertion': [_q(type: 'insertion', stem: '들어가기에 적절한 곳은?')],
    };
    final plan = KoreanExamSetBuilder.build(
      banks: banks,
      passageText: shortPassage,
      random: Random(1),
    );
    expect(plan.mode, KoreanQuizSessionMode.exam);
    expect(plan.questions.length, 4);
    expect(
      [for (final q in plan.questions) q['_compositeType']],
      ['content_match', 'inference', 'viewpoint', 'context_vocab'],
    );
    expect(plan.header, '[1~4] 다음 글을 읽고 물음에 답하시오.');
    expect(
      plan.questions.any((q) => q['_compositeType'] == 'reorder'),
      isFalse,
    );
    expect(
      plan.questions.any((q) => q['_compositeType'] == 'insertion'),
      isFalse,
    );
    expect(
      plan.questions.any((q) => q['_compositeType'] == 'theme'),
      isFalse,
    );
  });

  test('단문은 4문항, 긴 글은 6문항까지 채운다', () {
    final banks = {
      'content_match': [_q(type: 'content_match', stem: '일치하지 않는 것은?')],
      'inference': [_q(type: 'inference', stem: '추론할 수 있는 것은?')],
      'viewpoint': [_q(type: 'viewpoint', stem: '보기로 적절하지 않은 것은?')],
      'context_vocab': [_q(type: 'context_vocab', stem: '문맥상 의미는?', word: '정의')],
      'critique': [_q(type: 'critique', stem: '비판으로 적절한 것은?')],
      'cause_process': [_q(type: 'cause_process', stem: '원인으로 적절한 것은?')],
    };
    final shortPlan = KoreanExamSetBuilder.build(
      banks: banks,
      passageText: shortPassage,
      random: Random(2),
    );
    expect(shortPlan.lengthClass, KoreanPassageLengthClass.short);
    expect(shortPlan.questions.length, 4);

    final longPlan = KoreanExamSetBuilder.build(
      banks: banks,
      passageText: longPassage,
      random: Random(2),
    );
    expect(longPlan.lengthClass, KoreanPassageLengthClass.standard);
    expect(longPlan.questions.length, 6);
    expect(longPlan.questions.last['_compositeType'], 'context_vocab');
  });

  test('실전 세트에는 순서 배열·문장 삽입이 없고 연습 세트에는 들어갈 수 있다', () {
    final banks = {
      'content_match': [_q(type: 'content_match', stem: '일치하지 않는 것은?')],
      'reorder': [_q(type: 'reorder', stem: '바르게 배열한 것은?')],
      'insertion': [_q(type: 'insertion', stem: '들어가기에 적절한 곳은?')],
    };
    final exam = KoreanExamSetBuilder.build(
      banks: banks,
      passageText: shortPassage,
      mode: KoreanQuizSessionMode.exam,
      random: Random(3),
    );
    expect(
      exam.questions.every((q) => q['_compositeType'] == 'content_match'),
      isTrue,
    );

    final practice = KoreanExamSetBuilder.build(
      banks: banks,
      passageText: shortPassage,
      mode: KoreanQuizSessionMode.practice,
      random: Random(3),
    );
    final types = {for (final q in practice.questions) q['_compositeType']};
    expect(types.contains('reorder') || types.contains('insertion'), isTrue);
  });

  test('(가)(나) 지문은 6문항을 권장하고 관점 비교를 넣는다', () {
    final banks = {
      'content_match': [_q(type: 'content_match', stem: '일치하지 않는 것은?')],
      'inference': [_q(type: 'inference', stem: '추론할 수 있는 것은?')],
      'viewpoint': [_q(type: 'viewpoint', stem: '보기로 적절하지 않은 것은?')],
      'viewpoint_compare': [_q(type: 'viewpoint_compare', stem: '(가)와 (나)에 대한 설명으로 적절한 것은?')],
      'context_vocab': [_q(type: 'context_vocab', stem: '문맥상 의미는?', word: '정의')],
      'critique': [_q(type: 'critique', stem: '비판으로 적절한 것은?')],
    };
    final plan = KoreanExamSetBuilder.build(
      banks: banks,
      passageText: gaNaPassage,
      random: Random(4),
    );
    expect(plan.hasGaNa, isTrue);
    expect(plan.questions.length, 6);
    expect(
      plan.questions.any((q) => q['_compositeType'] == 'viewpoint_compare'),
      isTrue,
    );
  });

  test('세트 문항이 같은 지문 표지를 공유한다', () {
    const passage = '정의는 공동체의 약속이며, 평등은 그 절차를 지탱한다.';
    final banks = {
      'content_match': [_q(type: 'content_match', stem: '일치하지 않는 것은?', passage: passage)],
      'context_vocab': [
        _q(type: 'context_vocab', stem: '문맥상 의미는?', word: '정의', passage: passage),
      ],
      'inference': [
        _q(type: 'inference', stem: '추론할 수 있는 것은?', word: '평등', passage: passage),
      ],
    };
    final plan = KoreanExamSetBuilder.build(
      banks: banks,
      passageText: passage,
      mode: KoreanQuizSessionMode.exam,
      random: Random(5),
    );
    final snapshots = [
      for (final q in plan.questions)
        (q['_passageSnapshot'] as Map)['text'].toString(),
    ];
    expect(snapshots.toSet().length, 1);
    expect(RegExp(r'[ⓐⓑⓒⓓⓔ]정의').hasMatch(snapshots.first), isTrue);
    expect(RegExp(r'[ⓐⓑⓒⓓⓔ]평등').hasMatch(snapshots.first), isTrue);
  });

  test('부정 발문이 적으면 경고만 남긴다', () {
    final banks = {
      'content_match': [_q(type: 'content_match', stem: '일치하는 것은?')],
      'inference': [_q(type: 'inference', stem: '추론할 수 있는 것은?')],
      'viewpoint': [_q(type: 'viewpoint', stem: '보기로 적절한 것은?')],
      'context_vocab': [_q(type: 'context_vocab', stem: '문맥상 의미는?')],
    };
    final plan = KoreanExamSetBuilder.build(
      banks: banks,
      passageText: shortPassage,
      random: Random(6),
    );
    expect(
      plan.warnings.any((w) => w.contains('적절하지 않은 것은')),
      isTrue,
    );
  });
}
