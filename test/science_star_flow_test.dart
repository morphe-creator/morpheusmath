import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/science_concept_checks.dart';
import 'package:morpheusmath/features/science/data/science_star_flow.dart';
import 'package:morpheusmath/features/science/data/science_star_session_repository.dart';
import 'package:morpheusmath/features/science/domain/science_accuracy_grading.dart';
import 'package:morpheusmath/features/science/domain/science_star_settlement.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _topic = 'P-FL-01';

class _Wallet {
  _Wallet(this.balance);
  int balance;
  final List<String> ledger = [];
  int refundCalls = 0;
  bool failNextRefund = false;

  Future<bool> spend(int cost, String label) async {
    if (balance < cost) return false;
    balance -= cost;
    ledger.add('-$cost $label');
    return true;
  }

  Future<void> refund(int amount, String label) async {
    if (failNextRefund) {
      failNextRefund = false;
      throw StateError('지급 중단을 가정');
    }
    refundCalls++;
    balance += amount;
    ledger.add('+$amount $label');
  }
}

Future<({ScienceStarFlow flow, ScienceStarSessionRepository repo, _Wallet wallet})>
    _make({int stars = 10}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final repo = ScienceStarSessionRepository(prefs);
  final wallet = _Wallet(stars);
  final flow = ScienceStarFlow(repo, spend: wallet.spend, refund: wallet.refund);
  return (flow: flow, repo: repo, wallet: wallet);
}

List<String> get _conceptIds => ScienceConceptChecks.idsOfTopic(_topic);

Future<void> _answerConcept(ScienceStarFlow flow, {required int wrong}) async {
  final ids = _conceptIds;
  for (var i = 0; i < ids.length; i++) {
    await flow.recordConcept(_topic, ids[i], i >= wrong);
  }
}

