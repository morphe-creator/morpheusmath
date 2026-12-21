import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  for (final id in [
    'THM-04',
    'THM-05',
    'THM-06',
    'THH-01',
    'THH-02',
    'THH-03',
  ]) {
    test('$id balanced assessment and distinct practice source', () {
      final bank = parsePracticeTxt(
        File(
          'docs/tech_home_pilot/batch_01/$id.practice.txt',
        ).readAsStringSync(),
        expectedUnit: id,
      );
      // THH-02 adds P203 (U2, 2026-12-17 review: compare one function across homes).
      expect(bank.questions.length, id == 'THH-02' ? 8 : 7);
      expect(bank.statements.length, 12);
      for (final q in bank.questions) {
        expect(q.options.toSet().length, 5);
        expect(q.answerIndex, isNotNull);
        expect(
          q.sourceId,
          q.id == 'P103'
              ? 'U1'
              : q.id == 'P203'
                  ? 'U2'
                  : (q.stage == PracticeStage.practicalTwo ? 'T1' : 'S1'),
        );
      }
      for (var round = 0; round < 10; round++) {
        final drawn = bank.draw(PracticeStage.ox, 10, round: round);
        expect(drawn.length, 10);
        expect(drawn.where((q) => q.truth).length, 5);
      }
    });
  }
}
