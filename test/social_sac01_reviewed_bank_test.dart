import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  test('SAC-01 revision has balanced OX and independent 10 + 10 practical questions', () {
    final bank = parsePracticeTxt(
      File('docs/social_pilots/sac01/SAC-01.practice.reviewed_v2_20261211.txt').readAsStringSync(),
      expectedUnit: 'SAC-01',
      imageExists: (p) => File(p).existsSync(),
    );
    final ox = bank.statementPool(PracticeStage.ox).toList();
    expect(ox.length, 30);
    expect(ox.where((x) => x.truth).length, 15);
    expect(bank.statementPool(PracticeStage.evidence).length, 16);
    final r1 = bank.pool(PracticeStage.practicalOne).toList();
    final r2 = bank.pool(PracticeStage.practicalTwo).toList();
    expect(r1.length, 10);
    expect(r2.length, 10);
    expect(r2.map((q) => q.sourceId).toSet().length, greaterThanOrEqualTo(4));
    expect(r2.map((q) => q.sourceId).toSet().intersection(r1.map((q) => q.sourceId).toSet()), isEmpty);
    for (final q in [...r1, ...r2]) {
      expect(q.options.toSet().length, 5);
      expect(q.answerIndex, inInclusiveRange(0, 4));
      expect(q.explanation, isNotEmpty);
    }
    for (final n in [0, 1, 2]) {
      final sample = bank.draw(PracticeStage.ox, 10, round: n);
      expect(sample.map((q) => q.id).toSet().length, 10);
      expect(sample.where((q) => q.truth).length, 5);
    }
    expect(reviewPracticeBank(bank), isEmpty);
    for (final exam in [r1, r2]) {
      for (final index in [0, 1, 2, 3, 4]) {
        expect(exam.where((q) => q.answerIndex == index).length, 2);
      }
    }
  });
}
