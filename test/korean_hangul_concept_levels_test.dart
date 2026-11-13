import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_concept_levels.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_level_progress.dart';

void main() {
  test('개념학습은 6단계이고 탭마다 10문제 이상 은행, 개념 페이지는 4~5장이다', () {
    final levels = KoreanHangulConceptLevels.levels;
    expect(levels, hasLength(KoreanHangulActivity.levelCount(KoreanHangulActivity.concept)));
    expect(KoreanHangulConceptLevels.questionsPerSession, 10);
    final ids = <String>{};
    for (final level in levels) {
      expect(
        level.concepts.length,
        greaterThanOrEqualTo(KoreanHangulConceptLevels.questionsPerSession),
        reason: level.title,
      );
      expect(
        level.practices.length,
        greaterThanOrEqualTo(KoreanHangulConceptLevels.questionsPerSession),
        reason: level.title,
      );
      expect(level.pages.length, inInclusiveRange(4, 5), reason: level.title);
      for (final q in [
        ...level.concepts.map((q) => (q.id, q.choices, q.correctIndex, q.question)),
        ...level.practices.map((q) => (q.id, q.choices, q.correctIndex, q.question)),
      ]) {
        expect(ids.add(q.$1), isTrue, reason: q.$1);
        expect(q.$2, hasLength(4), reason: q.$1);
        expect(q.$2.toSet(), hasLength(4), reason: q.$1);
        expect(q.$3, inInclusiveRange(0, 3), reason: q.$1);
        expect(q.$4.contains('㉠'), isFalse, reason: q.$1);
      }
    }
  });

  test('한 번 풀 때 탭마다 겹치지 않는 10문제를 섞어 낸다', () {
    final random = Random(7);
    for (final level in KoreanHangulConceptLevels.levels) {
      for (final pool in [level.concepts, level.practices]) {
        final session = KoreanHangulConceptLevels.session(pool, random: random);
        expect(session, hasLength(10));
        expect(session.toSet(), hasLength(10));
        expect(pool.toSet().containsAll(session), isTrue);
      }
      final ids = [
        for (var i = 0; i < 20; i++)
          KoreanHangulConceptLevels.session(level.practices, random: random)
              .map((q) => q.id)
              .join(','),
      ];
      expect(ids.toSet().length, greaterThan(1), reason: level.title);
    }
  });

  test('어려운 문법 용어를 쓰지 않는다', () {
    const banned = ['음절', '초성', '중성', '종성', '표기', '품사', '주격조사'];
    for (final level in KoreanHangulConceptLevels.levels) {
      final text = [
        level.title,
        level.subtitle,
        for (final p in level.pages) ...[p.title, p.body, ...p.examples],
        ...level.mistakes,
        for (final q in level.concepts) ...[q.question, ...q.choices, q.explanation],
        for (final q in level.practices) ...[q.question, ...q.choices, q.explanation],
      ].join(' ');
      for (final word in banned) {
        expect(text.contains(word), isFalse, reason: '${level.title} $word');
      }
    }
  });
}
