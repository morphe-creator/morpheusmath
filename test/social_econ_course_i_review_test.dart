import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

const _base = 'docs/social_pilots/eco_course/';
const _units = [
  ('ECO-02', '경제문제해결과시장경제', ['전통', '계획', '재산권', '계약', '가격']),
  ('ECO-03', '경제적유인과합리적선택', ['매몰비용', '경제적 유인', '한계 편익', '한계 비용', '순편익']),
];

void main() {
  test('ECO I: 186 countable items, concept prompts, and bank quality', () {
    final specs = [
      ('ECO-01','docs/social_pilots/eco01/', '희소성과기회비용', 4, ['기회비용']),
      for (final (id, label, terms) in _units) (id, _base, label, 5, terms),
    ];
    var total = 0;
    for (final (id, dir, label, prompts, terms) in specs) {
      final text = File('$dir${id}_$label.txt').readAsStringSync();
      final concept = convertSocialConceptTxt(text, knownUnitIds: {id});
      expect(concept.issues.where((i) => i.error), isEmpty, reason: id);
      expect(concept.prompts, prompts, reason: id);
      for (final term in terms) {
        expect(text, contains(term), reason: id);
      }
      final bank = parsePracticeTxt(
        File('$dir$id.practice.txt').readAsStringSync(), expectedUnit: id,
      );
      final ox = bank.statementPool(PracticeStage.ox).toList();
      final d = bank.statementPool(PracticeStage.evidence).toList();
      final p = bank.pool(PracticeStage.practicalOne).toList();
      final f = bank.pool(PracticeStage.practicalTwo).toList();
      expect([ox.length, d.length, p.length, f.length], [30, 12, 10, 10], reason: id);
      total += ox.length + d.length + p.length + f.length;
      expect(ox.where((q) => q.truth).length, 15, reason: id);
      expect(d.where((q) => q.truth).length, 6, reason: id);
      expect(d.map((q) => q.sourceId).toSet().length, 4, reason: id);
      expect(f.map((q) => q.sourceId).toSet().length, 6, reason: id);
      expect(f.map((q) => q.sourceId).toSet().intersection({
        ...p.map((q) => q.sourceId), ...d.map((q) => q.sourceId),
      }), isEmpty, reason: id);
      for (final stage in [p, f]) {
        for (var k = 0; k < 5; k++) {
          expect(stage.where((q) => q.answerIndex == k).length, 2, reason: id);
        }
      }
      for (final q in [...ox, ...d].where((q) => !q.truth)) {
        expect(q.text.split(q.errorPhrase!).length, 2, reason: '$id:${q.id}');
        expect(q.text.replaceFirst(q.errorPhrase!, q.correction!), isNot(q.text));
      }
      expect(reviewPracticeBank(bank), isEmpty, reason: id);
    }
    expect(total, 186);
  });
}