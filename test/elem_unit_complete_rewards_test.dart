import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_diff2_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_integ2_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_seqlim_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_unit_complete_rewards.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_diff2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_integ2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_seqlim.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';

/// 지갑 흉내: dedupeKey가 같으면 두 번 주지 않는다(HorongOrbController와 같은 규칙).
class _FakeOrbs {
  final keys = <String>{};
  var balance = 0;
  final reasons = <String>[];
  Future<bool> earn(int amount, {required String reason, String? dedupeKey}) async {
    if (dedupeKey != null && !keys.add(dedupeKey)) return false;
    balance += amount;
    reasons.add(reason);
    return true;
  }
}

class _FakeDrops implements ElemPlayItemDropSink {
  final got = <String>{};
  @override
  Future<bool> grant(ElemPlayItemDrop drop) async => got.add(drop.dedupeKey);
}

void main() {
  group('대단원 완료 보상 훅(구슬 · 공용 플레이 아이템)', () {
    test('미적분Ⅱ 세 단원의 모든 트리 · 사다리 · 평가 트리가 제 단원으로 이어진다', () {
      for (final (u, ladder) in [(unitH3SeqLim, h3SeqLimLadder), (unitH3Diff2, h3Diff2Ladder), (unitH3Integ2, h3Integ2Ladder)]) {
        expect(ElemUnitCompleteRewards.enabledUnits.containsKey(u.id), isTrue);
        for (final t in u.allTrees) {
          expect(ElemUnitCompleteRewards.unitIdForTree(t.id), u.id, reason: t.id);
        }
        expect(ElemUnitCompleteRewards.unitIdForTree(ladder.treeId), u.id);
        expect(ElemUnitCompleteRewards.unitIdForTree('${ladder.treeId}/adv3'), u.id);
        expect(ElemUnitCompleteRewards.dropFor(u.id)!.itemId, startsWith('play_item.'));
      }
      // 기존 단원은 건드리지 않는다.
      expect(ElemUnitCompleteRewards.unitIdForTree('고2-극한-01'), isNull);
      expect(ElemUnitCompleteRewards.unitIdForTree('고3-통계-01'), isNull);
    });

    test('중 · 상 첫 통과에만 구슬 +1과 아이템, 두 번째는 없음', () async {
      final orbs = _FakeOrbs();
      final drops = _FakeDrops();
      Future<String?> run(ElemExamDifficulty d, bool passed, {bool eligible = true, String tree = '고3-미분법-01'}) =>
          ElemUnitCompleteRewards.onExamFinished(
              treeId: tree, difficultyId: d.id, passed: passed, eligible: (_) => eligible, earnOrb: orbs.earn, drops: drops);
      expect(await run(ElemExamDifficulty.mid, false), isNull);
      expect(await run(ElemExamDifficulty.low, true), isNull);
      expect(await run(ElemExamDifficulty.mid, true, eligible: false), isNull);
      expect(orbs.balance, 0);
      final first = await run(ElemExamDifficulty.mid, true);
      expect(first, '호롱의 구슬 +1 · 접선 나침반 획득');
      expect(await run(ElemExamDifficulty.high, true), isNull);
      expect(orbs.balance, 1);
      expect(orbs.reasons, [ElemUnitCompleteRewards.reason]);
      expect(drops.got, {'elem-unit-drop:h3-diff2'});
      expect(await run(ElemExamDifficulty.high, true, tree: '고3-적분법-01'), isNotNull);
      expect(orbs.balance, 2);
      expect(await run(ElemExamDifficulty.high, true, tree: '고2-극한-01'), isNull);
    });

    test('공용 인벤토리 없으면(기본 sink) 구슬만', () async {
      final orbs = _FakeOrbs();
      final msg = await ElemUnitCompleteRewards.onExamFinished(
          treeId: '고3-수열극한-01', difficultyId: 'high', passed: true, eligible: (_) => true, earnOrb: orbs.earn);
      expect(msg, '호롱의 구슬 +1');
      expect(ElemUnitCompleteRewards.merge('난이도 상 통과 · 별빛 결정 +2 획득!', msg), '난이도 상 통과 · 별빛 결정 +2 획득! · 대단원 완료! 호롱의 구슬 +1');
      expect(ElemUnitCompleteRewards.merge(null, msg), '대단원 완료! 호롱의 구슬 +1');
      expect(ElemUnitCompleteRewards.merge('x', null), 'x');
    });
  });
}
