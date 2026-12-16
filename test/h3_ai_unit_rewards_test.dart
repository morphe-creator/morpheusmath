import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_ai_unit_rewards.dart';

void main() {
  group('고3 인공지능 수학 단원 완료 보상', () {
    late Map<String, int> orbs;
    late Set<String> items;
    Future<bool> earn(int amount, {required String reason, String? dedupeKey}) async {
      expect(reason, H3AiUnitRewards.reason);
      if (orbs.containsKey(dedupeKey)) return false;
      orbs[dedupeKey!] = amount;
      return true;
    }

    Future<bool> drop(String itemId, {required String dedupeKey}) async => items.add('$dedupeKey/$itemId');

    setUp(() {
      orbs = {};
      items = {};
    });

    test('네 단원의 트리 id를 알아보고 다른 고3 훅과 겹치지 않는다', () {
      expect(H3AiUnitRewards.unitOf('고3-AI기초-01'), 'h3-ai-intro');
      expect(H3AiUnitRewards.unitOf('고3-AI자료-응용'), 'h3-ai-data');
      expect(H3AiUnitRewards.unitOf('고3-AI예측-03'), 'h3-ai-pred');
      expect(H3AiUnitRewards.unitOf('고3-AI최적-02'), 'h3-ai-opt');
      for (final other in ['고3-이차곡선-01', '고3-벡터-01', '고3-공간-01', '고3-수열극한-01', '고3-미분법-01', '고3-적분법-01', '고3-확률-01']) {
        expect(H3AiUnitRewards.covers(other), isFalse, reason: other);
      }
      expect(H3AiUnitRewards.unitIds, ['h3-ai-intro', 'h3-ai-data', 'h3-ai-pred', 'h3-ai-opt']);
      expect(H3AiUnitRewards.playItemOf.keys, H3AiUnitRewards.unitIds);
      expect(H3AiUnitRewards.playItemLabel.keys, H3AiUnitRewards.unitIds);
      expect(H3AiUnitRewards.playItemOf.values.toSet().length, 4);
    });

    test('통과하면 구슬과 플레이 아이템을 한 번만 준다', () async {
      final a = await H3AiUnitRewards.claimUnitClear(treeId: '고3-AI최적-01', passed: true, earnOrb: earn, dropItem: drop);
      expect(a, '「최적화와 의사결정」 단원 완료! 호롱의 구슬 3개 · 플레이 아이템 「경사 썰매」를 받았어요.');
      expect(orbs, {'h3ai_unit_clear:h3-ai-opt': 3});
      expect(items, {'h3ai_unit_item:h3-ai-opt/play_item.ai_descent_sled'});
      expect(await H3AiUnitRewards.claimUnitClear(treeId: '고3-AI최적-03', passed: true, earnOrb: earn, dropItem: drop), isNull);
      expect(orbs.length, 1);
    });

    test('통과하지 못했거나 학년 제한이면 주지 않는다', () async {
      expect(await H3AiUnitRewards.claimUnitClear(treeId: '고3-AI자료-01', passed: false, earnOrb: earn), isNull);
      expect(await H3AiUnitRewards.claimUnitClear(treeId: '고3-AI자료-01', passed: true, earnOrb: earn, eligible: false), isNull);
      expect(await H3AiUnitRewards.claimUnitClear(treeId: '고3-벡터-01', passed: true, earnOrb: earn), isNull);
      expect(orbs, isEmpty);
    });

    test('플레이 아이템 지갑이 없으면 구슬만 준다', () async {
      final a = await H3AiUnitRewards.claimUnitClear(treeId: '고3-AI기초-02', passed: true, earnOrb: earn);
      expect(a, '「인공지능과 수학」 단원 완료! 호롱의 구슬 3개를 받았어요.');
    });

    test('안내 문구 잇기', () {
      expect(H3AiUnitRewards.join(null, null), isNull);
      expect(H3AiUnitRewards.join('', '구슬'), '구슬');
      expect(H3AiUnitRewards.join('별빛 결정 1개', '구슬'), '별빛 결정 1개\n구슬');
    });
  });
}
