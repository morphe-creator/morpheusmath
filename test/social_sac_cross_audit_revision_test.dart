import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/practice_txt/practice_txt.dart';

const _paths = {
  'SAC-01': 'docs/social_pilots/sac01/SAC-01.practice.reviewed_v3_20261211.txt',
  'SAC-02': 'docs/social_pilots/sac_course/i01/SAC-02.practice.txt',
  'SAC-03': 'docs/social_pilots/sac_course/i02a/SAC-03.practice.txt',
  'SAC-04': 'docs/social_pilots/sac_course/i03/SAC-04.practice.txt',
  'SAC-05': 'docs/social_pilots/sac_course/ii01/SAC-05.practice.txt',
  'SAC-06': 'docs/social_pilots/sac_course/ii02/SAC-06.practice.txt',
  'SAC-07': 'docs/social_pilots/sac_course/ii03/SAC-07.practice.txt',
  'SAC-08': 'docs/social_pilots/sac_course/ii04/SAC-08.practice.txt',
  'SAC-09': 'docs/social_pilots/sac_course/iii01/SAC-09.practice.txt',
  'SAC-10': 'docs/social_pilots/sac_course/iii02/SAC-10.practice.txt',
  'SAC-11': 'docs/social_pilots/sac_course/iii03/SAC-11.practice.txt',
  'SAC-12': 'docs/social_pilots/sac_course/iii04/SAC-12.practice.txt',
  'SAC-13': 'docs/social_pilots/sac_course/iv01/SAC-13.practice.txt',
  'SAC-14': 'docs/social_pilots/sac_course/iv02/SAC-14.practice.txt',
  'SAC-15': 'docs/social_pilots/sac_course/iv03/SAC-15.practice.txt',
};

PracticeBank _load(String id) =>
    parsePracticeTxt(File(_paths[id]!).readAsStringSync(), expectedUnit: id);

String _correct(PracticeBank bank, String id) {
  final q = bank.statements[id]!;
  expect(q.truth, isFalse);
  expect(q.text.split(q.errorPhrase!).length, 2);
  return q.text.replaceFirst(q.errorPhrase!, q.correction!);
}

void main() {
  test('SAC 전범위 15단원 총 941문항: 조합형의 내부 진술은 독립 문항에서 제외', () {
    var total = 0;
    for (final id in _paths.keys) {
      final bank = _load(id);
      final ox = bank.statementPool(PracticeStage.ox).toList();
      expect(ox.where((q) => q.truth).length, 15, reason: id);
      final evidence = bank.statementPool(PracticeStage.evidence).toList();
      final p = bank.pool(PracticeStage.practicalOne).toList();
      final f = bank.pool(PracticeStage.practicalTwo).toList();
      expect(
        [ox.length, evidence.length, p.length, f.length],
        [
          30,
          switch (id) {
            'SAC-01' => 17,
            'SAC-15' => 13,
            _ => 12,
          },
          id == 'SAC-01' ? 11 : 10,
          switch (id) {
            'SAC-07' || 'SAC-13' => 11,
            'SAC-15' => 12,
            _ => 10,
          },
        ],
        reason: id,
      );
      for (final q in bank.statements.values.where((s) => !s.truth)) {
        expect(_correct(bank, q.id), isNot(q.text), reason: '$id:${q.id}');
      }
      for (final list in [p, f]) {
        for (var i = 0; i < 5; i++) {
          expect(
            list.where((q) => q.answerIndex == i).length,
            inInclusiveRange(2, 3),
            reason: id,
          );
        }
      }
      expect(
        f.map((q) => q.sourceId).toSet().intersection({
          ...p.map((q) => q.sourceId),
          ...evidence.map((q) => q.sourceId),
        }),
        isEmpty,
        reason: id,
      );
      expect(reviewPracticeBank(bank), isEmpty, reason: id);
      total += ox.length + evidence.length + p.length + f.length;
    }
    expect(total, 941);
  });

  test('정답·해설과 실제 OX 구절 치환의 대표 오류가 재발하지 않는다', () {
    final q = _load('SAC-02').questions.singleWhere((v) => v.id == 'F05');
    expect(q.answer, '3');
    expect(q.explanation, contains('④·⑤'));
    expect(q.explanation, isNot(contains('③·④')));
    expect(_correct(_load('SAC-07'), 'X17'), contains('규범의 약화와 혼란을'));
    expect(_correct(_load('SAC-07'), 'D06'), contains('있지만 학생마다'));
    expect(_correct(_load('SAC-08'), 'D03'), '자료에는 환승객 수의 변화가 나오지 않는다.');
    expect(
      _correct(_load('SAC-09'), 'D05'),
      '가족 모임과 영상 동아리가 영화를 즐긴 이유는 서로 달랐다.',
    );
    expect(_correct(_load('SAC-09'), 'X26'), isNot(contains('다른 해석은 줄어들어')));
  });
}
