import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  const directory = 'docs/tech_home_pilot';
  for (var n = 1; n <= 3; n++) {
    final id = 'THM-0$n';
    test('$id shared TXT, lesson parser and ten-question OX draw', () {
      final raw = File('$directory/$id.txt').readAsStringSync();
      // This is only a compatibility probe, not an app registration.
      final converted = convertSocialConceptTxt(
        raw.replaceFirst('@교과 기술·가정', '@교과 사회'),
        knownUnitIds: {id},
      );
      expect(converted.ok, isTrue, reason: converted.issues.join('\n'));
      final lessons = ElemConceptMarkdown.parseDocument(converted.converted);
      expect(lessons.single.unitId, id);
      expect(lessons.single.plan, isNotNull);
      expect(converted.prompts, 3);
      expect(converted.figures, 3);
      expect(converted.recapItems, 2);
      final bank = parsePracticeTxt(
        File('$directory/$id.practice.txt').readAsStringSync(),
        expectedUnit: id,
      );
      expect(bank.sources.length, 2);
      expect(bank.statements.length, 12);
      expect(bank.questions.length, 6);
      expect(reviewPracticeBank(bank), isEmpty);
      final longest = bank.questions.where((q) {
        final answer = q.options[q.answerIndex!];
        return q.options.where((s) => s.length >= answer.length).length == 1;
      });
      expect(longest.length, lessThanOrEqualTo(1), reason: 'longest answer bias');
      for (var round = 0; round < 12; round++) {
        final drawn = bank.draw(PracticeStage.ox, 10, round: round);
        expect(drawn.map((s) => s.id).toSet().length, 10);
        expect(drawn.where((s) => s.truth).length, 5);
      }
      expect(bank.pool(PracticeStage.practicalTwo).every((q) => q.sourceId == 'T1'), isTrue);
    });
  }
}
