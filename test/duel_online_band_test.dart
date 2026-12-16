import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/data/duel_online_bands.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';

void main() {
  const heldOut = <String>[
    'E-ADD-22',
    'E-ADD-24',
    'E-ADD-25',
    'E-ADD-26',
    'E-ADD-27',
    'E-ADD-28',
    'E-SUB-21',
    'E-SUB-22',
    'E-SUB-23',
    'E-FM-01',
    'E-FM-06',
    'E-FD-06',
    'E-MUL-11',
    'E-MUL-12',
    'E-PAT-01',
    'E-PAT-02',
    'E-NUM-01',
    'E-NUM-02',
    'E-NUM-04',
    'E-NUM-05',
    'E-NUM-06',
    'mul_10',
    'mul_20',
    'div_10',
    'div_20',
  ];

  test('세 채널 목록은 겹치지 않고 앱에 있는 레벨만 쓴다', () {
    final known = {for (final level in allSkillLevels) level.id};
    final seen = <String>{};
    expect(DuelOnlineBands.foundation, hasLength(24));
    expect(DuelOnlineBands.standard, hasLength(32));
    expect(DuelOnlineBands.advanced, hasLength(25));
    for (final band in DuelOnlineBand.values) {
      final ids = DuelOnlineBands.stageIds(band);
      expect(ids.toSet(), hasLength(ids.length), reason: band.labelKo);
      for (final id in ids) {
        expect(seen.add(id), isTrue, reason: '$id 가 두 채널에 있습니다');
        expect(known.contains(id), isTrue, reason: id);
        expect(heldOut.contains(id), isFalse, reason: id);
      }
    }
    for (final id in heldOut) {
      expect(seen.contains(id), isFalse, reason: id);
    }
  });

  test('각 채널은 방 최대 문항 수까지 뽑힌다', () {
    for (final band in DuelOnlineBand.values) {
      final questions = DuelOnlineBands.build(
        band: band,
        count: DuelOnlineSettings.questionCountOptions.last,
        seed: 11,
      );
      expect(
        questions,
        hasLength(DuelOnlineSettings.questionCountOptions.last),
        reason: band.labelKo,
      );
      expect(
        questions.map((q) => q.prompt).toSet(),
        hasLength(questions.length),
        reason: band.labelKo,
      );
      for (final q in questions) {
        expect(q.options.length, greaterThanOrEqualTo(4), reason: q.prompt);
        expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
