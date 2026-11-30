import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_estimate.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_session.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_item_bank.dart';

void main() {
  test('전부 틀림·전부 맞힘·난이도별 분포의 추정 IQ 범위', () {
    const cases = <String, (List<int>, int, int)>{
      'all_wrong': ([0, 0, 0, 0, 0], 55, 70),
      'all_right': ([8, 8, 8, 8, 8], 135, 145),
      'L1_only': ([8, 0, 0, 0, 0], 70, 88),
      'L1L2': ([8, 8, 0, 0, 0], 85, 100),
      'L1L3': ([8, 8, 8, 0, 0], 100, 120),
      'L1L4': ([8, 8, 8, 8, 0], 120, 140),
      'L4L5_only': ([0, 0, 0, 8, 8], 105, 125),
      'half_all': ([4, 4, 4, 4, 4], 90, 115),
      'guess_all': ([2, 2, 2, 2, 2], 70, 85),
      'avg_pattern': ([8, 6, 4, 2, 0], 90, 110),
      'strong': ([8, 8, 7, 5, 3], 115, 135),
      'weak': ([6, 3, 1, 0, 0], 70, 90),
      'hard_many_easy_miss': ([4, 5, 6, 7, 7], 115, 140),
      'easy_all_hard_half': ([8, 8, 4, 4, 4], 108, 130),
    };

    final buf = StringBuffer('IQ_SIMULATION\n');
    buf.writeln('scenario\tL1-L5\tIQ\trange');
    cases.forEach((name, value) {
      final (pattern, lo, hi) = value;
      final iq = IqEstimate.simulate(pattern);
      buf.writeln('$name\t${pattern.join(",")}\t$iq\t$lo-$hi');
      expect(iq, inInclusiveRange(lo, hi), reason: name);
      expect(iq, inInclusiveRange(IqEstimate.minIq, IqEstimate.maxIq));
    });
    // ignore: avoid_print
    print(buf.toString());

    final easyOnly = IqEstimate.simulate(const [8, 0, 0, 0, 0]);
    final hardOnly = IqEstimate.simulate(const [0, 0, 0, 8, 8]);
    final allRight = IqEstimate.simulate(const [8, 8, 8, 8, 8]);
    final allWrong = IqEstimate.simulate(const [0, 0, 0, 0, 0]);
    final guess = IqEstimate.simulate(const [2, 2, 2, 2, 2]);
    expect(easyOnly, lessThan(allRight));
    expect(easyOnly, lessThan(100), reason: '쉬운 문항만 맞히면 평균을 넘기지 않는다');
    expect(hardOnly, greaterThan(easyOnly), reason: '고난도만 맞힌 값이 쉬운 문항만보다 낮으면 안 된다');
    expect(hardOnly, greaterThan(guess));
    expect(allWrong, lessThan(guess));
    expect(allRight, IqEstimate.maxIq);
  });

  test('추정 IQ는 평균 100·표준편차 15 척도이고 55~145로 자른다', () {
    expect(IqEstimate.mean, 100);
    expect(IqEstimate.sd, 15);
    expect(IqEstimate.minIq, 55);
    expect(IqEstimate.maxIq, 145);
    expect(
      IqEstimate.fromLevelScores(const {}),
      IqEstimate.baseIq,
    );
  });

  test('세션 결과는 난이도 분포에 맞는 추정 IQ를 넣는다', () {
    final session = IqGeneratorCatalog.startSession(
      const IqSessionArgs(seed: 20261127),
    );
    for (var i = 0; i < session.length; i++) {
      final item = session.items[i];
      final pass = item.difficulty <= 2;
      session.answer(i, pass ? item.answerIndex : (item.answerIndex + 1) % 4);
    }
    final result = session.toResult();
    expect(result.correct, 16);
    expect(result.iqEstimate, IqEstimate.simulate(const [8, 8, 0, 0, 0]));
    expect(result.iqEstimate, inInclusiveRange(85, 100));
  });
}
