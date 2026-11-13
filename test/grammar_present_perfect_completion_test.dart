import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_practice_session.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const levelId = 'E-GR-B-11B-P';

  test('현재완료 연습은 어떤 시드에서도 서로 다른 10문항으로 완주할 수 있다', () {
    for (var seed = 0; seed < 200; seed++) {
      final items = samplePracticeFor(levelId, random: Random(seed));
      expect(items, hasLength(10), reason: 'seed=$seed');
      expect(
        items.map((item) => item.id).toSet(),
        hasLength(10),
        reason: 'seed=$seed',
      );
      for (final item in items) {
        expect(item.isBuild, isTrue, reason: '${item.id} / seed=$seed');
        expect(
          item.acceptsBuilt(item.correctWords),
          isTrue,
          reason: '${item.id} / seed=$seed',
        );
      }
    }
  });

  test('현재완료는 점수와 관계없이 1회 완주하면 기기에 완료로 남는다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = GrammarScoreRepository(prefs);

    expect(repository.isPracticeComplete(levelId), isFalse);
    await repository.recordSession(levelId: levelId, correct: 0, total: 10);
    expect(repository.isPracticeComplete(levelId), isTrue);

    await repository.recordSession(levelId: levelId, correct: 10, total: 10);
    expect(repository.getAllBestRecords()[levelId]?.score, 100);
    expect(repository.isPracticeComplete(levelId), isTrue);
  });
}