void main() {
  group('정산 계산', () {
    test('36문항(개념 13 + 연습 23): 틀린 개수별 별', () {
      const expected = {
        0: 3, 1: 3, 2: 3, 3: 3, // 92% 이상
        4: 2, 5: 2, 6: 2, 7: 2, // 89~81%
        8: 1, 9: 1, 10: 1, // 78~72%
        11: 0, 12: 0, 20: 0,
      };
      expected.forEach((wrong, stars) {
        final o = ScienceStarOutcome(
          conceptTotal: 13,
          conceptCorrect: 13 - (wrong > 13 ? 13 : wrong),
          practiceTotal: 23,
          practiceCorrect: 23 - (wrong > 13 ? wrong - 13 : 0),
          conceptSpent: 3,
          practiceSpent: 1,
        );
        expect(o.wrong, wrong);
        expect(o.stars, stars, reason: '틀린 $wrong개 → ${o.percent}%');
        expect(
          o.stars,
          ScienceAccuracyGrading.starsFromPercent(
            (((36 - wrong) / 36) * 100).round(),
          ),
        );
        expect(o.refundAmount, stars == 3 ? 4 : 0);
      });
    });

    test('별 3개를 지키는 틀린 개수 한도', () {
      expect(ScienceStarOutcome.allowedWrongForThreeStars(36), 3);
      expect(ScienceStarOutcome.allowedWrongForThreeStars(23), 2);
      expect(ScienceStarOutcome.allowedWrongForThreeStars(10), 1);
    });

    test('개념 기록이 없으면 개념 문제를 틀린 것으로 센다', () {
      final o = ScienceStarOutcome.compute(
        conceptIds: _conceptIds,
        conceptResults: const {},
        conceptSpent: 3,
        practiceCorrect: 23,
        practiceTotal: 23,
        practiceSpent: 1,
      );
      expect(o.conceptTotal, 13);
      expect(o.wrongConcept, 13);
      expect(o.wrongPractice, 0);
      expect(o.stars, 0);
      expect(o.refundAmount, 0);
      expect(o.wrongSummary, '틀린 13개 (개념 13 · 연습 0)');
    });

    test('개념 소모가 0이면 개념 문제를 세지 않고 연습만 평가한다', () {
      final o = ScienceStarOutcome.compute(
        conceptIds: _conceptIds,
        conceptResults: const {},
        conceptSpent: 0,
        practiceCorrect: 21,
        practiceTotal: 23,
        practiceSpent: 1,
      );
      expect(o.conceptTotal, 0);
      expect(o.total, 23);
      expect(o.stars, 3);
      expect(o.refundAmount, 1);
      expect(o.wrongSummary, '틀린 2개 (연습 2)');
    });

    test('문구: 환급 여부와 틀린 개수', () {
      const perfect = ScienceStarOutcome(
        conceptTotal: 13, conceptCorrect: 13,
        practiceTotal: 23, practiceCorrect: 23,
        conceptSpent: 3, practiceSpent: 1,
      );
      expect(perfect.wrongSummary, '틀린 문제 없음');
      expect(perfect.refundSummary, contains('4개를 모두 돌려받았다'));
      const two = ScienceStarOutcome(
        conceptTotal: 13, conceptCorrect: 10,
        practiceTotal: 23, practiceCorrect: 21,
        conceptSpent: 3, practiceSpent: 1,
      );
      expect(two.wrongSummary, '틀린 5개 (개념 3 · 연습 2)');
      expect(two.refundSummary, contains('4개는 돌려받지 못했다'));
    });

    test('저장했다가 읽으면 같다', () {
      const o = ScienceStarOutcome(
        conceptTotal: 13, conceptCorrect: 12,
        practiceTotal: 23, practiceCorrect: 22,
        conceptSpent: 3, practiceSpent: 1,
      );
      final back = ScienceStarOutcome.fromJson(o.toJson())!;
      expect(back.toJson(), o.toJson());
      expect(ScienceStarOutcome.fromJson('x'), isNull);
    });
  });

  group('저장소', () {
    test('기록이 없던 기기에서는 빈 값이고 키도 만들지 않는다', () async {
      final t = await _make();
      expect(t.repo.conceptResults(_topic), isEmpty);
      expect(t.repo.session(_topic), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(scienceConceptChecksKey), isFalse);
      expect(prefs.containsKey(scienceStarSessionKey), isFalse);
    });

    test('개념 결과는 첫 시도만 남고 지우면 사라진다', () async {
      final t = await _make();
      expect(await t.repo.recordConcept(_topic, 'P-FL-01-K-1', false), isTrue);
      expect(await t.repo.recordConcept(_topic, 'P-FL-01-K-1', true), isFalse);
      await t.repo.recordConcept(_topic, 'P-FL-01-K-2', true);
      expect(t.repo.conceptResults(_topic), {
        'P-FL-01-K-1': false,
        'P-FL-01-K-2': true,
      });
      await t.repo.clearConcept(_topic);
      expect(t.repo.conceptResults(_topic), isEmpty);
    });

    test('깨진 저장값은 없는 것으로 읽는다', () async {
      SharedPreferences.setMockInitialValues({
        scienceConceptChecksKey: '{깨짐',
        scienceStarSessionKey: '[1,2]',
      });
      final prefs = await SharedPreferences.getInstance();
      final repo = ScienceStarSessionRepository(prefs);
      expect(repo.conceptResults(_topic), isEmpty);
      expect(repo.session(_topic), isNull);
      expect(await repo.recordConcept(_topic, 'P-FL-01-K-1', true), isTrue);
    });

    test('다른 단원 기록과 섞이지 않는다', () async {
      final t = await _make();
      await t.repo.recordConcept('P-FL-03', 'P-FL-03-K-1', true);
      await t.repo.recordConcept(_topic, 'P-FL-01-K-1', false);
      expect(t.repo.conceptResults('P-FL-03'), {'P-FL-03-K-1': true});
      await t.repo.clearConcept(_topic);
      expect(t.repo.conceptResults('P-FL-03'), {'P-FL-03-K-1': true});
    });
  });

  group('별 흐름 시나리오', () {
    test('3별: 개념 3 + 연습 1을 전부 돌려받고 두 번째 정산은 환급하지 않는다', () async {
      final t = await _make(stars: 10);
      expect(await t.flow.enterConcept(_topic), ScienceStarEntryResult.charged);
      expect(t.wallet.balance, 7);
      await _answerConcept(t.flow, wrong: 1);
      expect(await t.flow.enterPractice(_topic), ScienceStarEntryResult.charged);
      expect(t.wallet.balance, 6);
      final o = (await t.flow.settle(
        _topic,
        conceptIds: _conceptIds,
        practiceCorrect: 23,
        practiceTotal: 23,
      ))!;
      expect(o.wrong, 1);
      expect(o.stars, 3);
      expect(t.wallet.balance, 10);
      expect(t.wallet.refundCalls, 1);
      final again = (await t.flow.settle(
        _topic,
        conceptIds: _conceptIds,
        practiceCorrect: 0,
        practiceTotal: 23,
      ))!;
      expect(again.toJson(), o.toJson());
      expect(t.wallet.balance, 10);
      expect(t.wallet.refundCalls, 1);
    });

    test('2별: 소모 4개를 그대로 유지한다', () async {
      final t = await _make(stars: 10);
      await t.flow.enterConcept(_topic);
      await _answerConcept(t.flow, wrong: 2);
      await t.flow.enterPractice(_topic);
      final o = (await t.flow.settle(
        _topic,
        conceptIds: _conceptIds,
        practiceCorrect: 21,
        practiceTotal: 23,
      ))!;
      expect(o.wrong, 4);
      expect(o.stars, 2);
      expect(o.refundAmount, 0);
      expect(t.wallet.balance, 6);
      expect(t.wallet.refundCalls, 0);
    });

    test('0별: 소모 4개를 그대로 유지한다', () async {
      final t = await _make(stars: 10);
      await t.flow.enterConcept(_topic);
      await _answerConcept(t.flow, wrong: 13);
      await t.flow.enterPractice(_topic);
      final o = (await t.flow.settle(
        _topic,
        conceptIds: _conceptIds,
        practiceCorrect: 5,
        practiceTotal: 23,
      ))!;
      expect(o.stars, 0);
      expect(t.wallet.balance, 6);
    });

    test('강제종료(연습 중 이탈): 소모 확정, 다음 입장은 새 세션으로 다시 쓴다', () async {
      final t = await _make(stars: 10);
      await t.flow.enterConcept(_topic);
      await _answerConcept(t.flow, wrong: 0);
      await t.flow.enterPractice(_topic);
      expect(t.wallet.balance, 6);
      // 정산 없이 앱이 꺼졌다가 개념 노드부터 다시 들어온다.
      expect(await t.flow.enterConcept(_topic), ScienceStarEntryResult.charged);
      expect(t.wallet.balance, 3);
      expect(t.repo.conceptResults(_topic), isEmpty);
      expect(t.wallet.refundCalls, 0);
      expect(t.repo.session(_topic)!.phase, ScienceStarPhase.concept);
    });

    test('연습만 다시 들어오면 앞 소모는 확정하고 연습만 평가한다', () async {
      final t = await _make(stars: 10);
      await t.flow.enterConcept(_topic);
      await _answerConcept(t.flow, wrong: 0);
      await t.flow.enterPractice(_topic);
      expect(await t.flow.enterPractice(_topic), ScienceStarEntryResult.charged);
      expect(t.wallet.balance, 5); // 3 + 1 + 1
      final s = t.repo.session(_topic)!;
      expect(s.conceptSpent, 0);
      expect(s.practiceSpent, 1);
      final o = (await t.flow.settle(
        _topic,
        conceptIds: _conceptIds,
        practiceCorrect: 23,
        practiceTotal: 23,
      ))!;
      expect(o.conceptTotal, 0);
      expect(o.refundAmount, 1);
      expect(t.wallet.balance, 6);
    });

    test('재진입(개념만 하고 나갔다가 다시 들어옴): 더 쓰지 않고 기록을 이어 간다', () async {
      final t = await _make(stars: 10);
      await t.flow.enterConcept(_topic);
      await t.flow.recordConcept(_topic, 'P-FL-01-K-1', false);
      expect(await t.flow.enterConcept(_topic), ScienceStarEntryResult.resumed);
      expect(t.wallet.balance, 7);
      expect(t.repo.conceptResults(_topic), {'P-FL-01-K-1': false});
      // 다시 풀어도 첫 시도가 남는다.
      await t.flow.recordConcept(_topic, 'P-FL-01-K-1', true);
      expect(t.repo.conceptResults(_topic)['P-FL-01-K-1'], isFalse);
    });

    test('정산 뒤 다시 들어오면 새 세션으로 3개를 새로 쓴다', () async {
      final t = await _make(stars: 10);
      await t.flow.enterConcept(_topic);
      await _answerConcept(t.flow, wrong: 0);
      await t.flow.enterPractice(_topic);
      await t.flow.settle(_topic,
          conceptIds: _conceptIds, practiceCorrect: 23, practiceTotal: 23);
      expect(t.wallet.balance, 10);
      expect(await t.flow.enterConcept(_topic), ScienceStarEntryResult.charged);
      expect(t.wallet.balance, 7);
      expect(t.repo.conceptResults(_topic), isEmpty);
      expect(t.repo.session(_topic)!.phase, ScienceStarPhase.concept);
    });

    test('개념 없이 연습만: 1개 소모, 3별이면 1개 환급', () async {
      final t = await _make(stars: 5);
      expect(await t.flow.enterPractice(_topic), ScienceStarEntryResult.charged);
      expect(t.wallet.balance, 4);
      final o = (await t.flow.settle(_topic,
          conceptIds: _conceptIds, practiceCorrect: 22, practiceTotal: 23))!;
      expect(o.stars, 3);
      expect(t.wallet.balance, 5);
    });

    test('별이 모자라면 들어가지 못하고 세션도 만들지 않는다', () async {
      final t = await _make(stars: 2);
      expect(await t.flow.enterConcept(_topic), ScienceStarEntryResult.insufficient);
      expect(t.wallet.balance, 2);
      expect(t.repo.session(_topic), isNull);
      final t0 = await _make(stars: 0);
      expect(await t0.flow.enterPractice(_topic), ScienceStarEntryResult.insufficient);
      expect(t0.repo.session(_topic), isNull);
    });

    test('개념 단계가 아닐 때 온 개념 결과는 무시한다', () async {
      final t = await _make(stars: 10);
      await t.flow.recordConcept(_topic, 'P-FL-01-K-1', true);
      expect(t.repo.conceptResults(_topic), isEmpty);
      await t.flow.enterPractice(_topic);
      await t.flow.recordConcept(_topic, 'P-FL-01-K-1', true);
      expect(t.repo.conceptResults(_topic), isEmpty);
    });

    test('세션이 없거나 연습 전이면 정산하지 않는다', () async {
      final t = await _make(stars: 10);
      expect(
        await t.flow.settle(_topic,
            conceptIds: _conceptIds, practiceCorrect: 23, practiceTotal: 23),
        isNull,
      );
      await t.flow.enterConcept(_topic);
      expect(
        await t.flow.settle(_topic,
            conceptIds: _conceptIds, practiceCorrect: 23, practiceTotal: 23),
        isNull,
      );
      expect(t.wallet.refundCalls, 0);
    });

    test('환급 도중 앱이 꺼져도 다음에 한 번만 돌려준다', () async {
      final t = await _make(stars: 10);
      await t.flow.enterConcept(_topic);
      await _answerConcept(t.flow, wrong: 0);
      await t.flow.enterPractice(_topic);
      t.wallet.failNextRefund = true;
      await expectLater(
        t.flow.settle(_topic,
            conceptIds: _conceptIds, practiceCorrect: 23, practiceTotal: 23),
        throwsStateError,
      );
      expect(t.wallet.balance, 6);
      final pending = t.repo.session(_topic)!;
      expect(pending.isSettled, isTrue);
      expect(pending.refundPaid, isFalse);
      await t.flow.payPendingRefund(_topic);
      expect(t.wallet.balance, 10);
      await t.flow.payPendingRefund(_topic);
      expect(t.wallet.balance, 10);
      expect(t.wallet.refundCalls, 1);
    });

    test('저장된 세션은 다른 흐름 객체에서도 같게 읽힌다(재시작)', () async {
      final t = await _make(stars: 10);
      await t.flow.enterConcept(_topic);
      final prefs = await SharedPreferences.getInstance();
      final repo2 = ScienceStarSessionRepository(prefs);
      final flow2 = ScienceStarFlow(repo2, spend: t.wallet.spend, refund: t.wallet.refund);
      expect(await flow2.enterConcept(_topic), ScienceStarEntryResult.resumed);
      expect(t.wallet.balance, 7);
    });
  });
}
