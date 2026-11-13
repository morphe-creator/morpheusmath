import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_choice_order.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_memory.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 맵에 있는 연습·총괄평가 별의 levelId(-P).
List<String> _practiceLevels() => [
  for (final level in KoreanGrammarForest.allLevels)
    if (level.id.endsWith('-P')) level.id,
];

List<String> _topics() => [
  for (final level in KoreanGrammarForest.allLevels)
    if (level.id.endsWith('-T')) KoreanGrammarForest.topicIdOf(level.id),
];

void main() {
  test('시도마다 섞어도 정답 보기와 보기 묶음은 원래 문항과 같다', () {
    for (final levelId in _practiceLevels()) {
      final base = KoreanGrammarPractice.forLevelId(levelId);
      for (var seed = 0; seed < 12; seed++) {
        final shown = KoreanGrammarPractice.attemptForLevelId(
          levelId,
          random: Random(seed),
        );
        expect(shown.length, base.length, reason: levelId);
        for (var i = 0; i < base.length; i++) {
          final a = base[i];
          final b = shown[i];
          expect(b.id, a.id);
          expect([...b.choices]..sort(), [...a.choices]..sort(), reason: a.id);
          expect(
            b.choices[b.correctIndex],
            a.choices[a.correctIndex],
            reason: a.id,
          );
          expect(b.why, a.why, reason: a.id);
        }
      }
    }
  });

  test('섞인 정답 자리는 다섯 칸에 고루 퍼지고, 시도마다 달라진다', () {
    final counts = List<int>.filled(5, 0);
    var moved = 0;
    for (final levelId in _practiceLevels()) {
      final first = KoreanGrammarPractice.attemptForLevelId(
        levelId,
        random: Random(1),
      );
      final second = KoreanGrammarPractice.attemptForLevelId(
        levelId,
        random: Random(2),
      );
      for (var i = 0; i < first.length; i++) {
        if (first[i].keepChoiceOrder) continue;
        counts[first[i].correctIndex]++;
        if (first[i].correctIndex != second[i].correctIndex) moved++;
      }
    }
    final total = counts.reduce((a, b) => a + b);
    for (final c in counts) {
      expect(c / total, lessThan(0.3), reason: '$counts');
    }
    expect(moved, greaterThan(total ~/ 2));
  });

  test('순서를 지켜야 하는 문항은 규칙으로 잡혀 섞이지 않는다', () {
    final locked = <String>{};
    for (final levelId in _practiceLevels()) {
      final base = KoreanGrammarPractice.forLevelId(levelId);
      final shown = KoreanGrammarPractice.attemptForLevelId(
        levelId,
        random: Random(7),
      );
      for (var i = 0; i < base.length; i++) {
        if (!base[i].keepChoiceOrder) continue;
        locked.add(base[i].id);
        expect(shown[i].choices, base[i].choices, reason: base[i].id);
        expect(shown[i].correctIndex, base[i].correctIndex);
      }
    }
    expect(
      locked,
      containsAll(<String>[
        'KG-PH-01-P-14', // ㉠, ㉡, ㉠과 ㉡ …
        'KG-PH-02-P-6', // 마지막 칸 「셋 모두 마찰음이다」
        'KG-PH-05-P-4', // 〈보기〉 ㄱ, ㄴ 조합
        'KG-PH-06-P-3', // 〈보기〉 ㄱ, ㄷ 조합
        'KG-WD-01-P-3', // 2 · 3 · 4 · 5 · 7
        'KG-ST-R2-P-2', // 마지막 칸 「없다」
      ]),
    );
  });

  test('순서 규칙: 조합형·메타 보기·차례 수·번호 참조만 잠근다', () {
    String? reason(String q, List<String> c) =>
        KoreanGrammarChoiceOrder.lockReason('x', q, c);
    expect(
      reason('<보기> ㄱ. 가 ㄴ. 나 ㄷ. 다 중 옳은 것만 고른 것은?', [
        'ㄱ',
        'ㄴ',
        'ㄱ, ㄴ',
        'ㄴ, ㄷ',
        'ㄱ, ㄴ, ㄷ',
      ]),
      isNotNull,
    );
    expect(reason('보어는?', ['그', '학생이', '는', '아니다', '없다']), isNotNull);
    expect(reason('답은?', ['가', '나', '다', '모두 맞음']), isNotNull);
    expect(reason('답은?', ['①과 ②', '가', '나', '다']), isNotNull);
    expect(reason('몇 개?', ['2개', '3개', '4개', '5개']), isNotNull);
    // 일반 문항과, 자음 묶음(〈보기〉 표지가 아님)은 섞는다.
    expect(reason('파찰음만 묶인 것은?', ['ㅅ, ㅆ', 'ㄱ, ㄲ', 'ㅈ, ㅉ, ㅊ']), isNull);
    expect(reason('옳은 것은?', ['없다', 'ㅎ', 'ㅊ']), isNull);
    expect(reason('수는?', ['19', '40', '21', '29']), isNull);
    // 초등 「없음」 칸도 같은 규칙으로 잠긴다.
    expect(
      KoreanGrammarChoiceOrder.lockReason('EL-SOUND-NONE', '“집”의 받침은 무엇일까요?', [
        'ㅈ',
        'ㅣ',
        'ㅂ',
        '없음',
      ]),
      isNotNull,
    );
  });

  test('keepChoiceOrder 문항은 shuffledChoices가 그대로 돌려준다', () {
    const item = SciencePredictItem(
      id: 'x',
      question: 'q',
      choices: ['ㄱ', 'ㄴ', 'ㄱ, ㄴ'],
      correctIndex: 2,
      why: 'w',
      keepChoiceOrder: true,
    );
    final out = item.shuffledChoices(Random(3));
    expect(out.choices, item.choices);
    expect(out.correctIndex, 2);
  });

  test('해설은 보기 번호(①, 3번)로 가리키지 않는다', () {
    final ref = KoreanGrammarChoiceOrder.choiceNumberRef;
    for (final levelId in _practiceLevels()) {
      for (final item in KoreanGrammarPractice.forLevelId(levelId)) {
        if (item.keepChoiceOrder) continue;
        expect(ref.hasMatch(item.why), isFalse, reason: item.id);
        expect(ref.hasMatch(item.whyPoints ?? ''), isFalse, reason: item.id);
      }
    }
    for (final topic in _topics()) {
      for (final quiz in KoreanGrammarMemory.forTopic(topic)!.quizzes) {
        if (quiz.keepChoiceOrder) continue;
        expect(ref.hasMatch(quiz.why), isFalse, reason: quiz.id);
      }
    }
  });
}
