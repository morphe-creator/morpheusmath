import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  const dir = 'docs/tech_home_pilot/batch_03_middle';
  for (final id in [
    'THM-10',
    'THM-11',
    'THM-12',
    'THM-13',
    'THM-14',
    'THM-15',
  ]) {
    test('$id 대화·표·요약과 자료해석형 문항을 읽는다', () {
      final raw = File(
        '$dir/$id.txt',
      ).readAsStringSync().replaceFirst('@교과 기술·가정', '@교과 사회');
      final converted = convertSocialConceptTxt(
        raw,
        knownUnitIds: {id},
        assetExists: (path) => File(path).existsSync(),
      );
      expect(converted.ok, isTrue, reason: converted.issues.join(' | '));
      final lesson = ElemConceptMarkdown.parseDocument(
        converted.converted,
      ).single;
      expect(lesson.unitId, id);
      expect(lesson.plan, isNotNull);
      expect(converted.prompts, 3);
      expect(converted.figures, 3);
      expect(converted.recapItems, 2);
      final bank = parsePracticeTxt(
        File('$dir/$id.practice.txt').readAsStringSync(),
        expectedUnit: id,
      );
      expect(bank.sources.length, 2);
      expect(bank.questions.length, 3);
      expect(bank.statements.length, 10);
      final draw = bank.draw(PracticeStage.ox, 10, round: 0);
      expect(draw.where((s) => s.truth).length, 5);
      expect(bank.questions.any((q) => q.answerIndex == null), isFalse);
      for (final q in bank.questions) {
        expect(q.options.toSet().length, 5);
        expect(q.sourceId, q.stage == PracticeStage.practicalTwo ? 'T1' : 'S1');
      }
    });
  }
}
