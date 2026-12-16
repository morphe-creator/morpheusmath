import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/h3_geo_unit_rewards.dart';

void main() {
  group('고3 기하 단원 완료 보상', () {
    late Map<String, int> orbs;
    late Set<String> items;
    Future<bool> earn(int amount, {required String reason, String? dedupeKey}) async {
      if (orbs.containsKey(dedupeKey)) return false;
      orbs[dedupeKey!] = amount;
      return true;
    }

    Future<bool> drop(String itemId, {required String dedupeKey}) async => items.add('$dedupeKey/$itemId');

    setUp(() {
      orbs = {};
      items = {};
    });

    test('세 단원의 트리 id를 알아본다', () {
      expect(H3GeoUnitRewards.unitOf('고3-이차곡선-01'), 'h3-conic');
      expect(H3GeoUnitRewards.unitOf('고3-벡터-01'), 'h3-vec');
      expect(H3GeoUnitRewards.unitOf('고3-공간-01'), 'h3-space');
      expect(H3GeoUnitRewards.unitOf('고3-경우의수-01'), isNull);
      expect(H3GeoUnitRewards.covers('고2-수열-01'), isFalse);
    });

    test('통과하면 구슬과 플레이 아이템을 한 번만 준다', () async {
      final a = await H3GeoUnitRewards.claimUnitClear(treeId: '고3-공간-01', passed: true, earnOrb: earn, dropItem: drop);
      expect(a, contains('공간도형과 공간좌표'));
      expect(a, contains('호롱의 구슬 3개'));
      expect(orbs, {'h3geo_unit_clear:h3-space': 3});
      expect(items, {'h3geo_unit_item:h3-space/play_item_geo_space_cube'});
      final again = await H3GeoUnitRewards.claimUnitClear(treeId: '고3-공간-01', passed: true, earnOrb: earn, dropItem: drop);
      expect(again, isNull);
      expect(orbs.length, 1);
    });

    test('통과하지 못했거나 학년 제한이면 주지 않는다', () async {
      expect(await H3GeoUnitRewards.claimUnitClear(treeId: '고3-벡터-01', passed: false, earnOrb: earn), isNull);
      expect(await H3GeoUnitRewards.claimUnitClear(treeId: '고3-벡터-01', passed: true, earnOrb: earn, eligible: false), isNull);
      expect(await H3GeoUnitRewards.claimUnitClear(treeId: '고3-확률-01', passed: true, earnOrb: earn), isNull);
      expect(orbs, isEmpty);
    });

    test('플레이 아이템 지갑이 없으면 구슬만 준다', () async {
      final a = await H3GeoUnitRewards.claimUnitClear(treeId: '고3-이차곡선-01', passed: true, earnOrb: earn);
      expect(a, '「이차곡선」 단원 완료! 호롱의 구슬 3개를 받았어요.');
    });

    test('안내 문구 잇기', () {
      expect(H3GeoUnitRewards.join(null, null), isNull);
      expect(H3GeoUnitRewards.join('별빛 결정 1개', null), '별빛 결정 1개');
      expect(H3GeoUnitRewards.join('별빛 결정 1개', '구슬'), '별빛 결정 1개\n구슬');
    });
  });
}
