import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

void main() {
  test('ECO II: three dialogues and 186 independent practice items', () {
    final spec = [
      ('ECO-04', '시장균형의결정과변동', 5, ['수요량', '균형', '곡선 자체', '가로축']),
      ('ECO-05', '시장기능의효율성과한계', 4, ['총잉여', '효율', '형평', '외부 효과', '정보 비대칭']),
      ('ECO-06', '공공부문의경제적역할과시장개입', 5, ['공공재', '비경합성', '비배제성', '가격 상한', '정부 실패']),
    ];
    var all = 0;
    final sourceText = <String>{};
    for (final (id, topic, prompts, terms) in spec) {
      const dir = 'docs/social_pilots/eco_course/';
      final raw = File('$dir${id}_$topic.txt').readAsStringSync();
      final lesson = convertSocialConceptTxt(raw, knownUnitIds: {id});
      expect(lesson.issues.where((it) => it.error), isEmpty, reason: id);
      expect(lesson.prompts, prompts, reason: id);
      for (final t in terms) {
        expect(raw, contains(t), reason: id);
      }
      final bankText = File('$dir$id.practice.txt').readAsStringSync();
      for (final line in bankText.split(RegExp(r'\r?\n')).where((it) => it.startsWith('본문:'))) {
        expect(sourceText.add(line.trim()), isTrue, reason: 'duplicate source: $id — $line');
      }
      final bank = parsePracticeTxt(bankText, expectedUnit: id);
      final ox = bank.statementPool(PracticeStage.ox).toList();
      final data = bank.statementPool(PracticeStage.evidence).toList();
      final p = bank.pool(PracticeStage.practicalOne).toList();
      final f = bank.pool(PracticeStage.practicalTwo).toList();
      expect([ox.length, data.length, p.length, f.length], [30, 12, 10, 10], reason: id);
      all += ox.length + data.length + p.length + f.length;
      expect(ox.where((it) => it.truth).length, 15, reason: id);
      expect(data.where((it) => it.truth).length, 6, reason: id);
      expect(data.map((it) => it.sourceId).toSet().length, 4, reason: id);
      expect(f.map((it) => it.sourceId).toSet().length, 6, reason: id);
      expect(f.map((it) => it.sourceId).toSet().intersection({
        ...data.map((it) => it.sourceId), ...p.map((it) => it.sourceId)
      }), isEmpty, reason: id);
      for (final set in [p, f]) {
        for (var position = 0; position < 5; position++) {
          expect(set.where((it) => it.answerIndex == position).length, 2, reason: id);
        }
      }
      for (final it in [...ox, ...data].where((v) => !v.truth)) {
        expect(it.text.split(it.errorPhrase!).length, 2, reason: '$id:${it.id}');
      }
      expect(reviewPracticeBank(bank), isEmpty, reason: id);
    }
    expect(all, 186);
  });
}