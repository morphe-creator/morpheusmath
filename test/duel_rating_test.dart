import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/duel/domain/duel_rating.dart';

DuelMember _m(String uid, int correct, int ms, {bool retired = false}) =>
    DuelMember(
      uid: uid,
      displayName: uid,
      status: DuelMemberStatus.submitted,
      correctCount: correct,
      elapsedMs: ms,
      retired: retired,
    );

void main() {
  test('급수 라벨', () {
    expect(DuelRating.gradeLabel(40), '10급');
    expect(DuelRating.gradeLabel(100), '10급');
    expect(DuelRating.gradeLabel(149), '10급');
    expect(DuelRating.gradeLabel(150), '9급');
    expect(DuelRating.gradeLabel(550), '1급');
    expect(DuelRating.gradeLabel(600), '초단');
    expect(DuelRating.gradeLabel(650), '2단');
    expect(DuelRating.gradeLabel(1000), '9단');
    expect(DuelRating.gradeLabel(5000), '9단');
  });

  test('인원별 점수표', () {
    List<int> row(int n) => [
      for (var p = 1; p <= n; p++) DuelRating.positionDelta(p, n),
    ];
    expect(row(2), [10, -10]);
    expect(row(3), [11, 0, -11]);
    expect(row(4), [12, 4, -4, -12]);
    expect(row(5), [13, 7, 0, -7, -13]);
    expect(row(6), [14, 8, 3, -3, -8, -14]);
    expect(row(7), [15, 10, 5, 0, -5, -10, -15]);
    expect(row(8), [16, 11, 7, 2, -2, -7, -11, -16]);
  });

  test('기권은 꼴찌, 동점은 평균', () {
    final p = DuelRating.placements([
      _m('a', 10, 5000),
      _m('b', 10, 5000),
      _m('c', 0, 300000, retired: true),
    ]);
    expect(p['a']!.rank, 1);
    expect(p['b']!.rank, 1);
    expect(p['a']!.delta, 6); // (11 + 0) / 2 반올림
    expect(p['c']!.rank, 3);
    expect(p['c']!.delta, -11);
  });

  test('마감 시간 선택지', () {
    expect(DuelSettleLimit.options, [30, 60, 90, 120, 150, 180]);
    expect(DuelSettleLimit.label(90), '1분 30초');
    expect(DuelSettleLimit.normalize(null), 120);
    expect(DuelSettleLimit.normalize(999), 180);
  });

  test('통계 기록은 최근 10판만 남긴다', () {
    var s = const DuelStats();
    for (var i = 0; i < 12; i++) {
      s = s.record(DuelMatchEntry(
        rank: 1, players: 2, correct: i, total: 20, elapsedMs: 1000, delta: 10,
      ));
    }
    expect(s.recent.length, 10);
    expect(s.rating, 220);
    expect(s.best!.correct, 11);
  });
}