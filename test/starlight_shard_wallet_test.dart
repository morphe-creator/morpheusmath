// 별빛 파편(공용 강화 재료) 지갑 · 등급별 드롭 확률 · 공용 드롭 헬퍼.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_crystal_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';

/// 정해 둔 값을 차례로 돌려주는 난수(드롭 판정 · 2개 판정 순서).
class _Seq implements Random {
  _Seq(this.values);
  final List<double> values;
  int i = 0;

  @override
  double nextDouble() => values[i++ % values.length];
  @override
  bool nextBool() => nextDouble() < 0.5;
  @override
  int nextInt(int max) => (nextDouble() * max).floor();
}

Future<(ProviderContainer, SharedPreferences)> _make(Map<String, Object> v) async {
  SharedPreferences.setMockInitialValues(v);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  return (c, prefs);
}

void main() {
  group('등급별 드롭 확률', () {
    test('좋은 등급일수록 확률이 높다: S 85 · A 60 · B 35 · C 15 · D 5 · F 0', () {
      expect(StarlightShardRewards.chanceOf('S'), 0.85);
      expect(StarlightShardRewards.chanceOf('A'), 0.60);
      expect(StarlightShardRewards.chanceOf('B'), 0.35);
      expect(StarlightShardRewards.chanceOf('C'), 0.15);
      expect(StarlightShardRewards.chanceOf('D'), 0.05);
      expect(StarlightShardRewards.chanceOf('F'), 0.0);
      final order = ['S', 'A', 'B', 'C', 'D', 'F'];
      for (var i = 0; i < order.length - 1; i++) {
        expect(
          StarlightShardRewards.chanceOf(order[i]),
          greaterThan(StarlightShardRewards.chanceOf(order[i + 1])),
          reason: '${order[i]} > ${order[i + 1]}',
        );
        expect(
          StarlightShardRewards.doubleChanceOf(order[i]),
          greaterThanOrEqualTo(StarlightShardRewards.doubleChanceOf(order[i + 1])),
        );
      }
      // 소문자 · 공백 허용, 모르는 글자는 0%.
      expect(StarlightShardRewards.chanceOf(' a '), 0.60);
      expect(StarlightShardRewards.chanceOf('Z'), 0.0);
      expect(StarlightShardRewards.chanceOf(''), 0.0);
      expect(StarlightShardRewards.chanceSummary(), 'S 85% · A 60% · B 35% · C 15%');
    });

    test('roll: 경계값(확률 바로 아래는 드롭 · 이상이면 꽝), 1개 또는 2개', () {
      // 첫 난수 = 드롭 판정, 둘째 난수 = 2개 판정.
      expect(StarlightShardRewards.roll('S', _Seq([0.8499, 0.9])), 1);
      expect(StarlightShardRewards.roll('S', _Seq([0.8499, 0.39])), 2);
      expect(StarlightShardRewards.roll('S', _Seq([0.85, 0.0])), 0);
      expect(StarlightShardRewards.roll('A', _Seq([0.59, 0.24])), 2);
      expect(StarlightShardRewards.roll('A', _Seq([0.59, 0.25])), 1);
      expect(StarlightShardRewards.roll('B', _Seq([0.34, 0.5])), 1);
      expect(StarlightShardRewards.roll('C', _Seq([0.14, 0.0])), 1, reason: 'C는 항상 1개');
      expect(StarlightShardRewards.roll('C', _Seq([0.15, 0.0])), 0);
      expect(StarlightShardRewards.roll('F', _Seq([0.0, 0.0])), 0, reason: 'F는 절대 드롭 없음');
      for (final g in StarlightShardRewards.dropChance.keys) {
        for (final r in [0.0, 0.3, 0.7, 0.999]) {
          final n = StarlightShardRewards.roll(g, _Seq([r, r]));
          expect(n, inInclusiveRange(0, StarlightShardRewards.maxPerDrop));
        }
      }
    });

    test('많이 굴리면 등급 순서대로 평균 획득량이 줄어든다(고정 시드)', () {
      double mean(String g) {
        final r = Random(2026);
        var sum = 0;
        const n = 20000;
        for (var i = 0; i < n; i++) {
          sum += StarlightShardRewards.roll(g, r);
        }
        return sum / n;
      }

      final m = {for (final g in ['S', 'A', 'B', 'C', 'D', 'F']) g: mean(g)};
      expect(m['S']!, closeTo(0.85 * 1.40, 0.04));
      expect(m['A']!, closeTo(0.60 * 1.25, 0.04));
      expect(m['B']!, closeTo(0.35 * 1.10, 0.03));
      expect(m['C']!, closeTo(0.15, 0.02));
      expect(m['F'], 0);
      expect(m['S']!, greaterThan(m['A']!));
      expect(m['A']!, greaterThan(m['B']!));
      expect(m['B']!, greaterThan(m['C']!));
      expect(m['C']!, greaterThan(m['D']!));
      expect(m['D']!, greaterThan(m['F']!));
    });

    test('정답 수 → 등급 글자(오답 0 = S, 1 = A …)', () {
      expect(StarlightShardRewards.gradeOfScore(correct: 10, total: 10), 'S');
      expect(StarlightShardRewards.gradeOfScore(correct: 9, total: 10), 'A');
      expect(StarlightShardRewards.gradeOfScore(correct: 8, total: 10), 'B');
      expect(StarlightShardRewards.gradeOfScore(correct: 7, total: 10), 'C');
      expect(StarlightShardRewards.gradeOfScore(correct: 0, total: 10), 'F');
      expect(StarlightShardRewards.gradeOfScore(correct: 0, total: 0), 'F');
    });
  });

  group('지갑 · 저장', () {
    test('받기 · 쓰기 · 모자라면 null · 중복 키 무시', () {
      var w = const StarlightShardWallet();
      w = w.earn(3, reason: 'r', dedupeKey: 'k1');
      expect(w.balance, 3);
      expect(w.earn(5, reason: 'r', dedupeKey: 'k1'), same(w), reason: '같은 키는 두 번 주지 않는다');
      expect(w.earn(0, reason: 'r'), same(w));
      final s = w.spend(2, reason: 'u', contentId: 'x')!;
      expect(s.balance, 1);
      expect(s.totalSpent, 2);
      expect(s.history.first.delta, -2);
      expect(w.spend(4, reason: 'u'), isNull);
      expect(w.spend(-1, reason: 'u'), isNull);
    });

    test('JSON 왕복 · 깨진 데이터는 빈 지갑 · 기록은 40개까지', () async {
      var w = const StarlightShardWallet();
      for (var i = 0; i < 60; i++) {
        w = w.earn(1, reason: 'r', dedupeKey: 'k$i');
      }
      expect(w.history.length, StarlightShardWallet.maxHistory);
      final back = StarlightShardWallet.fromMap(jsonDecode(jsonEncode(w.toMap())));
      expect(back.balance, 60);
      expect(back.totalEarned, 60);
      expect(back.claimedKeys.length, 60);
      expect(StarlightShardWallet.fromMap('nope').balance, 0);
      final (c, prefs) = await _make({StorageKeys.starlightShardWalletV1: '{깨짐'});
      expect(c.read(starlightShardControllerProvider).balance, 0);
      expect(prefs.getString(StorageKeys.starlightShardWalletV1), '{깨짐');
    });

    test('저장 키는 구슬 · 별빛 결정과 따로 있고 서로 섞이지 않는다', () async {
      expect(StorageKeys.starlightShardWalletV1, 'starlight_shard_wallet_v1');
      expect(
        {StorageKeys.starlightShardWalletV1, StorageKeys.horongOrbWallet, StorageKeys.starlightCrystalWalletV1}.length,
        3,
      );
      final (c, prefs) = await _make({
        StorageKeys.horongOrbWallet: jsonEncode({'balance': 4}),
        StorageKeys.starlightCrystalWalletV1: jsonEncode({'balance': 2}),
      });
      expect(await c.read(starlightShardControllerProvider.notifier).earn(5, reason: 't'), isTrue);
      expect(c.read(starlightShardControllerProvider).balance, 5);
      expect(c.read(horongOrbControllerProvider).balance, 4);
      expect(c.read(starlightCrystalControllerProvider).balance, 2);
      expect(StarlightShardRepository(prefs).load().balance, 5);
      expect(HorongOrbRepository(prefs).load().balance, 4);
    });
  });

  group('공용 드롭 헬퍼(claimDrop · claimDropForScore)', () {
    test('S 등급이면 드롭되어 지갑에 쌓이고 다시 열어도 남는다', () async {
      final (c, prefs) = await _make({});
      final ctl = c.read(starlightShardControllerProvider.notifier);
      final got = await ctl.claimDrop(grade: 'S', random: _Seq([0.1, 0.1]));
      expect(got, 2);
      expect(c.read(starlightShardControllerProvider).balance, 2);
      expect(c.read(starlightShardControllerProvider).history.first.reason, StarlightShardRewards.dropReason);
      expect(StarlightShardRepository(prefs).load().balance, 2);
    });

    test('꽝이면 0개이고 지갑은 그대로, F는 아무리 운이 좋아도 0개', () async {
      final (c, _) = await _make({});
      final ctl = c.read(starlightShardControllerProvider.notifier);
      expect(await ctl.claimDrop(grade: 'C', random: _Seq([0.9, 0.0])), 0);
      expect(await ctl.claimDrop(grade: 'F', random: _Seq([0.0, 0.0])), 0);
      expect(c.read(starlightShardControllerProvider).balance, 0);
      expect(c.read(starlightShardControllerProvider).history, isEmpty);
    });

    test('같은 dedupeKey는 한 번만 굴린다', () async {
      final (c, _) = await _make({});
      final ctl = c.read(starlightShardControllerProvider.notifier);
      expect(await ctl.claimDrop(grade: 'S', dedupeKey: 'set-1', random: _Seq([0.0, 0.9])), 1);
      expect(await ctl.claimDrop(grade: 'S', dedupeKey: 'set-1', random: _Seq([0.0, 0.0])), 0);
      expect(c.read(starlightShardControllerProvider).balance, 1);
      // 꽝이었던 키는 쌓이지 않으므로 다시 굴릴 수 있다(저장하지 않음).
      expect(await ctl.claimDrop(grade: 'C', dedupeKey: 'set-2', random: _Seq([0.9])), 0);
      expect(await ctl.claimDrop(grade: 'S', dedupeKey: 'set-2', random: _Seq([0.0, 0.9])), 1);
    });

    test('claimDropForScore는 정답 수로 등급을 구해 굴린다', () async {
      final (c, _) = await _make({});
      final ctl = c.read(starlightShardControllerProvider.notifier);
      // 10문제 중 9개 = A(60%): 0.59는 드롭, 0.61은 꽝.
      expect(await ctl.claimDropForScore(correct: 9, total: 10, random: _Seq([0.59, 0.9])), 1);
      expect(await ctl.claimDropForScore(correct: 9, total: 10, random: _Seq([0.61, 0.0])), 0);
      // 같은 난수여도 등급이 낮으면 꽝: 0.5는 B(35%)에서 꽝.
      expect(await ctl.claimDropForScore(correct: 8, total: 10, random: _Seq([0.5, 0.0])), 0);
      expect(c.read(starlightShardControllerProvider).balance, 1);
    });

    test('내 학년보다 낮은 콘텐츠는 보상이 없다(구슬 · 별빛 결정과 같은 규칙)', () async {
      final (c, _) = await _make({StorageKeys.learnerSchoolGrade: 'm1'});
      final ctl = c.read(starlightShardControllerProvider.notifier);
      expect(await ctl.claimDrop(grade: 'S', contentGrade: 5, random: _Seq([0.0, 0.9])), 0);
      expect(await ctl.claimDrop(grade: 'S', contentGrade: 7, random: _Seq([0.0, 0.9])), 1);
      expect(c.read(starlightShardControllerProvider).balance, 1);
    });

    test('난수 Provider를 덮어쓰면 기본 난수 대신 쓴다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        starlightShardRandomProvider.overrideWithValue(_Seq([0.0, 0.0])),
      ]);
      addTearDown(c.dispose);
      expect(await c.read(starlightShardControllerProvider.notifier).claimDrop(grade: 'S'), 2);
    });
  });

  group('쓰기(능력치 강화 · 시뮬레이션 강화 공용)', () {
    test('모자라면 false로 아무것도 쓰지 않고, 충분하면 차감하며 기록한다', () async {
      final (c, _) = await _make({StorageKeys.starlightShardWalletV1: jsonEncode({'balance': 3})});
      final ctl = c.read(starlightShardControllerProvider.notifier);
      expect(await ctl.spend(4, reason: 'sim_upgrade', contentId: 'sail:1'), isFalse);
      expect(c.read(starlightShardControllerProvider).balance, 3);
      expect(await ctl.spend(2, reason: 'sim_upgrade', contentId: 'sail:1'), isTrue);
      expect(c.read(starlightShardControllerProvider).balance, 1);
      final e = c.read(starlightShardControllerProvider).history.first;
      expect((e.reason, e.contentId, e.delta), ('sim_upgrade', 'sail:1', -2));
      expect(await ctl.spend(-1, reason: 'x'), isFalse);
    });

    test('개발자 계정은 쓰지 않고 통과한다', () async {
      final (c, _) = await _make({StorageKeys.googleUserEmail: AdminConfig.googleEmail});
      final ctl = c.read(starlightShardControllerProvider.notifier);
      expect(ctl.canSpend(99), isTrue);
      expect(await ctl.spend(99, reason: 'sim_upgrade'), isTrue);
      expect(c.read(starlightShardControllerProvider).totalSpent, 0);
    });
  });
}
