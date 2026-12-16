import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  test('SAC-06 covers five dialogue choices and 62 bank items without fresh-source overlap', () {
    const d = 'docs/social_pilots/sac_course/ii02/';
    final source = File('${d}SAC-06_개인과사회집단및사회조직.txt').readAsStringSync();
    final parsed = convertSocialConceptTxt(
      source, knownUnitIds: const {'SAC-06'},
    );
    expect(parsed.issues.where((x) => x.error), isEmpty);
    expect(parsed.prompts, 5);
    for (final phrase in ['준거 집단', '비공식 조직', '자발적 결사체', '관료제', '목표 전치']) {
      expect(source, contains(phrase));
    }
    final bank = parsePracticeTxt(
      File('${d}SAC-06.practice.txt').readAsStringSync(), expectedUnit: 'SAC-06',
    );
    final ox = bank.statementPool(PracticeStage.ox).toList();
    final evidence = bank.statementPool(PracticeStage.evidence).toList();
    final p = bank.pool(PracticeStage.practicalOne).toList();
    final f = bank.pool(PracticeStage.practicalTwo).toList();
    expect([ox.length, evidence.length, p.length, f.length], [30, 12, 10, 10]);
    expect(ox.where((x) => x.truth).length, 15);
    expect(evidence.map((q) => q.sourceId).toSet().length, 4);
    expect(f.map((q) => q.sourceId).toSet().length, 6);
    expect(f.map((q) => q.sourceId).toSet().intersection(
      {...evidence.map((q) => q.sourceId), ...p.map((q) => q.sourceId)}), isEmpty);
    for (final list in [p, f]) {
      for (var i = 0; i < 5; i++) {
        expect(list.where((question) => question.answerIndex == i).length, 2);
      }
      final order = list.map((q) => q.answer).join();
      expect(order.substring(0, 5), isNot(order.substring(5)));
    }
    expect(reviewPracticeBank(bank), isEmpty);
  });
}
